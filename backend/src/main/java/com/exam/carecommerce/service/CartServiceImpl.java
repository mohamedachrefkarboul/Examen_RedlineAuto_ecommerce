package com.exam.carecommerce.service;

import com.exam.carecommerce.dto.CartItem;
import com.exam.carecommerce.exception.ResourceNotFoundException;
import com.exam.carecommerce.model.Car;
import com.exam.carecommerce.repository.CarRepository;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

@Service
public class CartServiceImpl implements CartService {

    private final Map<Long, List<CartItem>> userCarts = new ConcurrentHashMap<>();
    private final AtomicLong itemIdCounter = new AtomicLong(1);
    private final CarRepository carRepository;

    public CartServiceImpl(CarRepository carRepository) {
        this.carRepository = carRepository;
    }

    @Override
    public List<CartItem> addToCart(Long userId, CartItem item) {
        Car car = carRepository.findById(item.getCarId())
                .orElseThrow(() -> new ResourceNotFoundException("Car not found with ID: " + item.getCarId()));

        List<CartItem> cart = userCarts.computeIfAbsent(userId, k -> new ArrayList<>());

        // Check if car already exists in user's cart, if so update quantity
        Optional<CartItem> existingItem = cart.stream()
                .filter(i -> i.getCarId().equals(item.getCarId()))
                .findFirst();

        if (existingItem.isPresent()) {
            CartItem cartItem = existingItem.get();
            cartItem.setQuantity(cartItem.getQuantity() + item.getQuantity());
        } else {
            item.setItemId(itemIdCounter.getAndIncrement());
            item.setBrand(car.getBrand());
            item.setModel(car.getModel());
            item.setPrice(car.getPrice());
            cart.add(item);
        }

        return cart;
    }

    @Override
    public List<CartItem> getCart(Long userId) {
        return userCarts.getOrDefault(userId, new ArrayList<>());
    }

    @Override
    public List<CartItem> removeFromCart(Long itemId) {
        for (Map.Entry<Long, List<CartItem>> entry : userCarts.entrySet()) {
            List<CartItem> cart = entry.getValue();
            Optional<CartItem> itemToRemove = cart.stream()
                    .filter(i -> i.getItemId().equals(itemId))
                    .findFirst();
            if (itemToRemove.isPresent()) {
                cart.remove(itemToRemove.get());
                return cart;
            }
        }
        throw new ResourceNotFoundException("Cart item not found with ID: " + itemId);
    }
}
