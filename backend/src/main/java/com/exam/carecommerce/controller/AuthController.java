package com.exam.carecommerce.controller;

import com.exam.carecommerce.dto.LoginRequest;
import com.exam.carecommerce.model.User;
import com.exam.carecommerce.repository.UserRepository;
import com.exam.carecommerce.service.AuthService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private final AuthService authService;
    private final com.exam.carecommerce.repository.UserRepository userRepository;

    public AuthController(AuthService authService, com.exam.carecommerce.repository.UserRepository userRepository) {
        this.authService = authService;
        this.userRepository = userRepository;
    }

    @PostMapping("/register")
    public ResponseEntity<User> registerUser(@RequestBody User user) {
        User registeredUser = authService.registerUser(user);
        return new ResponseEntity<>(registeredUser, HttpStatus.CREATED);
    }

    @PostMapping("/login")
    public ResponseEntity<Map<String, Object>> login(@RequestBody LoginRequest loginRequest) {
        boolean isAuthenticated = authService.authenticate(loginRequest.getUsername(), loginRequest.getPassword());
        Map<String, Object> response = new HashMap<>();

        if (isAuthenticated) {
            // Fetch the real user to return their ID and email
            Optional<User> userOpt = userRepository.findByUsername(loginRequest.getUsername());
            response.put("status", "SUCCESS");
            response.put("message", "Authentication successful.");
            response.put("token", "dummy-jwt-token-placeholder");
            if (userOpt.isPresent()) {
                User user = userOpt.get();
                response.put("userId", user.getId());
                response.put("email", user.getEmail());
                response.put("username", user.getUsername());
                response.put("role", user.getRole());
            }
            return ResponseEntity.ok(response);
        } else {
            response.put("status", "UNAUTHORIZED");
            response.put("message", "Invalid username or password.");
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(response);
        }
    }
}
