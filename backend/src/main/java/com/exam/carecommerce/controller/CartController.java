package com.exam.carecommerce.controller;

import com.exam.carecommerce.dto.CartItem;
import com.exam.carecommerce.dto.CartRequest;
import com.exam.carecommerce.service.CartService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/cart")
public class CartController {

    private final CartService cartService;

    // Constructor-based injection
    public CartController(CartService cartService) {
        this.cartService = cartService;
    }

    @PostMapping("/add")
    public ResponseEntity<List<CartItem>> addToCart(@RequestBody CartRequest cartRequest) {
        CartItem item = new CartItem();
        item.setCarId(cartRequest.getCarId());
        item.setQuantity(cartRequest.getQuantity());

        List<CartItem> updatedCart = cartService.addToCart(cartRequest.getUserId(), item);
        return new ResponseEntity<>(updatedCart, HttpStatus.CREATED);
    }

    @GetMapping("/{userId}")
    public ResponseEntity<List<CartItem>> getCartByUserId(@PathVariable Long userId) {
        List<CartItem> cart = cartService.getCart(userId);
        return ResponseEntity.ok(cart);
    }

    @DeleteMapping("/remove/{itemId}")
    public ResponseEntity<List<CartItem>> removeFromCart(@PathVariable Long itemId) {
        List<CartItem> updatedCart = cartService.removeFromCart(itemId);
        return ResponseEntity.ok(updatedCart);
    }
}
