package com.exam.carecommerce.service;

import com.exam.carecommerce.dto.CartItem;
import java.util.List;

public interface CartService {
    List<CartItem> addToCart(Long userId, CartItem item);
    List<CartItem> getCart(Long userId);
    List<CartItem> removeFromCart(Long itemId);
}
