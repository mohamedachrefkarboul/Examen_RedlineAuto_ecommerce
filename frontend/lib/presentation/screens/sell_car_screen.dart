import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/car_list_provider.dart';
import '../../services/notification_service.dart';
import '../../data/models/car_model.dart';

class SellCarScreen extends ConsumerStatefulWidget {
  final CarModel? existingCar;
  
  const SellCarScreen({Key? key, this.existingCar}) : super(key: key);

  @override
  ConsumerState<SellCarScreen> createState() => _SellCarScreenState();
}

class _SellCarScreenState extends ConsumerState<SellCarScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _horsepowerController = TextEditingController();
  final _kilometrageController = TextEditingController();
  final _maxSpeedController = TextEditingController();
  // Image gallery states
  List<String> _imageUrls = [];

  // Dropdown states
  String _selectedFuelType = 'Gasoline';
  String _selectedCondition = 'USED';
  String _selectedTransmission = 'Automatic';
  String _selectedCategory = 'Sedan';

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingCar != null) {
      final car = widget.existingCar!;
      _brandController.text = car.brand;
      _modelController.text = car.model;
      _yearController.text = car.year.toString();
      _priceController.text = car.price.toString();
      _descriptionController.text = car.description ?? '';
      _horsepowerController.text = car.horsepower?.toString() ?? '';
      _kilometrageController.text = car.kilometrage?.toString() ?? '';
      _maxSpeedController.text = car.maxSpeed?.toString() ?? '';
      
      _selectedFuelType = car.fuelType ?? 'Gasoline';
      _selectedCondition = car.carCondition ?? 'USED';
      _selectedTransmission = car.transmission ?? 'Automatic';
      _selectedCategory = car.category ?? 'Sedan';
      
      if (car.images.isNotEmpty) {
        _imageUrls = car.images.map((e) => e.imageUrl).toList();
      }
    } else {
      _imageUrls = ['https://images.unsplash.com/photo-1549399542-7e3f8b79c341?auto=format&fit=crop&w=800&q=80'];
    }
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _horsepowerController.dispose();
    _kilometrageController.dispose();
    _maxSpeedController.dispose();
    super.dispose();
  }

  Future<void> _submitListing() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final apiService = ref.read(apiServiceProvider);
      
      if (widget.existingCar != null) {
        await apiService.updateCar(
          carId: widget.existingCar!.id,
          brand: _brandController.text.trim(),
          model: _modelController.text.trim(),
          year: int.parse(_yearController.text.trim()),
          price: double.parse(_priceController.text.trim()),
          description: _descriptionController.text.trim(),
          horsepower: int.parse(_horsepowerController.text.trim()),
          fuelType: _selectedFuelType,
          condition: _selectedCondition,
          kilometrage: int.parse(_kilometrageController.text.trim()),
          maxSpeed: int.parse(_maxSpeedController.text.trim()),
          transmission: _selectedTransmission,
          category: _selectedCategory,
          imageUrls: _imageUrls,
        );
      } else {
        await apiService.addCar(
          brand: _brandController.text.trim(),
          model: _modelController.text.trim(),
          year: int.parse(_yearController.text.trim()),
          price: double.parse(_priceController.text.trim()),
          description: _descriptionController.text.trim(),
          horsepower: int.parse(_horsepowerController.text.trim()),
          fuelType: _selectedFuelType,
          condition: _selectedCondition,
          kilometrage: int.parse(_kilometrageController.text.trim()),
          maxSpeed: int.parse(_maxSpeedController.text.trim()),
          transmission: _selectedTransmission,
          category: _selectedCategory,
          imageUrls: _imageUrls,
        );
      }

      // Refresh list and notify
      await ref.read(carListProvider.notifier).refresh();

      // Fire local notification
      final brand = _brandController.text.trim();
      final model = _modelController.text.trim();
      if (widget.existingCar != null) {
        await NotificationService().showGenericNotification(
          title: '✏️ Listing Updated',
          body: '$brand $model has been updated in the catalog.',
          id: 200,
        );
      } else {
        await NotificationService().showNewListingNotification(
          brand: brand,
          model: model,
          price: double.tryParse(_priceController.text.trim()) ?? 0,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.existingCar != null
                ? 'Vehicle updated successfully!'
                : 'Vehicle listed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: const Color(0xFFE50914),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const cardBgColor = Color(0xFF16161C);
    const primaryColor = Color(0xFFE50914);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0C),
      appBar: AppBar(
        backgroundColor: cardBgColor,
        elevation: 0,
        title: Text(
          widget.existingCar != null ? 'EDIT YOUR VEHICLE' : 'SELL YOUR VEHICLE',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.existingCar != null ? 'Update Listing on Redline Luxury' : 'List Your Car on Redline Luxury',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Reach premium buyers instantly. Please fill out all accurate details of your vehicle.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 20),
                Card(
                  color: cardBgColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: Colors.white10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Brand and Model
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _brandController,
                                label: 'Brand',
                                hint: 'e.g. Ford, Tesla',
                                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTextField(
                                controller: _modelController,
                                label: 'Model',
                                hint: 'e.g. Raptor, S Plaid',
                                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Year and Price
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _yearController,
                                label: 'Year',
                                hint: 'e.g. 2022',
                                keyboardType: TextInputType.number,
                                validator: (val) {
                                  if (val == null || val.isEmpty) return 'Required';
                                  final year = int.tryParse(val);
                                  if (year == null || year < 1900 || year > 2027) return 'Invalid Year';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTextField(
                                controller: _priceController,
                                label: 'Price (\$)',
                                hint: 'e.g. 45000',
                                keyboardType: TextInputType.number,
                                validator: (val) {
                                  if (val == null || val.isEmpty) return 'Required';
                                  if (double.tryParse(val) == null) return 'Invalid Price';
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Horsepower and Max Speed
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _horsepowerController,
                                label: 'Horsepower (HP)',
                                hint: 'e.g. 450',
                                keyboardType: TextInputType.number,
                                validator: (val) {
                                  if (val == null || val.isEmpty) return 'Required';
                                  if (int.tryParse(val) == null) return 'Invalid HP';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTextField(
                                controller: _maxSpeedController,
                                label: 'Max Speed (km/h)',
                                hint: 'e.g. 250',
                                keyboardType: TextInputType.number,
                                validator: (val) {
                                  if (val == null || val.isEmpty) return 'Required';
                                  if (int.tryParse(val) == null) return 'Invalid Speed';
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Kilometrage and Fuel Type
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _kilometrageController,
                                label: 'Kilometrage (km)',
                                hint: 'e.g. 15000',
                                keyboardType: TextInputType.number,
                                validator: (val) {
                                  if (val == null || val.isEmpty) return 'Required';
                                  if (int.tryParse(val) == null) return 'Invalid KM';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDropdown(
                                label: 'Fuel Type',
                                value: _selectedFuelType,
                                items: ['Gasoline', 'Diesel', 'Electric', 'Hybrid'],
                                onChanged: (val) => setState(() => _selectedFuelType = val!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Condition and Transmission
                        Row(
                          children: [
                            Expanded(
                              child: _buildDropdown(
                                label: 'Condition',
                                value: _selectedCondition,
                                items: ['NEW', 'USED'],
                                onChanged: (val) => setState(() => _selectedCondition = val!),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildDropdown(
                                label: 'Transmission',
                                value: _selectedTransmission,
                                items: ['Automatic', 'Manual'],
                                onChanged: (val) => setState(() => _selectedTransmission = val!),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildDropdown(
                          label: 'Category',
                          value: _selectedCategory,
                          items: ['Pickup', 'Muscle', 'SUV', 'Sedan', 'Sport'],
                          onChanged: (val) => setState(() => _selectedCategory = val!),
                        ),
                        const SizedBox(height: 16),
                        // Vehicle Gallery section
                        const Text(
                          'Vehicle Gallery (Add up to 4 images)',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 100,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _imageUrls.length < 4 ? _imageUrls.length + 1 : _imageUrls.length,
                            itemBuilder: (context, index) {
                              if (index == _imageUrls.length) {
                                return GestureDetector(
                                  onTap: _showAddImageOptions,
                                  child: Container(
                                    width: 100,
                                    margin: const EdgeInsets.only(right: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1E1E24),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: const Color(0xFFE50914).withOpacity(0.3),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: _isUploadingImage
                                          ? [
                                              const SizedBox(
                                                width: 24,
                                                height: 24,
                                                child: CircularProgressIndicator(
                                                  color: Color(0xFFE50914),
                                                  strokeWidth: 2,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              const Text(
                                                'Uploading...',
                                                style: TextStyle(color: Colors.white54, fontSize: 10),
                                              ),
                                            ]
                                          : [
                                              const Icon(Icons.add_photo_alternate_outlined, color: Color(0xFFE50914), size: 28),
                                              const SizedBox(height: 4),
                                              const Text(
                                                'Add Image',
                                                style: TextStyle(color: Colors.white54, fontSize: 11, fontWeight: FontWeight.w600),
                                              ),
                                            ],
                                    ),
                                  ),
                                );
                              }

                              final url = _imageUrls[index];
                              return Container(
                                width: 100,
                                margin: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E1E24),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white10),
                                ),
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        url,
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => Container(
                                          color: Colors.grey[900],
                                          width: 100,
                                          height: 100,
                                          child: const Icon(Icons.broken_image, color: Colors.white38),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _imageUrls.removeAt(index);
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.redAccent,
                                            size: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Description
                        _buildTextField(
                          controller: _descriptionController,
                          label: 'Description',
                          hint: 'Tell buyers about your vehicle\'s state and history...',
                          maxLines: 4,
                          validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitListing,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 5,
                      shadowColor: primaryColor.withOpacity(0.5),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text(
                            'SUBMIT VEHICLE LISTING',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white30, fontSize: 13),
            fillColor: const Color(0xFF0A0A0C),
            filled: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.white10),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE50914), width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0C),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              dropdownColor: const Color(0xFF16161C),
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
              isExpanded: true,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  bool _isUploadingImage = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() => _isUploadingImage = true);
      try {
        final apiService = ref.read(apiServiceProvider);
        final url = await apiService.uploadImage(pickedFile);
        setState(() {
          _imageUrls.add(url);
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Upload failed: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isUploadingImage = false);
        }
      }
    }
  }

  void _showAddImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16161C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: Color(0xFFE50914)),
                title: const Text('Pick from Device', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
              ListTile(
                leading: const Icon(Icons.link, color: Color(0xFFE50914)),
                title: const Text('Add Image URL', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _showAddImageUrlDialog();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddImageUrlDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF16161C),
          title: const Text(
            'Add Image URL',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Enter direct image URL...',
              hintStyle: TextStyle(color: Colors.white30),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFE50914))),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
            ),
            TextButton(
              onPressed: () {
                final url = controller.text.trim();
                if (url.isNotEmpty) {
                  setState(() {
                    _imageUrls.add(url);
                  });
                }
                Navigator.pop(context);
              },
              child: const Text('Add', style: TextStyle(color: Color(0xFFE50914), fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}
