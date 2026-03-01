package com.example.taskforge.auth.repository;


import com.example.taskforge.BaseIntegrationTest;
import com.example.taskforge.auth.entity.User;
import com.example.taskforge.auth.entity.UserRole;
import jakarta.transaction.Transactional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.test.context.ActiveProfiles;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("test")
@Transactional
public class UserRepositoryTest extends BaseIntegrationTest {

    @Autowired
    private UserRepository userRepository;

    private User testUser;

    @BeforeEach
    void setUp() {
        testUser = User.builder()
                .email("test@test.dev")
                .username("testuser")
                .passwordHash("$2a$12$hashedpassword")
                .fullName("Test User")
                .role(UserRole.DEVELOPER)
                .isVerified(false)
                .isLocked(false)
                .failedLoginAttempts(0)
                .build();
    }

    @Test
    void shouldSaveUser() {

        User savedUser = userRepository.saveAndFlush(testUser);

        assertThat(savedUser.getId()).isNotNull();
        assertThat(savedUser.getEmail()).isEqualTo("test@test.dev");
        assertThat(savedUser.getCreatedAt()).isNotNull();
        assertThat(savedUser.getUpdatedAt()).isNotNull();
    }

    @Test
    void shouldFindUserByEmail() {

        userRepository.saveAndFlush(testUser);

        Optional<User> found = userRepository.findByEmail("test@test.dev");

        assertThat(found).isPresent();
        assertThat(found.get().getEmail()).isEqualTo("test@test.dev");
    }

    @Test
    void shouldReturnEmptyWhenUserNotFoundByEmail() {

        Optional<User> found = userRepository.findByEmail("user@user.dev");

        assertThat(found).isEmpty();
    }

    @Test
    void shouldFindUserByUsername() {

        userRepository.saveAndFlush(testUser);

        Optional<User> found = userRepository.findByUsername("testuser");

        assertThat(found).isPresent();
        assertThat(found.get().getUsername()).isEqualTo("testuser");
    }

    @Test
    void shouldCheckIfEmailExists() {

        userRepository.saveAndFlush(testUser);

        boolean exists = userRepository.existsByEmail("test@test.dev");

        assertThat(exists).isTrue();
    }

    @Test
    void shouldCheckIfUsernameExists() {

        userRepository.saveAndFlush(testUser);

        boolean exists = userRepository.existsByUsername("testuser");

        assertThat(exists).isTrue();
    }

    @Test
    void shouldNotAllowDuplicateEmail() {

        userRepository.saveAndFlush(testUser);

        User duplicateEmailUser = User.builder()
                .email("test@test.dev")
                .username("anotheruser")
                .passwordHash("$2a$12$hashedpassword")
                .role(UserRole.DEVELOPER)
                .build();

        assertThatThrownBy(() -> {
            userRepository.saveAndFlush(duplicateEmailUser);
        }).isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void shouldFindUsersByRole() {

        User admin = User.builder()
                .email("admin@test.dev")
                .username("admin")
                .passwordHash("$2a$12$hashedpassword")
                .role(UserRole.ADMIN)
                .build();

        userRepository.saveAndFlush(testUser);
        userRepository.saveAndFlush(admin);

        List<User> developers = userRepository.findByRole(UserRole.DEVELOPER);
        List<User> admins = userRepository.findByRole(UserRole.ADMIN);

        assertThat(developers).hasSize(1);
        assertThat(developers.get(0).getRole()).isEqualTo(UserRole.DEVELOPER);
        assertThat(admins).hasSize(1);
        assertThat(admins.get(0).getRole()).isEqualTo(UserRole.ADMIN);
    }

    @Test
    void shouldFindUserWithExpiredLock() {

        User lockedUser = User.builder()
                .email("locked@test.dev")
                .username("lockeduser")
                .passwordHash("$2a$12$hashedpassword")
                .role(UserRole.DEVELOPER)
                .isLocked(true)
                .lockedUntil(LocalDateTime.now().minusMinutes(5))
                .build();

        userRepository.saveAndFlush(lockedUser);

        List<User> usersWithExpiredLock = userRepository.findUsersWithExpiredLock(LocalDateTime.now());

        assertThat(usersWithExpiredLock).hasSize(1);
        assertThat(usersWithExpiredLock.getFirst().getEmail()).isEqualTo("locked@test.dev");
    }

    @Test
    void shouldIncrementFailedLoginAttempts() {

        userRepository.saveAndFlush(testUser);

        testUser.incrementFailedLoginAttempts();
        userRepository.saveAndFlush(testUser);

        User found = userRepository.findByEmail("test@test.dev").orElseThrow();
        assertThat(found.getFailedLoginAttempts()).isEqualTo(1);
    }

    @Test
    void shouldLockAccountAfter5FailedAttempts() {

        userRepository.saveAndFlush(testUser);

        for (int i = 0; i < 5; i++) {
            testUser.incrementFailedLoginAttempts();
        }

        userRepository.save(testUser);

        User found = userRepository.findByEmail("test@test.dev").orElseThrow();
        assertThat(found.getFailedLoginAttempts()).isEqualTo(5);
        assertThat(found.getIsLocked()).isTrue();
        assertThat(found.getLockedUntil()).isNotNull();
        assertThat(found.isAccountLocked()).isTrue();
    }

    @Test
    void shouldUnlockAccount() {

        testUser.setIsLocked(true);
        testUser.setLockedUntil(LocalDateTime.now().plusMinutes(10));
        testUser.setFailedLoginAttempts(5);
        userRepository.saveAndFlush(testUser);

        testUser.unlockAccount();
        userRepository.save(testUser);

        User found = userRepository.findByEmail("test@test.dev").orElseThrow();
        assertThat(found.getIsLocked()).isFalse();
        assertThat(found.getLockedUntil()).isNull();
        assertThat(found.getFailedLoginAttempts()).isEqualTo(0);
    }
}
