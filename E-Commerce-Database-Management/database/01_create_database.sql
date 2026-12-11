-- ============================================================================
-- File: 01_create_database.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Creates the ecommerce_management database with UTF-8 support
--          and selects it as the active schema.
-- ============================================================================

-- Drop the database if starting completely fresh (uncomment only for clean reset)
DROP DATABASE IF EXISTS ecommerce_management;

-- Create the database using utf8mb4 for full Unicode support (including ₹ symbol)
CREATE DATABASE ecommerce_management
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

-- Switch to the newly created database
USE ecommerce_management;

-- Verify active database
SELECT DATABASE() AS active_database;
