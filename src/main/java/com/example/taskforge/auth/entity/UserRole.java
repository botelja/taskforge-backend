package com.example.taskforge.auth.entity;

/**
 * User roles in the system.
 * Defines different permission levels for users.
 */
public enum UserRole {
    /**
     * Administrator - full system access
     * Can manage all users, projects and settings
     */
    ADMIN,

    /**
     * Project Lead - can manage specific projects
     * Can create/edit/delete projects they lead
     * Can manage project members
     */
    PROJECT_LEAD,

    /**
     * Developer - standard user
     * Can create and edit own task
     * Can comment on all tasks in accessible projects
     */
    DEVELOPER
}
