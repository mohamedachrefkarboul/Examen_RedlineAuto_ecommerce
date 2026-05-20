package com.exam.carecommerce.model;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "cars")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class Car {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @Column(name = "brand", nullable = false)
    private String brand;

    @Column(name = "model", nullable = false)
    private String model;

    @Column(name = "manufacture_year", nullable = false)
    private Integer year;

    @Column(name = "price", nullable = false)
    private Double price;

    @Column(name = "description", length = 1000)
    private String description;

    @Column(name = "horsepower")
    private Integer horsepower;

    @Column(name = "fuel_type")
    private String fuelType;

    @Column(name = "car_condition", nullable = false)
    private String carCondition = "NEW";

    @Column(name = "kilometrage")
    private Integer kilometrage = 0;

    @Column(name = "max_speed")
    private Integer maxSpeed = 250;

    @Column(name = "transmission", nullable = false)
    private String transmission = "Automatic";

    @Column(name = "listing_status")
    private String listingStatus = "Available";

    @Column(name = "category")
    private String category = "Sedan";

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "seller_id", nullable = false)
    @JsonIgnoreProperties({"password", "passwordHash", "role", "fcmToken", "cars", "orders"})
    private User user;

    @OneToMany(mappedBy = "car", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.EAGER)
    private List<CarImage> images = new ArrayList<>();
}
