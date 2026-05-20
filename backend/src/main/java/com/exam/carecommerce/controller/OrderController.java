package com.exam.carecommerce.controller;

import com.exam.carecommerce.dto.CheckoutItemRequest;
import com.exam.carecommerce.dto.CheckoutRequest;
import com.exam.carecommerce.model.Car;
import com.exam.carecommerce.model.Order;
import com.exam.carecommerce.model.OrderItem;
import com.exam.carecommerce.service.OrderService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.List;

@RestController
@RequestMapping("/api/orders")
public class OrderController {

    private final OrderService orderService;

    // Constructor-based injection
    public OrderController(OrderService orderService) {
        this.orderService = orderService;
    }

    @PostMapping("/checkout")
    public ResponseEntity<Order> checkout(@RequestBody CheckoutRequest checkoutRequest) {
        List<OrderItem> orderItems = new ArrayList<>();

        for (CheckoutItemRequest itemRequest : checkoutRequest.getItems()) {
            OrderItem orderItem = new OrderItem();
            
            // Create a shell Car entity to hold the ID for the service lookup
            Car car = new Car();
            car.setId(itemRequest.getCarId());
            
            orderItem.setCar(car);
            orderItem.setQuantity(itemRequest.getQuantity());
            
            orderItems.add(orderItem);
        }

        Order order = orderService.createOrder(checkoutRequest.getUserId(), orderItems);
        return new ResponseEntity<>(order, HttpStatus.CREATED);
    }

    @GetMapping("/user/{userId}")
    public ResponseEntity<List<Order>> getOrdersByUserId(@PathVariable Long userId) {
        List<Order> orders = orderService.getOrdersByUserId(userId);
        return ResponseEntity.ok(orders);
    }
}
