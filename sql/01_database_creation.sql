-- Project: Retail Sales and Customer Behaviour Analysis
-- Author: Aneke Lawrence Eze
-- Phase 3: SQL Database Development
-- Section 1: Database Creation

-- Create the project database
CREATE DATABASE IF NOT EXISTS retail_customer_behaviour
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

-- Select the project database
USE retail_customer_behaviour;

-- Verify the active database
SELECT DATABASE() AS ActiveDatabase;
