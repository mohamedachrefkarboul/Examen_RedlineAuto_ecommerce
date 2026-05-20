package com.exam.carecommerce.service;

import com.exam.carecommerce.model.User;

public interface AuthService {
    User registerUser(User user);
    boolean authenticate(String username, String password);
}
