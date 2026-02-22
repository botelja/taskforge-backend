-- ============================================
-- TaskForge Database Schema - Initial Setup
-- Version: 1.0
-- Description: Core tables for users, projects, tasks, and relationships
-- ============================================

-- ============================================
-- Users Table
-- ============================================
CREATE TABLE users (
                       id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                       email VARCHAR(255) UNIQUE NOT NULL,
                       username VARCHAR(100) UNIQUE NOT NULL,
                       password_hash VARCHAR(255) NOT NULL,
                       full_name VARCHAR(255),
                       avatar_url VARCHAR(500),
                       role VARCHAR(50) NOT NULL DEFAULT 'DEVELOPER',
                       is_verified BOOLEAN DEFAULT FALSE,
                       is_locked BOOLEAN DEFAULT FALSE,
                       failed_login_attempts INTEGER DEFAULT 0,
                       locked_until TIMESTAMP,
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                       updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

                       CONSTRAINT chk_role CHECK (role IN ('ADMIN', 'PROJECT_LEAD', 'DEVELOPER')),
                       CONSTRAINT chk_email_format CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT chk_username_length CHECK (length(username) >= 3 AND length(username) <= 100),
    CONSTRAINT chk_failed_attempts CHECK (failed_login_attempts >= 0)
);

COMMENT ON TABLE users IS 'User accounts with authentication details';
COMMENT ON COLUMN users.password_hash IS 'BCrypt hashed password (strength 12)';
COMMENT ON COLUMN users.failed_login_attempts IS 'Counter for failed login attempts (locks at 5)';
COMMENT ON COLUMN users.locked_until IS 'Timestamp when account lockout expires';

-- ============================================
-- Projects Table
-- ============================================
CREATE TABLE projects (
                          id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                          project_key VARCHAR(10) UNIQUE NOT NULL,
                          name VARCHAR(200) NOT NULL,
                          description TEXT,
                          lead_id UUID REFERENCES users(id) ON DELETE SET NULL,
                          visibility VARCHAR(20) DEFAULT 'PUBLIC',
                          status VARCHAR(20) DEFAULT 'ACTIVE',
                          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                          updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

                          CONSTRAINT chk_project_key_format CHECK (project_key ~* '^[A-Z][A-Z0-9]{1,9}$'),
    CONSTRAINT chk_visibility CHECK (visibility IN ('PUBLIC', 'PRIVATE')),
    CONSTRAINT chk_status CHECK (status IN ('ACTIVE', 'ARCHIVED'))
);

COMMENT ON TABLE projects IS 'Projects containing tasks';
COMMENT ON COLUMN projects.project_key IS 'Unique project identifier (e.g., TF, PROJ)';
COMMENT ON COLUMN projects.visibility IS 'PUBLIC = all users can see, PRIVATE = only members';

-- ============================================
-- Project Members Table (Join Table)
-- ============================================
CREATE TABLE project_members (
                                 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                 project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
                                 user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                                 joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

                                 CONSTRAINT uq_project_member UNIQUE(project_id, user_id)
);

COMMENT ON TABLE project_members IS 'Many-to-many relationship between projects and users';

-- ============================================
-- Tasks Table
-- ============================================
CREATE TABLE tasks (
                       id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                       task_key VARCHAR(20) UNIQUE NOT NULL,
                       project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
                       title VARCHAR(200) NOT NULL,
                       description TEXT,
                       status VARCHAR(50) DEFAULT 'BACKLOG',
                       priority VARCHAR(20) DEFAULT 'MEDIUM',
                       assignee_id UUID REFERENCES users(id) ON DELETE SET NULL,
                       reporter_id UUID NOT NULL REFERENCES users(id) ON DELETE SET NULL,
                       due_date DATE,
                       estimated_hours DECIMAL(5,2),
                       board_order INTEGER,
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                       updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

                       CONSTRAINT chk_task_key_format CHECK (task_key ~* '^[A-Z][A-Z0-9]+-[0-9]+$'),
    CONSTRAINT chk_status CHECK (status IN ('BACKLOG', 'TO_DO', 'IN_PROGRESS', 'IN_REVIEW', 'DONE')),
    CONSTRAINT chk_priority CHECK (priority IN ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL')),
    CONSTRAINT chk_estimated_hours CHECK (estimated_hours IS NULL OR estimated_hours > 0)
);

COMMENT ON TABLE tasks IS 'Tasks/issues within projects';
COMMENT ON COLUMN tasks.task_key IS 'Unique task identifier (e.g., TF-123)';
COMMENT ON COLUMN tasks.board_order IS 'Order of task on Kanban board within status column';

-- ============================================
-- Task Comments Table
-- ============================================
CREATE TABLE task_comments (
                               id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                               task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
                               user_id UUID NOT NULL REFERENCES users(id) ON DELETE SET NULL,
                               content TEXT NOT NULL,
                               created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                               updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

                               CONSTRAINT chk_content_not_empty CHECK (length(trim(content)) > 0)
);

COMMENT ON TABLE task_comments IS 'Comments on tasks';

-- ============================================
-- Labels Table
-- ============================================
CREATE TABLE labels (
                        id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                        project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
                        name VARCHAR(50) NOT NULL,
                        color VARCHAR(7),
                        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

                        CONSTRAINT uq_project_label_name UNIQUE(project_id, name),
                        CONSTRAINT chk_color_format CHECK (color IS NULL OR color ~* '^#[0-9A-F]{6}$')
    );

COMMENT ON TABLE labels IS 'Custom labels for categorizing tasks';
COMMENT ON COLUMN labels.color IS 'Hex color code (e.g., #FF5733)';

-- ============================================
-- Task Labels Table (Join Table)
-- ============================================
CREATE TABLE task_labels (
                             task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
                             label_id UUID NOT NULL REFERENCES labels(id) ON DELETE CASCADE,

                             PRIMARY KEY (task_id, label_id)
);

COMMENT ON TABLE task_labels IS 'Many-to-many relationship between tasks and labels';

-- ============================================
-- Task Links Table (Task Relationships)
-- ============================================
CREATE TABLE task_links (
                            id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                            source_task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
                            target_task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
                            link_type VARCHAR(50) NOT NULL,
                            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

                            CONSTRAINT chk_link_type CHECK (link_type IN ('BLOCKS', 'BLOCKED_BY', 'RELATES_TO', 'DUPLICATES', 'DUPLICATE_OF')),
                            CONSTRAINT chk_not_self_link CHECK (source_task_id != target_task_id),
    CONSTRAINT uq_task_link UNIQUE(source_task_id, target_task_id, link_type)
);

COMMENT ON TABLE task_links IS 'Relationships between tasks (blocks, relates to, etc.)';

-- ============================================
-- Activity Log Table
-- ============================================
CREATE TABLE activity_log (
                              id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                              task_id UUID NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
                              user_id UUID REFERENCES users(id) ON DELETE SET NULL,
                              action VARCHAR(50) NOT NULL,
                              field_changed VARCHAR(100),
                              old_value TEXT,
                              new_value TEXT,
                              created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

                              CONSTRAINT chk_action CHECK (action IN (
                                  'CREATED', 'UPDATED', 'DELETED', 'COMMENTED',
                                  'STATUS_CHANGED', 'ASSIGNED', 'UNASSIGNED',
                                  'PRIORITY_CHANGED', 'DUE_DATE_CHANGED',
                                  'LABEL_ADDED', 'LABEL_REMOVED'
                                  ))
    );

COMMENT ON TABLE activity_log IS 'Audit log of all task changes';
COMMENT ON COLUMN activity_log.action IS 'Type of change that occurred';
COMMENT ON COLUMN activity_log.field_changed IS 'Which field was changed (if applicable)';

-- ============================================
-- Create updated_at trigger function
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION update_updated_at_column() IS 'Automatically updates updated_at timestamp on row update';

-- ============================================
-- Apply triggers to tables with updated_at
-- ============================================
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_projects_updated_at BEFORE UPDATE ON projects
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_tasks_updated_at BEFORE UPDATE ON tasks
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_comments_updated_at BEFORE UPDATE ON task_comments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();