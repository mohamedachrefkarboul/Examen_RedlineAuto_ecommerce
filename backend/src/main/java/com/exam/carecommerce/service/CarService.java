package com.exam.carecommerce.service;

import com.exam.carecommerce.model.Car;
import java.util.List;

public interface CarService {
    List<Car> getAllCars();
    Car getCarById(Long id);
    Car createCar(Car car, Long userId);
    Car updateCar(Long carId, Car car);
}
