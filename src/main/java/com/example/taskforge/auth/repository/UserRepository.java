package com.example.taskforge.auth.repository;

import com.example.taskforge.auth.entity.User;
import com.example.taskforge.auth.entity.UserRole;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository interface for User entity.
 * Provides CRUD operations and custom query methods.
 */
@Repository
public interface UserRepository extends JpaRepository<User, UUID> {

    /**
     * Find a user by email address.
     *
     * @param email the email address to search for
     * @return Optional containing the user if found
     */
    Optional<User> findByEmail(String email);

    /**
     * Find a user by username.
     *
     * @param username the username to search for
     * @return Optional containing the username if found
     */
    Optional<User> findByUsername(String username);

    /**
     * Find a user by email and username.
     * Useful for login where user can use either email or username
     *
     * @param email the email to search for
     * @param username the username to search for
     * @return Optional containing the user if found
     */
    Optional<User> findByEmailOrUsername(String email, String username);

    /**
     * Check if user exists with the given email.
     *
     * @param email the email to check
     * @return true if user exists, false otherwise
     */
    boolean existsByEmail(String email);

    /**
     * Check if user exists with the given username.
     *
     * @param username the username to check
     * @return true if user exists, false otherwise
     */
    boolean existsByUsername(String username);

    /**
     * Find all users with a specific role.
     *
     * @param role the role to filter by
     * @return list of users with the specified role
     */
    List<User> findByRole(UserRole role);

    /**
     * Find all verified users.
     *
     * @return list of verified users
     */
    List<User> findByIsVerifiedTrue();

    /**
     * Find all locked users.
     *
     * @return list of locked users
     */
    List<User> findByIsLockedTrue();

    /**
     * Find users whose lock has expired.
     * These users should be automatically unlocked.
     *
     * @param now the current timestamp
     * @return list of users with expired locks
     */
    @Query("SELECT u FROM User u WHERE u.isLocked = true AND u.lockedUntil < :now")
    List<User> findUsersWithExpiredLock(@Param("now")LocalDateTime now);

    /**
     * Count users by role.
     *
     * @param role the role to count
     * @return number of users with the specified role
     */
    long countByRole(UserRole role);

    /**
     * Find users created after a specific date.
     *
     * @param date the data to filter by
     * @return list of users created after the specified date
     */
    List<User> findByCreatedAtAfter(LocalDateTime date);
}
