package com.exam.carecommerce.service;

import com.exam.carecommerce.exception.BadRequestException;
import com.exam.carecommerce.model.User;
import com.exam.carecommerce.repository.UserRepository;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
public class AuthServiceImpl implements AuthService {

    private final UserRepository userRepository;

    // Constructor injection
    public AuthServiceImpl(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Override
    public User registerUser(User user) {
        if (userRepository.existsByUsername(user.getUsername())) {
            throw new BadRequestException("Username '" + user.getUsername() + "' is already taken.");
        }

        if (userRepository.existsByEmail(user.getEmail())) {
            throw new BadRequestException("Email '" + user.getEmail() + "' is already in use.");
        }

        // TODO: Encrypt password using BCryptPasswordEncoder once security filters are fully setup.
        // user.setPassword(passwordEncoder.encode(user.getPassword()));

        return userRepository.save(user);
    }

    @Override
    public boolean authenticate(String username, String password) {
        Optional<User> userOpt = userRepository.findByUsername(username);
        if (userOpt.isEmpty()) {
            return false;
        }

        User user = userOpt.get();
        // TODO: Match encrypted password: passwordEncoder.matches(password, user.getPassword())
        return user.getPassword().equals(password);
    }
}
