-- ============================================================
-- E-Ticketing System - MySQL Database
-- Converted from PostgreSQL to MySQL
-- Generated: 2026-07-06
-- ============================================================

-- Buat database
CREATE DATABASE IF NOT EXISTS `eticketing_db`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `eticketing_db`;

-- ============================================================
-- 1. TABEL: migrations
-- ============================================================
CREATE TABLE `migrations` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `migration` VARCHAR(255) NOT NULL,
    `batch` INT NOT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 2. TABEL: users
-- ============================================================
CREATE TABLE `users` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(255) NOT NULL,
    `email` VARCHAR(255) NOT NULL,
    `email_verified_at` TIMESTAMP NULL DEFAULT NULL,
    `password` VARCHAR(255) NOT NULL,
    `role` ENUM('admin', 'helpdesk', 'user') NOT NULL DEFAULT 'user',
    `is_active` TINYINT(1) NOT NULL DEFAULT 1,
    `remember_token` VARCHAR(100) NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `users_email_unique` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 3. TABEL: password_reset_tokens
-- ============================================================
CREATE TABLE `password_reset_tokens` (
    `email` VARCHAR(255) NOT NULL,
    `token` VARCHAR(255) NOT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 4. TABEL: sessions
-- ============================================================
CREATE TABLE `sessions` (
    `id` VARCHAR(255) NOT NULL,
    `user_id` BIGINT UNSIGNED NULL DEFAULT NULL,
    `ip_address` VARCHAR(45) NULL DEFAULT NULL,
    `user_agent` TEXT NULL DEFAULT NULL,
    `payload` LONGTEXT NOT NULL,
    `last_activity` INT NOT NULL,
    PRIMARY KEY (`id`),
    KEY `sessions_user_id_index` (`user_id`),
    KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 5. TABEL: cache
-- ============================================================
CREATE TABLE `cache` (
    `key` VARCHAR(255) NOT NULL,
    `value` MEDIUMTEXT NOT NULL,
    `expiration` INT NOT NULL,
    PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 6. TABEL: cache_locks
-- ============================================================
CREATE TABLE `cache_locks` (
    `key` VARCHAR(255) NOT NULL,
    `owner` VARCHAR(255) NOT NULL,
    `expiration` INT NOT NULL,
    PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 7. TABEL: jobs
-- ============================================================
CREATE TABLE `jobs` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `queue` VARCHAR(255) NOT NULL,
    `payload` LONGTEXT NOT NULL,
    `attempts` TINYINT UNSIGNED NOT NULL,
    `reserved_at` INT UNSIGNED NULL DEFAULT NULL,
    `available_at` INT UNSIGNED NOT NULL,
    `created_at` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id`),
    KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 8. TABEL: job_batches
-- ============================================================
CREATE TABLE `job_batches` (
    `id` VARCHAR(255) NOT NULL,
    `name` VARCHAR(255) NOT NULL,
    `total_jobs` INT NOT NULL,
    `pending_jobs` INT NOT NULL,
    `failed_jobs` INT NOT NULL,
    `failed_job_ids` LONGTEXT NOT NULL,
    `options` MEDIUMTEXT NULL DEFAULT NULL,
    `cancelled_at` INT NULL DEFAULT NULL,
    `created_at` INT NOT NULL,
    `finished_at` INT NULL DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 9. TABEL: failed_jobs
-- ============================================================
CREATE TABLE `failed_jobs` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uuid` VARCHAR(255) NOT NULL,
    `connection` TEXT NOT NULL,
    `queue` TEXT NOT NULL,
    `payload` LONGTEXT NOT NULL,
    `exception` LONGTEXT NOT NULL,
    `failed_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 10. TABEL: tickets
-- ============================================================
CREATE TABLE `tickets` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `title` VARCHAR(255) NOT NULL,
    `description` TEXT NOT NULL,
    `status` ENUM('open', 'assigned', 'in_progress', 'closed') NOT NULL DEFAULT 'open',
    `user_id` BIGINT UNSIGNED NOT NULL,
    `assigned_to` BIGINT UNSIGNED NULL DEFAULT NULL,
    `attachment` VARCHAR(255) NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `tickets_user_id_foreign` (`user_id`),
    KEY `tickets_assigned_to_foreign` (`assigned_to`),
    CONSTRAINT `tickets_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
    CONSTRAINT `tickets_assigned_to_foreign` FOREIGN KEY (`assigned_to`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 11. TABEL: comments
-- ============================================================
CREATE TABLE `comments` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `ticket_id` BIGINT UNSIGNED NOT NULL,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `message` TEXT NOT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `comments_ticket_id_foreign` (`ticket_id`),
    KEY `comments_user_id_foreign` (`user_id`),
    CONSTRAINT `comments_ticket_id_foreign` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE,
    CONSTRAINT `comments_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 12. TABEL: notifications
-- ============================================================
CREATE TABLE `notifications` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT UNSIGNED NOT NULL,
    `title` VARCHAR(255) NOT NULL,
    `message` TEXT NOT NULL,
    `is_read` TINYINT(1) NOT NULL DEFAULT 0,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `notifications_user_id_foreign` (`user_id`),
    CONSTRAINT `notifications_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 13. TABEL: ticket_histories
-- ============================================================
CREATE TABLE `ticket_histories` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `ticket_id` BIGINT UNSIGNED NOT NULL,
    `status` VARCHAR(255) NOT NULL,
    `note` TEXT NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `ticket_histories_ticket_id_foreign` (`ticket_id`),
    CONSTRAINT `ticket_histories_ticket_id_foreign` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 14. TABEL: personal_access_tokens (Sanctum)
-- ============================================================
CREATE TABLE `personal_access_tokens` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `tokenable_type` VARCHAR(255) NOT NULL,
    `tokenable_id` BIGINT UNSIGNED NOT NULL,
    `name` VARCHAR(255) NOT NULL,
    `token` VARCHAR(64) NOT NULL,
    `abilities` TEXT NULL DEFAULT NULL,
    `last_used_at` TIMESTAMP NULL DEFAULT NULL,
    `expires_at` TIMESTAMP NULL DEFAULT NULL,
    `created_at` TIMESTAMP NULL DEFAULT NULL,
    `updated_at` TIMESTAMP NULL DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
    KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`, `tokenable_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


-- ============================================================
-- INSERT DATA CONTOH (SEED)
-- ============================================================

-- Data migrations
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_07_03_100930_create_tickets_table', 1),
(5, '2026_07_03_100931_create_comments_table', 1),
(6, '2026_07_03_100931_create_notifications_table', 1),
(7, '2026_07_03_100931_create_ticket_histories_table', 1),
(8, '2026_07_03_101521_create_personal_access_tokens_table', 1),
(9, '2026_07_04_205134_add_is_active_to_users_table', 2);

-- Data users
INSERT INTO `users` (`id`, `name`, `email`, `email_verified_at`, `password`, `role`, `is_active`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'Sanjaya Test', 'sanjaya@test.com', NULL, '$2y$12$78QgRGyiZCxxSAxh6lNJMOb7v3LLJzMNwk558Lk.R1HYKRAEun1GG', 'admin', 1, NULL, '2026-07-03 10:20:07', '2026-07-04 08:52:53'),
(2, 'sanjaya', 'coba@gmail.com', NULL, '$2y$12$8QbAFAEiZds8d.RqIN1Cg.5heO485cFHuFY6OyLAyhNgxSPZwUBMC', 'user', 1, NULL, '2026-07-03 15:00:50', '2026-07-03 15:00:50'),
(3, 'sanjaya', 'decul558@gmail.com', NULL, '$2y$12$iV2jPS7W3aQRnW9pa7TM9OwUxGBThKbIt3h34QyboG.uUUljkJ/Xe', 'user', 0, NULL, '2026-07-04 08:10:09', '2026-07-04 20:56:54'),
(4, 'Budi Helpdesk', 'budi@helpdesk.com', NULL, '$2y$12$/ZiyPr.ssMhW0R7eBibnoed3b6FmMHGPXuoNwd/MbrKVmBmrt7y9C', 'helpdesk', 1, NULL, '2026-07-04 08:30:00', '2026-07-04 08:30:00');

-- Data tickets
INSERT INTO `tickets` (`id`, `title`, `description`, `status`, `user_id`, `assigned_to`, `attachment`, `created_at`, `updated_at`) VALUES
(1, 'Laptop tidak bisa connect WiFi', 'Laptop kantor tidak bisa connect ke WiFi sejak pagi ini', 'in_progress', 1, NULL, NULL, '2026-07-03 10:24:13', '2026-07-03 10:35:12'),
(3, 'eror', 'akaks', 'open', 1, NULL, 'tickets/uBKohGL8KX1bjnwhLc0rJZCIswVPVH0kyilcCTdp.png', '2026-07-04 16:13:23', '2026-07-04 16:13:23');

-- Data notifications
INSERT INTO `notifications` (`id`, `user_id`, `title`, `message`, `is_read`, `created_at`, `updated_at`) VALUES
(1, 1, 'Status Tiket Diperbarui', 'Tiket "Laptop tidak bisa connect WiFi" sekarang berstatus: in_progress', 0, '2026-07-03 10:35:12', '2026-07-03 10:35:12'),
(2, 4, 'Tiket Baru Ditugaskan', 'Anda ditugaskan menangani tiket: Printer tidak bisa print', 0, '2026-07-04 08:40:53', '2026-07-04 08:40:53'),
(3, 4, 'Tiket Baru Ditugaskan', 'Anda ditugaskan menangani tiket: Printer tidak bisa print', 0, '2026-07-04 08:41:14', '2026-07-04 08:41:14'),
(4, 4, 'Tiket Baru Ditugaskan', 'Anda ditugaskan menangani tiket: Printer tidak bisa print', 0, '2026-07-04 08:41:21', '2026-07-04 08:41:21'),
(5, 1, 'Status Tiket Diperbarui', 'Tiket "Printer tidak bisa print" sekarang berstatus: closed', 0, '2026-07-04 08:42:02', '2026-07-04 08:42:02');

-- Data ticket_histories
INSERT INTO `ticket_histories` (`id`, `ticket_id`, `status`, `note`, `created_at`, `updated_at`) VALUES
(1, 1, 'open', 'Tiket dibuat', '2026-07-03 10:24:13', '2026-07-03 10:24:13'),
(2, 1, 'in_progress', 'Sedang dicek teknisi', '2026-07-03 10:30:40', '2026-07-03 10:30:40'),
(3, 1, 'closed', 'Sudah selesai ditangani', '2026-07-03 10:33:55', '2026-07-03 10:33:55'),
(4, 1, 'in_progress', 'Testing notifikasi lagi', '2026-07-03 10:35:12', '2026-07-03 10:35:12'),
(10, 3, 'open', 'Tiket dibuat', '2026-07-04 16:13:23', '2026-07-04 16:13:23');
