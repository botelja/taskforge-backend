package com.example.taskforge.common.security;

import com.example.taskforge.auth.entity.User;
import com.example.taskforge.auth.entity.UserRole;
import com.example.taskforge.common.config.JwtProperties;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Date;

import static org.assertj.core.api.AssertionsForClassTypes.assertThat;
import static org.junit.jupiter.api.Assertions.*;

class JwtUtilTest {

    private JwtUtil jwtUtil;
    private JwtProperties jwtProperties;
    private UserDetails userDetails;

    @BeforeEach
    void setUp() {
        jwtProperties = new JwtProperties();
        jwtProperties.setSecret("mySecretKeyThatIsAtLeast256BitsLongForHS256AlgorithmSecurity");
        jwtProperties.setAccessTokenExpiration(900000L);
        jwtProperties.setRefreshTokenExpiration(604800000L);
        jwtProperties.setIssuer("taskforge-test");

        jwtUtil = new JwtUtil(jwtProperties);

        User user = User.builder()
                .email("test@test.dev")
                .username("testuser")
                .passwordHash("hashedPassword")
                .role(UserRole.DEVELOPER)
                .isLocked(false)
                .build();

        userDetails = new JwtUserDetails(user);
    }

    @Test
    void shouldGenerateAccessToken() {

        String token = jwtUtil.generateAccessToken(userDetails);

        assertThat(token).isNotNull();
        assertThat(token).isNotEmpty();
        assertThat(token.split("\\.")).hasSize(3);
    }

    @Test
    void shouldGenerateRefreshToken() {

        String token = jwtUtil.generateRefreshToken(userDetails.getUsername());

        assertThat(token).isNotNull();
        assertThat(token).isNotEmpty();
        assertThat(token.split("\\.")).hasSize(3);
    }

    @Test
    void shouldExtractExpirationFromToken() {

        String token = jwtUtil.generateAccessToken(userDetails);

        Date expiration = jwtUtil.extractExpiration(token);

        assertThat(expiration).isAfter(new Date());
    }

    @Test
    void shouldExtractTokenType() {

        String accessToken = jwtUtil.generateAccessToken(userDetails);
        String refreshToken = jwtUtil.generateRefreshToken(userDetails.getUsername());

        String accessType = jwtUtil.extractTokenType(accessToken);
        String refreshType = jwtUtil.extractTokenType(refreshToken);

        assertThat(accessType).isEqualTo("access");
        assertThat(refreshType).isEqualTo("refresh");
    }

    @Test
    void shouldValidateValidToken() {

        String token = jwtUtil.generateAccessToken(userDetails);

        Boolean isVaild = jwtUtil.validateToken(token, userDetails);

        assertThat(isVaild).isTrue();
    }

    @Test
    void shouldNotValidateExpiredToken() {

        jwtProperties.setAccessTokenExpiration(1L);
        String token = jwtUtil.generateAccessToken(userDetails);

        try {
            Thread.sleep(10);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }

        Boolean isValid = jwtUtil.validateToken(token, userDetails);

        assertThat(isValid).isFalse();
    }

    @Test
    void shouldNotValidateTokenWithWrongUsername() {

        String token = jwtUtil.generateAccessToken(userDetails);

        User differntUser = User.builder()
                .email("test11@test.dev")
                .username("differentuser")
                .passwordHash("hashedPassword")
                .role(UserRole.DEVELOPER)
                .isLocked(false)
                .build();

        UserDetails differentUserDetails = new JwtUserDetails(differntUser);

        Boolean isValid = jwtUtil.validateToken(token, differentUserDetails);

        assertThat(isValid).isFalse();
    }

    @Test
    void shouldNotValidateMalformedToken() {

        String malformedToken = "this.is.not.a.valid.jwt.token";

        Boolean isValid = jwtUtil.validateToken(malformedToken, userDetails);

        assertThat(isValid).isFalse();
    }

    @Test
    void shouldDetectExpiredToken() {

        jwtProperties.setAccessTokenExpiration(1L);
        String token = jwtUtil.generateAccessToken(userDetails);

        try {
            Thread.sleep(10);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }

        Boolean isExpired = jwtUtil.isTokenExpired(token);

        assertThat(isExpired).isTrue();
    }

    @Test
    void shouldDetectNonExpiredToken() {

        String token = jwtUtil.generateAccessToken(userDetails);

        Boolean isExpired = jwtUtil.isTokenExpired(token);

        assertThat(isExpired).isFalse();
    }

    @Test
    void shouldValidateTokenWithoutUserDetails() {

        String token = jwtUtil.generateAccessToken(userDetails);

        Boolean isValid = jwtUtil.validateToken(token);

        assertThat(isValid).isTrue();
    }

    @Test
    void shouldNotValidateInvalidTokenWithoutUserDetails() {

        String invalidToken = "invalid.token.here";

        Boolean isVaild = jwtUtil.validateToken(invalidToken);

        assertThat(isVaild).isFalse();
    }

}
