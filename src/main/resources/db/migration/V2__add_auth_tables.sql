-- ============================================
-- TaskForge Database Schema - Authentication Tables
-- Version: 1.0
-- Description: Tables for JWT refresh tokens, email verification, and password reset
-- ============================================

-- ============================================
-- Refresh Tokens Table
-- ============================================
CREATE TABLE refresh_tokens (
                                id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                                token VARCHAR(500) UNIQUE NOT NULL,
                                expires_at TIMESTAMP NOT NULL,
                                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                revoked BOOLEAN DEFAULT FALSE,

                                CONSTRAINT chk_expires_future CHECK (expires_at > created_at)
);

COMMENT ON TABLE refresh_tokens IS 'JWT refresh tokens for token rotation';
COMMENT ON COLUMN refresh_tokens.revoked IS 'True if token has been revoked (logout)';

-- ============================================
-- Email Verification Tokens Table
-- ============================================
CREATE TABLE email_verification_tokens (
                                           id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                           user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                                           token VARCHAR(255) UNIQUE NOT NULL,
                                           expires_at TIMESTAMP NOT NULL,
                                           created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                           used BOOLEAN DEFAULT FALSE,

                                           CONSTRAINT chk_verification_expires_future CHECK (expires_at > created_at)
);

COMMENT ON TABLE email_verification_tokens IS 'Tokens for email verification (24 hour expiry)';
COMMENT ON COLUMN email_verification_tokens.used IS 'True if token has been used';

-- ============================================
-- Password Reset Tokens Table
-- ============================================
CREATE TABLE password_reset_tokens (
                                       id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                       user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                                       token VARCHAR(255) UNIQUE NOT NULL,
                                       expires_at TIMESTAMP NOT NULL,
                                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                       used BOOLEAN DEFAULT FALSE,

                                       CONSTRAINT chk_reset_expires_future CHECK (expires_at > created_at)
);

COMMENT ON TABLE password_reset_tokens IS 'Tokens for password reset (1 hour expiry)';
COMMENT ON COLUMN password_reset_tokens.used IS 'True if token has been used';

-- ============================================
-- Cleanup old tokens function (optional but useful)
-- ============================================
CREATE OR REPLACE FUNCTION cleanup_expired_tokens()
RETURNS void AS $$
BEGIN
    -- Delete expired refresh tokens
DELETE FROM refresh_tokens
WHERE expires_at < CURRENT_TIMESTAMP OR revoked = TRUE;

-- Delete expired verification tokens
DELETE FROM email_verification_tokens
WHERE expires_at < CURRENT_TIMESTAMP OR used = TRUE;

-- Delete expired password reset tokens
DELETE FROM password_reset_tokens
WHERE expires_at < CURRENT_TIMESTAMP OR used = TRUE;

RAISE NOTICE 'Expired tokens cleaned up';
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION cleanup_expired_tokens() IS 'Deletes all expired or used tokens (call periodically)';