/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.16-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: absensi
-- ------------------------------------------------------
-- Server version	10.11.16-MariaDB-ubu2204-log

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `activity_log`
--

DROP TABLE IF EXISTS `activity_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `activity_log` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `log_name` varchar(255) DEFAULT NULL,
  `description` text NOT NULL,
  `subject_type` varchar(255) DEFAULT NULL,
  `event` varchar(255) DEFAULT NULL,
  `subject_id` bigint(20) unsigned DEFAULT NULL,
  `causer_type` varchar(255) DEFAULT NULL,
  `causer_id` bigint(20) unsigned DEFAULT NULL,
  `properties` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`properties`)),
  `batch_uuid` uuid DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `subject` (`subject_type`,`subject_id`),
  KEY `causer` (`causer_type`,`causer_id`),
  KEY `activity_log_log_name_index` (`log_name`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `activity_log`
--

LOCK TABLES `activity_log` WRITE;
/*!40000 ALTER TABLE `activity_log` DISABLE KEYS */;
INSERT INTO `activity_log` VALUES
(1,'Resource','User Created','App\\Models\\User','Created',1,NULL,NULL,'{\"email\":\"admin@admin.com\",\"name\":\"Admin\",\"updated_at\":\"2026-06-22 08:13:31\",\"created_at\":\"2026-06-22 08:13:31\",\"id\":1}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(2,'Resource','User Updated','App\\Models\\User','Updated',1,NULL,NULL,'[]',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(3,'Resource','Division Created','App\\Models\\Division','Created',1,NULL,NULL,'{\"name\":\"IT Department\",\"description\":\"Divisi IT\",\"updated_at\":\"2026-06-22 08:13:31\",\"created_at\":\"2026-06-22 08:13:31\",\"id\":1}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(4,'Resource','Shift Updated','App\\Models\\Shift','Updated',1,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(5,'Resource','Shift Updated','App\\Models\\Shift','Updated',2,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(6,'Resource','Shift Updated','App\\Models\\Shift','Updated',3,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(7,'Resource','Shift Updated','App\\Models\\Shift','Updated',4,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(8,'Resource','Shift Updated','App\\Models\\Shift','Updated',5,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(9,'Resource','Shift Updated','App\\Models\\Shift','Updated',6,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(10,'Resource','Shift Updated','App\\Models\\Shift','Updated',7,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(11,'Resource','Shift Updated','App\\Models\\Shift','Updated',8,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(12,'Resource','Shift Updated','App\\Models\\Shift','Updated',9,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(13,'Resource','Shift Updated','App\\Models\\Shift','Updated',10,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(14,'Resource','Shift Updated','App\\Models\\Shift','Updated',11,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(15,'Resource','Shift Updated','App\\Models\\Shift','Updated',12,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(16,'Resource','Shift Updated','App\\Models\\Shift','Updated',13,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(17,'Resource','Shift Updated','App\\Models\\Shift','Updated',14,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(18,'Resource','Shift Updated','App\\Models\\Shift','Updated',15,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(19,'Resource','Shift Updated','App\\Models\\Shift','Updated',16,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(20,'Resource','Shift Updated','App\\Models\\Shift','Updated',17,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(21,'Resource','Shift Updated','App\\Models\\Shift','Updated',18,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(22,'Resource','Shift Updated','App\\Models\\Shift','Updated',19,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(23,'Resource','Shift Updated','App\\Models\\Shift','Updated',20,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(24,'Resource','Shift Updated','App\\Models\\Shift','Updated',21,NULL,NULL,'{\"late_tolerance\":15}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(25,'Resource','Employee Created','App\\Models\\Employee','Created',1,NULL,NULL,'{\"user_id\":1,\"division_id\":1,\"shift_id\":1,\"name\":\"Admin\",\"email\":\"admin@admin.com\",\"phone\":\"08123456789\",\"address\":\"Jakarta\",\"join_date\":\"2026-06-22 08:13:31\",\"is_active\":true,\"updated_at\":\"2026-06-22 08:13:31\",\"created_at\":\"2026-06-22 08:13:31\",\"id\":1}',NULL,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(26,'Access','Admin logged in',NULL,'Login',NULL,'App\\Models\\User',1,'{\"ip\":\"172.22.0.1\",\"user_agent\":\"Mozilla\\/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit\\/537.36 (KHTML, like Gecko) Chrome\\/149.0.0.0 Safari\\/537.36\"}',NULL,'2026-06-22 08:15:47','2026-06-22 08:15:47'),
(27,'Resource','Attendance Created by Admin','App\\Models\\Attendance','Created',1,'App\\Models\\User',1,'{\"user_id\":1,\"employee_id\":1,\"shift_id\":1,\"check_in\":\"2026-06-22 08:17:57\",\"status\":\"terlambat\",\"is_late\":true,\"late_duration\":17,\"work_duration\":0,\"photo\":\"attendance-photos\\/zXxdzNptByf8uch8FaSr6Biu2TEG5BjHaHnS2Eb6.png\",\"updated_at\":\"2026-06-22 08:17:57\",\"created_at\":\"2026-06-22 08:17:57\",\"id\":1}',NULL,'2026-06-22 08:17:57','2026-06-22 08:17:57'),
(28,'Resource','User Updated','App\\Models\\User','Updated',1,NULL,NULL,'{\"updated_at\":\"2026-06-22 08:36:05\"}',NULL,'2026-06-22 08:36:05','2026-06-22 08:36:05'),
(29,'Resource','Employee Updated','App\\Models\\Employee','Updated',1,NULL,NULL,'{\"join_date\":\"2026-06-22 08:36:05\",\"updated_at\":\"2026-06-22 08:36:05\"}',NULL,'2026-06-22 08:36:05','2026-06-22 08:36:05');
/*!40000 ALTER TABLE `activity_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `announcements`
--

DROP TABLE IF EXISTS `announcements`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `announcements` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `content` text DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `announcements`
--

LOCK TABLES `announcements` WRITE;
/*!40000 ALTER TABLE `announcements` DISABLE KEYS */;
/*!40000 ALTER TABLE `announcements` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendances`
--

DROP TABLE IF EXISTS `attendances`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendances` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `employee_id` bigint(20) unsigned DEFAULT NULL,
  `shift_id` bigint(20) unsigned DEFAULT NULL,
  `check_in` datetime DEFAULT NULL,
  `check_out` datetime DEFAULT NULL,
  `status` varchar(255) NOT NULL DEFAULT 'hadir',
  `is_late` tinyint(1) NOT NULL DEFAULT 0,
  `late_duration` int(11) NOT NULL DEFAULT 0,
  `work_duration` int(11) NOT NULL DEFAULT 0,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `photo` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `attendances_user_id_foreign` (`user_id`),
  KEY `attendances_employee_id_foreign` (`employee_id`),
  KEY `attendances_shift_id_foreign` (`shift_id`),
  CONSTRAINT `attendances_employee_id_foreign` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`) ON DELETE SET NULL,
  CONSTRAINT `attendances_shift_id_foreign` FOREIGN KEY (`shift_id`) REFERENCES `shifts` (`id`) ON DELETE SET NULL,
  CONSTRAINT `attendances_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendances`
--

LOCK TABLES `attendances` WRITE;
/*!40000 ALTER TABLE `attendances` DISABLE KEYS */;
INSERT INTO `attendances` VALUES
(1,1,1,1,'2026-06-22 08:17:57',NULL,'terlambat',1,17,0,NULL,'2026-06-22 08:17:57','2026-06-22 08:17:57','attendance-photos/zXxdzNptByf8uch8FaSr6Biu2TEG5BjHaHnS2Eb6.png');
/*!40000 ALTER TABLE `attendances` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cache`
--

DROP TABLE IF EXISTS `cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache`
--

LOCK TABLES `cache` WRITE;
/*!40000 ALTER TABLE `cache` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cache_locks`
--

DROP TABLE IF EXISTS `cache_locks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache_locks`
--

LOCK TABLES `cache_locks` WRITE;
/*!40000 ALTER TABLE `cache_locks` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache_locks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `divisions`
--

DROP TABLE IF EXISTS `divisions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `divisions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `divisions`
--

LOCK TABLES `divisions` WRITE;
/*!40000 ALTER TABLE `divisions` DISABLE KEYS */;
INSERT INTO `divisions` VALUES
(1,'IT Department','Divisi IT','2026-06-22 08:13:31','2026-06-22 08:13:31');
/*!40000 ALTER TABLE `divisions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employees`
--

DROP TABLE IF EXISTS `employees`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `employees` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `division_id` bigint(20) unsigned DEFAULT NULL,
  `shift_id` bigint(20) unsigned DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `join_date` date DEFAULT NULL,
  `birth_date` date DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `employees_email_unique` (`email`),
  KEY `employees_division_id_foreign` (`division_id`),
  KEY `employees_shift_id_foreign` (`shift_id`),
  KEY `employees_user_id_foreign` (`user_id`),
  CONSTRAINT `employees_division_id_foreign` FOREIGN KEY (`division_id`) REFERENCES `divisions` (`id`) ON DELETE SET NULL,
  CONSTRAINT `employees_shift_id_foreign` FOREIGN KEY (`shift_id`) REFERENCES `shifts` (`id`) ON DELETE SET NULL,
  CONSTRAINT `employees_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employees`
--

LOCK TABLES `employees` WRITE;
/*!40000 ALTER TABLE `employees` DISABLE KEYS */;
INSERT INTO `employees` VALUES
(1,1,1,1,'Admin','admin@admin.com','08123456789','Jakarta','2026-06-22',NULL,1,'2026-06-22 08:13:31','2026-06-22 08:36:05');
/*!40000 ALTER TABLE `employees` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `failed_jobs`
--

DROP TABLE IF EXISTS `failed_jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `failed_jobs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `failed_jobs`
--

LOCK TABLES `failed_jobs` WRITE;
/*!40000 ALTER TABLE `failed_jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `failed_jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `holidays`
--

DROP TABLE IF EXISTS `holidays`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `holidays` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `holidays`
--

LOCK TABLES `holidays` WRITE;
/*!40000 ALTER TABLE `holidays` DISABLE KEYS */;
/*!40000 ALTER TABLE `holidays` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `job_batches`
--

DROP TABLE IF EXISTS `job_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `job_batches`
--

LOCK TABLES `job_batches` WRITE;
/*!40000 ALTER TABLE `job_batches` DISABLE KEYS */;
/*!40000 ALTER TABLE `job_batches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `jobs`
--

DROP TABLE IF EXISTS `jobs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `jobs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) unsigned NOT NULL,
  `reserved_at` int(10) unsigned DEFAULT NULL,
  `available_at` int(10) unsigned NOT NULL,
  `created_at` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `jobs`
--

LOCK TABLES `jobs` WRITE;
/*!40000 ALTER TABLE `jobs` DISABLE KEYS */;
/*!40000 ALTER TABLE `jobs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_requests`
--

DROP TABLE IF EXISTS `leave_requests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_requests` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `employee_id` bigint(20) unsigned NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `reason` varchar(255) NOT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `leave_requests_user_id_foreign` (`user_id`),
  KEY `leave_requests_employee_id_foreign` (`employee_id`),
  CONSTRAINT `leave_requests_employee_id_foreign` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`) ON DELETE CASCADE,
  CONSTRAINT `leave_requests_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_requests`
--

LOCK TABLES `leave_requests` WRITE;
/*!40000 ALTER TABLE `leave_requests` DISABLE KEYS */;
/*!40000 ALTER TABLE `leave_requests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES
(1,'0001_01_01_000000_create_users_table',1),
(2,'0001_01_01_000001_create_cache_table',1),
(3,'0001_01_01_000002_create_jobs_table',1),
(4,'2025_04_12_082932_create_permission_tables',1),
(5,'2025_04_12_083218_create_activity_log_table',1),
(6,'2025_04_12_083219_add_event_column_to_activity_log_table',1),
(7,'2025_04_12_083220_add_batch_uuid_column_to_activity_log_table',1),
(8,'2025_04_12_083341_add_themes_settings_to_users_table',1),
(9,'2026_05_14_144310_create_divisions_table',1),
(10,'2026_05_14_144310_create_shifts_table',1),
(11,'2026_05_14_144312_create_employees_table',1),
(12,'2026_05_14_144312_create_holidays_table',1),
(13,'2026_05_14_144313_create_attendances_table',1),
(14,'2026_05_14_165944_add_academic_fields_to_shifts_table',1),
(15,'2026_05_14_170310_fix_shifts_table_structure',1),
(16,'2026_05_14_170439_fix_attendances_table_structure',1),
(17,'2026_05_14_184537_drop_academic_fields_from_shifts_table',1),
(18,'2026_05_15_072845_create_shift_user_table',1),
(19,'2026_05_17_101834_change_status_enum',1),
(20,'2026_05_17_102410_add_is_late_to_attendances_table',1),
(21,'2026_05_17_130446_fix_attendance_structure_final',1),
(22,'2026_06_01_014829_create_announcements_table',1),
(23,'2026_06_01_095522_add_birth_date_to_employees_table',1),
(24,'2026_06_01_102947_add_user_id_to_employees_table',1),
(25,'2026_06_01_105140_create_leave_requests_table',1),
(26,'2026_06_01_110138_create_permission_requests_table',1);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `model_has_permissions`
--

DROP TABLE IF EXISTS `model_has_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_has_permissions` (
  `permission_id` bigint(20) unsigned NOT NULL,
  `model_type` varchar(255) NOT NULL,
  `model_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`permission_id`,`model_id`,`model_type`),
  KEY `model_has_permissions_model_id_model_type_index` (`model_id`,`model_type`),
  CONSTRAINT `model_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `model_has_permissions`
--

LOCK TABLES `model_has_permissions` WRITE;
/*!40000 ALTER TABLE `model_has_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `model_has_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `model_has_roles`
--

DROP TABLE IF EXISTS `model_has_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `model_has_roles` (
  `role_id` bigint(20) unsigned NOT NULL,
  `model_type` varchar(255) NOT NULL,
  `model_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`role_id`,`model_id`,`model_type`),
  KEY `model_has_roles_model_id_model_type_index` (`model_id`,`model_type`),
  CONSTRAINT `model_has_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `model_has_roles`
--

LOCK TABLES `model_has_roles` WRITE;
/*!40000 ALTER TABLE `model_has_roles` DISABLE KEYS */;
/*!40000 ALTER TABLE `model_has_roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_reset_tokens`
--

DROP TABLE IF EXISTS `password_reset_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_tokens`
--

LOCK TABLES `password_reset_tokens` WRITE;
/*!40000 ALTER TABLE `password_reset_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `password_reset_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `permission_requests`
--

DROP TABLE IF EXISTS `permission_requests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `permission_requests` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `employee_id` bigint(20) unsigned NOT NULL,
  `type` enum('izin','sakit') NOT NULL DEFAULT 'izin',
  `date` date NOT NULL,
  `reason` text NOT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `permission_requests_user_id_foreign` (`user_id`),
  KEY `permission_requests_employee_id_foreign` (`employee_id`),
  CONSTRAINT `permission_requests_employee_id_foreign` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`) ON DELETE CASCADE,
  CONSTRAINT `permission_requests_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permission_requests`
--

LOCK TABLES `permission_requests` WRITE;
/*!40000 ALTER TABLE `permission_requests` DISABLE KEYS */;
/*!40000 ALTER TABLE `permission_requests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `permissions`
--

DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `guard_name` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `permissions_name_guard_name_unique` (`name`,`guard_name`)
) ENGINE=InnoDB AUTO_INCREMENT=67 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permissions`
--

LOCK TABLES `permissions` WRITE;
/*!40000 ALTER TABLE `permissions` DISABLE KEYS */;
INSERT INTO `permissions` VALUES
(1,'view_announcement','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(2,'view_any_announcement','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(3,'create_announcement','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(4,'update_announcement','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(5,'delete_announcement','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(6,'delete_any_announcement','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(7,'view_attendance','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(8,'view_any_attendance','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(9,'create_attendance','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(10,'update_attendance','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(11,'delete_attendance','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(12,'delete_any_attendance','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(13,'view_division','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(14,'view_any_division','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(15,'create_division','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(16,'update_division','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(17,'delete_division','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(18,'delete_any_division','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(19,'view_employee','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(20,'view_any_employee','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(21,'create_employee','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(22,'update_employee','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(23,'delete_employee','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(24,'delete_any_employee','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(25,'view_holiday','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(26,'view_any_holiday','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(27,'create_holiday','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(28,'update_holiday','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(29,'delete_holiday','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(30,'delete_any_holiday','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(31,'view_leave::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(32,'view_any_leave::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(33,'create_leave::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(34,'update_leave::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(35,'delete_leave::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(36,'delete_any_leave::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(37,'view_permission::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(38,'view_any_permission::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(39,'create_permission::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(40,'update_permission::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(41,'delete_permission::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(42,'delete_any_permission::request','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(43,'view_shift','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(44,'view_any_shift','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(45,'create_shift','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(46,'update_shift','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(47,'delete_shift','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(48,'delete_any_shift','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(49,'view_user','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(50,'view_any_user','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(51,'create_user','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(52,'update_user','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(53,'delete_user','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(54,'delete_any_user','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(55,'page_AttendanceReport','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(56,'widget_AdminStatsOverview','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(57,'widget_AnnouncementWidget','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(58,'widget_AttendanceCalendarWidget','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(59,'widget_BirthdayWidget','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(60,'widget_LateEmployeeWidget','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(61,'widget_QuickActionWidget','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(62,'widget_ShiftSummaryWidget','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(63,'widget_TopEmployeeWidget','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(64,'widget_StatsOverview','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(65,'widget_AttendanceChart','web','2026-06-22 08:13:30','2026-06-22 08:13:30'),
(66,'widget_LatestAccessLogs','web','2026-06-22 08:13:30','2026-06-22 08:13:30');
/*!40000 ALTER TABLE `permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_has_permissions`
--

DROP TABLE IF EXISTS `role_has_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_has_permissions` (
  `permission_id` bigint(20) unsigned NOT NULL,
  `role_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`permission_id`,`role_id`),
  KEY `role_has_permissions_role_id_foreign` (`role_id`),
  CONSTRAINT `role_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `role_has_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_has_permissions`
--

LOCK TABLES `role_has_permissions` WRITE;
/*!40000 ALTER TABLE `role_has_permissions` DISABLE KEYS */;
INSERT INTO `role_has_permissions` VALUES
(1,1),
(2,1),
(3,1),
(4,1),
(5,1),
(6,1),
(7,1),
(8,1),
(9,1),
(10,1),
(11,1),
(12,1),
(13,1),
(14,1),
(15,1),
(16,1),
(17,1),
(18,1),
(19,1),
(20,1),
(21,1),
(22,1),
(23,1),
(24,1),
(25,1),
(26,1),
(27,1),
(28,1),
(29,1),
(30,1),
(31,1),
(32,1),
(33,1),
(34,1),
(35,1),
(36,1),
(37,1),
(38,1),
(39,1),
(40,1),
(41,1),
(42,1),
(43,1),
(44,1),
(45,1),
(46,1),
(47,1),
(48,1),
(49,1),
(50,1),
(51,1),
(52,1),
(53,1),
(54,1),
(55,1),
(56,1),
(57,1),
(58,1),
(59,1),
(60,1),
(61,1),
(62,1),
(63,1),
(64,1),
(65,1),
(66,1);
/*!40000 ALTER TABLE `role_has_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `guard_name` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `roles_name_guard_name_unique` (`name`,`guard_name`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES
(1,'super_admin','web','2026-06-22 08:13:30','2026-06-22 08:13:30');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) unsigned DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions`
--

LOCK TABLES `sessions` WRITE;
/*!40000 ALTER TABLE `sessions` DISABLE KEYS */;
INSERT INTO `sessions` VALUES
('Wv7meKFO0gvTqmRNIRQwGQvMPX1ZjYUbyE4rhnhv',1,'172.22.0.1','Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/149.0.0.0 Safari/537.36','ZXlKcGRpSTZJak5PZEZSNVlsbE5TVWRqTlc1allrcHFUMjFHUWtFOVBTSXNJblpoYkhWbElqb2lVbkpJVVROQmNUWTJNRWRIWTNSalJqaHZkR2hMWkZGSUwzSk9hRUpLWjNwclZFaGhkMk5IY2psWFlUaHZkMnQ2WWtjeFFrTkVXWE4yVjJoUU5VTTRUekpRUzNGUk0yZG5OM280VG1WdVIyRlBLMVpxWkdsek0zbGxWMGxZWTBScU1UZzNPVlEyU1VWc04wNHdRU3RtUTFCTVF6bDFiV05JWlVSRGFXSTFObEZOWlROblpHeHBTMU56Y0RkNlVYaDBZU3RoZVRkMWFUZ3hVMWxJU0ZrMFVtbE5TV3RQTnpGV2FHTkVhSE5aY0dRMWVERlRTV2RvVWs1b1JVTjBjMjF6WVVOV1YycFVhSEJyVlRoMVJqRm9ZemxxZVZWSVlWQnVVVzFUYTNjM1RrSkJZV2xtTnk5YVNtMHJNM3BuYVRWbk1Dc3JjVmRUYldsME1XUmpUbVJsUkUwMlNGVktXbXcyZG5OT05uUkhaMGRXTUZkaE5FVnpSRlI1ZW1GMFMzVTVhRTlZYW10NlUwdDRUVmRIYTNKblpHZFhiMFJLVEVabVYxVTJjVEJSZFRkdFpubE5iWGhRUVRKcGFFdFVTVFJWY1hGWVZHVklRMjQxZFZoSFdIbEZiSFp5VFdWdFVtSTFWRFJJUjNCTlVXRnphSFZVYTFGWE4xQkRNMGRSWkZNeEt6bG9kVmw0ZVhwSmIzRmFhWHBtUmxsdVJtUm1abTkxT0hacVRFNWljbUZHU1N0T1p6WmFOamhEWlRkWlJtUjVaR0owTjJ4Rk0yNUtaa2h2VG5oSWFUY3JhSGxOUVZWNGVsSkhZVzkyUmxKd1Z5dEJSbTlGUm1KSVptZE1TRzVFYVZJeUx6aHFjVmxvV25jNE1YaHRjamhoWTBOeGJrcHNUU3Q0WTJwRlpERXhUbmRtTVRSNlVraHNSVVUxWVM4d2EycHdSRmR4Y3pWUVpuVklSbXBDV1dWdlpFUkNWemxEWlhoUWJFc3lVMGRpVDJoSVMwMVRZbVZJUkdGSGNrVllJaXdpYldGaklqb2lOakZoT1RWaU9XSXlNRE5oTkRJMU1XSmxaRGt5T0RNeFl6ZGxZVFkxWm1FNFlUUXhaRFkxWkRSaU9XUmpOR1ZqT0RabVpESXhaV05rT1RZM09HRTRNeUlzSW5SaFp5STZJaUo5',1782092144);
/*!40000 ALTER TABLE `sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shift_user`
--

DROP TABLE IF EXISTS `shift_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `shift_user` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) unsigned NOT NULL,
  `shift_id` bigint(20) unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `shift_user_user_id_foreign` (`user_id`),
  KEY `shift_user_shift_id_foreign` (`shift_id`),
  CONSTRAINT `shift_user_shift_id_foreign` FOREIGN KEY (`shift_id`) REFERENCES `shifts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `shift_user_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shift_user`
--

LOCK TABLES `shift_user` WRITE;
/*!40000 ALTER TABLE `shift_user` DISABLE KEYS */;
/*!40000 ALTER TABLE `shift_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shifts`
--

DROP TABLE IF EXISTS `shifts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `shifts` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `day_of_week` varchar(255) DEFAULT NULL,
  `late_tolerance` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shifts`
--

LOCK TABLES `shifts` WRITE;
/*!40000 ALTER TABLE `shifts` DISABLE KEYS */;
INSERT INTO `shifts` VALUES
(1,'Shift Pagi','08:00:00','16:00:00','Monday',15,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(2,'Shift Siang','13:00:00','21:00:00','Monday',15,'2026-06-22 08:13:31','2026-06-22 08:13:31'),
(3,'Shift Malam','21:00:00','05:00:00','Monday',15,'2026-06-22 08:13:31','2026-06-22 08:13:31');
/*!40000 ALTER TABLE `shifts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `avatar_url` varchar(255) DEFAULT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `theme` varchar(255) DEFAULT 'sunset',
  `theme_color` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES
(1,NULL,'Admin','admin@admin.com',NULL,'$2y$12$.y4S7HO7LMm5YLfP2xP2FueDAFWIt7FBEWaYD0RhihjcSVyCT.tn6',NULL,'2026-06-22 08:13:31','2026-06-22 08:36:05','sunset',NULL);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-06-22  1:37:58
