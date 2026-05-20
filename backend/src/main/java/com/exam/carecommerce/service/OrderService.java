package com.exam.carecommerce.service;

import com.exam.carecommerce.model.Order;
import com.exam.carecommerce.model.OrderItem;
import java.util.List;

public interface OrderService {
    Double calculateTotalPrice(List<OrderItem> items);
    Order createOrder(Long userId, List<OrderItem> items);
    List<Order> getOrdersByUserId(Long userId);
}
