package com.exam.carecommerce;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import com.exam.carecommerce.model.User;
import com.exam.carecommerce.repository.UserRepository;

@SpringBootApplication
public class CarEcommerceApplication {
    public static void main(String[] args) {
        SpringApplication.run(CarEcommerceApplication.class, args);
    }

    @Bean
    public CommandLineRunner dataSeeder(UserRepository userRepository) {
        return args -> {
            // Check if admin exists
            if (!userRepository.existsByUsername("admin")) {
                User admin = new User();
                admin.setUsername("admin");
                admin.setEmail("admin@redline.com");
                admin.setPassword("admin123");
                admin.setFullName("System Administrator");
                admin.setRole("ADMIN");
                userRepository.save(admin);
                System.out.println("✅ Admin account created: admin / admin123");
            }
        };
    }
}
