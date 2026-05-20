package com.exam.carecommerce.controller;

import com.exam.carecommerce.model.Car;
import com.exam.carecommerce.service.CarService;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/cars")
public class CarController {

    private final CarService carService;

    // Constructor-based injection
    public CarController(CarService carService) {
        this.carService = carService;
    }

    @GetMapping
    public ResponseEntity<List<Car>> getAllCars() {
        List<Car> cars = carService.getAllCars();
        return ResponseEntity.ok(cars);
    }

    @GetMapping("/{id}")
    public ResponseEntity<Car> getCarById(@PathVariable Long id) {
        Car car = carService.getCarById(id);
        return ResponseEntity.ok(car);
    }

    @PostMapping("/add/{userId}")
    public ResponseEntity<Car> createCar(@RequestBody Car car, @PathVariable Long userId) {
        Car createdCar = carService.createCar(car, userId);
        return ResponseEntity.ok(createdCar);
    }

    @PutMapping("/update/{carId}")
    public ResponseEntity<Car> updateCar(@RequestBody Car car, @PathVariable Long carId) {
        Car updatedCar = carService.updateCar(carId, car);
        return ResponseEntity.ok(updatedCar);
    }
}
