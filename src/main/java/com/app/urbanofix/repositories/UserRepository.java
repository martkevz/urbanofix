package com.app.urbanofix.repositories;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.app.urbanofix.Models.User;
import com.app.urbanofix.Models.Enums.UserRole;

public interface UserRepository extends JpaRepository <User, String>{

    public Optional<User> findById(String id);
    
    public Optional<User> findByEmailIgnoreCase(String email);

    public List<User> findByRole(UserRole role);

    public Optional<User> findByPhone(String phone);

    public List<User> findByIsActiveTrue();

    //  Finds users by role and active status combination (ex: find all active citizens).
    List<User> findByRoleAndIsActive(UserRole role, Boolean isActive);

    Boolean existsByEmailIgnoreCase(String email);

    Boolean existsByPhone(String phone);

    // Finds all users ordered by creation date (newest first).
    List<User> findAllByOrderByCreatedAtDesc();

    // Finds active users ordered by creation date (newest first).
    List<User> findByIsActiveTrueOrderByCreatedAtDesc();
}