-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Feb 17, 2026 at 10:29 AM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.0.28

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `prostocalc_db`
--
CREATE DATABASE IF NOT EXISTS `prostocalc_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `prostocalc_db`;

-- --------------------------------------------------------

--
-- Table structure for table `ai_chats`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `ai_chats`;
CREATE TABLE IF NOT EXISTS `ai_chats` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `user_role` enum('patient','dentist') NOT NULL,
  `message` text NOT NULL,
  `response` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `ai_chats`:
--

-- --------------------------------------------------------

--
-- Table structure for table `ai_cost_estimations`
--
-- Creation: Feb 11, 2026 at 07:26 AM
-- Last update: Feb 17, 2026 at 08:38 AM
--

DROP TABLE IF EXISTS `ai_cost_estimations`;
CREATE TABLE IF NOT EXISTS `ai_cost_estimations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `patient_id` int(11) DEFAULT NULL,
  `dentist_id` int(11) DEFAULT NULL,
  `treatment_plan_id` int(11) DEFAULT NULL,
  `mode` enum('calculator','approved') NOT NULL,
  `total_estimated_cost` decimal(10,2) NOT NULL,
  `currency` varchar(10) DEFAULT 'INR',
  `confidence_score` decimal(3,2) DEFAULT 0.00,
  `visibility` enum('private','shared_with_patient') DEFAULT 'private',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `ai_cost_estimations`:
--

-- --------------------------------------------------------

--
-- Table structure for table `ai_cost_estimation_items`
--
-- Creation: Feb 11, 2026 at 07:26 AM
-- Last update: Feb 17, 2026 at 08:38 AM
--

DROP TABLE IF EXISTS `ai_cost_estimation_items`;
CREATE TABLE IF NOT EXISTS `ai_cost_estimation_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `ai_cost_estimation_id` int(11) NOT NULL,
  `treatment_code` varchar(50) DEFAULT NULL,
  `treatment_name` varchar(255) NOT NULL,
  `unit_cost` decimal(10,2) NOT NULL,
  `quantity` int(11) DEFAULT 1,
  `subtotal` decimal(10,2) NOT NULL,
  `cost_source` enum('default','dentist_catalog','ai_adjusted') DEFAULT 'default',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `ai_cost_estimation_id` (`ai_cost_estimation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `ai_cost_estimation_items`:
--   `ai_cost_estimation_id`
--       `ai_cost_estimations` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `ai_treatment_explanations`
--
-- Creation: Feb 11, 2026 at 07:26 AM
-- Last update: Feb 17, 2026 at 08:38 AM
--

DROP TABLE IF EXISTS `ai_treatment_explanations`;
CREATE TABLE IF NOT EXISTS `ai_treatment_explanations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `ai_cost_estimation_id` int(11) NOT NULL,
  `context` enum('calculator','approved_plan','timeline') NOT NULL,
  `explanation_text` text NOT NULL,
  `language` varchar(10) DEFAULT 'en',
  `disclaimer_version` varchar(50) DEFAULT 'v1.0',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `ai_cost_estimation_id` (`ai_cost_estimation_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `ai_treatment_explanations`:
--   `ai_cost_estimation_id`
--       `ai_cost_estimations` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `ai_usage_logs`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `ai_usage_logs`;
CREATE TABLE IF NOT EXISTS `ai_usage_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `dentist_id` int(11) NOT NULL,
  `ai_type` enum('COST_PREDICTION','TREATMENT_EXPLANATION','OUTCOME_FORECAST') DEFAULT NULL,
  `input_summary` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `dentist_id` (`dentist_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `ai_usage_logs`:
--   `dentist_id`
--       `dentists` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `appointments`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `appointments`;
CREATE TABLE IF NOT EXISTS `appointments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `request_id` int(11) NOT NULL,
  `scheduled_date` date NOT NULL,
  `scheduled_time` time NOT NULL,
  `duration_minutes` int(11) DEFAULT 30,
  `status` enum('SCHEDULED','COMPLETED','CANCELLED') DEFAULT 'SCHEDULED',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `visit_status` enum('scheduled','arrived','in_progress','visited','not_visited','postponed','cancelled') DEFAULT 'scheduled',
  `visit_type` enum('initial','follow_up','procedure','review') DEFAULT 'initial',
  `rescheduled_from` int(11) DEFAULT NULL,
  `dentist_notes` text DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `check_in_time` datetime DEFAULT NULL,
  `actual_start_time` datetime DEFAULT NULL,
  `actual_end_time` datetime DEFAULT NULL,
  `priority` enum('NORMAL','URGENT','EMERGENCY') DEFAULT 'NORMAL',
  `visit_category` enum('CONSULTATION','PROCEDURE','FOLLOW_UP','EMERGENCY') DEFAULT 'CONSULTATION',
  PRIMARY KEY (`id`),
  KEY `request_id` (`request_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `appointments`:
--   `request_id`
--       `consultation_requests` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `appointment_status_history`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `appointment_status_history`;
CREATE TABLE IF NOT EXISTS `appointment_status_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `appointment_id` int(11) NOT NULL,
  `old_status` varchar(30) DEFAULT NULL,
  `new_status` varchar(30) DEFAULT NULL,
  `changed_by` enum('dentist','system') DEFAULT 'dentist',
  `reason` text DEFAULT NULL,
  `metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metadata`)),
  `changed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `appointment_id` (`appointment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `appointment_status_history`:
--   `appointment_id`
--       `appointments` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `behavior_baseline`
--
-- Creation: Feb 14, 2026 at 07:32 AM
--

DROP TABLE IF EXISTS `behavior_baseline`;
CREATE TABLE IF NOT EXISTS `behavior_baseline` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `patient_id` int(11) NOT NULL,
  `tobacco_baseline` int(11) DEFAULT 0,
  `areca_baseline` int(11) DEFAULT 0,
  `baseline_recorded_date` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_baseline` (`patient_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `behavior_baseline`:
--

-- --------------------------------------------------------

--
-- Table structure for table `chats`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `chats`;
CREATE TABLE IF NOT EXISTS `chats` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `patient_id` int(11) NOT NULL,
  `dentist_id` int(11) NOT NULL,
  `appointment_id` int(11) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `patient_id` (`patient_id`),
  KEY `dentist_id` (`dentist_id`),
  KEY `appointment_id` (`appointment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `chats`:
--   `patient_id`
--       `patients` -> `id`
--   `dentist_id`
--       `dentists` -> `id`
--   `appointment_id`
--       `appointments` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `consultation_requests`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `consultation_requests`;
CREATE TABLE IF NOT EXISTS `consultation_requests` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `patient_id` int(11) NOT NULL,
  `dentist_id` int(11) NOT NULL,
  `status` enum('PENDING','APPROVED','REJECTED','CANCELLED','COMPLETED') DEFAULT 'PENDING',
  `request_message` text DEFAULT NULL,
  `requested_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `responded_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `patient_id` (`patient_id`),
  KEY `dentist_id` (`dentist_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `consultation_requests`:
--   `patient_id`
--       `patients` -> `id`
--   `dentist_id`
--       `dentists` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `daily_behavior_logs`
--
-- Creation: Feb 14, 2026 at 06:45 AM
--

DROP TABLE IF EXISTS `daily_behavior_logs`;
CREATE TABLE IF NOT EXISTS `daily_behavior_logs` (
  `id` varchar(36) NOT NULL,
  `user_id` int(11) NOT NULL,
  `behavior_type` enum('tobacco','physio') NOT NULL,
  `date` date NOT NULL,
  `quantity` int(11) DEFAULT 0,
  `craving_level` int(11) DEFAULT NULL,
  `completed` tinyint(1) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`,`behavior_type`,`date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `daily_behavior_logs`:
--

-- --------------------------------------------------------

--
-- Table structure for table `daily_streak_logs`
--
-- Creation: Feb 14, 2026 at 08:48 AM
--

DROP TABLE IF EXISTS `daily_streak_logs`;
CREATE TABLE IF NOT EXISTS `daily_streak_logs` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `patient_id` bigint(20) NOT NULL,
  `streak_type` varchar(50) NOT NULL,
  `log_date` date NOT NULL,
  `is_completed` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_patient_log` (`patient_id`,`streak_type`,`log_date`),
  KEY `idx_patient_type_date` (`patient_id`,`streak_type`,`log_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `daily_streak_logs`:
--

-- --------------------------------------------------------

--
-- Table structure for table `dentists`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `dentists`;
CREATE TABLE IF NOT EXISTS `dentists` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) NOT NULL,
  `clinic_name` varchar(100) NOT NULL,
  `license_number` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `clinic_address` text DEFAULT NULL,
  `clinic_city` varchar(100) DEFAULT NULL,
  `clinic_phone` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `license_number` (`license_number`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `dentists`:
--

-- --------------------------------------------------------

--
-- Table structure for table `dentist_profiles`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `dentist_profiles`;
CREATE TABLE IF NOT EXISTS `dentist_profiles` (
  `dentist_id` int(11) NOT NULL,
  `specialization` varchar(100) DEFAULT NULL,
  `experience_years` int(11) DEFAULT NULL,
  `consultation_fee` decimal(10,2) DEFAULT NULL,
  `clinic_latitude` decimal(10,8) DEFAULT NULL,
  `clinic_longitude` decimal(11,8) DEFAULT NULL,
  PRIMARY KEY (`dentist_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `dentist_profiles`:
--   `dentist_id`
--       `dentists` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `dentist_schedule_slots`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `dentist_schedule_slots`;
CREATE TABLE IF NOT EXISTS `dentist_schedule_slots` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `dentist_id` int(11) NOT NULL,
  `date` date NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `slot_status` enum('available','booked','blocked') DEFAULT 'available',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `slot_label` varchar(50) DEFAULT NULL,
  `color_code` varchar(10) DEFAULT '#0D9488',
  PRIMARY KEY (`id`),
  KEY `dentist_id` (`dentist_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `dentist_schedule_slots`:
--   `dentist_id`
--       `dentists` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `dentist_settings`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `dentist_settings`;
CREATE TABLE IF NOT EXISTS `dentist_settings` (
  `dentist_id` int(11) NOT NULL,
  `accept_patient_requests` tinyint(1) DEFAULT 1,
  `visible_to_patients` tinyint(1) DEFAULT 1,
  `consultation_mode` enum('FULL','CALCULATION_ONLY') DEFAULT 'FULL',
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`dentist_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `dentist_settings`:
--   `dentist_id`
--       `dentists` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `dentist_treatment_costs`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `dentist_treatment_costs`;
CREATE TABLE IF NOT EXISTS `dentist_treatment_costs` (
  `dentist_id` int(11) NOT NULL,
  `treatment_id` int(11) NOT NULL,
  `custom_cost` decimal(10,2) DEFAULT NULL,
  `is_enabled` tinyint(1) DEFAULT 1,
  PRIMARY KEY (`dentist_id`,`treatment_id`),
  KEY `treatment_id` (`treatment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `dentist_treatment_costs`:
--   `dentist_id`
--       `dentists` -> `id`
--   `treatment_id`
--       `treatment_catalog` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `exercises`
--
-- Creation: Feb 13, 2026 at 04:20 AM
--

DROP TABLE IF EXISTS `exercises`;
CREATE TABLE IF NOT EXISTS `exercises` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `instruction` text DEFAULT NULL,
  `duration_seconds` int(11) DEFAULT 30,
  `reps` int(11) DEFAULT 5,
  `icon_name` varchar(100) DEFAULT NULL,
  `category` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `exercises`:
--

-- --------------------------------------------------------

--
-- Table structure for table `exercise_ai_insights`
--
-- Creation: Feb 13, 2026 at 04:58 AM
--

DROP TABLE IF EXISTS `exercise_ai_insights`;
CREATE TABLE IF NOT EXISTS `exercise_ai_insights` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `analysis` text NOT NULL,
  `improvement_tips` text DEFAULT NULL,
  `precautions` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `exercise_ai_insights`:
--

-- --------------------------------------------------------

--
-- Table structure for table `exercise_logs`
--
-- Creation: Feb 13, 2026 at 03:12 AM
--

DROP TABLE IF EXISTS `exercise_logs`;
CREATE TABLE IF NOT EXISTS `exercise_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `exercise_id` int(11) NOT NULL,
  `completion_date` date NOT NULL,
  `completed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `duration_performed` int(11) DEFAULT NULL,
  `reps_performed` int(11) DEFAULT NULL,
  `status` enum('completed','partial','skipped') DEFAULT 'completed',
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `completion_date` (`completion_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `exercise_logs`:
--

-- --------------------------------------------------------

--
-- Table structure for table `habit_reduction_logs`
--
-- Creation: Feb 14, 2026 at 07:32 AM
--

DROP TABLE IF EXISTS `habit_reduction_logs`;
CREATE TABLE IF NOT EXISTS `habit_reduction_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `patient_id` int(11) NOT NULL,
  `entry_datetime` datetime NOT NULL,
  `tobacco_count` int(11) DEFAULT 0,
  `areca_count` int(11) DEFAULT 0,
  `craving_level` int(11) DEFAULT NULL,
  `mood_score` int(11) DEFAULT NULL,
  `trigger_type` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_patient_date` (`patient_id`,`entry_datetime`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `habit_reduction_logs`:
--

-- --------------------------------------------------------

--
-- Table structure for table `habit_reduction_logs_backup`
--
-- Creation: Feb 14, 2026 at 07:32 AM
--

DROP TABLE IF EXISTS `habit_reduction_logs_backup`;
CREATE TABLE IF NOT EXISTS `habit_reduction_logs_backup` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `patient_id` int(11) NOT NULL,
  `entry_date` date NOT NULL,
  `tobacco_count` int(11) DEFAULT 0,
  `areca_count` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `habit_reduction_logs_backup`:
--

-- --------------------------------------------------------

--
-- Table structure for table `habit_risk_analysis`
--
-- Creation: Feb 12, 2026 at 08:38 AM
--

DROP TABLE IF EXISTS `habit_risk_analysis`;
CREATE TABLE IF NOT EXISTS `habit_risk_analysis` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `patient_id` int(11) NOT NULL,
  `tobacco_per_day` int(11) DEFAULT 0,
  `tobacco_years` int(11) DEFAULT 0,
  `areca_per_day` int(11) DEFAULT 0,
  `areca_years` int(11) DEFAULT 0,
  `alcohol` tinyint(1) DEFAULT 0,
  `mouth_opening_mm` float DEFAULT 0,
  `current_grade` varchar(20) DEFAULT '',
  `calculated_risk_multiplier` float DEFAULT 1,
  `fibrosis_risk_percent` float DEFAULT 0,
  `counseling_level` varchar(50) DEFAULT 'Low',
  `created_at` datetime DEFAULT current_timestamp(),
  `dentist_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `patient_id` (`patient_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `habit_risk_analysis`:
--   `patient_id`
--       `patients` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `health_streaks`
--
-- Creation: Feb 14, 2026 at 08:48 AM
--

DROP TABLE IF EXISTS `health_streaks`;
CREATE TABLE IF NOT EXISTS `health_streaks` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `patient_id` int(11) NOT NULL,
  `streak_type` varchar(50) NOT NULL,
  `current_streak` int(11) DEFAULT 0,
  `longest_streak` int(11) DEFAULT 0,
  `last_updated` date DEFAULT NULL,
  `streak_status` enum('active','broken') DEFAULT 'active',
  `last_break_date` date DEFAULT NULL,
  `consistency_score` int(11) DEFAULT 0,
  `relapse_risk_score` int(11) DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_streak` (`patient_id`,`streak_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `health_streaks`:
--

-- --------------------------------------------------------

--
-- Table structure for table `medications`
--
-- Creation: Feb 14, 2026 at 04:01 AM
--

DROP TABLE IF EXISTS `medications`;
CREATE TABLE IF NOT EXISTS `medications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `patient_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `dosage` varchar(100) DEFAULT NULL,
  `frequency` varchar(100) DEFAULT NULL,
  `duration_days` int(11) DEFAULT NULL,
  `start_date` date NOT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `scheduled_time` time DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `color_tag` varchar(20) DEFAULT '#3B82F6',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `medications`:
--

-- --------------------------------------------------------

--
-- Table structure for table `medication_logs`
--
-- Creation: Feb 14, 2026 at 03:38 AM
--

DROP TABLE IF EXISTS `medication_logs`;
CREATE TABLE IF NOT EXISTS `medication_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `medication_id` int(11) NOT NULL,
  `log_date` date NOT NULL,
  `status` enum('taken','missed') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `actual_take_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_med_log` (`medication_id`,`log_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `medication_logs`:
--

-- --------------------------------------------------------

--
-- Table structure for table `messages`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `messages`;
CREATE TABLE IF NOT EXISTS `messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `chat_id` int(11) NOT NULL,
  `sender_role` enum('PATIENT','DENTIST') NOT NULL,
  `message` text NOT NULL,
  `sent_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `chat_id` (`chat_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `messages`:
--   `chat_id`
--       `chats` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `mouth_opening_logs`
--
-- Creation: Feb 13, 2026 at 08:37 AM
--

DROP TABLE IF EXISTS `mouth_opening_logs`;
CREATE TABLE IF NOT EXISTS `mouth_opening_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `patient_id` int(11) NOT NULL,
  `entry_date` date NOT NULL,
  `value_mm` float NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `mouth_opening_logs`:
--

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `notifications`;
CREATE TABLE IF NOT EXISTS `notifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `user_type` enum('PATIENT','DENTIST') NOT NULL,
  `title` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `related_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `notifications`:
--

-- --------------------------------------------------------

--
-- Table structure for table `password_resets`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `password_resets`;
CREATE TABLE IF NOT EXISTS `password_resets` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `email` varchar(100) NOT NULL,
  `otp` varchar(6) NOT NULL,
  `role` varchar(20) NOT NULL,
  `expires_at` bigint(20) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `email` (`email`),
  KEY `otp` (`otp`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `password_resets`:
--

-- --------------------------------------------------------

--
-- Table structure for table `patients`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `patients`;
CREATE TABLE IF NOT EXISTS `patients` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `dentist_id` int(11) DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `patients`:
--

-- --------------------------------------------------------

--
-- Table structure for table `patient_exercise_settings`
--
-- Creation: Feb 13, 2026 at 04:51 AM
--

DROP TABLE IF EXISTS `patient_exercise_settings`;
CREATE TABLE IF NOT EXISTS `patient_exercise_settings` (
  `user_id` int(11) NOT NULL,
  `morning_reminder` tinyint(1) DEFAULT 1,
  `evening_reminder` tinyint(1) DEFAULT 1,
  `smart_reminders` tinyint(1) DEFAULT 1,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `morning_time` time DEFAULT '09:00:00',
  `evening_time` time DEFAULT '20:00:00',
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `patient_exercise_settings`:
--

-- --------------------------------------------------------

--
-- Table structure for table `patient_locations`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `patient_locations`;
CREATE TABLE IF NOT EXISTS `patient_locations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `patient_id` int(11) NOT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `street_address` text DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `district` varchar(100) DEFAULT NULL,
  `state` varchar(100) DEFAULT NULL,
  `postal_code` varchar(20) DEFAULT NULL,
  `country` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `patient_id` (`patient_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `patient_locations`:
--   `patient_id`
--       `patients` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `patient_mouth_measurements`
--
-- Creation: Feb 13, 2026 at 03:12 AM
--

DROP TABLE IF EXISTS `patient_mouth_measurements`;
CREATE TABLE IF NOT EXISTS `patient_mouth_measurements` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `measurement_mm` decimal(5,2) NOT NULL,
  `measurement_date` date NOT NULL,
  `logged_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `measurement_date` (`measurement_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `patient_mouth_measurements`:
--

-- --------------------------------------------------------

--
-- Table structure for table `patient_profiles`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `patient_profiles`;
CREATE TABLE IF NOT EXISTS `patient_profiles` (
  `patient_id` int(11) NOT NULL,
  `age` int(11) DEFAULT NULL,
  `gender` varchar(20) DEFAULT NULL,
  `medical_history` text DEFAULT NULL,
  PRIMARY KEY (`patient_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `patient_profiles`:
--   `patient_id`
--       `patients` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `refresh_tokens`
--
-- Creation: Feb 13, 2026 at 07:15 AM
--

DROP TABLE IF EXISTS `refresh_tokens`;
CREATE TABLE IF NOT EXISTS `refresh_tokens` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `user_type` enum('patient','dentist') NOT NULL,
  `token` text NOT NULL,
  `device_id` varchar(255) DEFAULT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `revoked` tinyint(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `token` (`token`(255))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `refresh_tokens`:
--

-- --------------------------------------------------------

--
-- Table structure for table `relapse_events`
--
-- Creation: Feb 14, 2026 at 06:45 AM
--

DROP TABLE IF EXISTS `relapse_events`;
CREATE TABLE IF NOT EXISTS `relapse_events` (
  `id` varchar(36) NOT NULL,
  `user_id` int(11) NOT NULL,
  `behavior_type` enum('tobacco','physio') NOT NULL,
  `relapse_date` date NOT NULL,
  `trigger_note` text DEFAULT NULL,
  `severity` int(11) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `relapse_events`:
--

-- --------------------------------------------------------

--
-- Table structure for table `treatment_catalog`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `treatment_catalog`;
CREATE TABLE IF NOT EXISTS `treatment_catalog` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `category` enum('GENERAL','SURGERY','PROSTHODONTICS','ENDODONTICS','ORTHODONTICS','PEDODONTICS') DEFAULT 'GENERAL',
  `default_cost` decimal(10,2) NOT NULL,
  `description` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `treatment_catalog`:
--

-- --------------------------------------------------------

--
-- Table structure for table `treatment_plans`
--
-- Creation: Feb 11, 2026 at 07:26 AM
-- Last update: Feb 17, 2026 at 08:38 AM
--

DROP TABLE IF EXISTS `treatment_plans`;
CREATE TABLE IF NOT EXISTS `treatment_plans` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `dentist_id` int(11) NOT NULL,
  `patient_id` int(11) DEFAULT NULL,
  `request_id` int(11) DEFAULT NULL,
  `total_cost` decimal(10,2) DEFAULT 0.00,
  `ai_explanation` text DEFAULT NULL,
  `clinical_notes` text DEFAULT NULL,
  `ai_confidence` float DEFAULT 1,
  `share_cost_details` tinyint(1) DEFAULT 0,
  `share_ai_explanation` tinyint(1) DEFAULT 0,
  `status` enum('DRAFT','FINAL') DEFAULT 'DRAFT',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `dentist_id` (`dentist_id`),
  KEY `patient_id` (`patient_id`),
  KEY `request_id` (`request_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `treatment_plans`:
--   `dentist_id`
--       `dentists` -> `id`
--   `patient_id`
--       `patients` -> `id`
--   `request_id`
--       `consultation_requests` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `treatment_plan_items`
--
-- Creation: Feb 11, 2026 at 07:26 AM
-- Last update: Feb 17, 2026 at 08:38 AM
--

DROP TABLE IF EXISTS `treatment_plan_items`;
CREATE TABLE IF NOT EXISTS `treatment_plan_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `plan_id` int(11) NOT NULL,
  `treatment_id` int(11) DEFAULT NULL,
  `treatment_name` varchar(255) DEFAULT NULL,
  `tooth_number` varchar(20) DEFAULT NULL,
  `cost_override` decimal(10,2) DEFAULT NULL,
  `sessions_estimate` int(11) DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `plan_id` (`plan_id`),
  KEY `treatment_id` (`treatment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `treatment_plan_items`:
--   `plan_id`
--       `treatment_plans` -> `id`
--   `treatment_id`
--       `treatment_catalog` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `treatment_timeline`
--
-- Creation: Feb 11, 2026 at 07:26 AM
--

DROP TABLE IF EXISTS `treatment_timeline`;
CREATE TABLE IF NOT EXISTS `treatment_timeline` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `request_id` int(11) NOT NULL,
  `status` enum('CONSULTATION_APPROVED','DIAGNOSIS_COMPLETED','TREATMENT_PLANNED','TREATMENT_STARTED','IN_PROGRESS','FOLLOW_UP','COMPLETED') NOT NULL,
  `notes` text DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `request_id` (`request_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `treatment_timeline`:
--   `request_id`
--       `consultation_requests` -> `id`
--

-- --------------------------------------------------------

--
-- Table structure for table `user_activity_streaks`
--
-- Creation: Feb 11, 2026 at 07:26 AM
-- Last update: Feb 17, 2026 at 08:37 AM
--

DROP TABLE IF EXISTS `user_activity_streaks`;
CREATE TABLE IF NOT EXISTS `user_activity_streaks` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `user_type` enum('PATIENT','DENTIST') NOT NULL,
  `current_streak` int(11) DEFAULT 0,
  `longest_streak` int(11) DEFAULT 0,
  `last_active_date` date DEFAULT NULL,
  `streak_status` enum('active','broken') DEFAULT 'active',
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_user` (`user_id`,`user_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `user_activity_streaks`:
--

-- --------------------------------------------------------

--
-- Table structure for table `user_behaviors`
--
-- Creation: Feb 14, 2026 at 06:45 AM
--

DROP TABLE IF EXISTS `user_behaviors`;
CREATE TABLE IF NOT EXISTS `user_behaviors` (
  `id` varchar(36) NOT NULL,
  `user_id` int(11) NOT NULL,
  `behavior_type` enum('tobacco','physio') NOT NULL,
  `target_per_day` int(11) DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `user_behaviors`:
--

-- --------------------------------------------------------

--
-- Table structure for table `user_daily_activity`
--
-- Creation: Feb 11, 2026 at 07:26 AM
-- Last update: Feb 17, 2026 at 08:37 AM
--

DROP TABLE IF EXISTS `user_daily_activity`;
CREATE TABLE IF NOT EXISTS `user_daily_activity` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `user_type` enum('PATIENT','DENTIST') NOT NULL,
  `activity_date` date DEFAULT NULL,
  `activity_type` enum('login','appointment_view','treatment_check') DEFAULT 'login',
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_daily` (`user_id`,`user_type`,`activity_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- RELATIONSHIPS FOR TABLE `user_daily_activity`:
--

--
-- Constraints for dumped tables
--

--
-- Constraints for table `ai_cost_estimation_items`
--
ALTER TABLE `ai_cost_estimation_items`
  ADD CONSTRAINT `ai_cost_estimation_items_ibfk_1` FOREIGN KEY (`ai_cost_estimation_id`) REFERENCES `ai_cost_estimations` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `ai_treatment_explanations`
--
ALTER TABLE `ai_treatment_explanations`
  ADD CONSTRAINT `ai_treatment_explanations_ibfk_1` FOREIGN KEY (`ai_cost_estimation_id`) REFERENCES `ai_cost_estimations` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `ai_usage_logs`
--
ALTER TABLE `ai_usage_logs`
  ADD CONSTRAINT `ai_usage_logs_ibfk_1` FOREIGN KEY (`dentist_id`) REFERENCES `dentists` (`id`);

--
-- Constraints for table `appointments`
--
ALTER TABLE `appointments`
  ADD CONSTRAINT `appointments_ibfk_1` FOREIGN KEY (`request_id`) REFERENCES `consultation_requests` (`id`);

--
-- Constraints for table `appointment_status_history`
--
ALTER TABLE `appointment_status_history`
  ADD CONSTRAINT `appointment_status_history_ibfk_1` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `chats`
--
ALTER TABLE `chats`
  ADD CONSTRAINT `chats_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`),
  ADD CONSTRAINT `chats_ibfk_2` FOREIGN KEY (`dentist_id`) REFERENCES `dentists` (`id`),
  ADD CONSTRAINT `chats_ibfk_3` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`id`);

--
-- Constraints for table `consultation_requests`
--
ALTER TABLE `consultation_requests`
  ADD CONSTRAINT `consultation_requests_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`),
  ADD CONSTRAINT `consultation_requests_ibfk_2` FOREIGN KEY (`dentist_id`) REFERENCES `dentists` (`id`);

--
-- Constraints for table `dentist_profiles`
--
ALTER TABLE `dentist_profiles`
  ADD CONSTRAINT `dentist_profiles_ibfk_1` FOREIGN KEY (`dentist_id`) REFERENCES `dentists` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `dentist_schedule_slots`
--
ALTER TABLE `dentist_schedule_slots`
  ADD CONSTRAINT `dentist_schedule_slots_ibfk_1` FOREIGN KEY (`dentist_id`) REFERENCES `dentists` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `dentist_settings`
--
ALTER TABLE `dentist_settings`
  ADD CONSTRAINT `dentist_settings_ibfk_1` FOREIGN KEY (`dentist_id`) REFERENCES `dentists` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `dentist_treatment_costs`
--
ALTER TABLE `dentist_treatment_costs`
  ADD CONSTRAINT `dentist_treatment_costs_ibfk_1` FOREIGN KEY (`dentist_id`) REFERENCES `dentists` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `dentist_treatment_costs_ibfk_2` FOREIGN KEY (`treatment_id`) REFERENCES `treatment_catalog` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `habit_risk_analysis`
--
ALTER TABLE `habit_risk_analysis`
  ADD CONSTRAINT `habit_risk_analysis_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`);

--
-- Constraints for table `messages`
--
ALTER TABLE `messages`
  ADD CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`chat_id`) REFERENCES `chats` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `patient_locations`
--
ALTER TABLE `patient_locations`
  ADD CONSTRAINT `patient_locations_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `patient_profiles`
--
ALTER TABLE `patient_profiles`
  ADD CONSTRAINT `patient_profiles_ibfk_1` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `treatment_plans`
--
ALTER TABLE `treatment_plans`
  ADD CONSTRAINT `treatment_plans_ibfk_1` FOREIGN KEY (`dentist_id`) REFERENCES `dentists` (`id`),
  ADD CONSTRAINT `treatment_plans_ibfk_2` FOREIGN KEY (`patient_id`) REFERENCES `patients` (`id`),
  ADD CONSTRAINT `treatment_plans_ibfk_3` FOREIGN KEY (`request_id`) REFERENCES `consultation_requests` (`id`);

--
-- Constraints for table `treatment_plan_items`
--
ALTER TABLE `treatment_plan_items`
  ADD CONSTRAINT `treatment_plan_items_ibfk_1` FOREIGN KEY (`plan_id`) REFERENCES `treatment_plans` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `treatment_plan_items_ibfk_2` FOREIGN KEY (`treatment_id`) REFERENCES `treatment_catalog` (`id`);

--
-- Constraints for table `treatment_timeline`
--
ALTER TABLE `treatment_timeline`
  ADD CONSTRAINT `treatment_timeline_ibfk_1` FOREIGN KEY (`request_id`) REFERENCES `consultation_requests` (`id`) ON DELETE CASCADE;


--
-- Metadata
--
USE `phpmyadmin`;

--
-- Metadata for table ai_chats
--

--
-- Metadata for table ai_cost_estimations
--

--
-- Metadata for table ai_cost_estimation_items
--

--
-- Metadata for table ai_treatment_explanations
--

--
-- Metadata for table ai_usage_logs
--

--
-- Metadata for table appointments
--

--
-- Metadata for table appointment_status_history
--

--
-- Metadata for table behavior_baseline
--

--
-- Metadata for table chats
--

--
-- Metadata for table consultation_requests
--

--
-- Metadata for table daily_behavior_logs
--

--
-- Metadata for table daily_streak_logs
--

--
-- Metadata for table dentists
--

--
-- Metadata for table dentist_profiles
--

--
-- Metadata for table dentist_schedule_slots
--

--
-- Metadata for table dentist_settings
--

--
-- Metadata for table dentist_treatment_costs
--

--
-- Metadata for table exercises
--

--
-- Metadata for table exercise_ai_insights
--

--
-- Metadata for table exercise_logs
--

--
-- Metadata for table habit_reduction_logs
--

--
-- Dumping data for table `pma__table_uiprefs`
--

INSERT INTO `pma__table_uiprefs` (`username`, `db_name`, `table_name`, `prefs`, `last_update`) VALUES
('root', 'prostocalc_db', 'habit_reduction_logs', '{\"CREATE_TIME\":\"2026-02-14 13:02:28\",\"col_order\":[0,1,2,3,4,6,5,7,8],\"col_visib\":[1,1,1,1,1,1,1,1,1],\"sorted_col\":\"`habit_reduction_logs`.`mood_score` DESC\"}', '2026-02-14 09:14:12');

--
-- Metadata for table habit_reduction_logs_backup
--

--
-- Metadata for table habit_risk_analysis
--

--
-- Metadata for table health_streaks
--

--
-- Metadata for table medications
--

--
-- Metadata for table medication_logs
--

--
-- Metadata for table messages
--

--
-- Metadata for table mouth_opening_logs
--

--
-- Metadata for table notifications
--

--
-- Metadata for table password_resets
--

--
-- Metadata for table patients
--

--
-- Metadata for table patient_exercise_settings
--

--
-- Metadata for table patient_locations
--

--
-- Metadata for table patient_mouth_measurements
--

--
-- Metadata for table patient_profiles
--

--
-- Metadata for table refresh_tokens
--

--
-- Metadata for table relapse_events
--

--
-- Metadata for table treatment_catalog
--

--
-- Metadata for table treatment_plans
--

--
-- Metadata for table treatment_plan_items
--

--
-- Metadata for table treatment_timeline
--

--
-- Metadata for table user_activity_streaks
--

--
-- Metadata for table user_behaviors
--

--
-- Metadata for table user_daily_activity
--

--
-- Metadata for database prostocalc_db
--
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
