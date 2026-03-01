package com.example.taskforge.common.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.context.annotation.Configuration;

@Configuration
@ConfigurationProperties(prefix = "jwt")
@Data
public class JwtProperties {

    private String secret;

    // 15 minutes
    private Long accessTokenExpiration = 900000L;

    // 7 days
    private Long refreshTokenExpiration = 604800000L;

    private String issuer = "taskforge";
}
