package com.exam.carecommerce.service;

import com.exam.carecommerce.exception.ResourceNotFoundException;
import com.exam.carecommerce.model.Car;
import com.exam.carecommerce.model.User;
import com.exam.carecommerce.repository.CarRepository;
import com.exam.carecommerce.repository.UserRepository;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class CarServiceImpl implements CarService {

    private final CarRepository carRepository;
    private final UserRepository userRepository;

    // Constructor injection
    public CarServiceImpl(CarRepository carRepository, UserRepository userRepository) {
        this.carRepository = carRepository;
        this.userRepository = userRepository;
    }

    @Override
    public List<Car> getAllCars() {
        return carRepository.findAll();
    }

    @Override
    public Car getCarById(Long id) {
        return carRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Car not found with ID: " + id));
    }

    @Override
    public Car createCar(Car car, Long userId) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with ID: " + userId));
        car.setUser(user);
        
        // Setup back-references for images if present
        if (car.getImages() != null) {
            car.getImages().forEach(img -> img.setCar(car));
        }
        
        return carRepository.save(car);
    }

    @Override
    public Car updateCar(Long carId, Car carDetails) {
        Car existingCar = carRepository.findById(carId)
                .orElseThrow(() -> new ResourceNotFoundException("Car not found with ID: " + carId));

        existingCar.setBrand(carDetails.getBrand());
        existingCar.setModel(carDetails.getModel());
        existingCar.setYear(carDetails.getYear());
        existingCar.setPrice(carDetails.getPrice());
        existingCar.setDescription(carDetails.getDescription());
        existingCar.setHorsepower(carDetails.getHorsepower());
        existingCar.setFuelType(carDetails.getFuelType());
        existingCar.setCarCondition(carDetails.getCarCondition());
        existingCar.setKilometrage(carDetails.getKilometrage());
        existingCar.setMaxSpeed(carDetails.getMaxSpeed());
        existingCar.setTransmission(carDetails.getTransmission());
        existingCar.setCategory(carDetails.getCategory());

        // Update images list correctly
        if (existingCar.getImages() != null) {
            existingCar.getImages().clear();
        }
        if (carDetails.getImages() != null) {
            carDetails.getImages().forEach(img -> {
                img.setCar(existingCar);
                existingCar.getImages().add(img);
            });
        }

        return carRepository.save(existingCar);
    }
}
