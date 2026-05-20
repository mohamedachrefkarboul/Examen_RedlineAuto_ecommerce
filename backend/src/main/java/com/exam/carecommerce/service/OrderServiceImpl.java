package com.exam.carecommerce.service;

import com.exam.carecommerce.exception.ResourceNotFoundException;
import com.exam.carecommerce.model.Car;
import com.exam.carecommerce.model.Order;
import com.exam.carecommerce.model.OrderItem;
import com.exam.carecommerce.model.User;
import com.exam.carecommerce.repository.CarRepository;
import com.exam.carecommerce.repository.OrderRepository;
import com.exam.carecommerce.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class OrderServiceImpl implements OrderService {

    private final OrderRepository orderRepository;
    private final UserRepository userRepository;
    private final CarRepository carRepository;

    // Constructor injection
    public OrderServiceImpl(
            OrderRepository orderRepository,
            UserRepository userRepository,
            CarRepository carRepository) {
        this.orderRepository = orderRepository;
        this.userRepository = userRepository;
        this.carRepository = carRepository;
    }

    @Override
    public Double calculateTotalPrice(List<OrderItem> items) {
        double total = 0.0;
        for (OrderItem item : items) {
            Car car = carRepository.findById(item.getCar().getId())
                    .orElseThrow(() -> new ResourceNotFoundException("Car not found with ID: " + item.getCar().getId()));
            total += car.getPrice() * item.getQuantity();
        }
        return total;
    }

    @Override
    @Transactional
    public Order createOrder(Long userId, List<OrderItem> items) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with ID: " + userId));

        Order order = new Order();
        order.setUser(user);
        order.setStatus("PENDING");

        double total = 0.0;
        for (OrderItem item : items) {
            Car car = carRepository.findById(item.getCar().getId())
                    .orElseThrow(() -> new ResourceNotFoundException("Car not found with ID: " + item.getCar().getId()));

            OrderItem orderItem = new OrderItem();
            orderItem.setOrder(order);
            orderItem.setCar(car);
            orderItem.setQuantity(item.getQuantity());

            order.getOrderItems().add(orderItem);

            total += car.getPrice() * item.getQuantity();
        }
        order.setTotalPrice(total);

        return orderRepository.save(order);
    }

    @Override
    public List<Order> getOrdersByUserId(Long userId) {
        if (!userRepository.existsById(userId)) {
            throw new ResourceNotFoundException("User not found with ID: " + userId);
        }
        return orderRepository.findByUserId(userId);
    }
}
