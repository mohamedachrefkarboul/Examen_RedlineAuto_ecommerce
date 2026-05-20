package com.exam.carecommerce.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class CartItem {
    private Long itemId;      // Unique identifier for the item in the cart
    private Long carId;       // ID of the car
    private String brand;
    private String model;
    private Double price;
    private Integer quantity;
}
