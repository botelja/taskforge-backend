-- ============================================
-- TaskForge Database Schema - Performance Indexes
-- Version: 1.0
-- Description: Indexes on frequently queried columns
-- ============================================

-- ============================================
-- Users Table Indexes
-- ============================================
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_created_at ON users(created_at);

-- ============================================
-- Refresh Tokens Indexes
-- ============================================
CREATE INDEX idx_refresh_tokens_user ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_token ON refresh_tokens(token);
CREATE INDEX idx_refresh_tokens_expires ON refresh_tokens(expires_at);

-- ============================================
-- Projects Indexes
-- ============================================
CREATE INDEX idx_projects_key ON projects(project_key);
CREATE INDEX idx_projects_lead ON projects(lead_id);
CREATE INDEX idx_projects_status ON projects(status);
CREATE INDEX idx_projects_created_at ON projects(created_at);

-- ============================================
-- Project Members Indexes
-- ============================================
CREATE INDEX idx_project_members_project ON project_members(project_id);
CREATE INDEX idx_project_members_user ON project_members(user_id);

-- ============================================
-- Tasks Indexes (CRITICAL for performance)
-- ============================================
CREATE INDEX idx_tasks_project ON tasks(project_id);
CREATE INDEX idx_tasks_assignee ON tasks(assignee_id);
CREATE INDEX idx_tasks_reporter ON tasks(reporter_id);
CREATE INDEX idx_tasks_status ON tasks(status);
CREATE INDEX idx_tasks_priority ON tasks(priority);
CREATE INDEX idx_tasks_due_date ON tasks(due_date);
CREATE INDEX idx_tasks_created_at ON tasks(created_at);

-- Composite index for Kanban board queries (project + status + order)
CREATE INDEX idx_tasks_board_order ON tasks(project_id, status, board_order);

-- Full-text search index for title and description (PostgreSQL specific)
CREATE INDEX idx_tasks_search ON tasks USING gin(to_tsvector('english', coalesce(title, '') || ' ' || coalesce(description, '')));

-- ============================================
-- Task Comments Indexes
-- ============================================
CREATE INDEX idx_comments_task ON task_comments(task_id);
CREATE INDEX idx_comments_user ON task_comments(user_id);
CREATE INDEX idx_comments_created_at ON task_comments(created_at);

-- ============================================
-- Labels Indexes
-- ============================================
CREATE INDEX idx_labels_project ON labels(project_id);

-- ============================================
-- Task Labels Indexes
-- ============================================
CREATE INDEX idx_task_labels_task ON task_labels(task_id);
CREATE INDEX idx_task_labels_label ON task_labels(label_id);

-- ============================================
-- Task Links Indexes
-- ============================================
CREATE INDEX idx_task_links_source ON task_links(source_task_id);
CREATE INDEX idx_task_links_target ON task_links(target_task_id);

-- ============================================
-- Activity Log Indexes
-- ============================================
CREATE INDEX idx_activity_task ON activity_log(task_id);
CREATE INDEX idx_activity_user ON activity_log(user_id);
CREATE INDEX idx_activity_created_at ON activity_log(created_at);
CREATE INDEX idx_activity_action ON activity_log(action);

-- ============================================
-- Email Verification Tokens Indexes
-- ============================================
CREATE INDEX idx_email_verification_user ON email_verification_tokens(user_id);
CREATE INDEX idx_email_verification_token ON email_verification_tokens(token);

-- ============================================
-- Password Reset Tokens Indexes
-- ============================================
CREATE INDEX idx_password_reset_user ON password_reset_tokens(user_id);
CREATE INDEX idx_password_reset_token ON password_reset_tokens(token);