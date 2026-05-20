import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../data/models/car_model.dart';
import '../data/models/cart_item_model.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  late final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Web uses localhost; Android emulator uses 10.0.2.2 to reach host machine.
  // For a physical Android device, replace 10.0.2.2 with your PC's local IP (e.g. 192.168.1.x).
  static String get _baseUrl => kIsWeb
      ? 'http://localhost:8080/api/v1/api'
      : 'http://10.20.1.17:8080/api/v1/api';

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Interceptor to automatically append JWT token to every outgoing request
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'jwt_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          // Handle global network/response errors
          return handler.next(e);
        },
      ),
    );
  }

  /// Uploads an image file to the backend and returns the hosted URL.
  Future<String> uploadImage(XFile file) async {
    try {
      final bytes = await file.readAsBytes();
      final fileName = file.name;
      
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: fileName),
      });

      final response = await _dio.post(
        '/upload',
        data: formData,
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data['url'] as String;
      } else {
        throw ApiException('Failed to upload image. Status code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw ApiException(e.response?.data['message'] ?? e.message ?? 'Unknown error occurred during upload.');
    } catch (e) {
      throw ApiException('Unexpected error: $e');
    }
  }

  /// Authenticate user via username/email and password.
  /// Saves the JWT token and user ID to secure storage upon success.
  Future<bool> login(String usernameOrEmail, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'username': usernameOrEmail,
          'password': password,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> data = response.data;
        
        if (data['status'] == 'SUCCESS') {
          final String? token = data['token'];
          // Backend now returns real userId as a number
          final String userId = data['userId']?.toString() ?? '';

          if (token != null && userId.isNotEmpty) {
            await _storage.write(key: 'jwt_token', value: token);
            await _storage.write(key: 'user_id', value: userId);

            // Save real email from the login response
            if (data['email'] != null) {
              await _storage.write(key: 'profile_email', value: data['email'].toString());
            }
            // Save user role if provided
            if (data['role'] != null) {
              await _storage.write(key: 'user_role', value: data['role'].toString());
            }
            // Save username for profile display (only if not already set by register)
            if (data['username'] != null) {
              final existing = await _storage.read(key: 'profile_name');
              if (existing == null || existing.isEmpty || existing == 'Guest User') {
                await _storage.write(key: 'profile_name', value: data['username'].toString());
              }
            }
            return true;
          }
        }
      }
      throw ApiException('Invalid username or password.');
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw ApiException('An unexpected authentication error occurred.');
    }
  }

  /// Register a new user and pre-save profile data for immediate profile display.
  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: {
          'username': username,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 201) {
        // Pre-save profile data so it appears immediately after login
        await _storage.write(key: 'profile_name', value: username);
        await _storage.write(key: 'profile_email', value: email);
        return true;
      }
      throw ApiException('Registration failed. Please try again.');
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('An unexpected error occurred during registration.');
    }
  }

  /// Retrieve the catalog of available cars.
  Future<List<CarModel>> getCars() async {
    try {
      final response = await _dio.get('/cars');
      
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> dataList = response.data;
        return dataList.map((json) => CarModel.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw ApiException('Failed to load cars list.');
    }
  }

  /// Fetch user's cart items from backend.
  Future<List<CartItemModel>> getCart() async {
    try {
      final String? userIdStr = await _storage.read(key: 'user_id');
      if (userIdStr == null) {
        throw ApiException('User session not found. Please log in.');
      }
      final int userId = int.parse(userIdStr);

      final response = await _dio.get('/cart/$userId');
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> list = response.data;
        return list.map((json) => CartItemModel.fromJson(json)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw ApiException('Failed to retrieve cart items.');
    }
  }

  /// Add a car to the user's shopping cart.
  /// Resolves the logged-in user ID from secure storage automatically.
  Future<List<CartItemModel>> addToCart(int carId, int quantity) async {
    try {
      final String? userIdStr = await _storage.read(key: 'user_id');
      if (userIdStr == null) {
        throw ApiException('User session not found. Please log in.');
      }

      final int userId = int.parse(userIdStr);

      final response = await _dio.post(
        '/cart/add',
        data: {
          'userId': userId,
          'carId': carId,
          'quantity': quantity,
        },
      );

      if (response.statusCode == 201 && response.data != null) {
        final List<dynamic> list = response.data;
        return list.map((json) => CartItemModel.fromJson(json)).toList();
      }
      return getCart();
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to add item to cart.');
    }
  }

  /// Remove item from user's cart by item ID.
  Future<List<CartItemModel>> removeFromCart(int itemId) async {
    try {
      final response = await _dio.delete('/cart/remove/$itemId');
      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> list = response.data;
        return list.map((json) => CartItemModel.fromJson(json)).toList();
      }
      return getCart();
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw ApiException('Failed to remove item from cart.');
    }
  }

  /// Proceed with checkout.
  Future<void> checkout(List<CartItemModel> items) async {
    try {
      final String? userIdStr = await _storage.read(key: 'user_id');
      if (userIdStr == null) {
        throw ApiException('User session not found. Please log in.');
      }
      final int userId = int.parse(userIdStr);

      final listItems = items.map((i) => {
        'carId': i.carId,
        'quantity': i.quantity,
      }).toList();

      await _dio.post(
        '/orders/checkout',
        data: {
          'userId': userId,
          'items': listItems,
        },
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw ApiException('Checkout request failed.');
    }
  }

  /// Add a new car listing linked to the currently logged in user.
  Future<CarModel> addCar({
    required String brand,
    required String model,
    required int year,
    required double price,
    required String description,
    required int horsepower,
    required String fuelType,
    required String condition,
    required int kilometrage,
    required int maxSpeed,
    required String transmission,
    required String category,
    required List<String> imageUrls,
  }) async {
    try {
      final String? userIdStr = await _storage.read(key: 'user_id');
      if (userIdStr == null) {
        throw ApiException('User session not found. Please log in.');
      }
      final int userId = int.parse(userIdStr);

      final Map<String, dynamic> carData = {
        'brand': brand,
        'model': model,
        'year': year,
        'price': price,
        'description': description,
        'horsepower': horsepower,
        'fuelType': fuelType,
        'carCondition': condition,
        'kilometrage': kilometrage,
        'maxSpeed': maxSpeed,
        'transmission': transmission,
        'category': category,
        'images': imageUrls.map((url) => {'imageUrl': url}).toList(),
      };

      final response = await _dio.post(
        '/cars/add/$userId',
        data: carData,
      );

      if (response.statusCode == 200 && response.data != null) {
        return CarModel.fromJson(response.data);
      }
      throw ApiException('Failed to add car listing.');
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('An unexpected error occurred while listing the car.');
    }
  }

  Future<CarModel> updateCar({
    required int carId,
    required String brand,
    required String model,
    required int year,
    required double price,
    required String description,
    required int horsepower,
    required String fuelType,
    required String condition,
    required int kilometrage,
    required int maxSpeed,
    required String transmission,
    required String category,
    required List<String> imageUrls,
  }) async {
    try {
      final Map<String, dynamic> carData = {
        'brand': brand,
        'model': model,
        'year': year,
        'price': price,
        'description': description,
        'horsepower': horsepower,
        'fuelType': fuelType,
        'carCondition': condition,
        'kilometrage': kilometrage,
        'maxSpeed': maxSpeed,
        'transmission': transmission,
        'category': category,
        'images': imageUrls.map((url) => {'imageUrl': url}).toList(),
      };

      final response = await _dio.put(
        '/cars/update/$carId',
        data: carData,
      );

      if (response.statusCode == 200 && response.data != null) {
        return CarModel.fromJson(response.data);
      }
      throw ApiException('Failed to update car listing.');
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('An unexpected error occurred while updating the car.');
    }
  }

  /// Helper to convert DioException to user-friendly messages.
  ApiException _handleDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return ApiException('Network request timed out. Please check your internet connection.');
    }

    if (error.type == DioExceptionType.connectionError) {
      return ApiException('Unable to connect to server. Please ensure the backend is running.');
    }

    final response = error.response;
    if (response != null) {
      final int statusCode = response.statusCode ?? 500;
      final dynamic responseData = response.data;
      
      if (responseData is Map && responseData.containsKey('message')) {
        return ApiException(responseData['message'].toString(), statusCode: statusCode);
      }
      
      switch (statusCode) {
        case 400:
          return ApiException('Bad Request details mismatch.', statusCode: statusCode);
        case 401:
          return ApiException('Session expired or unauthorized credentials.', statusCode: statusCode);
        case 403:
          return ApiException('Access forbidden.', statusCode: statusCode);
        case 404:
          return ApiException('Requested resource not found.', statusCode: statusCode);
        case 500:
          return ApiException('Internal Server Error. Please try again later.', statusCode: statusCode);
        default:
          return ApiException('Server returned error status code: $statusCode', statusCode: statusCode);
      }
    }

    return ApiException('Connection failed. Please check backend address.');
  }
}
