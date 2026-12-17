-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Hôte : 127.0.0.1
-- Généré le : jeu. 17 déc. 2026 à 22:17
-- Version du serveur : 10.6.25-MariaDB
-- Version de PHP : 8.5.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de données : `joboffers`
--
CREATE DATABASE IF NOT EXISTS `joboffers` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `joboffers`;

-- --------------------------------------------------------

--
-- Structure de la table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `crawl_errors`
--

CREATE TABLE `crawl_errors` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `crawl_run_id` bigint(20) UNSIGNED NOT NULL,
  `source_id` bigint(20) UNSIGNED NOT NULL,
  `level` varchar(10) NOT NULL DEFAULT 'warning',
  `message` text NOT NULL,
  `context` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`context`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `crawl_runs`
--

CREATE TABLE `crawl_runs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `batch_id` varchar(36) DEFAULT NULL,
  `source_id` bigint(20) UNSIGNED NOT NULL,
  `trigger_type` varchar(20) NOT NULL DEFAULT 'manual',
  `status` varchar(20) NOT NULL DEFAULT 'running',
  `started_at` datetime NOT NULL,
  `finished_at` datetime DEFAULT NULL,
  `pages_crawled` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `offers_found` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `offers_added` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `offers_updated` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `offers_duplicates` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `offers_skipped_validated` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `errors_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `message` varchar(500) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `editorial_configs`
--

CREATE TABLE `editorial_configs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  `category` varchar(64) NOT NULL DEFAULT 'default',
  `language` varchar(12) NOT NULL DEFAULT 'fr',
  `audience` varchar(128) NOT NULL DEFAULT 'general audience',
  `tone` varchar(64) NOT NULL DEFAULT 'professional',
  `video_format` varchar(64) NOT NULL DEFAULT 'short_video',
  `duration_minutes` decimal(6,2) NOT NULL DEFAULT 1.50,
  `template_file` varchar(255) DEFAULT NULL,
  `template` longtext DEFAULT NULL,
  `validation_rules` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`validation_rules`)),
  `narration_language` varchar(12) NOT NULL DEFAULT 'fr-FR',
  `narration_voice` varchar(255) DEFAULT NULL,
  `studio_options` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`studio_options`)),
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) DEFAULT NULL,
  `connection` varchar(255) NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `generated_scripts`
--

CREATE TABLE `generated_scripts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED NOT NULL,
  `editorial_config_id` int(10) UNSIGNED DEFAULT NULL,
  `llm_provider_id` int(10) UNSIGNED DEFAULT NULL,
  `language` varchar(12) NOT NULL,
  `title` varchar(255) NOT NULL,
  `body` longtext NOT NULL,
  `output_format` varchar(64) NOT NULL DEFAULT 'short_video',
  `estimated_duration_minutes` decimal(6,2) DEFAULT NULL,
  `review_status` varchar(16) NOT NULL DEFAULT 'pending',
  `reviewed_by` varchar(128) DEFAULT NULL,
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `edited_manually` tinyint(1) NOT NULL DEFAULT 0,
  `generation_prompt` longtext DEFAULT NULL,
  `generation_metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`generation_metadata`)),
  `validation_report` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`validation_report`)),
  `validated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `job_batches`
--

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
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `job_offers`
--

CREATE TABLE `job_offers` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `source_id` bigint(20) UNSIGNED DEFAULT NULL,
  `title` varchar(300) NOT NULL,
  `salary_min` decimal(12,2) DEFAULT NULL,
  `salary_max` decimal(12,2) DEFAULT NULL,
  `salary_currency` varchar(10) DEFAULT NULL,
  `salary_periodicity` varchar(20) DEFAULT NULL,
  `company` varchar(200) DEFAULT NULL,
  `location` varchar(200) DEFAULT NULL,
  `contract_type` varchar(60) DEFAULT NULL,
  `experience` varchar(100) DEFAULT NULL,
  `education_level` varchar(100) DEFAULT NULL,
  `skills` text DEFAULT NULL,
  `description` longtext DEFAULT NULL,
  `published_at` date DEFAULT NULL,
  `application_deadline` date DEFAULT NULL,
  `original_url` varchar(600) DEFAULT NULL,
  `source_site_name` varchar(200) DEFAULT NULL,
  `collected_at` datetime DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `moderation_status` varchar(20) NOT NULL DEFAULT 'pending',
  `manually_edited_at` timestamp NULL DEFAULT NULL,
  `dedup_key` varchar(64) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Doublure de structure pour la vue `job_offers_published`
-- (Voir ci-dessous la vue réelle)
--
CREATE TABLE `job_offers_published` (
`id` bigint(20) unsigned
,`status` varchar(9)
,`category` varchar(9)
,`title` varchar(300)
,`company` varchar(200)
,`location` varchar(200)
,`contract_type` varchar(60)
,`experience` varchar(100)
,`education_level` varchar(100)
,`salary` varchar(75)
,`salary_min` decimal(12,2)
,`salary_max` decimal(12,2)
,`salary_currency` varchar(10)
,`salary_periodicity` varchar(20)
,`requirements` text
,`benefits` binary(0)
,`description` longtext
,`url` varchar(600)
,`published_at` date
,`application_deadline` date
,`source` varchar(200)
,`collected_at` datetime
,`updated_at` timestamp
);

-- --------------------------------------------------------

--
-- Structure de la table `l2_failed_jobs`
--

CREATE TABLE `l2_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) DEFAULT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_jobs`
--

CREATE TABLE `l2_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_job_batches`
--

CREATE TABLE `l2_job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_l6_recommendations`
--

CREATE TABLE `l2_l6_recommendations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `l6_recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `dedupe_key` varchar(64) NOT NULL,
  `strategy_key` varchar(64) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `scope` varchar(120) DEFAULT NULL,
  `l6_status` varchar(20) NOT NULL,
  `version` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `payload_hash` varchar(64) NOT NULL,
  `contract_version` varchar(64) NOT NULL,
  `generated_at` timestamp NULL DEFAULT NULL,
  `received_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `expires_at` timestamp NULL DEFAULT NULL,
  `decision` varchar(16) NOT NULL DEFAULT 'received',
  `decision_reason` text DEFAULT NULL,
  `decision_actor` varchar(64) DEFAULT NULL,
  `decided_at` timestamp NULL DEFAULT NULL,
  `confidence` decimal(5,2) DEFAULT NULL,
  `sample_size` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`payload`)),
  `evidence_summary` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`evidence_summary`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_l6_recommendation_events`
--

CREATE TABLE `l2_l6_recommendation_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `l6_recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `event` varchar(16) NOT NULL,
  `l2_content_id` varchar(190) DEFAULT NULL,
  `l2_content_type` varchar(32) DEFAULT NULL,
  `event_payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`event_payload`)),
  `event_key` varchar(64) NOT NULL,
  `feedback_status` varchar(16) NOT NULL DEFAULT 'pending',
  `feedback_response` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`feedback_response`)),
  `attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `sent_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_l6_recommendation_usages`
--

CREATE TABLE `l2_l6_recommendation_usages` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `l6_recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `pipeline_run_id` bigint(20) UNSIGNED DEFAULT NULL,
  `generated_script_id` bigint(20) UNSIGNED DEFAULT NULL,
  `language` varchar(10) NOT NULL,
  `injection_point` varchar(48) NOT NULL,
  `applied_directives` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`applied_directives`)),
  `result` varchar(16) NOT NULL DEFAULT 'applied',
  `l6_feedback_state` varchar(16) NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l3_failed_jobs`
--

CREATE TABLE `l3_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) DEFAULT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l3_jobs`
--

CREATE TABLE `l3_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l3_job_batches`
--

CREATE TABLE `l3_job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_analytics_snapshots`
--

CREATE TABLE `l4_analytics_snapshots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `captured_on` date NOT NULL,
  `views` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `impressions` bigint(20) UNSIGNED DEFAULT NULL,
  `ctr` decimal(6,2) DEFAULT NULL,
  `avg_view_duration_seconds` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `likes` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `comments` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `subs_gained` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_channels`
--

CREATE TABLE `l4_channels` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `code` enum('fr','ar') NOT NULL,
  `label` varchar(255) NOT NULL,
  `google_project` varchar(255) NOT NULL,
  `youtube_channel_id` varchar(255) DEFAULT NULL,
  `handle` varchar(255) DEFAULT NULL,
  `access_token` text DEFAULT NULL,
  `refresh_token` text DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `default_language` varchar(10) NOT NULL DEFAULT 'fr',
  `default_category_id` int(10) UNSIGNED NOT NULL DEFAULT 27,
  `default_privacy` enum('public','unlisted','private') NOT NULL DEFAULT 'public',
  `default_playlist_id` bigint(20) UNSIGNED DEFAULT NULL,
  `uploads_playlist_id` varchar(255) DEFAULT NULL,
  `timezone` varchar(64) NOT NULL DEFAULT 'Africa/Casablanca',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `last_token_refresh_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_daily_selections`
--

CREATE TABLE `l4_daily_selections` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `selection_date` date NOT NULL,
  `channel_code` enum('fr','ar') NOT NULL,
  `slot` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `offer_id` bigint(20) UNSIGNED NOT NULL,
  `offer_table` varchar(64) NOT NULL DEFAULT 'job_offers_published',
  `score` decimal(8,3) NOT NULL DEFAULT 0.000,
  `breakdown` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`breakdown`)),
  `status` enum('selected','consumed','expired','cancelled') NOT NULL DEFAULT 'selected',
  `reason` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_failed_jobs`
--

CREATE TABLE `l4_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) DEFAULT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_jobs`
--

CREATE TABLE `l4_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED DEFAULT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED DEFAULT NULL,
  `created_at` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_migrations`
--

CREATE TABLE `l4_migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_playlists`
--

CREATE TABLE `l4_playlists` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_id` bigint(20) UNSIGNED NOT NULL,
  `youtube_playlist_id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  `language` varchar(10) NOT NULL DEFAULT 'fr',
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_quota_usage`
--

CREATE TABLE `l4_quota_usage` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `google_project` varchar(255) NOT NULL,
  `usage_date` date NOT NULL,
  `units_used` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `uploads_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_social_accounts`
--

CREATE TABLE `l4_social_accounts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `platform` varchar(20) NOT NULL,
  `locale` varchar(2) NOT NULL,
  `label` varchar(120) DEFAULT NULL,
  `external_user_id` varchar(190) DEFAULT NULL,
  `access_token` text DEFAULT NULL,
  `refresh_token` text DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `refresh_expires_at` timestamp NULL DEFAULT NULL,
  `last_token_refresh_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_social_posts`
--

CREATE TABLE `l4_social_posts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `platform` varchar(20) NOT NULL,
  `locale` varchar(2) NOT NULL,
  `status` varchar(12) NOT NULL DEFAULT 'pending',
  `external_id` varchar(190) DEFAULT NULL,
  `permalink_url` varchar(500) DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `last_error` text DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_state`
--

CREATE TABLE `l4_state` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(255) NOT NULL,
  `value` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_uploads`
--

CREATE TABLE `l4_uploads` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_id` bigint(20) UNSIGNED NOT NULL,
  `narration_job_id` bigint(20) UNSIGNED NOT NULL,
  `source_ref` varchar(255) DEFAULT NULL,
  `language` varchar(10) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` longtext DEFAULT NULL,
  `tags` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`tags`)),
  `video_path_l3` varchar(255) NOT NULL,
  `thumbnail_path_l3` varchar(255) DEFAULT NULL,
  `transcript_path_l3` varchar(255) DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `privacy` enum('public','unlisted','private') NOT NULL DEFAULT 'public',
  `publish_at` timestamp NULL DEFAULT NULL,
  `category_id` int(10) UNSIGNED NOT NULL DEFAULT 27,
  `status` enum('pending','uploading','processing','scheduled','published','failed','skipped') NOT NULL DEFAULT 'pending',
  `youtube_video_id` varchar(255) DEFAULT NULL,
  `youtube_url` varchar(255) DEFAULT NULL,
  `thumbnail_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `caption_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `playlist_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `comment_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `attempts` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `last_error` text DEFAULT NULL,
  `uploaded_at` timestamp NULL DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_upload_events`
--

CREATE TABLE `l4_upload_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED DEFAULT NULL,
  `action` enum('upload','thumbnail','caption','playlist','comment','publish','token_refresh','crosslink','social','slot_reconcile') NOT NULL DEFAULT 'upload',
  `attempt` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `http_status` int(10) UNSIGNED DEFAULT NULL,
  `error_code` varchar(100) DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  `duration_ms` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_upload_slots`
--

CREATE TABLE `l4_upload_slots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_id` bigint(20) UNSIGNED NOT NULL,
  `weekday` tinyint(3) UNSIGNED NOT NULL COMMENT '0 = dimanche',
  `time_of_day` time NOT NULL,
  `timezone` varchar(64) NOT NULL DEFAULT 'Africa/Casablanca',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_api_events`
--

CREATE TABLE `l5_api_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `scope` varchar(64) NOT NULL,
  `event` varchar(64) NOT NULL,
  `http_status` int(10) UNSIGNED DEFAULT NULL,
  `context` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_campaigns`
--

CREATE TABLE `l5_campaigns` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `editorial_context` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`editorial_context`)),
  `offer_resolved_at` timestamp NULL DEFAULT NULL,
  `activated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_failed_jobs`
--

CREATE TABLE `l5_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) DEFAULT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_jobs`
--

CREATE TABLE `l5_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_job_batches`
--

CREATE TABLE `l5_job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_landing_views`
--

CREATE TABLE `l5_landing_views` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `locale` varchar(8) NOT NULL,
  `source` varchar(40) DEFAULT NULL,
  `viewed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `ip_hash` varchar(24) DEFAULT NULL,
  `dedup_key` varchar(64) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_migrations`
--

CREATE TABLE `l5_migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_password_reset_tokens`
--

CREATE TABLE `l5_password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_platform_metrics`
--

CREATE TABLE `l5_platform_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `post_id` bigint(20) UNSIGNED NOT NULL,
  `platform` varchar(20) NOT NULL,
  `captured_on` date NOT NULL,
  `impressions` bigint(20) UNSIGNED DEFAULT NULL,
  `reactions` bigint(20) UNSIGNED DEFAULT NULL,
  `comments` bigint(20) UNSIGNED DEFAULT NULL,
  `shares` bigint(20) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_post_events`
--

CREATE TABLE `l5_post_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `post_id` bigint(20) UNSIGNED DEFAULT NULL,
  `account_id` bigint(20) UNSIGNED DEFAULT NULL,
  `event` varchar(32) NOT NULL,
  `attempt` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `http_status` int(10) UNSIGNED DEFAULT NULL,
  `error_code` varchar(64) DEFAULT NULL,
  `request_excerpt` text DEFAULT NULL,
  `response_excerpt` text DEFAULT NULL,
  `duration_ms` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_publication_slots`
--

CREATE TABLE `l5_publication_slots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `locale` varchar(8) DEFAULT NULL,
  `platform` varchar(20) DEFAULT NULL,
  `weekday` tinyint(3) UNSIGNED NOT NULL,
  `time_of_day` time NOT NULL,
  `max_posts` smallint(5) UNSIGNED NOT NULL DEFAULT 1,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_settings`
--

CREATE TABLE `l5_settings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(190) NOT NULL,
  `value` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`value`)),
  `type` varchar(32) NOT NULL DEFAULT 'string',
  `description` varchar(500) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_social_accounts`
--

CREATE TABLE `l5_social_accounts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `platform` varchar(20) NOT NULL,
  `label` varchar(120) DEFAULT NULL,
  `external_id` varchar(190) DEFAULT NULL,
  `locale` varchar(8) DEFAULT NULL,
  `author_urn` varchar(255) DEFAULT NULL,
  `access_token` text DEFAULT NULL,
  `refresh_token` text DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `refresh_expires_at` timestamp NULL DEFAULT NULL,
  `scopes_granted` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`scopes_granted`)),
  `capabilities` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`capabilities`)),
  `status` varchar(20) NOT NULL DEFAULT 'connected',
  `last_error` text DEFAULT NULL,
  `last_checked_at` timestamp NULL DEFAULT NULL,
  `last_publish_at` timestamp NULL DEFAULT NULL,
  `publish_count_today` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `publish_count_date` varchar(10) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_social_posts`
--

CREATE TABLE `l5_social_posts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `campaign_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED NOT NULL,
  `platform` varchar(20) NOT NULL,
  `locale` varchar(8) DEFAULT NULL,
  `variant_tag` varchar(32) NOT NULL DEFAULT 'direct',
  `content_text` text NOT NULL,
  `link_type` varchar(20) NOT NULL DEFAULT 'direct',
  `link_url` varchar(500) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'draft',
  `scheduled_at` timestamp NULL DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `external_id` varchar(190) DEFAULT NULL,
  `permalink_url` varchar(500) DEFAULT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `last_error` text DEFAULT NULL,
  `idempotency_key` varchar(128) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_state`
--

CREATE TABLE `l5_state` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(190) NOT NULL,
  `value` text DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_tracking_clicks`
--

CREATE TABLE `l5_tracking_clicks` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tracking_link_id` bigint(20) UNSIGNED NOT NULL,
  `campaign_id` bigint(20) UNSIGNED NOT NULL,
  `post_id` bigint(20) UNSIGNED DEFAULT NULL,
  `platform` varchar(20) DEFAULT NULL,
  `clicked_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `ip_hash` varchar(24) DEFAULT NULL,
  `ua_hash` varchar(24) DEFAULT NULL,
  `referer_host` varchar(190) DEFAULT NULL,
  `dedup_key` varchar(64) NOT NULL,
  `is_unique` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_tracking_daily_aggregates`
--

CREATE TABLE `l5_tracking_daily_aggregates` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `metric_date` date NOT NULL,
  `campaign_id` bigint(20) UNSIGNED NOT NULL,
  `post_id` bigint(20) UNSIGNED DEFAULT NULL,
  `platform` varchar(32) NOT NULL,
  `metric_type` varchar(64) NOT NULL,
  `source` varchar(32) NOT NULL DEFAULT 'l5_tracking',
  `raw_count` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `unique_count` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `computed_at` timestamp NULL DEFAULT NULL,
  `provenance` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`provenance`)),
  `export_status` varchar(24) NOT NULL DEFAULT 'pending',
  `exported_at` timestamp NULL DEFAULT NULL,
  `export_attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `last_export_error` text DEFAULT NULL,
  `l6_dedupe_key` varchar(191) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_tracking_links`
--

CREATE TABLE `l5_tracking_links` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `token` varchar(32) NOT NULL,
  `post_id` bigint(20) UNSIGNED DEFAULT NULL,
  `campaign_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED DEFAULT NULL,
  `platform` varchar(20) NOT NULL,
  `kind` varchar(20) NOT NULL DEFAULT 'post',
  `destination_url` varchar(500) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_users`
--

CREATE TABLE `l5_users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_videos`
--

CREATE TABLE `l5_videos` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `narration_job_id` bigint(20) UNSIGNED DEFAULT NULL,
  `channel_code` varchar(8) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `youtube_video_id` varchar(64) DEFAULT NULL,
  `youtube_url` varchar(500) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `resolution_status` varchar(20) NOT NULL DEFAULT 'pending',
  `resolution_attempts` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `first_seen_at` timestamp NULL DEFAULT NULL,
  `last_checked_at` timestamp NULL DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_action_audits`
--

CREATE TABLE `l6_action_audits` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `strategy_key` varchar(64) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `target_system` varchar(8) NOT NULL DEFAULT 'L2',
  `action` varchar(24) NOT NULL,
  `status_before` varchar(20) NOT NULL,
  `status_after` varchar(20) NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`payload`)),
  `payload_hash` varchar(64) NOT NULL,
  `contract_version` varchar(40) NOT NULL DEFAULT 'ytautomation.l6.strategies/v1',
  `actor` varchar(64) NOT NULL DEFAULT 'operator',
  `result` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_analytics_snapshots`
--

CREATE TABLE `l6_analytics_snapshots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `captured_on` date NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `engaged_views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `average_view_duration_seconds` int(10) UNSIGNED DEFAULT NULL,
  `average_view_percentage` decimal(6,2) DEFAULT NULL,
  `likes` bigint(20) UNSIGNED DEFAULT NULL,
  `comments` bigint(20) UNSIGNED DEFAULT NULL,
  `shares` bigint(20) UNSIGNED DEFAULT NULL,
  `subscribers_gained` int(10) UNSIGNED DEFAULT NULL,
  `subscribers_lost` int(10) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_api_events`
--

CREATE TABLE `l6_api_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `scope` varchar(64) NOT NULL,
  `event` varchar(64) NOT NULL,
  `http_status` int(10) UNSIGNED DEFAULT NULL,
  `context` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_channel_connections`
--

CREATE TABLE `l6_channel_connections` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `google_project_id` varchar(190) DEFAULT NULL,
  `client_id` text DEFAULT NULL,
  `client_secret` text DEFAULT NULL,
  `youtube_channel_id` varchar(190) DEFAULT NULL,
  `access_token` text DEFAULT NULL,
  `refresh_token` text DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `scopes_granted` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`scopes_granted`)),
  `status` varchar(20) NOT NULL DEFAULT 'pending',
  `last_error` text DEFAULT NULL,
  `authorized_at` timestamp NULL DEFAULT NULL,
  `last_sync_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_device_metrics`
--

CREATE TABLE `l6_device_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED DEFAULT NULL,
  `channel_code` varchar(8) NOT NULL,
  `captured_on` date NOT NULL,
  `device_type` varchar(32) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `engaged_views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_experiments`
--

CREATE TABLE `l6_experiments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(190) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `hypothesis` text NOT NULL,
  `baseline_desc` varchar(255) DEFAULT NULL,
  `variant_desc` varchar(255) DEFAULT NULL,
  `starts_on` date DEFAULT NULL,
  `ends_on` date DEFAULT NULL,
  `min_sample` int(10) UNSIGNED NOT NULL DEFAULT 8,
  `primary_metric` varchar(64) DEFAULT NULL,
  `results` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`results`)),
  `conclusion` varchar(20) NOT NULL DEFAULT 'running',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_failed_jobs`
--

CREATE TABLE `l6_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) DEFAULT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_geography_metrics`
--

CREATE TABLE `l6_geography_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `window_start` date NOT NULL,
  `window_end` date NOT NULL,
  `country` varchar(16) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `average_view_duration_seconds` int(10) UNSIGNED DEFAULT NULL,
  `average_view_percentage` decimal(6,2) DEFAULT NULL,
  `subscribers_gained` bigint(20) DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_ingestion_receipts`
--

CREATE TABLE `l6_ingestion_receipts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `source_system` varchar(32) NOT NULL,
  `contract` varchar(96) NOT NULL,
  `event_id` varchar(191) NOT NULL,
  `dedupe_key` varchar(191) NOT NULL,
  `status` varchar(24) NOT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `received_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_jobs`
--

CREATE TABLE `l6_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_job_batches`
--

CREATE TABLE `l6_job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_learning_observations`
--

CREATE TABLE `l6_learning_observations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `kind` varchar(40) NOT NULL,
  `channel_code` varchar(8) DEFAULT NULL,
  `language` varchar(10) DEFAULT NULL,
  `topic` varchar(64) NOT NULL,
  `description` text NOT NULL,
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`data`)),
  `sample_size` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `confidence` decimal(5,2) NOT NULL DEFAULT 0.00,
  `status` varchar(20) NOT NULL DEFAULT 'new',
  `observed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_migrations`
--

CREATE TABLE `l6_migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_password_reset_tokens`
--

CREATE TABLE `l6_password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_playback_location_metrics`
--

CREATE TABLE `l6_playback_location_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `captured_on` date NOT NULL,
  `playback_location_type` varchar(64) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_quota_usage`
--

CREATE TABLE `l6_quota_usage` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `api` varchar(32) NOT NULL,
  `usage_date` date NOT NULL,
  `units_used` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_reach_metrics`
--

CREATE TABLE `l6_reach_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `youtube_video_id` varchar(64) NOT NULL,
  `captured_on` date NOT NULL,
  `thumbnail_impressions` bigint(20) UNSIGNED DEFAULT NULL,
  `thumbnail_impressions_ctr` decimal(6,3) DEFAULT NULL,
  `source_report_id` varchar(64) DEFAULT NULL,
  `replaces_report_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_recommendations`
--

CREATE TABLE `l6_recommendations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `strategy_key` varchar(64) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `scope` varchar(120) DEFAULT NULL,
  `problem` text NOT NULL,
  `observation` text NOT NULL,
  `evidence` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`evidence`)),
  `hypothesis` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`hypothesis`)),
  `action` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`action`)),
  `sample_size` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `confidence` decimal(5,2) NOT NULL DEFAULT 0.00,
  `status` varchar(20) NOT NULL DEFAULT 'draft',
  `version` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `evaluation` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`evaluation`)),
  `approved_at` timestamp NULL DEFAULT NULL,
  `applied_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `revoked_at` timestamp NULL DEFAULT NULL,
  `revocation_reason` varchar(190) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_recommendation_evaluations`
--

CREATE TABLE `l6_recommendation_evaluations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `baseline` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`baseline`)),
  `variant` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`variant`)),
  `period_start` date DEFAULT NULL,
  `period_end` date DEFAULT NULL,
  `result` varchar(20) NOT NULL DEFAULT 'pending',
  `metrics` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metrics`)),
  `measured_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_reporting_jobs`
--

CREATE TABLE `l6_reporting_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `report_type_id` varchar(64) NOT NULL,
  `external_job_id` varchar(64) NOT NULL,
  `name` varchar(190) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `last_checked_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_reporting_reports`
--

CREATE TABLE `l6_reporting_reports` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `reporting_job_id` bigint(20) UNSIGNED NOT NULL,
  `external_report_id` varchar(64) NOT NULL,
  `start_time` timestamp NULL DEFAULT NULL,
  `end_time` timestamp NULL DEFAULT NULL,
  `api_create_time` timestamp NULL DEFAULT NULL,
  `downloaded_at` timestamp NULL DEFAULT NULL,
  `file_path` varchar(500) DEFAULT NULL,
  `rows_imported` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `is_backfill` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_retention_points`
--

CREATE TABLE `l6_retention_points` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `captured_on` date NOT NULL,
  `elapsed_ratio_bucket` tinyint(3) UNSIGNED NOT NULL,
  `audience_watch_ratio` decimal(8,5) DEFAULT NULL,
  `relative_retention_performance` decimal(8,5) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_social_attribution_events`
--

CREATE TABLE `l6_social_attribution_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `dedupe_key` varchar(191) NOT NULL,
  `source_system` varchar(32) NOT NULL,
  `contract_version` varchar(64) NOT NULL,
  `event_type` varchar(64) NOT NULL,
  `platform` varchar(32) DEFAULT NULL,
  `campaign_id` varchar(64) DEFAULT NULL,
  `content_id` varchar(64) DEFAULT NULL,
  `metric_date` date DEFAULT NULL,
  `metric_type` varchar(64) NOT NULL,
  `metric_value` decimal(20,4) NOT NULL DEFAULT 0.0000,
  `collected_at` timestamp NULL DEFAULT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`payload`)),
  `provenance` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`provenance`)),
  `ingested_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_state`
--

CREATE TABLE `l6_state` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(190) NOT NULL,
  `value` text DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_strategy_feedback`
--

CREATE TABLE `l6_strategy_feedback` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `strategy_key` varchar(64) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `contract_version` varchar(64) NOT NULL,
  `payload_hash` varchar(64) NOT NULL,
  `event` varchar(16) NOT NULL,
  `l2_content_id` varchar(190) DEFAULT NULL,
  `l2_content_type` varchar(32) DEFAULT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`payload`)),
  `event_payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`event_payload`)),
  `l2_occurred_at` timestamp NULL DEFAULT NULL,
  `received_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `source` varchar(64) DEFAULT NULL,
  `actor` varchar(64) DEFAULT NULL,
  `event_key` varchar(64) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_system_runs`
--

CREATE TABLE `l6_system_runs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_uuid` varchar(36) NOT NULL,
  `component` varchar(64) NOT NULL,
  `channel_code` varchar(8) DEFAULT NULL,
  `trigger` varchar(32) NOT NULL DEFAULT 'scheduler',
  `status` varchar(24) NOT NULL DEFAULT 'queued',
  `attempt` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `scheduled_for` timestamp NULL DEFAULT NULL,
  `started_at` timestamp NULL DEFAULT NULL,
  `finished_at` timestamp NULL DEFAULT NULL,
  `next_due_at` timestamp NULL DEFAULT NULL,
  `duration_ms` int(10) UNSIGNED DEFAULT NULL,
  `error_code` varchar(64) DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_thumbnail_analyses`
--

CREATE TABLE `l6_thumbnail_analyses` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `width` int(10) UNSIGNED DEFAULT NULL,
  `height` int(10) UNSIGNED DEFAULT NULL,
  `aspect_ratio` decimal(8,4) DEFAULT NULL,
  `metrics` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metrics`)),
  `downscale_scores` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`downscale_scores`)),
  `ocr_text` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`ocr_text`)),
  `score` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`score`)),
  `analyzer_version` varchar(16) NOT NULL DEFAULT '1.0',
  `analyzed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_traffic_source_metrics`
--

CREATE TABLE `l6_traffic_source_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `captured_on` date NOT NULL,
  `traffic_source_type` varchar(64) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_users`
--

CREATE TABLE `l6_users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_videos`
--

CREATE TABLE `l6_videos` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `narration_job_id` bigint(20) UNSIGNED DEFAULT NULL,
  `pipeline_run_id` bigint(20) UNSIGNED DEFAULT NULL,
  `offer_id` bigint(20) UNSIGNED DEFAULT NULL,
  `channel_code` varchar(8) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `youtube_video_id` varchar(64) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `duration_seconds` int(10) UNSIGNED DEFAULT NULL,
  `features` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`features`)),
  `first_seen_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_video_analyses`
--

CREATE TABLE `l6_video_analyses` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `technical` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`technical`)),
  `editorial` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`editorial`)),
  `score` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`score`)),
  `analyzer_version` varchar(16) NOT NULL DEFAULT '1.0',
  `analyzed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_video_scores`
--

CREATE TABLE `l6_video_scores` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `score_key` varchar(64) NOT NULL,
  `value` decimal(8,2) NOT NULL,
  `factors` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`factors`)),
  `weights` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`weights`)),
  `version` varchar(16) NOT NULL DEFAULT '1.0',
  `basis` varchar(255) NOT NULL DEFAULT 'calculated',
  `calculated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `llm_providers`
--

CREATE TABLE `llm_providers` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `driver` varchar(32) NOT NULL,
  `base_url` varchar(255) DEFAULT NULL,
  `api_key` text DEFAULT NULL,
  `model` varchar(255) DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `params` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`params`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `migrations_l2`
--

CREATE TABLE `migrations_l2` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `migrations_l3`
--

CREATE TABLE `migrations_l3` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `narration_assets`
--

CREATE TABLE `narration_assets` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED NOT NULL,
  `submission_id` bigint(20) UNSIGNED DEFAULT NULL,
  `kind` varchar(32) NOT NULL DEFAULT 'audio',
  `disk` varchar(32) NOT NULL,
  `path` varchar(255) NOT NULL,
  `original_url` text DEFAULT NULL,
  `mime_type` varchar(128) DEFAULT NULL,
  `size_bytes` bigint(20) UNSIGNED DEFAULT NULL,
  `metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metadata`)),
  `registered_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `narration_jobs`
--

CREATE TABLE `narration_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `source_ref` varchar(191) DEFAULT NULL,
  `title` varchar(300) DEFAULT NULL,
  `text` longtext NOT NULL,
  `language` varchar(20) NOT NULL DEFAULT 'fr-FR',
  `voice` varchar(191) DEFAULT NULL,
  `avatar` varchar(191) DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `status` varchar(20) NOT NULL DEFAULT 'queued',
  `error` text DEFAULT NULL,
  `audio_path` varchar(500) DEFAULT NULL,
  `audio_mime` varchar(100) DEFAULT NULL,
  `bytes` bigint(20) UNSIGNED DEFAULT NULL,
  `video_status` varchar(16) NOT NULL DEFAULT 'none',
  `video_path` varchar(255) DEFAULT NULL,
  `video_mime` varchar(64) DEFAULT NULL,
  `video_bytes` bigint(20) UNSIGNED DEFAULT NULL,
  `video_error` text DEFAULT NULL,
  `video_rendered_at` timestamp NULL DEFAULT NULL,
  `youtube_title` varchar(200) DEFAULT NULL,
  `youtube_description` text DEFAULT NULL,
  `youtube_tags` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`youtube_tags`)),
  `transcript_path` varchar(500) DEFAULT NULL,
  `transcript_txt_path` varchar(500) DEFAULT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `youtube_generated_at` timestamp NULL DEFAULT NULL,
  `endpoint` varchar(30) DEFAULT NULL,
  `attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `queued_at` timestamp NULL DEFAULT NULL,
  `started_at` timestamp NULL DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `failed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `narration_submissions`
--

CREATE TABLE `narration_submissions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED NOT NULL,
  `script_id` bigint(20) UNSIGNED DEFAULT NULL,
  `external_id` varchar(128) DEFAULT NULL,
  `language` varchar(12) DEFAULT NULL,
  `voice` varchar(64) DEFAULT NULL,
  `submitted_at` timestamp NULL DEFAULT NULL,
  `phase` varchar(24) NOT NULL DEFAULT 'pending',
  `status_payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`status_payload`)),
  `error_message` text DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `failed_at` timestamp NULL DEFAULT NULL,
  `connection_errors` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `poll_started_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `narration_validations`
--

CREATE TABLE `narration_validations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `narration_table` varchar(191) DEFAULT NULL,
  `narration_key` varchar(191) DEFAULT NULL,
  `title_snapshot` varchar(500) DEFAULT NULL,
  `text_snapshot` longtext DEFAULT NULL,
  `avatar_id` varchar(64) DEFAULT NULL,
  `voice` varchar(191) DEFAULT NULL,
  `tts_endpoint` varchar(32) DEFAULT NULL,
  `audio_path` varchar(512) DEFAULT NULL,
  `status` varchar(32) NOT NULL DEFAULT 'generated',
  `validated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `pipeline_events`
--

CREATE TABLE `pipeline_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED DEFAULT NULL,
  `step` varchar(48) NOT NULL,
  `status` varchar(24) NOT NULL,
  `level` varchar(16) NOT NULL DEFAULT 'info',
  `message` text NOT NULL,
  `context` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`context`)),
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `pipeline_runs`
--

CREATE TABLE `pipeline_runs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `source_id` varchar(128) NOT NULL,
  `source_table` varchar(128) NOT NULL,
  `variant` varchar(16) NOT NULL DEFAULT 'fr',
  `intake_mode` varchar(24) DEFAULT NULL,
  `source_fingerprint` varchar(64) NOT NULL,
  `source_snapshot` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`source_snapshot`)),
  `category` varchar(64) DEFAULT NULL,
  `editorial_config_id` int(10) UNSIGNED DEFAULT NULL,
  `llm_provider_id` int(10) UNSIGNED DEFAULT NULL,
  `status` varchar(32) NOT NULL,
  `current_step` varchar(48) DEFAULT NULL,
  `step_attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `auto_retry_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `active_token` varchar(64) DEFAULT NULL,
  `active_step` varchar(48) DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  `error_context` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`error_context`)),
  `started_at` timestamp NULL DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `step_updated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `processing_settings`
--

CREATE TABLE `processing_settings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `auto_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `frequency_minutes` int(10) UNSIGNED NOT NULL DEFAULT 5,
  `batch_size` int(10) UNSIGNED NOT NULL DEFAULT 20,
  `review_required` tinyint(1) NOT NULL DEFAULT 0,
  `script_max_attempts` int(10) UNSIGNED NOT NULL DEFAULT 3,
  `narration_submit_max_attempts` int(10) UNSIGNED NOT NULL DEFAULT 3,
  `poll_interval_seconds` int(10) UNSIGNED NOT NULL DEFAULT 15,
  `max_poll_minutes` int(10) UNSIGNED NOT NULL DEFAULT 60,
  `stall_minutes` int(10) UNSIGNED NOT NULL DEFAULT 30,
  `last_scan_at` timestamp NULL DEFAULT NULL,
  `last_scan_result` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`last_scan_result`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `sources`
--

CREATE TABLE `sources` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(200) NOT NULL,
  `start_url` varchar(500) NOT NULL,
  `site_type` varchar(50) NOT NULL DEFAULT 'job_board',
  `selectors` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`selectors`)),
  `pagination` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`pagination`)),
  `frequency_minutes` int(10) UNSIGNED NOT NULL DEFAULT 1440,
  `delay_seconds` int(10) UNSIGNED NOT NULL DEFAULT 2,
  `max_pages_per_run` int(10) UNSIGNED NOT NULL DEFAULT 5,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `last_run_at` timestamp NULL DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`);

--
-- Index pour la table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`);

--
-- Index pour la table `crawl_errors`
--
ALTER TABLE `crawl_errors`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `crawl_runs`
--
ALTER TABLE `crawl_runs`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `editorial_configs`
--
ALTER TABLE `editorial_configs`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `generated_scripts`
--
ALTER TABLE `generated_scripts`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `job_offers`
--
ALTER TABLE `job_offers`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l2_failed_jobs`
--
ALTER TABLE `l2_failed_jobs`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l2_jobs`
--
ALTER TABLE `l2_jobs`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l2_job_batches`
--
ALTER TABLE `l2_job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l2_l6_recommendations`
--
ALTER TABLE `l2_l6_recommendations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l2_l6_rec_dedupe_unique` (`dedupe_key`),
  ADD KEY `l2_l6_recommendations_l6_recommendation_id_index` (`l6_recommendation_id`),
  ADD KEY `l2_l6_recommendations_expires_at_index` (`expires_at`);

--
-- Index pour la table `l2_l6_recommendation_events`
--
ALTER TABLE `l2_l6_recommendation_events`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l2_l6_event_key_unique` (`event_key`),
  ADD KEY `l2_l6_recommendation_events_recommendation_id_index` (`recommendation_id`),
  ADD KEY `l2_l6_recommendation_events_l6_recommendation_id_index` (`l6_recommendation_id`);

--
-- Index pour la table `l2_l6_recommendation_usages`
--
ALTER TABLE `l2_l6_recommendation_usages`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l2_l6_usage_idem` (`recommendation_id`,`generated_script_id`,`injection_point`),
  ADD KEY `l2_l6_recommendation_usages_recommendation_id_index` (`recommendation_id`),
  ADD KEY `l2_l6_recommendation_usages_l6_recommendation_id_index` (`l6_recommendation_id`);

--
-- Index pour la table `l3_failed_jobs`
--
ALTER TABLE `l3_failed_jobs`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l3_jobs`
--
ALTER TABLE `l3_jobs`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l3_job_batches`
--
ALTER TABLE `l3_job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l4_analytics_snapshots`
--
ALTER TABLE `l4_analytics_snapshots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_analytics_snapshots_upload_id_captured_on_unique` (`upload_id`,`captured_on`);

--
-- Index pour la table `l4_channels`
--
ALTER TABLE `l4_channels`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_channels_code_unique` (`code`),
  ADD KEY `l4_channels_google_project_index` (`google_project`);

--
-- Index pour la table `l4_daily_selections`
--
ALTER TABLE `l4_daily_selections`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_daily_selections_day_channel_slot_unique` (`selection_date`,`channel_code`,`slot`),
  ADD KEY `l4_daily_selections_offer_id_selection_date_index` (`offer_id`,`selection_date`),
  ADD KEY `l4_daily_selections_status_index` (`status`),
  ADD KEY `l4_daily_selections_day_slot_index` (`selection_date`,`slot`);

--
-- Index pour la table `l4_failed_jobs`
--
ALTER TABLE `l4_failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_failed_jobs_uuid_unique` (`uuid`);

--
-- Index pour la table `l4_jobs`
--
ALTER TABLE `l4_jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l4_jobs_queue_reserved_at_index` (`queue`,`reserved_at`),
  ADD KEY `l4_jobs_queue_index` (`queue`);

--
-- Index pour la table `l4_migrations`
--
ALTER TABLE `l4_migrations`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l4_playlists`
--
ALTER TABLE `l4_playlists`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_playlists_channel_id_youtube_playlist_id_unique` (`channel_id`,`youtube_playlist_id`);

--
-- Index pour la table `l4_quota_usage`
--
ALTER TABLE `l4_quota_usage`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_quota_usage_google_project_usage_date_unique` (`google_project`,`usage_date`);

--
-- Index pour la table `l4_social_accounts`
--
ALTER TABLE `l4_social_accounts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_social_accounts_platform_locale_unique` (`platform`,`locale`);

--
-- Index pour la table `l4_social_posts`
--
ALTER TABLE `l4_social_posts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_social_posts_upload_id_platform_unique` (`upload_id`,`platform`),
  ADD KEY `l4_social_posts_status_index` (`status`);

--
-- Index pour la table `l4_state`
--
ALTER TABLE `l4_state`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_state_key_unique` (`key`);

--
-- Index pour la table `l4_uploads`
--
ALTER TABLE `l4_uploads`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_uploads_channel_id_narration_job_id_unique` (`channel_id`,`narration_job_id`),
  ADD KEY `l4_uploads_status_publish_at_index` (`status`,`publish_at`),
  ADD KEY `l4_uploads_channel_id_status_index` (`channel_id`,`status`),
  ADD KEY `l4_uploads_narration_job_id_index` (`narration_job_id`);

--
-- Index pour la table `l4_upload_events`
--
ALTER TABLE `l4_upload_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l4_upload_events_upload_id_foreign` (`upload_id`);

--
-- Index pour la table `l4_upload_slots`
--
ALTER TABLE `l4_upload_slots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_upload_slots_channel_id_weekday_time_of_day_unique` (`channel_id`,`weekday`,`time_of_day`);

--
-- Index pour la table `l5_api_events`
--
ALTER TABLE `l5_api_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l5_api_events_scope_index` (`scope`);

--
-- Index pour la table `l5_campaigns`
--
ALTER TABLE `l5_campaigns`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_campaigns_upload_id_unique` (`upload_id`),
  ADD KEY `l5_campaigns_video_id_index` (`video_id`),
  ADD KEY `l5_campaigns_channel_code_index` (`channel_code`),
  ADD KEY `l5_campaigns_status_index` (`status`);

--
-- Index pour la table `l5_failed_jobs`
--
ALTER TABLE `l5_failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_failed_jobs_uuid_unique` (`uuid`);

--
-- Index pour la table `l5_jobs`
--
ALTER TABLE `l5_jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l5_jobs_queue_index` (`queue`);

--
-- Index pour la table `l5_job_batches`
--
ALTER TABLE `l5_job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l5_landing_views`
--
ALTER TABLE `l5_landing_views`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_landing_views_dedup_key_unique` (`dedup_key`),
  ADD KEY `l5_landing_views_locale_index` (`locale`),
  ADD KEY `l5_landing_views_source_index` (`source`);

--
-- Index pour la table `l5_migrations`
--
ALTER TABLE `l5_migrations`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l5_password_reset_tokens`
--
ALTER TABLE `l5_password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Index pour la table `l5_platform_metrics`
--
ALTER TABLE `l5_platform_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_platform_metrics_post_id_captured_on_unique` (`post_id`,`captured_on`),
  ADD KEY `l5_platform_metrics_post_id_index` (`post_id`),
  ADD KEY `l5_platform_metrics_platform_index` (`platform`),
  ADD KEY `l5_platform_metrics_captured_on_index` (`captured_on`);

--
-- Index pour la table `l5_post_events`
--
ALTER TABLE `l5_post_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l5_post_events_post_id_event_index` (`post_id`,`event`),
  ADD KEY `l5_post_events_post_id_index` (`post_id`),
  ADD KEY `l5_post_events_account_id_index` (`account_id`);

--
-- Index pour la table `l5_publication_slots`
--
ALTER TABLE `l5_publication_slots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_publication_slots_locale_platform_weekday_time_of_day_unique` (`locale`,`platform`,`weekday`,`time_of_day`),
  ADD KEY `l5_publication_slots_weekday_is_active_index` (`weekday`,`is_active`);

--
-- Index pour la table `l5_settings`
--
ALTER TABLE `l5_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_settings_key_unique` (`key`);

--
-- Index pour la table `l5_social_accounts`
--
ALTER TABLE `l5_social_accounts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_social_accounts_platform_external_id_unique` (`platform`,`external_id`),
  ADD KEY `l5_social_accounts_platform_index` (`platform`),
  ADD KEY `l5_social_accounts_external_id_index` (`external_id`),
  ADD KEY `l5_social_accounts_locale_index` (`locale`),
  ADD KEY `l5_social_accounts_status_index` (`status`);

--
-- Index pour la table `l5_social_posts`
--
ALTER TABLE `l5_social_posts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_post_campaign_account_variant_unique` (`campaign_id`,`account_id`,`variant_tag`),
  ADD UNIQUE KEY `l5_social_posts_idempotency_key_unique` (`idempotency_key`),
  ADD KEY `l5_social_posts_status_scheduled_at_index` (`status`,`scheduled_at`),
  ADD KEY `l5_social_posts_campaign_id_index` (`campaign_id`),
  ADD KEY `l5_social_posts_account_id_index` (`account_id`),
  ADD KEY `l5_social_posts_platform_index` (`platform`),
  ADD KEY `l5_social_posts_status_index` (`status`),
  ADD KEY `l5_social_posts_scheduled_at_index` (`scheduled_at`),
  ADD KEY `l5_social_posts_external_id_index` (`external_id`);

--
-- Index pour la table `l5_state`
--
ALTER TABLE `l5_state`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_state_key_unique` (`key`);

--
-- Index pour la table `l5_tracking_clicks`
--
ALTER TABLE `l5_tracking_clicks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_tracking_clicks_dedup_key_unique` (`dedup_key`),
  ADD KEY `l5_tracking_clicks_tracking_link_id_index` (`tracking_link_id`),
  ADD KEY `l5_tracking_clicks_campaign_id_index` (`campaign_id`),
  ADD KEY `l5_tracking_clicks_post_id_index` (`post_id`),
  ADD KEY `l5_tracking_clicks_platform_index` (`platform`),
  ADD KEY `l5_tracking_clicks_clicked_at_index` (`clicked_at`);

--
-- Index pour la table `l5_tracking_daily_aggregates`
--
ALTER TABLE `l5_tracking_daily_aggregates`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_tracking_daily_agg_unique` (`metric_date`,`campaign_id`,`post_id`,`platform`,`metric_type`,`source`),
  ADD KEY `l5_tracking_daily_aggregates_metric_date_index` (`metric_date`),
  ADD KEY `l5_tracking_daily_aggregates_campaign_id_index` (`campaign_id`),
  ADD KEY `l5_tracking_daily_aggregates_post_id_index` (`post_id`),
  ADD KEY `l5_tracking_daily_aggregates_platform_index` (`platform`),
  ADD KEY `l5_tracking_daily_aggregates_metric_type_index` (`metric_type`),
  ADD KEY `l5_tracking_daily_aggregates_source_index` (`source`),
  ADD KEY `l5_tracking_daily_aggregates_export_status_index` (`export_status`),
  ADD KEY `l5_tracking_daily_aggregates_l6_dedupe_key_index` (`l6_dedupe_key`);

--
-- Index pour la table `l5_tracking_links`
--
ALTER TABLE `l5_tracking_links`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_tracking_links_token_unique` (`token`),
  ADD KEY `l5_tracking_links_post_id_index` (`post_id`),
  ADD KEY `l5_tracking_links_campaign_id_index` (`campaign_id`),
  ADD KEY `l5_tracking_links_account_id_index` (`account_id`),
  ADD KEY `l5_tracking_links_platform_index` (`platform`);

--
-- Index pour la table `l5_users`
--
ALTER TABLE `l5_users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_users_email_unique` (`email`);

--
-- Index pour la table `l5_videos`
--
ALTER TABLE `l5_videos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_videos_upload_id_unique` (`upload_id`),
  ADD KEY `l5_videos_resolution_status_last_checked_at_index` (`resolution_status`,`last_checked_at`),
  ADD KEY `l5_videos_narration_job_id_index` (`narration_job_id`),
  ADD KEY `l5_videos_channel_code_index` (`channel_code`),
  ADD KEY `l5_videos_youtube_video_id_index` (`youtube_video_id`),
  ADD KEY `l5_videos_resolution_status_index` (`resolution_status`);

--
-- Index pour la table `l6_action_audits`
--
ALTER TABLE `l6_action_audits`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_action_audit_idem` (`recommendation_id`,`contract_version`,`payload_hash`,`action`),
  ADD KEY `l6_action_audits_recommendation_id_index` (`recommendation_id`);

--
-- Index pour la table `l6_analytics_snapshots`
--
ALTER TABLE `l6_analytics_snapshots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_analytics_snapshots_video_id_captured_on_unique` (`video_id`,`captured_on`),
  ADD KEY `l6_analytics_snapshots_video_id_index` (`video_id`),
  ADD KEY `l6_analytics_snapshots_captured_on_index` (`captured_on`);

--
-- Index pour la table `l6_api_events`
--
ALTER TABLE `l6_api_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_api_events_scope_index` (`scope`);

--
-- Index pour la table `l6_channel_connections`
--
ALTER TABLE `l6_channel_connections`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_channel_connections_channel_code_unique` (`channel_code`),
  ADD KEY `l6_channel_connections_youtube_channel_id_index` (`youtube_channel_id`),
  ADD KEY `l6_channel_connections_status_index` (`status`);

--
-- Index pour la table `l6_device_metrics`
--
ALTER TABLE `l6_device_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_device_unique` (`video_id`,`channel_code`,`captured_on`,`device_type`),
  ADD KEY `l6_device_metrics_video_id_index` (`video_id`),
  ADD KEY `l6_device_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_device_metrics_captured_on_index` (`captured_on`),
  ADD KEY `l6_device_metrics_device_type_index` (`device_type`);

--
-- Index pour la table `l6_experiments`
--
ALTER TABLE `l6_experiments`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l6_failed_jobs`
--
ALTER TABLE `l6_failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_failed_jobs_uuid_unique` (`uuid`);

--
-- Index pour la table `l6_geography_metrics`
--
ALTER TABLE `l6_geography_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_geo_unique` (`channel_code`,`window_start`,`window_end`,`country`),
  ADD KEY `l6_geography_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_geography_metrics_window_start_index` (`window_start`),
  ADD KEY `l6_geography_metrics_window_end_index` (`window_end`),
  ADD KEY `l6_geography_metrics_country_index` (`country`);

--
-- Index pour la table `l6_ingestion_receipts`
--
ALTER TABLE `l6_ingestion_receipts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_ingestion_receipts_dedupe_key_unique` (`dedupe_key`),
  ADD KEY `l6_ingestion_receipts_source_system_index` (`source_system`),
  ADD KEY `l6_ingestion_receipts_contract_index` (`contract`),
  ADD KEY `l6_ingestion_receipts_event_id_index` (`event_id`),
  ADD KEY `l6_ingestion_receipts_status_index` (`status`);

--
-- Index pour la table `l6_jobs`
--
ALTER TABLE `l6_jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_jobs_queue_index` (`queue`);

--
-- Index pour la table `l6_job_batches`
--
ALTER TABLE `l6_job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l6_learning_observations`
--
ALTER TABLE `l6_learning_observations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_learning_observations_kind_index` (`kind`),
  ADD KEY `l6_learning_observations_channel_code_index` (`channel_code`),
  ADD KEY `l6_learning_observations_language_index` (`language`),
  ADD KEY `l6_learning_observations_topic_index` (`topic`);

--
-- Index pour la table `l6_migrations`
--
ALTER TABLE `l6_migrations`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l6_password_reset_tokens`
--
ALTER TABLE `l6_password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Index pour la table `l6_playback_location_metrics`
--
ALTER TABLE `l6_playback_location_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_playback_unique` (`channel_code`,`captured_on`,`playback_location_type`),
  ADD KEY `l6_playback_location_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_playback_location_metrics_captured_on_index` (`captured_on`),
  ADD KEY `l6_playback_location_metrics_playback_location_type_index` (`playback_location_type`);

--
-- Index pour la table `l6_quota_usage`
--
ALTER TABLE `l6_quota_usage`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_quota_unique` (`channel_code`,`api`,`usage_date`),
  ADD KEY `l6_quota_usage_channel_code_index` (`channel_code`),
  ADD KEY `l6_quota_usage_api_index` (`api`),
  ADD KEY `l6_quota_usage_usage_date_index` (`usage_date`);

--
-- Index pour la table `l6_reach_metrics`
--
ALTER TABLE `l6_reach_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_reach_unique` (`channel_code`,`youtube_video_id`,`captured_on`),
  ADD KEY `l6_reach_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_reach_metrics_youtube_video_id_index` (`youtube_video_id`),
  ADD KEY `l6_reach_metrics_captured_on_index` (`captured_on`);

--
-- Index pour la table `l6_recommendations`
--
ALTER TABLE `l6_recommendations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_recommendations_strategy_key_index` (`strategy_key`),
  ADD KEY `l6_recommendations_language_index` (`language`),
  ADD KEY `l6_recommendations_status_index` (`status`),
  ADD KEY `l6_recommendations_expires_at_index` (`expires_at`),
  ADD KEY `l6_recommendations_revoked_at_index` (`revoked_at`);

--
-- Index pour la table `l6_recommendation_evaluations`
--
ALTER TABLE `l6_recommendation_evaluations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_recommendation_evaluations_recommendation_id_index` (`recommendation_id`);

--
-- Index pour la table `l6_reporting_jobs`
--
ALTER TABLE `l6_reporting_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_reporting_jobs_external_job_id_unique` (`external_job_id`),
  ADD KEY `l6_reporting_jobs_channel_code_index` (`channel_code`),
  ADD KEY `l6_reporting_jobs_report_type_id_index` (`report_type_id`);

--
-- Index pour la table `l6_reporting_reports`
--
ALTER TABLE `l6_reporting_reports`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_reporting_reports_external_report_id_unique` (`external_report_id`),
  ADD KEY `l6_reporting_reports_reporting_job_id_index` (`reporting_job_id`);

--
-- Index pour la table `l6_retention_points`
--
ALTER TABLE `l6_retention_points`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_retention_unique` (`video_id`,`captured_on`,`elapsed_ratio_bucket`),
  ADD KEY `l6_retention_points_video_id_index` (`video_id`),
  ADD KEY `l6_retention_points_captured_on_index` (`captured_on`);

--
-- Index pour la table `l6_social_attribution_events`
--
ALTER TABLE `l6_social_attribution_events`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_social_attribution_events_dedupe_key_unique` (`dedupe_key`),
  ADD KEY `l6_social_attribution_events_source_system_index` (`source_system`),
  ADD KEY `l6_social_attribution_events_contract_version_index` (`contract_version`),
  ADD KEY `l6_social_attribution_events_event_type_index` (`event_type`),
  ADD KEY `l6_social_attribution_events_platform_index` (`platform`),
  ADD KEY `l6_social_attribution_events_campaign_id_index` (`campaign_id`),
  ADD KEY `l6_social_attribution_events_content_id_index` (`content_id`),
  ADD KEY `l6_social_attribution_events_metric_date_index` (`metric_date`),
  ADD KEY `l6_social_attribution_events_metric_type_index` (`metric_type`);

--
-- Index pour la table `l6_state`
--
ALTER TABLE `l6_state`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_state_key_unique` (`key`);

--
-- Index pour la table `l6_strategy_feedback`
--
ALTER TABLE `l6_strategy_feedback`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_strategy_feedback_event_key_unique` (`event_key`),
  ADD KEY `l6_feedback_lookup` (`recommendation_id`,`contract_version`,`payload_hash`),
  ADD KEY `l6_strategy_feedback_recommendation_id_index` (`recommendation_id`);

--
-- Index pour la table `l6_system_runs`
--
ALTER TABLE `l6_system_runs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_system_runs_run_uuid_unique` (`run_uuid`),
  ADD KEY `l6_system_runs_component_channel_code_status_index` (`component`,`channel_code`,`status`),
  ADD KEY `l6_system_runs_component_index` (`component`),
  ADD KEY `l6_system_runs_channel_code_index` (`channel_code`),
  ADD KEY `l6_system_runs_status_index` (`status`),
  ADD KEY `l6_system_runs_scheduled_for_index` (`scheduled_for`);

--
-- Index pour la table `l6_thumbnail_analyses`
--
ALTER TABLE `l6_thumbnail_analyses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_thumbnail_analyses_video_id_index` (`video_id`);

--
-- Index pour la table `l6_traffic_source_metrics`
--
ALTER TABLE `l6_traffic_source_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_traffic_unique` (`channel_code`,`captured_on`,`traffic_source_type`),
  ADD KEY `l6_traffic_source_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_traffic_source_metrics_captured_on_index` (`captured_on`),
  ADD KEY `l6_traffic_source_metrics_traffic_source_type_index` (`traffic_source_type`);

--
-- Index pour la table `l6_users`
--
ALTER TABLE `l6_users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_users_email_unique` (`email`);

--
-- Index pour la table `l6_videos`
--
ALTER TABLE `l6_videos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_videos_upload_id_unique` (`upload_id`),
  ADD KEY `l6_videos_narration_job_id_index` (`narration_job_id`),
  ADD KEY `l6_videos_pipeline_run_id_index` (`pipeline_run_id`),
  ADD KEY `l6_videos_offer_id_index` (`offer_id`),
  ADD KEY `l6_videos_channel_code_index` (`channel_code`),
  ADD KEY `l6_videos_youtube_video_id_index` (`youtube_video_id`),
  ADD KEY `l6_videos_published_at_index` (`published_at`);

--
-- Index pour la table `l6_video_analyses`
--
ALTER TABLE `l6_video_analyses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_video_analyses_video_id_index` (`video_id`);

--
-- Index pour la table `l6_video_scores`
--
ALTER TABLE `l6_video_scores`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_score_unique` (`video_id`,`score_key`,`version`),
  ADD KEY `l6_video_scores_video_id_index` (`video_id`),
  ADD KEY `l6_video_scores_score_key_index` (`score_key`);

--
-- Index pour la table `llm_providers`
--
ALTER TABLE `llm_providers`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `migrations_l2`
--
ALTER TABLE `migrations_l2`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `migrations_l3`
--
ALTER TABLE `migrations_l3`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `narration_assets`
--
ALTER TABLE `narration_assets`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `narration_jobs`
--
ALTER TABLE `narration_jobs`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `narration_submissions`
--
ALTER TABLE `narration_submissions`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `narration_validations`
--
ALTER TABLE `narration_validations`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `pipeline_events`
--
ALTER TABLE `pipeline_events`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `pipeline_runs`
--
ALTER TABLE `pipeline_runs`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `processing_settings`
--
ALTER TABLE `processing_settings`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Index pour la table `sources`
--
ALTER TABLE `sources`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `crawl_errors`
--
ALTER TABLE `crawl_errors`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `crawl_runs`
--
ALTER TABLE `crawl_runs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `editorial_configs`
--
ALTER TABLE `editorial_configs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `generated_scripts`
--
ALTER TABLE `generated_scripts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `job_offers`
--
ALTER TABLE `job_offers`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_failed_jobs`
--
ALTER TABLE `l2_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_jobs`
--
ALTER TABLE `l2_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_l6_recommendations`
--
ALTER TABLE `l2_l6_recommendations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_l6_recommendation_events`
--
ALTER TABLE `l2_l6_recommendation_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_l6_recommendation_usages`
--
ALTER TABLE `l2_l6_recommendation_usages`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l3_failed_jobs`
--
ALTER TABLE `l3_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l3_jobs`
--
ALTER TABLE `l3_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_analytics_snapshots`
--
ALTER TABLE `l4_analytics_snapshots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_channels`
--
ALTER TABLE `l4_channels`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_daily_selections`
--
ALTER TABLE `l4_daily_selections`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_failed_jobs`
--
ALTER TABLE `l4_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_jobs`
--
ALTER TABLE `l4_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_migrations`
--
ALTER TABLE `l4_migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_playlists`
--
ALTER TABLE `l4_playlists`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_quota_usage`
--
ALTER TABLE `l4_quota_usage`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_social_accounts`
--
ALTER TABLE `l4_social_accounts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_social_posts`
--
ALTER TABLE `l4_social_posts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_state`
--
ALTER TABLE `l4_state`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_uploads`
--
ALTER TABLE `l4_uploads`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_upload_events`
--
ALTER TABLE `l4_upload_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_upload_slots`
--
ALTER TABLE `l4_upload_slots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_api_events`
--
ALTER TABLE `l5_api_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_campaigns`
--
ALTER TABLE `l5_campaigns`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_failed_jobs`
--
ALTER TABLE `l5_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_jobs`
--
ALTER TABLE `l5_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_landing_views`
--
ALTER TABLE `l5_landing_views`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_migrations`
--
ALTER TABLE `l5_migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_platform_metrics`
--
ALTER TABLE `l5_platform_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_post_events`
--
ALTER TABLE `l5_post_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_publication_slots`
--
ALTER TABLE `l5_publication_slots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_settings`
--
ALTER TABLE `l5_settings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_social_accounts`
--
ALTER TABLE `l5_social_accounts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_social_posts`
--
ALTER TABLE `l5_social_posts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_state`
--
ALTER TABLE `l5_state`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_tracking_clicks`
--
ALTER TABLE `l5_tracking_clicks`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_tracking_daily_aggregates`
--
ALTER TABLE `l5_tracking_daily_aggregates`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_tracking_links`
--
ALTER TABLE `l5_tracking_links`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_users`
--
ALTER TABLE `l5_users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_videos`
--
ALTER TABLE `l5_videos`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_action_audits`
--
ALTER TABLE `l6_action_audits`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_analytics_snapshots`
--
ALTER TABLE `l6_analytics_snapshots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_api_events`
--
ALTER TABLE `l6_api_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_channel_connections`
--
ALTER TABLE `l6_channel_connections`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_device_metrics`
--
ALTER TABLE `l6_device_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_experiments`
--
ALTER TABLE `l6_experiments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_failed_jobs`
--
ALTER TABLE `l6_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_geography_metrics`
--
ALTER TABLE `l6_geography_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_ingestion_receipts`
--
ALTER TABLE `l6_ingestion_receipts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_jobs`
--
ALTER TABLE `l6_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_learning_observations`
--
ALTER TABLE `l6_learning_observations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_migrations`
--
ALTER TABLE `l6_migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_playback_location_metrics`
--
ALTER TABLE `l6_playback_location_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_quota_usage`
--
ALTER TABLE `l6_quota_usage`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_reach_metrics`
--
ALTER TABLE `l6_reach_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_recommendations`
--
ALTER TABLE `l6_recommendations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_recommendation_evaluations`
--
ALTER TABLE `l6_recommendation_evaluations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_reporting_jobs`
--
ALTER TABLE `l6_reporting_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_reporting_reports`
--
ALTER TABLE `l6_reporting_reports`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_retention_points`
--
ALTER TABLE `l6_retention_points`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_social_attribution_events`
--
ALTER TABLE `l6_social_attribution_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_state`
--
ALTER TABLE `l6_state`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_strategy_feedback`
--
ALTER TABLE `l6_strategy_feedback`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_system_runs`
--
ALTER TABLE `l6_system_runs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_thumbnail_analyses`
--
ALTER TABLE `l6_thumbnail_analyses`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_traffic_source_metrics`
--
ALTER TABLE `l6_traffic_source_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_users`
--
ALTER TABLE `l6_users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_videos`
--
ALTER TABLE `l6_videos`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_video_analyses`
--
ALTER TABLE `l6_video_analyses`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_video_scores`
--
ALTER TABLE `l6_video_scores`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `llm_providers`
--
ALTER TABLE `llm_providers`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `migrations_l2`
--
ALTER TABLE `migrations_l2`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `migrations_l3`
--
ALTER TABLE `migrations_l3`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `narration_assets`
--
ALTER TABLE `narration_assets`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `narration_jobs`
--
ALTER TABLE `narration_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `narration_submissions`
--
ALTER TABLE `narration_submissions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `narration_validations`
--
ALTER TABLE `narration_validations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `pipeline_events`
--
ALTER TABLE `pipeline_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `pipeline_runs`
--
ALTER TABLE `pipeline_runs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `processing_settings`
--
ALTER TABLE `processing_settings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `sources`
--
ALTER TABLE `sources`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

-- --------------------------------------------------------

--
-- Structure de la vue `job_offers_published`
--
DROP TABLE IF EXISTS `job_offers_published`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `job_offers_published`  AS SELECT `j`.`id` AS `id`, 'validated' AS `status`, 'job_offer' AS `category`, `j`.`title` AS `title`, `j`.`company` AS `company`, `j`.`location` AS `location`, `j`.`contract_type` AS `contract_type`, `j`.`experience` AS `experience`, `j`.`education_level` AS `education_level`, CASE WHEN `j`.`salary_min` is null AND `j`.`salary_max` is null THEN NULL ELSE trim(concat_ws(' ',case when `j`.`salary_min` is not null and `j`.`salary_max` is not null and `j`.`salary_min` <> `j`.`salary_max` then concat(cast(`j`.`salary_min` as unsigned),' - ',cast(`j`.`salary_max` as unsigned)) when `j`.`salary_min` is not null then concat('à partir de ',cast(`j`.`salary_min` as unsigned)) else concat('jusqu\'à ',cast(`j`.`salary_max` as unsigned)) end,`j`.`salary_currency`,case `j`.`salary_periodicity` when 'mensuel' then 'par mois' when 'annuel' then 'par an' else `j`.`salary_periodicity` end)) END AS `salary`, `j`.`salary_min` AS `salary_min`, `j`.`salary_max` AS `salary_max`, `j`.`salary_currency` AS `salary_currency`, `j`.`salary_periodicity` AS `salary_periodicity`, `j`.`skills` AS `requirements`, NULL AS `benefits`, `j`.`description` AS `description`, `j`.`original_url` AS `url`, `j`.`published_at` AS `published_at`, `j`.`application_deadline` AS `application_deadline`, `j`.`source_site_name` AS `source`, `j`.`collected_at` AS `collected_at`, `j`.`updated_at` AS `updated_at` FROM `job_offers` AS `j` WHERE `j`.`moderation_status` = 'validated' AND `j`.`is_active` = 1 ;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `l4_analytics_snapshots`
--
ALTER TABLE `l4_analytics_snapshots`
  ADD CONSTRAINT `l4_analytics_snapshots_upload_id_foreign` FOREIGN KEY (`upload_id`) REFERENCES `l4_uploads` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_playlists`
--
ALTER TABLE `l4_playlists`
  ADD CONSTRAINT `l4_playlists_channel_id_foreign` FOREIGN KEY (`channel_id`) REFERENCES `l4_channels` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_social_posts`
--
ALTER TABLE `l4_social_posts`
  ADD CONSTRAINT `l4_social_posts_upload_id_foreign` FOREIGN KEY (`upload_id`) REFERENCES `l4_uploads` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_uploads`
--
ALTER TABLE `l4_uploads`
  ADD CONSTRAINT `l4_uploads_channel_id_foreign` FOREIGN KEY (`channel_id`) REFERENCES `l4_channels` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_upload_events`
--
ALTER TABLE `l4_upload_events`
  ADD CONSTRAINT `l4_upload_events_upload_id_foreign` FOREIGN KEY (`upload_id`) REFERENCES `l4_uploads` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_upload_slots`
--
ALTER TABLE `l4_upload_slots`
  ADD CONSTRAINT `l4_upload_slots_channel_id_foreign` FOREIGN KEY (`channel_id`) REFERENCES `l4_channels` (`id`) ON DELETE CASCADE;
--
-- Base de données : `joboffers_import_1911`
--
CREATE DATABASE IF NOT EXISTS `joboffers_import_1911` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `joboffers_import_1911`;

-- --------------------------------------------------------

--
-- Structure de la table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` bigint(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `crawl_errors`
--

CREATE TABLE `crawl_errors` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `crawl_run_id` bigint(20) UNSIGNED NOT NULL,
  `source_id` bigint(20) UNSIGNED NOT NULL,
  `level` varchar(10) NOT NULL DEFAULT 'warning',
  `message` text NOT NULL,
  `context` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`context`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `crawl_runs`
--

CREATE TABLE `crawl_runs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `batch_id` varchar(36) DEFAULT NULL,
  `source_id` bigint(20) UNSIGNED NOT NULL,
  `trigger_type` varchar(20) NOT NULL DEFAULT 'manual',
  `status` varchar(20) NOT NULL DEFAULT 'running',
  `started_at` datetime NOT NULL,
  `finished_at` datetime DEFAULT NULL,
  `pages_crawled` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `offers_found` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `offers_added` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `offers_updated` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `offers_duplicates` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `offers_skipped_validated` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `errors_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `message` varchar(500) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `editorial_configs`
--

CREATE TABLE `editorial_configs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  `category` varchar(64) NOT NULL DEFAULT 'default',
  `language` varchar(12) NOT NULL DEFAULT 'fr',
  `audience` varchar(128) NOT NULL DEFAULT 'general audience',
  `tone` varchar(64) NOT NULL DEFAULT 'professional',
  `video_format` varchar(64) NOT NULL DEFAULT 'short_video',
  `duration_minutes` decimal(6,2) NOT NULL DEFAULT 1.50,
  `template_file` varchar(255) DEFAULT NULL,
  `template` longtext DEFAULT NULL,
  `validation_rules` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`validation_rules`)),
  `narration_language` varchar(12) NOT NULL DEFAULT 'fr-FR',
  `narration_voice` varchar(255) DEFAULT NULL,
  `studio_options` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`studio_options`)),
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` varchar(255) NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `generated_scripts`
--

CREATE TABLE `generated_scripts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED NOT NULL,
  `editorial_config_id` int(10) UNSIGNED DEFAULT NULL,
  `llm_provider_id` int(10) UNSIGNED DEFAULT NULL,
  `language` varchar(12) NOT NULL,
  `title` varchar(255) NOT NULL,
  `body` longtext NOT NULL,
  `output_format` varchar(64) NOT NULL DEFAULT 'short_video',
  `estimated_duration_minutes` decimal(6,2) DEFAULT NULL,
  `review_status` varchar(16) NOT NULL DEFAULT 'pending',
  `reviewed_by` varchar(128) DEFAULT NULL,
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `edited_manually` tinyint(1) NOT NULL DEFAULT 0,
  `generation_prompt` longtext DEFAULT NULL,
  `generation_metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`generation_metadata`)),
  `validation_report` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`validation_report`)),
  `validated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `job_batches`
--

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
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `job_offers`
--

CREATE TABLE `job_offers` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `source_id` bigint(20) UNSIGNED DEFAULT NULL,
  `title` varchar(300) NOT NULL,
  `salary_min` decimal(12,2) DEFAULT NULL,
  `salary_max` decimal(12,2) DEFAULT NULL,
  `salary_currency` varchar(10) DEFAULT NULL,
  `salary_periodicity` varchar(20) DEFAULT NULL,
  `company` varchar(200) DEFAULT NULL,
  `location` varchar(200) DEFAULT NULL,
  `contract_type` varchar(60) DEFAULT NULL,
  `experience` varchar(100) DEFAULT NULL,
  `education_level` varchar(100) DEFAULT NULL,
  `skills` text DEFAULT NULL,
  `description` longtext DEFAULT NULL,
  `published_at` date DEFAULT NULL,
  `application_deadline` date DEFAULT NULL,
  `original_url` varchar(600) DEFAULT NULL,
  `source_site_name` varchar(200) DEFAULT NULL,
  `collected_at` datetime DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `moderation_status` varchar(20) NOT NULL DEFAULT 'pending',
  `dedup_key` varchar(64) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Doublure de structure pour la vue `job_offers_published`
-- (Voir ci-dessous la vue réelle)
--
CREATE TABLE `job_offers_published` (
`id` bigint(20) unsigned
,`status` varchar(9)
,`category` varchar(9)
,`title` varchar(300)
,`company` varchar(200)
,`location` varchar(200)
,`contract_type` varchar(60)
,`experience` varchar(100)
,`education_level` varchar(100)
,`salary` varchar(75)
,`salary_min` decimal(12,2)
,`salary_max` decimal(12,2)
,`salary_currency` varchar(10)
,`salary_periodicity` varchar(20)
,`requirements` text
,`benefits` binary(0)
,`description` longtext
,`url` varchar(600)
,`published_at` date
,`application_deadline` date
,`source` varchar(200)
,`collected_at` datetime
,`updated_at` timestamp
);

-- --------------------------------------------------------

--
-- Structure de la table `l2_failed_jobs`
--

CREATE TABLE `l2_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_jobs`
--

CREATE TABLE `l2_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_job_batches`
--

CREATE TABLE `l2_job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l3_failed_jobs`
--

CREATE TABLE `l3_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l3_jobs`
--

CREATE TABLE `l3_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l3_job_batches`
--

CREATE TABLE `l3_job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_analytics_snapshots`
--

CREATE TABLE `l4_analytics_snapshots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `captured_on` date NOT NULL,
  `views` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `impressions` bigint(20) UNSIGNED DEFAULT NULL,
  `ctr` decimal(6,2) DEFAULT NULL,
  `avg_view_duration_seconds` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `likes` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `comments` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `subs_gained` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_channels`
--

CREATE TABLE `l4_channels` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `code` enum('fr','ar') NOT NULL,
  `label` varchar(255) NOT NULL,
  `google_project` varchar(255) NOT NULL,
  `youtube_channel_id` varchar(255) DEFAULT NULL,
  `handle` varchar(255) DEFAULT NULL,
  `access_token` text DEFAULT NULL,
  `refresh_token` text DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `default_language` varchar(10) NOT NULL DEFAULT 'fr',
  `default_category_id` int(10) UNSIGNED NOT NULL DEFAULT 27,
  `default_privacy` enum('public','unlisted','private') NOT NULL DEFAULT 'public',
  `default_playlist_id` bigint(20) UNSIGNED DEFAULT NULL,
  `uploads_playlist_id` varchar(255) DEFAULT NULL,
  `timezone` varchar(64) NOT NULL DEFAULT 'Africa/Casablanca',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `last_token_refresh_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_daily_selections`
--

CREATE TABLE `l4_daily_selections` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `selection_date` date NOT NULL,
  `channel_code` enum('fr','ar') NOT NULL,
  `offer_id` bigint(20) UNSIGNED NOT NULL,
  `offer_table` varchar(64) NOT NULL DEFAULT 'job_offers_published',
  `score` decimal(8,3) NOT NULL DEFAULT 0.000,
  `breakdown` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`breakdown`)),
  `status` enum('selected','consumed','expired','cancelled') NOT NULL DEFAULT 'selected',
  `reason` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_failed_jobs`
--

CREATE TABLE `l4_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_jobs`
--

CREATE TABLE `l4_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED DEFAULT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED DEFAULT NULL,
  `created_at` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_migrations`
--

CREATE TABLE `l4_migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_playlists`
--

CREATE TABLE `l4_playlists` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_id` bigint(20) UNSIGNED NOT NULL,
  `youtube_playlist_id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  `language` varchar(10) NOT NULL DEFAULT 'fr',
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_quota_usage`
--

CREATE TABLE `l4_quota_usage` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `google_project` varchar(255) NOT NULL,
  `usage_date` date NOT NULL,
  `units_used` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `uploads_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_state`
--

CREATE TABLE `l4_state` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(255) NOT NULL,
  `value` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_uploads`
--

CREATE TABLE `l4_uploads` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_id` bigint(20) UNSIGNED NOT NULL,
  `narration_job_id` bigint(20) UNSIGNED NOT NULL,
  `source_ref` varchar(255) DEFAULT NULL,
  `language` varchar(10) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` longtext DEFAULT NULL,
  `tags` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`tags`)),
  `video_path_l3` varchar(255) NOT NULL,
  `thumbnail_path_l3` varchar(255) DEFAULT NULL,
  `transcript_path_l3` varchar(255) DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `privacy` enum('public','unlisted','private') NOT NULL DEFAULT 'public',
  `publish_at` timestamp NULL DEFAULT NULL,
  `category_id` int(10) UNSIGNED NOT NULL DEFAULT 27,
  `status` enum('pending','uploading','processing','scheduled','published','failed','skipped') NOT NULL DEFAULT 'pending',
  `youtube_video_id` varchar(255) DEFAULT NULL,
  `youtube_url` varchar(255) DEFAULT NULL,
  `thumbnail_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `caption_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `playlist_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `comment_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `attempts` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `last_error` text DEFAULT NULL,
  `uploaded_at` timestamp NULL DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_upload_events`
--

CREATE TABLE `l4_upload_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED DEFAULT NULL,
  `action` enum('upload','thumbnail','caption','playlist','comment','publish','token_refresh') NOT NULL,
  `attempt` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `http_status` int(10) UNSIGNED DEFAULT NULL,
  `error_code` varchar(100) DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  `duration_ms` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_upload_slots`
--

CREATE TABLE `l4_upload_slots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_id` bigint(20) UNSIGNED NOT NULL,
  `weekday` tinyint(3) UNSIGNED NOT NULL COMMENT '0 = dimanche',
  `time_of_day` time NOT NULL,
  `timezone` varchar(64) NOT NULL DEFAULT 'Africa/Casablanca',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `llm_providers`
--

CREATE TABLE `llm_providers` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `driver` varchar(32) NOT NULL,
  `base_url` varchar(255) DEFAULT NULL,
  `api_key` text DEFAULT NULL,
  `model` varchar(255) DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `params` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`params`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `migrations_l2`
--

CREATE TABLE `migrations_l2` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `migrations_l3`
--

CREATE TABLE `migrations_l3` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `narration_assets`
--

CREATE TABLE `narration_assets` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED NOT NULL,
  `submission_id` bigint(20) UNSIGNED DEFAULT NULL,
  `kind` varchar(32) NOT NULL DEFAULT 'audio',
  `disk` varchar(32) NOT NULL,
  `path` varchar(255) NOT NULL,
  `original_url` text DEFAULT NULL,
  `mime_type` varchar(128) DEFAULT NULL,
  `size_bytes` bigint(20) UNSIGNED DEFAULT NULL,
  `metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metadata`)),
  `registered_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `narration_jobs`
--

CREATE TABLE `narration_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `source_ref` varchar(191) DEFAULT NULL,
  `title` varchar(300) DEFAULT NULL,
  `text` longtext NOT NULL,
  `language` varchar(20) NOT NULL DEFAULT 'fr-FR',
  `voice` varchar(191) DEFAULT NULL,
  `avatar` varchar(191) DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `status` varchar(20) NOT NULL DEFAULT 'queued',
  `error` text DEFAULT NULL,
  `audio_path` varchar(500) DEFAULT NULL,
  `audio_mime` varchar(100) DEFAULT NULL,
  `bytes` bigint(20) UNSIGNED DEFAULT NULL,
  `video_status` varchar(16) NOT NULL DEFAULT 'none',
  `video_path` varchar(255) DEFAULT NULL,
  `video_mime` varchar(64) DEFAULT NULL,
  `video_bytes` bigint(20) UNSIGNED DEFAULT NULL,
  `video_error` text DEFAULT NULL,
  `video_rendered_at` timestamp NULL DEFAULT NULL,
  `youtube_title` varchar(200) DEFAULT NULL,
  `youtube_description` text DEFAULT NULL,
  `youtube_tags` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`youtube_tags`)),
  `transcript_path` varchar(500) DEFAULT NULL,
  `transcript_txt_path` varchar(500) DEFAULT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `youtube_generated_at` timestamp NULL DEFAULT NULL,
  `endpoint` varchar(30) DEFAULT NULL,
  `attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `queued_at` timestamp NULL DEFAULT NULL,
  `started_at` timestamp NULL DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `failed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `narration_submissions`
--

CREATE TABLE `narration_submissions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED NOT NULL,
  `script_id` bigint(20) UNSIGNED DEFAULT NULL,
  `external_id` varchar(128) DEFAULT NULL,
  `language` varchar(12) DEFAULT NULL,
  `voice` varchar(64) DEFAULT NULL,
  `submitted_at` timestamp NULL DEFAULT NULL,
  `phase` varchar(24) NOT NULL DEFAULT 'pending',
  `status_payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`status_payload`)),
  `error_message` text DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `failed_at` timestamp NULL DEFAULT NULL,
  `connection_errors` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `poll_started_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `narration_validations`
--

CREATE TABLE `narration_validations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `narration_table` varchar(191) DEFAULT NULL,
  `narration_key` varchar(191) DEFAULT NULL,
  `title_snapshot` varchar(500) DEFAULT NULL,
  `text_snapshot` longtext DEFAULT NULL,
  `avatar_id` varchar(64) DEFAULT NULL,
  `voice` varchar(191) DEFAULT NULL,
  `tts_endpoint` varchar(32) DEFAULT NULL,
  `audio_path` varchar(512) DEFAULT NULL,
  `status` varchar(32) NOT NULL DEFAULT 'generated',
  `validated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `pipeline_events`
--

CREATE TABLE `pipeline_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED DEFAULT NULL,
  `step` varchar(48) NOT NULL,
  `status` varchar(24) NOT NULL,
  `level` varchar(16) NOT NULL DEFAULT 'info',
  `message` text NOT NULL,
  `context` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`context`)),
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `pipeline_runs`
--

CREATE TABLE `pipeline_runs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `source_id` varchar(128) NOT NULL,
  `source_table` varchar(128) NOT NULL,
  `variant` varchar(16) NOT NULL DEFAULT 'fr',
  `source_fingerprint` varchar(64) NOT NULL,
  `source_snapshot` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`source_snapshot`)),
  `category` varchar(64) DEFAULT NULL,
  `editorial_config_id` int(10) UNSIGNED DEFAULT NULL,
  `llm_provider_id` int(10) UNSIGNED DEFAULT NULL,
  `status` varchar(32) NOT NULL,
  `current_step` varchar(48) DEFAULT NULL,
  `step_attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `error_message` text DEFAULT NULL,
  `error_context` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`error_context`)),
  `started_at` timestamp NULL DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `step_updated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `processing_settings`
--

CREATE TABLE `processing_settings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `auto_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `frequency_minutes` int(10) UNSIGNED NOT NULL DEFAULT 5,
  `batch_size` int(10) UNSIGNED NOT NULL DEFAULT 20,
  `review_required` tinyint(1) NOT NULL DEFAULT 0,
  `script_max_attempts` int(10) UNSIGNED NOT NULL DEFAULT 3,
  `narration_submit_max_attempts` int(10) UNSIGNED NOT NULL DEFAULT 3,
  `poll_interval_seconds` int(10) UNSIGNED NOT NULL DEFAULT 15,
  `max_poll_minutes` int(10) UNSIGNED NOT NULL DEFAULT 60,
  `stall_minutes` int(10) UNSIGNED NOT NULL DEFAULT 30,
  `last_scan_at` timestamp NULL DEFAULT NULL,
  `last_scan_result` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`last_scan_result`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `sources`
--

CREATE TABLE `sources` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(200) NOT NULL,
  `start_url` varchar(500) NOT NULL,
  `site_type` varchar(50) NOT NULL DEFAULT 'job_board',
  `selectors` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`selectors`)),
  `pagination` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`pagination`)),
  `frequency_minutes` int(10) UNSIGNED NOT NULL DEFAULT 1440,
  `delay_seconds` int(10) UNSIGNED NOT NULL DEFAULT 2,
  `max_pages_per_run` int(10) UNSIGNED NOT NULL DEFAULT 5,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `last_run_at` timestamp NULL DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Index pour la table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Index pour la table `crawl_errors`
--
ALTER TABLE `crawl_errors`
  ADD PRIMARY KEY (`id`),
  ADD KEY `crawl_errors_source_id_foreign` (`source_id`),
  ADD KEY `crawl_errors_crawl_run_id_index` (`crawl_run_id`),
  ADD KEY `crawl_errors_level_index` (`level`);

--
-- Index pour la table `crawl_runs`
--
ALTER TABLE `crawl_runs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `crawl_runs_source_id_foreign` (`source_id`),
  ADD KEY `crawl_runs_batch_id_index` (`batch_id`),
  ADD KEY `crawl_runs_started_at_index` (`started_at`),
  ADD KEY `crawl_runs_status_index` (`status`);

--
-- Index pour la table `editorial_configs`
--
ALTER TABLE `editorial_configs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `editorial_configs_slug_unique` (`slug`);

--
-- Index pour la table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  ADD KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`);

--
-- Index pour la table `generated_scripts`
--
ALTER TABLE `generated_scripts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `generated_scripts_run_id_index` (`run_id`),
  ADD KEY `generated_scripts_review_status_index` (`review_status`);

--
-- Index pour la table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Index pour la table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `job_offers`
--
ALTER TABLE `job_offers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `job_offers_original_url_unique` (`original_url`),
  ADD KEY `job_offers_source_id_foreign` (`source_id`),
  ADD KEY `job_offers_dedup_key_index` (`dedup_key`),
  ADD KEY `job_offers_moderation_status_index` (`moderation_status`),
  ADD KEY `job_offers_is_active_index` (`is_active`),
  ADD KEY `job_offers_published_at_index` (`published_at`);

--
-- Index pour la table `l2_failed_jobs`
--
ALTER TABLE `l2_failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l2_failed_jobs_uuid_unique` (`uuid`);

--
-- Index pour la table `l2_jobs`
--
ALTER TABLE `l2_jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l2_jobs_queue_index` (`queue`),
  ADD KEY `l2_jobs_available_at_index` (`available_at`);

--
-- Index pour la table `l2_job_batches`
--
ALTER TABLE `l2_job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l3_failed_jobs`
--
ALTER TABLE `l3_failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l3_failed_jobs_uuid_unique` (`uuid`);

--
-- Index pour la table `l3_jobs`
--
ALTER TABLE `l3_jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l3_jobs_queue_index` (`queue`),
  ADD KEY `l3_jobs_available_at_index` (`available_at`);

--
-- Index pour la table `l3_job_batches`
--
ALTER TABLE `l3_job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l4_analytics_snapshots`
--
ALTER TABLE `l4_analytics_snapshots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_analytics_snapshots_upload_id_captured_on_unique` (`upload_id`,`captured_on`);

--
-- Index pour la table `l4_channels`
--
ALTER TABLE `l4_channels`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_channels_code_unique` (`code`),
  ADD KEY `l4_channels_google_project_index` (`google_project`);

--
-- Index pour la table `l4_daily_selections`
--
ALTER TABLE `l4_daily_selections`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_daily_selections_day_channel_unique` (`selection_date`,`channel_code`),
  ADD KEY `l4_daily_selections_offer_id_selection_date_index` (`offer_id`,`selection_date`),
  ADD KEY `l4_daily_selections_status_index` (`status`);

--
-- Index pour la table `l4_failed_jobs`
--
ALTER TABLE `l4_failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_failed_jobs_uuid_unique` (`uuid`);

--
-- Index pour la table `l4_jobs`
--
ALTER TABLE `l4_jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l4_jobs_queue_reserved_at_index` (`queue`,`reserved_at`),
  ADD KEY `l4_jobs_queue_index` (`queue`);

--
-- Index pour la table `l4_migrations`
--
ALTER TABLE `l4_migrations`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l4_playlists`
--
ALTER TABLE `l4_playlists`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_playlists_channel_id_youtube_playlist_id_unique` (`channel_id`,`youtube_playlist_id`);

--
-- Index pour la table `l4_quota_usage`
--
ALTER TABLE `l4_quota_usage`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_quota_usage_google_project_usage_date_unique` (`google_project`,`usage_date`);

--
-- Index pour la table `l4_state`
--
ALTER TABLE `l4_state`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_state_key_unique` (`key`);

--
-- Index pour la table `l4_uploads`
--
ALTER TABLE `l4_uploads`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_uploads_channel_id_narration_job_id_unique` (`channel_id`,`narration_job_id`),
  ADD KEY `l4_uploads_status_publish_at_index` (`status`,`publish_at`),
  ADD KEY `l4_uploads_channel_id_status_index` (`channel_id`,`status`),
  ADD KEY `l4_uploads_narration_job_id_index` (`narration_job_id`);

--
-- Index pour la table `l4_upload_events`
--
ALTER TABLE `l4_upload_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l4_upload_events_upload_id_foreign` (`upload_id`);

--
-- Index pour la table `l4_upload_slots`
--
ALTER TABLE `l4_upload_slots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_upload_slots_channel_id_weekday_time_of_day_unique` (`channel_id`,`weekday`,`time_of_day`);

--
-- Index pour la table `llm_providers`
--
ALTER TABLE `llm_providers`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `migrations_l2`
--
ALTER TABLE `migrations_l2`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `migrations_l3`
--
ALTER TABLE `migrations_l3`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `narration_assets`
--
ALTER TABLE `narration_assets`
  ADD PRIMARY KEY (`id`),
  ADD KEY `narration_assets_run_id_index` (`run_id`);

--
-- Index pour la table `narration_jobs`
--
ALTER TABLE `narration_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `narration_jobs_source_ref_unique` (`source_ref`),
  ADD KEY `narration_jobs_status_index` (`status`);

--
-- Index pour la table `narration_submissions`
--
ALTER TABLE `narration_submissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_submission_external` (`run_id`,`external_id`),
  ADD KEY `narration_submissions_run_id_index` (`run_id`),
  ADD KEY `narration_submissions_phase_index` (`phase`);

--
-- Index pour la table `narration_validations`
--
ALTER TABLE `narration_validations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `narration_validations_narration_key_index` (`narration_key`),
  ADD KEY `narration_validations_status_index` (`status`);

--
-- Index pour la table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Index pour la table `pipeline_events`
--
ALTER TABLE `pipeline_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `pipeline_events_run_id_index` (`run_id`),
  ADD KEY `pipeline_events_created_at_index` (`created_at`);

--
-- Index pour la table `pipeline_runs`
--
ALTER TABLE `pipeline_runs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_pipeline_source_variant` (`source_table`,`source_id`,`variant`),
  ADD KEY `pipeline_runs_step_updated_at_index` (`step_updated_at`),
  ADD KEY `pipeline_runs_status_index` (`status`);

--
-- Index pour la table `processing_settings`
--
ALTER TABLE `processing_settings`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Index pour la table `sources`
--
ALTER TABLE `sources`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sources_is_active_index` (`is_active`),
  ADD KEY `sources_last_run_at_index` (`last_run_at`);

--
-- Index pour la table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `crawl_errors`
--
ALTER TABLE `crawl_errors`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `crawl_runs`
--
ALTER TABLE `crawl_runs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `editorial_configs`
--
ALTER TABLE `editorial_configs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `generated_scripts`
--
ALTER TABLE `generated_scripts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `job_offers`
--
ALTER TABLE `job_offers`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_failed_jobs`
--
ALTER TABLE `l2_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_jobs`
--
ALTER TABLE `l2_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l3_failed_jobs`
--
ALTER TABLE `l3_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l3_jobs`
--
ALTER TABLE `l3_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_analytics_snapshots`
--
ALTER TABLE `l4_analytics_snapshots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_channels`
--
ALTER TABLE `l4_channels`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_daily_selections`
--
ALTER TABLE `l4_daily_selections`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_failed_jobs`
--
ALTER TABLE `l4_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_jobs`
--
ALTER TABLE `l4_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_migrations`
--
ALTER TABLE `l4_migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_playlists`
--
ALTER TABLE `l4_playlists`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_quota_usage`
--
ALTER TABLE `l4_quota_usage`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_state`
--
ALTER TABLE `l4_state`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_uploads`
--
ALTER TABLE `l4_uploads`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_upload_events`
--
ALTER TABLE `l4_upload_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_upload_slots`
--
ALTER TABLE `l4_upload_slots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `llm_providers`
--
ALTER TABLE `llm_providers`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `migrations_l2`
--
ALTER TABLE `migrations_l2`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `migrations_l3`
--
ALTER TABLE `migrations_l3`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `narration_assets`
--
ALTER TABLE `narration_assets`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `narration_jobs`
--
ALTER TABLE `narration_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `narration_submissions`
--
ALTER TABLE `narration_submissions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `narration_validations`
--
ALTER TABLE `narration_validations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `pipeline_events`
--
ALTER TABLE `pipeline_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `pipeline_runs`
--
ALTER TABLE `pipeline_runs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `processing_settings`
--
ALTER TABLE `processing_settings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `sources`
--
ALTER TABLE `sources`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

-- --------------------------------------------------------

--
-- Structure de la vue `job_offers_published`
--
DROP TABLE IF EXISTS `job_offers_published`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `job_offers_published`  AS SELECT `j`.`id` AS `id`, 'validated' AS `status`, 'job_offer' AS `category`, `j`.`title` AS `title`, `j`.`company` AS `company`, `j`.`location` AS `location`, `j`.`contract_type` AS `contract_type`, `j`.`experience` AS `experience`, `j`.`education_level` AS `education_level`, CASE WHEN `j`.`salary_min` is null AND `j`.`salary_max` is null THEN NULL ELSE trim(concat_ws(' ',case when `j`.`salary_min` is not null and `j`.`salary_max` is not null and `j`.`salary_min` <> `j`.`salary_max` then concat(cast(`j`.`salary_min` as unsigned),' - ',cast(`j`.`salary_max` as unsigned)) when `j`.`salary_min` is not null then concat('à partir de ',cast(`j`.`salary_min` as unsigned)) else concat('jusqu\'à ',cast(`j`.`salary_max` as unsigned)) end,`j`.`salary_currency`,case `j`.`salary_periodicity` when 'mensuel' then 'par mois' when 'annuel' then 'par an' else `j`.`salary_periodicity` end)) END AS `salary`, `j`.`salary_min` AS `salary_min`, `j`.`salary_max` AS `salary_max`, `j`.`salary_currency` AS `salary_currency`, `j`.`salary_periodicity` AS `salary_periodicity`, `j`.`skills` AS `requirements`, NULL AS `benefits`, `j`.`description` AS `description`, `j`.`original_url` AS `url`, `j`.`published_at` AS `published_at`, `j`.`application_deadline` AS `application_deadline`, `j`.`source_site_name` AS `source`, `j`.`collected_at` AS `collected_at`, `j`.`updated_at` AS `updated_at` FROM `job_offers` AS `j` WHERE `j`.`moderation_status` = 'validated' AND `j`.`is_active` = 1 ;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `crawl_errors`
--
ALTER TABLE `crawl_errors`
  ADD CONSTRAINT `crawl_errors_crawl_run_id_foreign` FOREIGN KEY (`crawl_run_id`) REFERENCES `crawl_runs` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `crawl_errors_source_id_foreign` FOREIGN KEY (`source_id`) REFERENCES `sources` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `crawl_runs`
--
ALTER TABLE `crawl_runs`
  ADD CONSTRAINT `crawl_runs_source_id_foreign` FOREIGN KEY (`source_id`) REFERENCES `sources` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `job_offers`
--
ALTER TABLE `job_offers`
  ADD CONSTRAINT `job_offers_source_id_foreign` FOREIGN KEY (`source_id`) REFERENCES `sources` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_analytics_snapshots`
--
ALTER TABLE `l4_analytics_snapshots`
  ADD CONSTRAINT `l4_analytics_snapshots_upload_id_foreign` FOREIGN KEY (`upload_id`) REFERENCES `l4_uploads` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_playlists`
--
ALTER TABLE `l4_playlists`
  ADD CONSTRAINT `l4_playlists_channel_id_foreign` FOREIGN KEY (`channel_id`) REFERENCES `l4_channels` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_uploads`
--
ALTER TABLE `l4_uploads`
  ADD CONSTRAINT `l4_uploads_channel_id_foreign` FOREIGN KEY (`channel_id`) REFERENCES `l4_channels` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_upload_events`
--
ALTER TABLE `l4_upload_events`
  ADD CONSTRAINT `l4_upload_events_upload_id_foreign` FOREIGN KEY (`upload_id`) REFERENCES `l4_uploads` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_upload_slots`
--
ALTER TABLE `l4_upload_slots`
  ADD CONSTRAINT `l4_upload_slots_channel_id_foreign` FOREIGN KEY (`channel_id`) REFERENCES `l4_channels` (`id`) ON DELETE CASCADE;
--
-- Base de données : `joboffers_l2_ops`
--
CREATE DATABASE IF NOT EXISTS `joboffers_l2_ops` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `joboffers_l2_ops`;

-- --------------------------------------------------------

--
-- Structure de la table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `editorial_configs`
--

CREATE TABLE `editorial_configs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  `category` varchar(64) NOT NULL DEFAULT 'default',
  `language` varchar(12) NOT NULL DEFAULT 'fr',
  `audience` varchar(128) NOT NULL DEFAULT 'general audience',
  `tone` varchar(64) NOT NULL DEFAULT 'professional',
  `video_format` varchar(64) NOT NULL DEFAULT 'short_video',
  `duration_minutes` decimal(6,2) NOT NULL DEFAULT 1.50,
  `template_file` varchar(255) DEFAULT NULL,
  `template` longtext DEFAULT NULL,
  `validation_rules` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`validation_rules`)),
  `narration_language` varchar(12) NOT NULL DEFAULT 'fr-FR',
  `narration_voice` varchar(255) DEFAULT NULL,
  `studio_options` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`studio_options`)),
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `generated_scripts`
--

CREATE TABLE `generated_scripts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED NOT NULL,
  `editorial_config_id` int(10) UNSIGNED DEFAULT NULL,
  `llm_provider_id` int(10) UNSIGNED DEFAULT NULL,
  `language` varchar(12) NOT NULL,
  `title` varchar(255) NOT NULL,
  `body` longtext NOT NULL,
  `output_format` varchar(64) NOT NULL DEFAULT 'short_video',
  `estimated_duration_minutes` decimal(6,2) DEFAULT NULL,
  `review_status` varchar(16) NOT NULL DEFAULT 'pending',
  `reviewed_by` varchar(128) DEFAULT NULL,
  `reviewed_at` timestamp NULL DEFAULT NULL,
  `edited_manually` tinyint(1) NOT NULL DEFAULT 0,
  `generation_prompt` longtext DEFAULT NULL,
  `generation_metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`generation_metadata`)),
  `validation_report` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`validation_report`)),
  `validated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_failed_jobs`
--

CREATE TABLE `l2_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_jobs`
--

CREATE TABLE `l2_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_job_batches`
--

CREATE TABLE `l2_job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_l6_recommendations`
--

CREATE TABLE `l2_l6_recommendations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `l6_recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `dedupe_key` varchar(64) NOT NULL,
  `strategy_key` varchar(64) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `scope` varchar(120) DEFAULT NULL,
  `l6_status` varchar(20) NOT NULL,
  `version` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `payload_hash` varchar(64) NOT NULL,
  `contract_version` varchar(64) NOT NULL,
  `generated_at` timestamp NULL DEFAULT NULL,
  `received_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `expires_at` timestamp NULL DEFAULT NULL,
  `decision` varchar(16) NOT NULL DEFAULT 'received',
  `decision_reason` text DEFAULT NULL,
  `decision_actor` varchar(64) DEFAULT NULL,
  `decided_at` timestamp NULL DEFAULT NULL,
  `confidence` decimal(5,2) DEFAULT NULL,
  `sample_size` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`payload`)),
  `evidence_summary` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`evidence_summary`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_l6_recommendation_events`
--

CREATE TABLE `l2_l6_recommendation_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `l6_recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `event` varchar(16) NOT NULL,
  `l2_content_id` varchar(190) DEFAULT NULL,
  `l2_content_type` varchar(32) DEFAULT NULL,
  `event_payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`event_payload`)),
  `event_key` varchar(64) NOT NULL,
  `feedback_status` varchar(16) NOT NULL DEFAULT 'pending',
  `feedback_response` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`feedback_response`)),
  `attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `sent_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l2_l6_recommendation_usages`
--

CREATE TABLE `l2_l6_recommendation_usages` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `l6_recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `pipeline_run_id` bigint(20) UNSIGNED DEFAULT NULL,
  `generated_script_id` bigint(20) UNSIGNED DEFAULT NULL,
  `language` varchar(10) NOT NULL,
  `injection_point` varchar(48) NOT NULL,
  `applied_directives` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`applied_directives`)),
  `result` varchar(16) NOT NULL DEFAULT 'applied',
  `l6_feedback_state` varchar(16) NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `llm_providers`
--

CREATE TABLE `llm_providers` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `driver` varchar(32) NOT NULL,
  `base_url` varchar(255) DEFAULT NULL,
  `api_key` text DEFAULT NULL,
  `model` varchar(255) DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `params` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`params`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `migrations_l2`
--

CREATE TABLE `migrations_l2` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `narration_assets`
--

CREATE TABLE `narration_assets` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED NOT NULL,
  `submission_id` bigint(20) UNSIGNED DEFAULT NULL,
  `kind` varchar(32) NOT NULL DEFAULT 'audio',
  `disk` varchar(32) NOT NULL,
  `path` varchar(255) NOT NULL,
  `original_url` text DEFAULT NULL,
  `mime_type` varchar(128) DEFAULT NULL,
  `size_bytes` bigint(20) UNSIGNED DEFAULT NULL,
  `metadata` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metadata`)),
  `registered_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `narration_submissions`
--

CREATE TABLE `narration_submissions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED NOT NULL,
  `script_id` bigint(20) UNSIGNED DEFAULT NULL,
  `external_id` varchar(128) DEFAULT NULL,
  `language` varchar(12) DEFAULT NULL,
  `voice` varchar(64) DEFAULT NULL,
  `submitted_at` timestamp NULL DEFAULT NULL,
  `phase` varchar(24) NOT NULL DEFAULT 'pending',
  `status_payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`status_payload`)),
  `error_message` text DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `failed_at` timestamp NULL DEFAULT NULL,
  `connection_errors` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `poll_started_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `pipeline_events`
--

CREATE TABLE `pipeline_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_id` bigint(20) UNSIGNED DEFAULT NULL,
  `step` varchar(48) NOT NULL,
  `status` varchar(24) NOT NULL,
  `level` varchar(16) NOT NULL DEFAULT 'info',
  `message` text NOT NULL,
  `context` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`context`)),
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `pipeline_runs`
--

CREATE TABLE `pipeline_runs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `source_id` varchar(128) NOT NULL,
  `source_table` varchar(128) NOT NULL,
  `variant` varchar(16) NOT NULL DEFAULT 'fr',
  `intake_mode` varchar(24) DEFAULT NULL,
  `source_fingerprint` varchar(64) NOT NULL,
  `source_snapshot` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`source_snapshot`)),
  `category` varchar(64) DEFAULT NULL,
  `editorial_config_id` int(10) UNSIGNED DEFAULT NULL,
  `llm_provider_id` int(10) UNSIGNED DEFAULT NULL,
  `status` varchar(32) NOT NULL,
  `current_step` varchar(48) DEFAULT NULL,
  `step_attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `auto_retry_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `active_token` varchar(64) DEFAULT NULL,
  `active_step` varchar(48) DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  `error_context` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`error_context`)),
  `started_at` timestamp NULL DEFAULT NULL,
  `completed_at` timestamp NULL DEFAULT NULL,
  `step_updated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `processing_settings`
--

CREATE TABLE `processing_settings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `auto_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `frequency_minutes` int(10) UNSIGNED NOT NULL DEFAULT 5,
  `batch_size` int(10) UNSIGNED NOT NULL DEFAULT 20,
  `review_required` tinyint(1) NOT NULL DEFAULT 0,
  `script_max_attempts` int(10) UNSIGNED NOT NULL DEFAULT 3,
  `narration_submit_max_attempts` int(10) UNSIGNED NOT NULL DEFAULT 3,
  `poll_interval_seconds` int(10) UNSIGNED NOT NULL DEFAULT 15,
  `max_poll_minutes` int(10) UNSIGNED NOT NULL DEFAULT 60,
  `stall_minutes` int(10) UNSIGNED NOT NULL DEFAULT 30,
  `last_scan_at` timestamp NULL DEFAULT NULL,
  `last_scan_result` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`last_scan_result`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`);

--
-- Index pour la table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`);

--
-- Index pour la table `editorial_configs`
--
ALTER TABLE `editorial_configs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `editorial_configs_slug_unique` (`slug`);

--
-- Index pour la table `generated_scripts`
--
ALTER TABLE `generated_scripts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `generated_scripts_run_id_index` (`run_id`),
  ADD KEY `generated_scripts_review_status_index` (`review_status`);

--
-- Index pour la table `l2_failed_jobs`
--
ALTER TABLE `l2_failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l2_failed_jobs_uuid_unique` (`uuid`);

--
-- Index pour la table `l2_jobs`
--
ALTER TABLE `l2_jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l2_jobs_queue_index` (`queue`),
  ADD KEY `l2_jobs_available_at_index` (`available_at`);

--
-- Index pour la table `l2_job_batches`
--
ALTER TABLE `l2_job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l2_l6_recommendations`
--
ALTER TABLE `l2_l6_recommendations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l2_l6_rec_dedupe_unique` (`dedupe_key`),
  ADD KEY `l2_l6_recommendations_l6_recommendation_id_index` (`l6_recommendation_id`),
  ADD KEY `l2_l6_recommendations_expires_at_index` (`expires_at`);

--
-- Index pour la table `l2_l6_recommendation_events`
--
ALTER TABLE `l2_l6_recommendation_events`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l2_l6_event_key_unique` (`event_key`),
  ADD KEY `l2_l6_recommendation_events_recommendation_id_index` (`recommendation_id`),
  ADD KEY `l2_l6_recommendation_events_l6_recommendation_id_index` (`l6_recommendation_id`);

--
-- Index pour la table `l2_l6_recommendation_usages`
--
ALTER TABLE `l2_l6_recommendation_usages`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l2_l6_usage_idem` (`recommendation_id`,`generated_script_id`,`injection_point`),
  ADD KEY `l2_l6_recommendation_usages_recommendation_id_index` (`recommendation_id`),
  ADD KEY `l2_l6_recommendation_usages_l6_recommendation_id_index` (`l6_recommendation_id`);

--
-- Index pour la table `llm_providers`
--
ALTER TABLE `llm_providers`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `migrations_l2`
--
ALTER TABLE `migrations_l2`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `narration_assets`
--
ALTER TABLE `narration_assets`
  ADD PRIMARY KEY (`id`),
  ADD KEY `narration_assets_run_id_index` (`run_id`);

--
-- Index pour la table `narration_submissions`
--
ALTER TABLE `narration_submissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_submission_external` (`run_id`,`external_id`),
  ADD KEY `narration_submissions_run_id_index` (`run_id`),
  ADD KEY `narration_submissions_phase_index` (`phase`);

--
-- Index pour la table `pipeline_events`
--
ALTER TABLE `pipeline_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `pipeline_events_run_id_index` (`run_id`),
  ADD KEY `pipeline_events_created_at_index` (`created_at`);

--
-- Index pour la table `pipeline_runs`
--
ALTER TABLE `pipeline_runs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_pipeline_source_variant` (`source_table`,`source_id`,`variant`),
  ADD KEY `pipeline_runs_step_updated_at_index` (`step_updated_at`),
  ADD KEY `pipeline_runs_status_index` (`status`),
  ADD KEY `idx_pipeline_active_job` (`active_token`,`active_step`);

--
-- Index pour la table `processing_settings`
--
ALTER TABLE `processing_settings`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `editorial_configs`
--
ALTER TABLE `editorial_configs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `generated_scripts`
--
ALTER TABLE `generated_scripts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_failed_jobs`
--
ALTER TABLE `l2_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_jobs`
--
ALTER TABLE `l2_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_l6_recommendations`
--
ALTER TABLE `l2_l6_recommendations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_l6_recommendation_events`
--
ALTER TABLE `l2_l6_recommendation_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l2_l6_recommendation_usages`
--
ALTER TABLE `l2_l6_recommendation_usages`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `llm_providers`
--
ALTER TABLE `llm_providers`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `migrations_l2`
--
ALTER TABLE `migrations_l2`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `narration_assets`
--
ALTER TABLE `narration_assets`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `narration_submissions`
--
ALTER TABLE `narration_submissions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `pipeline_events`
--
ALTER TABLE `pipeline_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `pipeline_runs`
--
ALTER TABLE `pipeline_runs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `processing_settings`
--
ALTER TABLE `processing_settings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;
--
-- Base de données : `joboffers_l4_p0test`
--
CREATE DATABASE IF NOT EXISTS `joboffers_l4_p0test` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `joboffers_l4_p0test`;

-- --------------------------------------------------------

--
-- Structure de la table `l4_analytics_snapshots`
--

CREATE TABLE `l4_analytics_snapshots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `captured_on` date NOT NULL,
  `views` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `impressions` bigint(20) UNSIGNED DEFAULT NULL,
  `ctr` decimal(6,2) DEFAULT NULL,
  `avg_view_duration_seconds` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `likes` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `comments` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `subs_gained` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_channels`
--

CREATE TABLE `l4_channels` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `code` enum('fr','ar') NOT NULL,
  `label` varchar(255) NOT NULL,
  `google_project` varchar(255) NOT NULL,
  `youtube_channel_id` varchar(255) DEFAULT NULL,
  `handle` varchar(255) DEFAULT NULL,
  `access_token` text DEFAULT NULL,
  `refresh_token` text DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `default_language` varchar(10) NOT NULL DEFAULT 'fr',
  `default_category_id` int(10) UNSIGNED NOT NULL DEFAULT 27,
  `default_privacy` enum('public','unlisted','private') NOT NULL DEFAULT 'public',
  `default_playlist_id` bigint(20) UNSIGNED DEFAULT NULL,
  `uploads_playlist_id` varchar(255) DEFAULT NULL,
  `timezone` varchar(64) NOT NULL DEFAULT 'Africa/Casablanca',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `last_token_refresh_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_daily_selections`
--

CREATE TABLE `l4_daily_selections` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `selection_date` date NOT NULL,
  `channel_code` enum('fr','ar') NOT NULL,
  `slot` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `offer_id` bigint(20) UNSIGNED NOT NULL,
  `offer_table` varchar(64) NOT NULL DEFAULT 'job_offers_published',
  `score` decimal(8,3) NOT NULL DEFAULT 0.000,
  `breakdown` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`breakdown`)),
  `status` enum('selected','consumed','expired','cancelled') NOT NULL DEFAULT 'selected',
  `reason` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_failed_jobs`
--

CREATE TABLE `l4_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_jobs`
--

CREATE TABLE `l4_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED DEFAULT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED DEFAULT NULL,
  `created_at` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_migrations`
--

CREATE TABLE `l4_migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_playlists`
--

CREATE TABLE `l4_playlists` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_id` bigint(20) UNSIGNED NOT NULL,
  `youtube_playlist_id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  `language` varchar(10) NOT NULL DEFAULT 'fr',
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_quota_usage`
--

CREATE TABLE `l4_quota_usage` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `google_project` varchar(255) NOT NULL,
  `usage_date` date NOT NULL,
  `units_used` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `uploads_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_social_accounts`
--

CREATE TABLE `l4_social_accounts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `platform` varchar(20) NOT NULL,
  `locale` varchar(2) NOT NULL,
  `label` varchar(120) DEFAULT NULL,
  `external_user_id` varchar(190) DEFAULT NULL,
  `access_token` text DEFAULT NULL,
  `refresh_token` text DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `refresh_expires_at` timestamp NULL DEFAULT NULL,
  `last_token_refresh_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_social_posts`
--

CREATE TABLE `l4_social_posts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `platform` varchar(20) NOT NULL,
  `locale` varchar(2) NOT NULL,
  `status` varchar(12) NOT NULL DEFAULT 'pending',
  `external_id` varchar(190) DEFAULT NULL,
  `permalink_url` varchar(500) DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `last_error` text DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_state`
--

CREATE TABLE `l4_state` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(255) NOT NULL,
  `value` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_uploads`
--

CREATE TABLE `l4_uploads` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_id` bigint(20) UNSIGNED NOT NULL,
  `narration_job_id` bigint(20) UNSIGNED NOT NULL,
  `source_ref` varchar(255) DEFAULT NULL,
  `language` varchar(10) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` longtext DEFAULT NULL,
  `tags` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`tags`)),
  `video_path_l3` varchar(255) NOT NULL,
  `thumbnail_path_l3` varchar(255) DEFAULT NULL,
  `transcript_path_l3` varchar(255) DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `privacy` enum('public','unlisted','private') NOT NULL DEFAULT 'public',
  `publish_at` timestamp NULL DEFAULT NULL,
  `category_id` int(10) UNSIGNED NOT NULL DEFAULT 27,
  `status` enum('pending','uploading','processing','scheduled','published','failed','skipped') NOT NULL DEFAULT 'pending',
  `youtube_video_id` varchar(255) DEFAULT NULL,
  `youtube_url` varchar(255) DEFAULT NULL,
  `thumbnail_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `caption_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `playlist_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `comment_status` enum('pending','done','failed','skipped') NOT NULL DEFAULT 'pending',
  `attempts` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `last_error` text DEFAULT NULL,
  `uploaded_at` timestamp NULL DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_upload_events`
--

CREATE TABLE `l4_upload_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED DEFAULT NULL,
  `action` enum('upload','thumbnail','caption','playlist','comment','publish','token_refresh','crosslink','social','slot_reconcile') NOT NULL DEFAULT 'upload',
  `attempt` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `http_status` int(10) UNSIGNED DEFAULT NULL,
  `error_code` varchar(100) DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  `duration_ms` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l4_upload_slots`
--

CREATE TABLE `l4_upload_slots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_id` bigint(20) UNSIGNED NOT NULL,
  `weekday` tinyint(3) UNSIGNED NOT NULL COMMENT '0 = dimanche',
  `time_of_day` time NOT NULL,
  `timezone` varchar(64) NOT NULL DEFAULT 'Africa/Casablanca',
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `l4_analytics_snapshots`
--
ALTER TABLE `l4_analytics_snapshots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_analytics_snapshots_upload_id_captured_on_unique` (`upload_id`,`captured_on`);

--
-- Index pour la table `l4_channels`
--
ALTER TABLE `l4_channels`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_channels_code_unique` (`code`),
  ADD KEY `l4_channels_google_project_index` (`google_project`);

--
-- Index pour la table `l4_daily_selections`
--
ALTER TABLE `l4_daily_selections`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_daily_selections_day_channel_slot_unique` (`selection_date`,`channel_code`,`slot`),
  ADD KEY `l4_daily_selections_offer_id_selection_date_index` (`offer_id`,`selection_date`),
  ADD KEY `l4_daily_selections_status_index` (`status`),
  ADD KEY `l4_daily_selections_day_slot_index` (`selection_date`,`slot`);

--
-- Index pour la table `l4_failed_jobs`
--
ALTER TABLE `l4_failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_failed_jobs_uuid_unique` (`uuid`);

--
-- Index pour la table `l4_jobs`
--
ALTER TABLE `l4_jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l4_jobs_queue_reserved_at_index` (`queue`,`reserved_at`),
  ADD KEY `l4_jobs_queue_index` (`queue`);

--
-- Index pour la table `l4_migrations`
--
ALTER TABLE `l4_migrations`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l4_playlists`
--
ALTER TABLE `l4_playlists`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_playlists_channel_id_youtube_playlist_id_unique` (`channel_id`,`youtube_playlist_id`);

--
-- Index pour la table `l4_quota_usage`
--
ALTER TABLE `l4_quota_usage`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_quota_usage_google_project_usage_date_unique` (`google_project`,`usage_date`);

--
-- Index pour la table `l4_social_accounts`
--
ALTER TABLE `l4_social_accounts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_social_accounts_platform_locale_unique` (`platform`,`locale`);

--
-- Index pour la table `l4_social_posts`
--
ALTER TABLE `l4_social_posts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_social_posts_upload_id_platform_unique` (`upload_id`,`platform`),
  ADD KEY `l4_social_posts_status_index` (`status`);

--
-- Index pour la table `l4_state`
--
ALTER TABLE `l4_state`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_state_key_unique` (`key`);

--
-- Index pour la table `l4_uploads`
--
ALTER TABLE `l4_uploads`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_uploads_channel_id_narration_job_id_unique` (`channel_id`,`narration_job_id`),
  ADD KEY `l4_uploads_status_publish_at_index` (`status`,`publish_at`),
  ADD KEY `l4_uploads_channel_id_status_index` (`channel_id`,`status`),
  ADD KEY `l4_uploads_narration_job_id_index` (`narration_job_id`);

--
-- Index pour la table `l4_upload_events`
--
ALTER TABLE `l4_upload_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l4_upload_events_upload_id_foreign` (`upload_id`);

--
-- Index pour la table `l4_upload_slots`
--
ALTER TABLE `l4_upload_slots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l4_upload_slots_channel_id_weekday_time_of_day_unique` (`channel_id`,`weekday`,`time_of_day`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `l4_analytics_snapshots`
--
ALTER TABLE `l4_analytics_snapshots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_channels`
--
ALTER TABLE `l4_channels`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_daily_selections`
--
ALTER TABLE `l4_daily_selections`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_failed_jobs`
--
ALTER TABLE `l4_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_jobs`
--
ALTER TABLE `l4_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_migrations`
--
ALTER TABLE `l4_migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_playlists`
--
ALTER TABLE `l4_playlists`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_quota_usage`
--
ALTER TABLE `l4_quota_usage`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_social_accounts`
--
ALTER TABLE `l4_social_accounts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_social_posts`
--
ALTER TABLE `l4_social_posts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_state`
--
ALTER TABLE `l4_state`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_uploads`
--
ALTER TABLE `l4_uploads`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_upload_events`
--
ALTER TABLE `l4_upload_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l4_upload_slots`
--
ALTER TABLE `l4_upload_slots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `l4_analytics_snapshots`
--
ALTER TABLE `l4_analytics_snapshots`
  ADD CONSTRAINT `l4_analytics_snapshots_upload_id_foreign` FOREIGN KEY (`upload_id`) REFERENCES `l4_uploads` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_playlists`
--
ALTER TABLE `l4_playlists`
  ADD CONSTRAINT `l4_playlists_channel_id_foreign` FOREIGN KEY (`channel_id`) REFERENCES `l4_channels` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_social_posts`
--
ALTER TABLE `l4_social_posts`
  ADD CONSTRAINT `l4_social_posts_upload_id_foreign` FOREIGN KEY (`upload_id`) REFERENCES `l4_uploads` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_uploads`
--
ALTER TABLE `l4_uploads`
  ADD CONSTRAINT `l4_uploads_channel_id_foreign` FOREIGN KEY (`channel_id`) REFERENCES `l4_channels` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_upload_events`
--
ALTER TABLE `l4_upload_events`
  ADD CONSTRAINT `l4_upload_events_upload_id_foreign` FOREIGN KEY (`upload_id`) REFERENCES `l4_uploads` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `l4_upload_slots`
--
ALTER TABLE `l4_upload_slots`
  ADD CONSTRAINT `l4_upload_slots_channel_id_foreign` FOREIGN KEY (`channel_id`) REFERENCES `l4_channels` (`id`) ON DELETE CASCADE;
--
-- Base de données : `joboffers_l5_phase62_test`
--
CREATE DATABASE IF NOT EXISTS `joboffers_l5_phase62_test` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `joboffers_l5_phase62_test`;

-- --------------------------------------------------------

--
-- Structure de la table `l5_api_events`
--

CREATE TABLE `l5_api_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `scope` varchar(64) NOT NULL,
  `event` varchar(64) NOT NULL,
  `http_status` int(10) UNSIGNED DEFAULT NULL,
  `context` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_campaigns`
--

CREATE TABLE `l5_campaigns` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `editorial_context` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`editorial_context`)),
  `offer_resolved_at` timestamp NULL DEFAULT NULL,
  `activated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_failed_jobs`
--

CREATE TABLE `l5_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_jobs`
--

CREATE TABLE `l5_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_job_batches`
--

CREATE TABLE `l5_job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_landing_views`
--

CREATE TABLE `l5_landing_views` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `locale` varchar(8) NOT NULL,
  `source` varchar(40) DEFAULT NULL,
  `viewed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `ip_hash` varchar(24) DEFAULT NULL,
  `dedup_key` varchar(64) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_migrations`
--

CREATE TABLE `l5_migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_password_reset_tokens`
--

CREATE TABLE `l5_password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_platform_metrics`
--

CREATE TABLE `l5_platform_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `post_id` bigint(20) UNSIGNED NOT NULL,
  `platform` varchar(20) NOT NULL,
  `captured_on` date NOT NULL,
  `impressions` bigint(20) UNSIGNED DEFAULT NULL,
  `reactions` bigint(20) UNSIGNED DEFAULT NULL,
  `comments` bigint(20) UNSIGNED DEFAULT NULL,
  `shares` bigint(20) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_post_events`
--

CREATE TABLE `l5_post_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `post_id` bigint(20) UNSIGNED DEFAULT NULL,
  `account_id` bigint(20) UNSIGNED DEFAULT NULL,
  `event` varchar(32) NOT NULL,
  `attempt` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `http_status` int(10) UNSIGNED DEFAULT NULL,
  `error_code` varchar(64) DEFAULT NULL,
  `request_excerpt` text DEFAULT NULL,
  `response_excerpt` text DEFAULT NULL,
  `duration_ms` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_publication_slots`
--

CREATE TABLE `l5_publication_slots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `locale` varchar(8) DEFAULT NULL,
  `platform` varchar(20) DEFAULT NULL,
  `weekday` tinyint(3) UNSIGNED NOT NULL,
  `time_of_day` time NOT NULL,
  `max_posts` smallint(5) UNSIGNED NOT NULL DEFAULT 1,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_settings`
--

CREATE TABLE `l5_settings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(190) NOT NULL,
  `value` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`value`)),
  `type` varchar(32) NOT NULL DEFAULT 'string',
  `description` varchar(500) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_social_accounts`
--

CREATE TABLE `l5_social_accounts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `platform` varchar(20) NOT NULL,
  `label` varchar(120) DEFAULT NULL,
  `external_id` varchar(190) DEFAULT NULL,
  `locale` varchar(8) DEFAULT NULL,
  `author_urn` varchar(255) DEFAULT NULL,
  `access_token` text DEFAULT NULL,
  `refresh_token` text DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `refresh_expires_at` timestamp NULL DEFAULT NULL,
  `scopes_granted` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`scopes_granted`)),
  `capabilities` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`capabilities`)),
  `status` varchar(20) NOT NULL DEFAULT 'connected',
  `last_error` text DEFAULT NULL,
  `last_checked_at` timestamp NULL DEFAULT NULL,
  `last_publish_at` timestamp NULL DEFAULT NULL,
  `publish_count_today` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `publish_count_date` varchar(10) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_social_posts`
--

CREATE TABLE `l5_social_posts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `campaign_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED NOT NULL,
  `platform` varchar(20) NOT NULL,
  `locale` varchar(8) DEFAULT NULL,
  `variant_tag` varchar(32) NOT NULL DEFAULT 'direct',
  `content_text` text NOT NULL,
  `link_type` varchar(20) NOT NULL DEFAULT 'direct',
  `link_url` varchar(500) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'draft',
  `scheduled_at` timestamp NULL DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `external_id` varchar(190) DEFAULT NULL,
  `permalink_url` varchar(500) DEFAULT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `last_error` text DEFAULT NULL,
  `idempotency_key` varchar(128) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_state`
--

CREATE TABLE `l5_state` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(190) NOT NULL,
  `value` text DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_tracking_clicks`
--

CREATE TABLE `l5_tracking_clicks` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tracking_link_id` bigint(20) UNSIGNED NOT NULL,
  `campaign_id` bigint(20) UNSIGNED NOT NULL,
  `post_id` bigint(20) UNSIGNED DEFAULT NULL,
  `platform` varchar(20) DEFAULT NULL,
  `clicked_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `ip_hash` varchar(24) DEFAULT NULL,
  `ua_hash` varchar(24) DEFAULT NULL,
  `referer_host` varchar(190) DEFAULT NULL,
  `dedup_key` varchar(64) NOT NULL,
  `is_unique` tinyint(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_tracking_daily_aggregates`
--

CREATE TABLE `l5_tracking_daily_aggregates` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `metric_date` date NOT NULL,
  `campaign_id` bigint(20) UNSIGNED NOT NULL,
  `post_id` bigint(20) UNSIGNED DEFAULT NULL,
  `platform` varchar(32) NOT NULL,
  `metric_type` varchar(64) NOT NULL,
  `source` varchar(32) NOT NULL DEFAULT 'l5_tracking',
  `raw_count` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `unique_count` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `computed_at` timestamp NULL DEFAULT NULL,
  `provenance` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`provenance`)),
  `export_status` varchar(24) NOT NULL DEFAULT 'pending',
  `exported_at` timestamp NULL DEFAULT NULL,
  `export_attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `last_export_error` text DEFAULT NULL,
  `l6_dedupe_key` varchar(191) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_tracking_links`
--

CREATE TABLE `l5_tracking_links` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `token` varchar(32) NOT NULL,
  `post_id` bigint(20) UNSIGNED DEFAULT NULL,
  `campaign_id` bigint(20) UNSIGNED NOT NULL,
  `account_id` bigint(20) UNSIGNED DEFAULT NULL,
  `platform` varchar(20) NOT NULL,
  `kind` varchar(20) NOT NULL DEFAULT 'post',
  `destination_url` varchar(500) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_users`
--

CREATE TABLE `l5_users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l5_videos`
--

CREATE TABLE `l5_videos` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `narration_job_id` bigint(20) UNSIGNED DEFAULT NULL,
  `channel_code` varchar(8) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `youtube_video_id` varchar(64) DEFAULT NULL,
  `youtube_url` varchar(500) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `resolution_status` varchar(20) NOT NULL DEFAULT 'pending',
  `resolution_attempts` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `first_seen_at` timestamp NULL DEFAULT NULL,
  `last_checked_at` timestamp NULL DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `l5_api_events`
--
ALTER TABLE `l5_api_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l5_api_events_scope_index` (`scope`);

--
-- Index pour la table `l5_campaigns`
--
ALTER TABLE `l5_campaigns`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_campaigns_upload_id_unique` (`upload_id`),
  ADD KEY `l5_campaigns_video_id_index` (`video_id`),
  ADD KEY `l5_campaigns_channel_code_index` (`channel_code`),
  ADD KEY `l5_campaigns_status_index` (`status`);

--
-- Index pour la table `l5_failed_jobs`
--
ALTER TABLE `l5_failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_failed_jobs_uuid_unique` (`uuid`);

--
-- Index pour la table `l5_jobs`
--
ALTER TABLE `l5_jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l5_jobs_queue_index` (`queue`);

--
-- Index pour la table `l5_job_batches`
--
ALTER TABLE `l5_job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l5_landing_views`
--
ALTER TABLE `l5_landing_views`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_landing_views_dedup_key_unique` (`dedup_key`),
  ADD KEY `l5_landing_views_locale_index` (`locale`),
  ADD KEY `l5_landing_views_source_index` (`source`);

--
-- Index pour la table `l5_migrations`
--
ALTER TABLE `l5_migrations`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l5_password_reset_tokens`
--
ALTER TABLE `l5_password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Index pour la table `l5_platform_metrics`
--
ALTER TABLE `l5_platform_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_platform_metrics_post_id_captured_on_unique` (`post_id`,`captured_on`),
  ADD KEY `l5_platform_metrics_post_id_index` (`post_id`),
  ADD KEY `l5_platform_metrics_platform_index` (`platform`),
  ADD KEY `l5_platform_metrics_captured_on_index` (`captured_on`);

--
-- Index pour la table `l5_post_events`
--
ALTER TABLE `l5_post_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l5_post_events_post_id_event_index` (`post_id`,`event`),
  ADD KEY `l5_post_events_post_id_index` (`post_id`),
  ADD KEY `l5_post_events_account_id_index` (`account_id`);

--
-- Index pour la table `l5_publication_slots`
--
ALTER TABLE `l5_publication_slots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_publication_slots_locale_platform_weekday_time_of_day_unique` (`locale`,`platform`,`weekday`,`time_of_day`),
  ADD KEY `l5_publication_slots_weekday_is_active_index` (`weekday`,`is_active`);

--
-- Index pour la table `l5_settings`
--
ALTER TABLE `l5_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_settings_key_unique` (`key`);

--
-- Index pour la table `l5_social_accounts`
--
ALTER TABLE `l5_social_accounts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_social_accounts_platform_external_id_unique` (`platform`,`external_id`),
  ADD KEY `l5_social_accounts_platform_index` (`platform`),
  ADD KEY `l5_social_accounts_external_id_index` (`external_id`),
  ADD KEY `l5_social_accounts_locale_index` (`locale`),
  ADD KEY `l5_social_accounts_status_index` (`status`);

--
-- Index pour la table `l5_social_posts`
--
ALTER TABLE `l5_social_posts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_post_campaign_account_variant_unique` (`campaign_id`,`account_id`,`variant_tag`),
  ADD UNIQUE KEY `l5_social_posts_idempotency_key_unique` (`idempotency_key`),
  ADD KEY `l5_social_posts_status_scheduled_at_index` (`status`,`scheduled_at`),
  ADD KEY `l5_social_posts_campaign_id_index` (`campaign_id`),
  ADD KEY `l5_social_posts_account_id_index` (`account_id`),
  ADD KEY `l5_social_posts_platform_index` (`platform`),
  ADD KEY `l5_social_posts_status_index` (`status`),
  ADD KEY `l5_social_posts_scheduled_at_index` (`scheduled_at`),
  ADD KEY `l5_social_posts_external_id_index` (`external_id`);

--
-- Index pour la table `l5_state`
--
ALTER TABLE `l5_state`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_state_key_unique` (`key`);

--
-- Index pour la table `l5_tracking_clicks`
--
ALTER TABLE `l5_tracking_clicks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_tracking_clicks_dedup_key_unique` (`dedup_key`),
  ADD KEY `l5_tracking_clicks_tracking_link_id_index` (`tracking_link_id`),
  ADD KEY `l5_tracking_clicks_campaign_id_index` (`campaign_id`),
  ADD KEY `l5_tracking_clicks_post_id_index` (`post_id`),
  ADD KEY `l5_tracking_clicks_platform_index` (`platform`),
  ADD KEY `l5_tracking_clicks_clicked_at_index` (`clicked_at`);

--
-- Index pour la table `l5_tracking_daily_aggregates`
--
ALTER TABLE `l5_tracking_daily_aggregates`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_tracking_daily_agg_unique` (`metric_date`,`campaign_id`,`post_id`,`platform`,`metric_type`,`source`),
  ADD KEY `l5_tracking_daily_aggregates_metric_date_index` (`metric_date`),
  ADD KEY `l5_tracking_daily_aggregates_campaign_id_index` (`campaign_id`),
  ADD KEY `l5_tracking_daily_aggregates_post_id_index` (`post_id`),
  ADD KEY `l5_tracking_daily_aggregates_platform_index` (`platform`),
  ADD KEY `l5_tracking_daily_aggregates_metric_type_index` (`metric_type`),
  ADD KEY `l5_tracking_daily_aggregates_source_index` (`source`),
  ADD KEY `l5_tracking_daily_aggregates_export_status_index` (`export_status`),
  ADD KEY `l5_tracking_daily_aggregates_l6_dedupe_key_index` (`l6_dedupe_key`);

--
-- Index pour la table `l5_tracking_links`
--
ALTER TABLE `l5_tracking_links`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_tracking_links_token_unique` (`token`),
  ADD KEY `l5_tracking_links_post_id_index` (`post_id`),
  ADD KEY `l5_tracking_links_campaign_id_index` (`campaign_id`),
  ADD KEY `l5_tracking_links_account_id_index` (`account_id`),
  ADD KEY `l5_tracking_links_platform_index` (`platform`);

--
-- Index pour la table `l5_users`
--
ALTER TABLE `l5_users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_users_email_unique` (`email`);

--
-- Index pour la table `l5_videos`
--
ALTER TABLE `l5_videos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l5_videos_upload_id_unique` (`upload_id`),
  ADD KEY `l5_videos_resolution_status_last_checked_at_index` (`resolution_status`,`last_checked_at`),
  ADD KEY `l5_videos_narration_job_id_index` (`narration_job_id`),
  ADD KEY `l5_videos_channel_code_index` (`channel_code`),
  ADD KEY `l5_videos_youtube_video_id_index` (`youtube_video_id`),
  ADD KEY `l5_videos_resolution_status_index` (`resolution_status`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `l5_api_events`
--
ALTER TABLE `l5_api_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_campaigns`
--
ALTER TABLE `l5_campaigns`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_failed_jobs`
--
ALTER TABLE `l5_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_jobs`
--
ALTER TABLE `l5_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_landing_views`
--
ALTER TABLE `l5_landing_views`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_migrations`
--
ALTER TABLE `l5_migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_platform_metrics`
--
ALTER TABLE `l5_platform_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_post_events`
--
ALTER TABLE `l5_post_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_publication_slots`
--
ALTER TABLE `l5_publication_slots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_settings`
--
ALTER TABLE `l5_settings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_social_accounts`
--
ALTER TABLE `l5_social_accounts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_social_posts`
--
ALTER TABLE `l5_social_posts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_state`
--
ALTER TABLE `l5_state`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_tracking_clicks`
--
ALTER TABLE `l5_tracking_clicks`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_tracking_daily_aggregates`
--
ALTER TABLE `l5_tracking_daily_aggregates`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_tracking_links`
--
ALTER TABLE `l5_tracking_links`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_users`
--
ALTER TABLE `l5_users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l5_videos`
--
ALTER TABLE `l5_videos`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;
--
-- Base de données : `joboffers_l6_ops`
--
CREATE DATABASE IF NOT EXISTS `joboffers_l6_ops` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `joboffers_l6_ops`;

-- --------------------------------------------------------

--
-- Structure de la table `l6_action_audits`
--

CREATE TABLE `l6_action_audits` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `strategy_key` varchar(64) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `target_system` varchar(8) NOT NULL DEFAULT 'L2',
  `action` varchar(24) NOT NULL,
  `status_before` varchar(20) NOT NULL,
  `status_after` varchar(20) NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`payload`)),
  `payload_hash` varchar(64) NOT NULL,
  `contract_version` varchar(40) NOT NULL DEFAULT 'ytautomation.l6.strategies/v1',
  `actor` varchar(64) NOT NULL DEFAULT 'operator',
  `result` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_analytics_snapshots`
--

CREATE TABLE `l6_analytics_snapshots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `captured_on` date NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `engaged_views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `average_view_duration_seconds` int(10) UNSIGNED DEFAULT NULL,
  `average_view_percentage` decimal(6,2) DEFAULT NULL,
  `likes` bigint(20) UNSIGNED DEFAULT NULL,
  `comments` bigint(20) UNSIGNED DEFAULT NULL,
  `shares` bigint(20) UNSIGNED DEFAULT NULL,
  `subscribers_gained` int(10) UNSIGNED DEFAULT NULL,
  `subscribers_lost` int(10) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_api_events`
--

CREATE TABLE `l6_api_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `scope` varchar(64) NOT NULL,
  `event` varchar(64) NOT NULL,
  `http_status` int(10) UNSIGNED DEFAULT NULL,
  `context` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_channel_connections`
--

CREATE TABLE `l6_channel_connections` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `google_project_id` varchar(190) DEFAULT NULL,
  `client_id` text DEFAULT NULL,
  `client_secret` text DEFAULT NULL,
  `youtube_channel_id` varchar(190) DEFAULT NULL,
  `access_token` text DEFAULT NULL,
  `refresh_token` text DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `scopes_granted` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`scopes_granted`)),
  `status` varchar(20) NOT NULL DEFAULT 'pending',
  `last_error` text DEFAULT NULL,
  `authorized_at` timestamp NULL DEFAULT NULL,
  `last_sync_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_device_metrics`
--

CREATE TABLE `l6_device_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED DEFAULT NULL,
  `channel_code` varchar(8) NOT NULL,
  `captured_on` date NOT NULL,
  `device_type` varchar(32) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `engaged_views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_experiments`
--

CREATE TABLE `l6_experiments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(190) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `hypothesis` text NOT NULL,
  `baseline_desc` varchar(255) DEFAULT NULL,
  `variant_desc` varchar(255) DEFAULT NULL,
  `starts_on` date DEFAULT NULL,
  `ends_on` date DEFAULT NULL,
  `min_sample` int(10) UNSIGNED NOT NULL DEFAULT 8,
  `primary_metric` varchar(64) DEFAULT NULL,
  `results` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`results`)),
  `conclusion` varchar(20) NOT NULL DEFAULT 'running',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_failed_jobs`
--

CREATE TABLE `l6_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_geography_metrics`
--

CREATE TABLE `l6_geography_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `window_start` date NOT NULL,
  `window_end` date NOT NULL,
  `country` varchar(16) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `average_view_duration_seconds` int(10) UNSIGNED DEFAULT NULL,
  `average_view_percentage` decimal(6,2) DEFAULT NULL,
  `subscribers_gained` bigint(20) DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_ingestion_receipts`
--

CREATE TABLE `l6_ingestion_receipts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `source_system` varchar(32) NOT NULL,
  `contract` varchar(96) NOT NULL,
  `event_id` varchar(191) NOT NULL,
  `dedupe_key` varchar(191) NOT NULL,
  `status` varchar(24) NOT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `received_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_jobs`
--

CREATE TABLE `l6_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_job_batches`
--

CREATE TABLE `l6_job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_learning_observations`
--

CREATE TABLE `l6_learning_observations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `kind` varchar(40) NOT NULL,
  `channel_code` varchar(8) DEFAULT NULL,
  `language` varchar(10) DEFAULT NULL,
  `topic` varchar(64) NOT NULL,
  `description` text NOT NULL,
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`data`)),
  `sample_size` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `confidence` decimal(5,2) NOT NULL DEFAULT 0.00,
  `status` varchar(20) NOT NULL DEFAULT 'new',
  `observed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_migrations`
--

CREATE TABLE `l6_migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_password_reset_tokens`
--

CREATE TABLE `l6_password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_playback_location_metrics`
--

CREATE TABLE `l6_playback_location_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `captured_on` date NOT NULL,
  `playback_location_type` varchar(64) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_quota_usage`
--

CREATE TABLE `l6_quota_usage` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `api` varchar(32) NOT NULL,
  `usage_date` date NOT NULL,
  `units_used` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_reach_metrics`
--

CREATE TABLE `l6_reach_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `youtube_video_id` varchar(64) NOT NULL,
  `captured_on` date NOT NULL,
  `thumbnail_impressions` bigint(20) UNSIGNED DEFAULT NULL,
  `thumbnail_impressions_ctr` decimal(6,3) DEFAULT NULL,
  `source_report_id` varchar(64) DEFAULT NULL,
  `replaces_report_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_recommendations`
--

CREATE TABLE `l6_recommendations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `strategy_key` varchar(64) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `scope` varchar(120) DEFAULT NULL,
  `problem` text NOT NULL,
  `observation` text NOT NULL,
  `evidence` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`evidence`)),
  `hypothesis` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`hypothesis`)),
  `action` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`action`)),
  `sample_size` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `confidence` decimal(5,2) NOT NULL DEFAULT 0.00,
  `status` varchar(20) NOT NULL DEFAULT 'draft',
  `version` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `evaluation` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`evaluation`)),
  `approved_at` timestamp NULL DEFAULT NULL,
  `applied_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `revoked_at` timestamp NULL DEFAULT NULL,
  `revocation_reason` varchar(190) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_recommendation_evaluations`
--

CREATE TABLE `l6_recommendation_evaluations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `baseline` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`baseline`)),
  `variant` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`variant`)),
  `period_start` date DEFAULT NULL,
  `period_end` date DEFAULT NULL,
  `result` varchar(20) NOT NULL DEFAULT 'pending',
  `metrics` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metrics`)),
  `measured_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_reporting_jobs`
--

CREATE TABLE `l6_reporting_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `report_type_id` varchar(64) NOT NULL,
  `external_job_id` varchar(64) NOT NULL,
  `name` varchar(190) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `last_checked_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_reporting_reports`
--

CREATE TABLE `l6_reporting_reports` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `reporting_job_id` bigint(20) UNSIGNED NOT NULL,
  `external_report_id` varchar(64) NOT NULL,
  `start_time` timestamp NULL DEFAULT NULL,
  `end_time` timestamp NULL DEFAULT NULL,
  `api_create_time` timestamp NULL DEFAULT NULL,
  `downloaded_at` timestamp NULL DEFAULT NULL,
  `file_path` varchar(500) DEFAULT NULL,
  `rows_imported` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `is_backfill` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_retention_points`
--

CREATE TABLE `l6_retention_points` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `captured_on` date NOT NULL,
  `elapsed_ratio_bucket` tinyint(3) UNSIGNED NOT NULL,
  `audience_watch_ratio` decimal(8,5) DEFAULT NULL,
  `relative_retention_performance` decimal(8,5) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_social_attribution_events`
--

CREATE TABLE `l6_social_attribution_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `dedupe_key` varchar(191) NOT NULL,
  `source_system` varchar(32) NOT NULL,
  `contract_version` varchar(64) NOT NULL,
  `event_type` varchar(64) NOT NULL,
  `platform` varchar(32) DEFAULT NULL,
  `campaign_id` varchar(64) DEFAULT NULL,
  `content_id` varchar(64) DEFAULT NULL,
  `metric_date` date DEFAULT NULL,
  `metric_type` varchar(64) NOT NULL,
  `metric_value` decimal(20,4) NOT NULL DEFAULT 0.0000,
  `collected_at` timestamp NULL DEFAULT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`payload`)),
  `provenance` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`provenance`)),
  `ingested_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_state`
--

CREATE TABLE `l6_state` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(190) NOT NULL,
  `value` text DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_strategy_feedback`
--

CREATE TABLE `l6_strategy_feedback` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `strategy_key` varchar(64) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `contract_version` varchar(64) NOT NULL,
  `payload_hash` varchar(64) NOT NULL,
  `event` varchar(16) NOT NULL,
  `l2_content_id` varchar(190) DEFAULT NULL,
  `l2_content_type` varchar(32) DEFAULT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`payload`)),
  `event_payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`event_payload`)),
  `l2_occurred_at` timestamp NULL DEFAULT NULL,
  `received_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `source` varchar(64) DEFAULT NULL,
  `actor` varchar(64) DEFAULT NULL,
  `event_key` varchar(64) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_system_runs`
--

CREATE TABLE `l6_system_runs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_uuid` varchar(36) NOT NULL,
  `component` varchar(64) NOT NULL,
  `channel_code` varchar(8) DEFAULT NULL,
  `trigger` varchar(32) NOT NULL DEFAULT 'scheduler',
  `status` varchar(24) NOT NULL DEFAULT 'queued',
  `attempt` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `scheduled_for` timestamp NULL DEFAULT NULL,
  `started_at` timestamp NULL DEFAULT NULL,
  `finished_at` timestamp NULL DEFAULT NULL,
  `next_due_at` timestamp NULL DEFAULT NULL,
  `duration_ms` int(10) UNSIGNED DEFAULT NULL,
  `error_code` varchar(64) DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_thumbnail_analyses`
--

CREATE TABLE `l6_thumbnail_analyses` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `width` int(10) UNSIGNED DEFAULT NULL,
  `height` int(10) UNSIGNED DEFAULT NULL,
  `aspect_ratio` decimal(8,4) DEFAULT NULL,
  `metrics` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metrics`)),
  `downscale_scores` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`downscale_scores`)),
  `ocr_text` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`ocr_text`)),
  `score` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`score`)),
  `analyzer_version` varchar(16) NOT NULL DEFAULT '1.0',
  `analyzed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_traffic_source_metrics`
--

CREATE TABLE `l6_traffic_source_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `captured_on` date NOT NULL,
  `traffic_source_type` varchar(64) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_users`
--

CREATE TABLE `l6_users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_videos`
--

CREATE TABLE `l6_videos` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `narration_job_id` bigint(20) UNSIGNED DEFAULT NULL,
  `pipeline_run_id` bigint(20) UNSIGNED DEFAULT NULL,
  `offer_id` bigint(20) UNSIGNED DEFAULT NULL,
  `channel_code` varchar(8) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `youtube_video_id` varchar(64) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `duration_seconds` int(10) UNSIGNED DEFAULT NULL,
  `features` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`features`)),
  `first_seen_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_video_analyses`
--

CREATE TABLE `l6_video_analyses` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `technical` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`technical`)),
  `editorial` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`editorial`)),
  `score` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`score`)),
  `analyzer_version` varchar(16) NOT NULL DEFAULT '1.0',
  `analyzed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_video_scores`
--

CREATE TABLE `l6_video_scores` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `score_key` varchar(64) NOT NULL,
  `value` decimal(8,2) NOT NULL,
  `factors` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`factors`)),
  `weights` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`weights`)),
  `version` varchar(16) NOT NULL DEFAULT '1.0',
  `basis` varchar(255) NOT NULL DEFAULT 'calculated',
  `calculated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `l6_action_audits`
--
ALTER TABLE `l6_action_audits`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_action_audit_idem` (`recommendation_id`,`contract_version`,`payload_hash`,`action`),
  ADD KEY `l6_action_audits_recommendation_id_index` (`recommendation_id`);

--
-- Index pour la table `l6_analytics_snapshots`
--
ALTER TABLE `l6_analytics_snapshots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_analytics_snapshots_video_id_captured_on_unique` (`video_id`,`captured_on`),
  ADD KEY `l6_analytics_snapshots_video_id_index` (`video_id`),
  ADD KEY `l6_analytics_snapshots_captured_on_index` (`captured_on`);

--
-- Index pour la table `l6_api_events`
--
ALTER TABLE `l6_api_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_api_events_scope_index` (`scope`);

--
-- Index pour la table `l6_channel_connections`
--
ALTER TABLE `l6_channel_connections`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_channel_connections_channel_code_unique` (`channel_code`),
  ADD KEY `l6_channel_connections_youtube_channel_id_index` (`youtube_channel_id`),
  ADD KEY `l6_channel_connections_status_index` (`status`);

--
-- Index pour la table `l6_device_metrics`
--
ALTER TABLE `l6_device_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_device_unique` (`video_id`,`channel_code`,`captured_on`,`device_type`),
  ADD KEY `l6_device_metrics_video_id_index` (`video_id`),
  ADD KEY `l6_device_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_device_metrics_captured_on_index` (`captured_on`),
  ADD KEY `l6_device_metrics_device_type_index` (`device_type`);

--
-- Index pour la table `l6_experiments`
--
ALTER TABLE `l6_experiments`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l6_failed_jobs`
--
ALTER TABLE `l6_failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_failed_jobs_uuid_unique` (`uuid`);

--
-- Index pour la table `l6_geography_metrics`
--
ALTER TABLE `l6_geography_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_geo_unique` (`channel_code`,`window_start`,`window_end`,`country`),
  ADD KEY `l6_geography_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_geography_metrics_window_start_index` (`window_start`),
  ADD KEY `l6_geography_metrics_window_end_index` (`window_end`),
  ADD KEY `l6_geography_metrics_country_index` (`country`);

--
-- Index pour la table `l6_ingestion_receipts`
--
ALTER TABLE `l6_ingestion_receipts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_ingestion_receipts_dedupe_key_unique` (`dedupe_key`),
  ADD KEY `l6_ingestion_receipts_source_system_index` (`source_system`),
  ADD KEY `l6_ingestion_receipts_contract_index` (`contract`),
  ADD KEY `l6_ingestion_receipts_event_id_index` (`event_id`),
  ADD KEY `l6_ingestion_receipts_status_index` (`status`);

--
-- Index pour la table `l6_jobs`
--
ALTER TABLE `l6_jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_jobs_queue_index` (`queue`);

--
-- Index pour la table `l6_job_batches`
--
ALTER TABLE `l6_job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l6_learning_observations`
--
ALTER TABLE `l6_learning_observations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_learning_observations_kind_index` (`kind`),
  ADD KEY `l6_learning_observations_channel_code_index` (`channel_code`),
  ADD KEY `l6_learning_observations_language_index` (`language`),
  ADD KEY `l6_learning_observations_topic_index` (`topic`);

--
-- Index pour la table `l6_migrations`
--
ALTER TABLE `l6_migrations`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l6_password_reset_tokens`
--
ALTER TABLE `l6_password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Index pour la table `l6_playback_location_metrics`
--
ALTER TABLE `l6_playback_location_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_playback_unique` (`channel_code`,`captured_on`,`playback_location_type`),
  ADD KEY `l6_playback_location_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_playback_location_metrics_captured_on_index` (`captured_on`),
  ADD KEY `l6_playback_location_metrics_playback_location_type_index` (`playback_location_type`);

--
-- Index pour la table `l6_quota_usage`
--
ALTER TABLE `l6_quota_usage`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_quota_unique` (`channel_code`,`api`,`usage_date`),
  ADD KEY `l6_quota_usage_channel_code_index` (`channel_code`),
  ADD KEY `l6_quota_usage_api_index` (`api`),
  ADD KEY `l6_quota_usage_usage_date_index` (`usage_date`);

--
-- Index pour la table `l6_reach_metrics`
--
ALTER TABLE `l6_reach_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_reach_unique` (`channel_code`,`youtube_video_id`,`captured_on`),
  ADD KEY `l6_reach_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_reach_metrics_youtube_video_id_index` (`youtube_video_id`),
  ADD KEY `l6_reach_metrics_captured_on_index` (`captured_on`);

--
-- Index pour la table `l6_recommendations`
--
ALTER TABLE `l6_recommendations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_recommendations_strategy_key_index` (`strategy_key`),
  ADD KEY `l6_recommendations_language_index` (`language`),
  ADD KEY `l6_recommendations_status_index` (`status`),
  ADD KEY `l6_recommendations_expires_at_index` (`expires_at`),
  ADD KEY `l6_recommendations_revoked_at_index` (`revoked_at`);

--
-- Index pour la table `l6_recommendation_evaluations`
--
ALTER TABLE `l6_recommendation_evaluations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_recommendation_evaluations_recommendation_id_index` (`recommendation_id`);

--
-- Index pour la table `l6_reporting_jobs`
--
ALTER TABLE `l6_reporting_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_reporting_jobs_external_job_id_unique` (`external_job_id`),
  ADD KEY `l6_reporting_jobs_channel_code_index` (`channel_code`),
  ADD KEY `l6_reporting_jobs_report_type_id_index` (`report_type_id`);

--
-- Index pour la table `l6_reporting_reports`
--
ALTER TABLE `l6_reporting_reports`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_reporting_reports_external_report_id_unique` (`external_report_id`),
  ADD KEY `l6_reporting_reports_reporting_job_id_index` (`reporting_job_id`);

--
-- Index pour la table `l6_retention_points`
--
ALTER TABLE `l6_retention_points`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_retention_unique` (`video_id`,`captured_on`,`elapsed_ratio_bucket`),
  ADD KEY `l6_retention_points_video_id_index` (`video_id`),
  ADD KEY `l6_retention_points_captured_on_index` (`captured_on`);

--
-- Index pour la table `l6_social_attribution_events`
--
ALTER TABLE `l6_social_attribution_events`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_social_attribution_events_dedupe_key_unique` (`dedupe_key`),
  ADD KEY `l6_social_attribution_events_source_system_index` (`source_system`),
  ADD KEY `l6_social_attribution_events_contract_version_index` (`contract_version`),
  ADD KEY `l6_social_attribution_events_event_type_index` (`event_type`),
  ADD KEY `l6_social_attribution_events_platform_index` (`platform`),
  ADD KEY `l6_social_attribution_events_campaign_id_index` (`campaign_id`),
  ADD KEY `l6_social_attribution_events_content_id_index` (`content_id`),
  ADD KEY `l6_social_attribution_events_metric_date_index` (`metric_date`),
  ADD KEY `l6_social_attribution_events_metric_type_index` (`metric_type`);

--
-- Index pour la table `l6_state`
--
ALTER TABLE `l6_state`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_state_key_unique` (`key`);

--
-- Index pour la table `l6_strategy_feedback`
--
ALTER TABLE `l6_strategy_feedback`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_strategy_feedback_event_key_unique` (`event_key`),
  ADD KEY `l6_feedback_lookup` (`recommendation_id`,`contract_version`,`payload_hash`),
  ADD KEY `l6_strategy_feedback_recommendation_id_index` (`recommendation_id`);

--
-- Index pour la table `l6_system_runs`
--
ALTER TABLE `l6_system_runs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_system_runs_run_uuid_unique` (`run_uuid`),
  ADD KEY `l6_system_runs_component_channel_code_status_index` (`component`,`channel_code`,`status`),
  ADD KEY `l6_system_runs_component_index` (`component`),
  ADD KEY `l6_system_runs_channel_code_index` (`channel_code`),
  ADD KEY `l6_system_runs_status_index` (`status`),
  ADD KEY `l6_system_runs_scheduled_for_index` (`scheduled_for`);

--
-- Index pour la table `l6_thumbnail_analyses`
--
ALTER TABLE `l6_thumbnail_analyses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_thumbnail_analyses_video_id_index` (`video_id`);

--
-- Index pour la table `l6_traffic_source_metrics`
--
ALTER TABLE `l6_traffic_source_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_traffic_unique` (`channel_code`,`captured_on`,`traffic_source_type`),
  ADD KEY `l6_traffic_source_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_traffic_source_metrics_captured_on_index` (`captured_on`),
  ADD KEY `l6_traffic_source_metrics_traffic_source_type_index` (`traffic_source_type`);

--
-- Index pour la table `l6_users`
--
ALTER TABLE `l6_users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_users_email_unique` (`email`);

--
-- Index pour la table `l6_videos`
--
ALTER TABLE `l6_videos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_videos_upload_id_unique` (`upload_id`),
  ADD KEY `l6_videos_narration_job_id_index` (`narration_job_id`),
  ADD KEY `l6_videos_pipeline_run_id_index` (`pipeline_run_id`),
  ADD KEY `l6_videos_offer_id_index` (`offer_id`),
  ADD KEY `l6_videos_channel_code_index` (`channel_code`),
  ADD KEY `l6_videos_youtube_video_id_index` (`youtube_video_id`),
  ADD KEY `l6_videos_published_at_index` (`published_at`);

--
-- Index pour la table `l6_video_analyses`
--
ALTER TABLE `l6_video_analyses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_video_analyses_video_id_index` (`video_id`);

--
-- Index pour la table `l6_video_scores`
--
ALTER TABLE `l6_video_scores`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_score_unique` (`video_id`,`score_key`,`version`),
  ADD KEY `l6_video_scores_video_id_index` (`video_id`),
  ADD KEY `l6_video_scores_score_key_index` (`score_key`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `l6_action_audits`
--
ALTER TABLE `l6_action_audits`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_analytics_snapshots`
--
ALTER TABLE `l6_analytics_snapshots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_api_events`
--
ALTER TABLE `l6_api_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_channel_connections`
--
ALTER TABLE `l6_channel_connections`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_device_metrics`
--
ALTER TABLE `l6_device_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_experiments`
--
ALTER TABLE `l6_experiments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_failed_jobs`
--
ALTER TABLE `l6_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_geography_metrics`
--
ALTER TABLE `l6_geography_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_ingestion_receipts`
--
ALTER TABLE `l6_ingestion_receipts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_jobs`
--
ALTER TABLE `l6_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_learning_observations`
--
ALTER TABLE `l6_learning_observations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_migrations`
--
ALTER TABLE `l6_migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_playback_location_metrics`
--
ALTER TABLE `l6_playback_location_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_quota_usage`
--
ALTER TABLE `l6_quota_usage`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_reach_metrics`
--
ALTER TABLE `l6_reach_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_recommendations`
--
ALTER TABLE `l6_recommendations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_recommendation_evaluations`
--
ALTER TABLE `l6_recommendation_evaluations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_reporting_jobs`
--
ALTER TABLE `l6_reporting_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_reporting_reports`
--
ALTER TABLE `l6_reporting_reports`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_retention_points`
--
ALTER TABLE `l6_retention_points`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_social_attribution_events`
--
ALTER TABLE `l6_social_attribution_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_state`
--
ALTER TABLE `l6_state`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_strategy_feedback`
--
ALTER TABLE `l6_strategy_feedback`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_system_runs`
--
ALTER TABLE `l6_system_runs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_thumbnail_analyses`
--
ALTER TABLE `l6_thumbnail_analyses`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_traffic_source_metrics`
--
ALTER TABLE `l6_traffic_source_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_users`
--
ALTER TABLE `l6_users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_videos`
--
ALTER TABLE `l6_videos`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_video_analyses`
--
ALTER TABLE `l6_video_analyses`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_video_scores`
--
ALTER TABLE `l6_video_scores`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;
--
-- Base de données : `joboffers_l6_phase62_test`
--
CREATE DATABASE IF NOT EXISTS `joboffers_l6_phase62_test` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `joboffers_l6_phase62_test`;

-- --------------------------------------------------------

--
-- Structure de la table `l6_action_audits`
--

CREATE TABLE `l6_action_audits` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `strategy_key` varchar(64) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `target_system` varchar(8) NOT NULL DEFAULT 'L2',
  `action` varchar(24) NOT NULL,
  `status_before` varchar(20) NOT NULL,
  `status_after` varchar(20) NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`payload`)),
  `payload_hash` varchar(64) NOT NULL,
  `contract_version` varchar(40) NOT NULL DEFAULT 'ytautomation.l6.strategies/v1',
  `actor` varchar(64) NOT NULL DEFAULT 'operator',
  `result` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_analytics_snapshots`
--

CREATE TABLE `l6_analytics_snapshots` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `captured_on` date NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `engaged_views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `average_view_duration_seconds` int(10) UNSIGNED DEFAULT NULL,
  `average_view_percentage` decimal(6,2) DEFAULT NULL,
  `likes` bigint(20) UNSIGNED DEFAULT NULL,
  `comments` bigint(20) UNSIGNED DEFAULT NULL,
  `shares` bigint(20) UNSIGNED DEFAULT NULL,
  `subscribers_gained` int(10) UNSIGNED DEFAULT NULL,
  `subscribers_lost` int(10) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_api_events`
--

CREATE TABLE `l6_api_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `scope` varchar(64) NOT NULL,
  `event` varchar(64) NOT NULL,
  `http_status` int(10) UNSIGNED DEFAULT NULL,
  `context` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_channel_connections`
--

CREATE TABLE `l6_channel_connections` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `google_project_id` varchar(190) DEFAULT NULL,
  `client_id` text DEFAULT NULL,
  `client_secret` text DEFAULT NULL,
  `youtube_channel_id` varchar(190) DEFAULT NULL,
  `access_token` text DEFAULT NULL,
  `refresh_token` text DEFAULT NULL,
  `token_expires_at` timestamp NULL DEFAULT NULL,
  `scopes_granted` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`scopes_granted`)),
  `status` varchar(20) NOT NULL DEFAULT 'pending',
  `last_error` text DEFAULT NULL,
  `authorized_at` timestamp NULL DEFAULT NULL,
  `last_sync_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_device_metrics`
--

CREATE TABLE `l6_device_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED DEFAULT NULL,
  `channel_code` varchar(8) NOT NULL,
  `captured_on` date NOT NULL,
  `device_type` varchar(32) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `engaged_views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_experiments`
--

CREATE TABLE `l6_experiments` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(190) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `hypothesis` text NOT NULL,
  `baseline_desc` varchar(255) DEFAULT NULL,
  `variant_desc` varchar(255) DEFAULT NULL,
  `starts_on` date DEFAULT NULL,
  `ends_on` date DEFAULT NULL,
  `min_sample` int(10) UNSIGNED NOT NULL DEFAULT 8,
  `primary_metric` varchar(64) DEFAULT NULL,
  `results` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`results`)),
  `conclusion` varchar(20) NOT NULL DEFAULT 'running',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_failed_jobs`
--

CREATE TABLE `l6_failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_geography_metrics`
--

CREATE TABLE `l6_geography_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `window_start` date NOT NULL,
  `window_end` date NOT NULL,
  `country` varchar(16) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `average_view_duration_seconds` int(10) UNSIGNED DEFAULT NULL,
  `average_view_percentage` decimal(6,2) DEFAULT NULL,
  `subscribers_gained` bigint(20) DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_ingestion_receipts`
--

CREATE TABLE `l6_ingestion_receipts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `source_system` varchar(32) NOT NULL,
  `contract` varchar(96) NOT NULL,
  `event_id` varchar(191) NOT NULL,
  `dedupe_key` varchar(191) NOT NULL,
  `status` varchar(24) NOT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `received_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_jobs`
--

CREATE TABLE `l6_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_job_batches`
--

CREATE TABLE `l6_job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_learning_observations`
--

CREATE TABLE `l6_learning_observations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `kind` varchar(40) NOT NULL,
  `channel_code` varchar(8) DEFAULT NULL,
  `language` varchar(10) DEFAULT NULL,
  `topic` varchar(64) NOT NULL,
  `description` text NOT NULL,
  `data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`data`)),
  `sample_size` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `confidence` decimal(5,2) NOT NULL DEFAULT 0.00,
  `status` varchar(20) NOT NULL DEFAULT 'new',
  `observed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_migrations`
--

CREATE TABLE `l6_migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_password_reset_tokens`
--

CREATE TABLE `l6_password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_playback_location_metrics`
--

CREATE TABLE `l6_playback_location_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `captured_on` date NOT NULL,
  `playback_location_type` varchar(64) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_quota_usage`
--

CREATE TABLE `l6_quota_usage` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `api` varchar(32) NOT NULL,
  `usage_date` date NOT NULL,
  `units_used` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_reach_metrics`
--

CREATE TABLE `l6_reach_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `youtube_video_id` varchar(64) NOT NULL,
  `captured_on` date NOT NULL,
  `thumbnail_impressions` bigint(20) UNSIGNED DEFAULT NULL,
  `thumbnail_impressions_ctr` decimal(6,3) DEFAULT NULL,
  `source_report_id` varchar(64) DEFAULT NULL,
  `replaces_report_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_recommendations`
--

CREATE TABLE `l6_recommendations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `strategy_key` varchar(64) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `scope` varchar(120) DEFAULT NULL,
  `problem` text NOT NULL,
  `observation` text NOT NULL,
  `evidence` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`evidence`)),
  `hypothesis` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`hypothesis`)),
  `action` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`action`)),
  `sample_size` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `confidence` decimal(5,2) NOT NULL DEFAULT 0.00,
  `status` varchar(20) NOT NULL DEFAULT 'draft',
  `version` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `evaluation` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`evaluation`)),
  `approved_at` timestamp NULL DEFAULT NULL,
  `applied_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `revoked_at` timestamp NULL DEFAULT NULL,
  `revocation_reason` varchar(190) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_recommendation_evaluations`
--

CREATE TABLE `l6_recommendation_evaluations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `baseline` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`baseline`)),
  `variant` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`variant`)),
  `period_start` date DEFAULT NULL,
  `period_end` date DEFAULT NULL,
  `result` varchar(20) NOT NULL DEFAULT 'pending',
  `metrics` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metrics`)),
  `measured_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_reporting_jobs`
--

CREATE TABLE `l6_reporting_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `report_type_id` varchar(64) NOT NULL,
  `external_job_id` varchar(64) NOT NULL,
  `name` varchar(190) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `last_checked_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_reporting_reports`
--

CREATE TABLE `l6_reporting_reports` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `reporting_job_id` bigint(20) UNSIGNED NOT NULL,
  `external_report_id` varchar(64) NOT NULL,
  `start_time` timestamp NULL DEFAULT NULL,
  `end_time` timestamp NULL DEFAULT NULL,
  `api_create_time` timestamp NULL DEFAULT NULL,
  `downloaded_at` timestamp NULL DEFAULT NULL,
  `file_path` varchar(500) DEFAULT NULL,
  `rows_imported` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `is_backfill` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_retention_points`
--

CREATE TABLE `l6_retention_points` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `captured_on` date NOT NULL,
  `elapsed_ratio_bucket` tinyint(3) UNSIGNED NOT NULL,
  `audience_watch_ratio` decimal(8,5) DEFAULT NULL,
  `relative_retention_performance` decimal(8,5) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_social_attribution_events`
--

CREATE TABLE `l6_social_attribution_events` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `dedupe_key` varchar(191) NOT NULL,
  `source_system` varchar(32) NOT NULL,
  `contract_version` varchar(64) NOT NULL,
  `event_type` varchar(64) NOT NULL,
  `platform` varchar(32) DEFAULT NULL,
  `campaign_id` varchar(64) DEFAULT NULL,
  `content_id` varchar(64) DEFAULT NULL,
  `metric_date` date DEFAULT NULL,
  `metric_type` varchar(64) NOT NULL,
  `metric_value` decimal(20,4) NOT NULL DEFAULT 0.0000,
  `collected_at` timestamp NULL DEFAULT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`payload`)),
  `provenance` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`provenance`)),
  `ingested_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_state`
--

CREATE TABLE `l6_state` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `key` varchar(190) NOT NULL,
  `value` text DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_strategy_feedback`
--

CREATE TABLE `l6_strategy_feedback` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recommendation_id` bigint(20) UNSIGNED NOT NULL,
  `strategy_key` varchar(64) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `contract_version` varchar(64) NOT NULL,
  `payload_hash` varchar(64) NOT NULL,
  `event` varchar(16) NOT NULL,
  `l2_content_id` varchar(190) DEFAULT NULL,
  `l2_content_type` varchar(32) DEFAULT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`payload`)),
  `event_payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`event_payload`)),
  `l2_occurred_at` timestamp NULL DEFAULT NULL,
  `received_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `source` varchar(64) DEFAULT NULL,
  `actor` varchar(64) DEFAULT NULL,
  `event_key` varchar(64) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_system_runs`
--

CREATE TABLE `l6_system_runs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `run_uuid` varchar(36) NOT NULL,
  `component` varchar(64) NOT NULL,
  `channel_code` varchar(8) DEFAULT NULL,
  `trigger` varchar(32) NOT NULL DEFAULT 'scheduler',
  `status` varchar(24) NOT NULL DEFAULT 'queued',
  `attempt` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `scheduled_for` timestamp NULL DEFAULT NULL,
  `started_at` timestamp NULL DEFAULT NULL,
  `finished_at` timestamp NULL DEFAULT NULL,
  `next_due_at` timestamp NULL DEFAULT NULL,
  `duration_ms` int(10) UNSIGNED DEFAULT NULL,
  `error_code` varchar(64) DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  `meta` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`meta`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_thumbnail_analyses`
--

CREATE TABLE `l6_thumbnail_analyses` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `width` int(10) UNSIGNED DEFAULT NULL,
  `height` int(10) UNSIGNED DEFAULT NULL,
  `aspect_ratio` decimal(8,4) DEFAULT NULL,
  `metrics` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`metrics`)),
  `downscale_scores` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`downscale_scores`)),
  `ocr_text` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`ocr_text`)),
  `score` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`score`)),
  `analyzer_version` varchar(16) NOT NULL DEFAULT '1.0',
  `analyzed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_traffic_source_metrics`
--

CREATE TABLE `l6_traffic_source_metrics` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `channel_code` varchar(8) NOT NULL,
  `captured_on` date NOT NULL,
  `traffic_source_type` varchar(64) NOT NULL,
  `views` bigint(20) UNSIGNED DEFAULT NULL,
  `estimated_minutes_watched` bigint(20) UNSIGNED DEFAULT NULL,
  `raw` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`raw`)),
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_users`
--

CREATE TABLE `l6_users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_videos`
--

CREATE TABLE `l6_videos` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `upload_id` bigint(20) UNSIGNED NOT NULL,
  `narration_job_id` bigint(20) UNSIGNED DEFAULT NULL,
  `pipeline_run_id` bigint(20) UNSIGNED DEFAULT NULL,
  `offer_id` bigint(20) UNSIGNED DEFAULT NULL,
  `channel_code` varchar(8) NOT NULL,
  `language` varchar(10) DEFAULT NULL,
  `youtube_video_id` varchar(64) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `thumbnail_path` varchar(500) DEFAULT NULL,
  `published_at` timestamp NULL DEFAULT NULL,
  `duration_seconds` int(10) UNSIGNED DEFAULT NULL,
  `features` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`features`)),
  `first_seen_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_video_analyses`
--

CREATE TABLE `l6_video_analyses` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `technical` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`technical`)),
  `editorial` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`editorial`)),
  `score` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`score`)),
  `analyzer_version` varchar(16) NOT NULL DEFAULT '1.0',
  `analyzed_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Structure de la table `l6_video_scores`
--

CREATE TABLE `l6_video_scores` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `video_id` bigint(20) UNSIGNED NOT NULL,
  `score_key` varchar(64) NOT NULL,
  `value` decimal(8,2) NOT NULL,
  `factors` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`factors`)),
  `weights` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`weights`)),
  `version` varchar(16) NOT NULL DEFAULT '1.0',
  `basis` varchar(255) NOT NULL DEFAULT 'calculated',
  `calculated_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `l6_action_audits`
--
ALTER TABLE `l6_action_audits`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_action_audit_idem` (`recommendation_id`,`contract_version`,`payload_hash`,`action`),
  ADD KEY `l6_action_audits_recommendation_id_index` (`recommendation_id`);

--
-- Index pour la table `l6_analytics_snapshots`
--
ALTER TABLE `l6_analytics_snapshots`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_analytics_snapshots_video_id_captured_on_unique` (`video_id`,`captured_on`),
  ADD KEY `l6_analytics_snapshots_video_id_index` (`video_id`),
  ADD KEY `l6_analytics_snapshots_captured_on_index` (`captured_on`);

--
-- Index pour la table `l6_api_events`
--
ALTER TABLE `l6_api_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_api_events_scope_index` (`scope`);

--
-- Index pour la table `l6_channel_connections`
--
ALTER TABLE `l6_channel_connections`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_channel_connections_channel_code_unique` (`channel_code`),
  ADD KEY `l6_channel_connections_youtube_channel_id_index` (`youtube_channel_id`),
  ADD KEY `l6_channel_connections_status_index` (`status`);

--
-- Index pour la table `l6_device_metrics`
--
ALTER TABLE `l6_device_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_device_unique` (`video_id`,`channel_code`,`captured_on`,`device_type`),
  ADD KEY `l6_device_metrics_video_id_index` (`video_id`),
  ADD KEY `l6_device_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_device_metrics_captured_on_index` (`captured_on`),
  ADD KEY `l6_device_metrics_device_type_index` (`device_type`);

--
-- Index pour la table `l6_experiments`
--
ALTER TABLE `l6_experiments`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l6_failed_jobs`
--
ALTER TABLE `l6_failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_failed_jobs_uuid_unique` (`uuid`);

--
-- Index pour la table `l6_geography_metrics`
--
ALTER TABLE `l6_geography_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_geo_unique` (`channel_code`,`window_start`,`window_end`,`country`),
  ADD KEY `l6_geography_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_geography_metrics_window_start_index` (`window_start`),
  ADD KEY `l6_geography_metrics_window_end_index` (`window_end`),
  ADD KEY `l6_geography_metrics_country_index` (`country`);

--
-- Index pour la table `l6_ingestion_receipts`
--
ALTER TABLE `l6_ingestion_receipts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_ingestion_receipts_dedupe_key_unique` (`dedupe_key`),
  ADD KEY `l6_ingestion_receipts_source_system_index` (`source_system`),
  ADD KEY `l6_ingestion_receipts_contract_index` (`contract`),
  ADD KEY `l6_ingestion_receipts_event_id_index` (`event_id`),
  ADD KEY `l6_ingestion_receipts_status_index` (`status`);

--
-- Index pour la table `l6_jobs`
--
ALTER TABLE `l6_jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_jobs_queue_index` (`queue`);

--
-- Index pour la table `l6_job_batches`
--
ALTER TABLE `l6_job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l6_learning_observations`
--
ALTER TABLE `l6_learning_observations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_learning_observations_kind_index` (`kind`),
  ADD KEY `l6_learning_observations_channel_code_index` (`channel_code`),
  ADD KEY `l6_learning_observations_language_index` (`language`),
  ADD KEY `l6_learning_observations_topic_index` (`topic`);

--
-- Index pour la table `l6_migrations`
--
ALTER TABLE `l6_migrations`
  ADD PRIMARY KEY (`id`);

--
-- Index pour la table `l6_password_reset_tokens`
--
ALTER TABLE `l6_password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Index pour la table `l6_playback_location_metrics`
--
ALTER TABLE `l6_playback_location_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_playback_unique` (`channel_code`,`captured_on`,`playback_location_type`),
  ADD KEY `l6_playback_location_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_playback_location_metrics_captured_on_index` (`captured_on`),
  ADD KEY `l6_playback_location_metrics_playback_location_type_index` (`playback_location_type`);

--
-- Index pour la table `l6_quota_usage`
--
ALTER TABLE `l6_quota_usage`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_quota_unique` (`channel_code`,`api`,`usage_date`),
  ADD KEY `l6_quota_usage_channel_code_index` (`channel_code`),
  ADD KEY `l6_quota_usage_api_index` (`api`),
  ADD KEY `l6_quota_usage_usage_date_index` (`usage_date`);

--
-- Index pour la table `l6_reach_metrics`
--
ALTER TABLE `l6_reach_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_reach_unique` (`channel_code`,`youtube_video_id`,`captured_on`),
  ADD KEY `l6_reach_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_reach_metrics_youtube_video_id_index` (`youtube_video_id`),
  ADD KEY `l6_reach_metrics_captured_on_index` (`captured_on`);

--
-- Index pour la table `l6_recommendations`
--
ALTER TABLE `l6_recommendations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_recommendations_strategy_key_index` (`strategy_key`),
  ADD KEY `l6_recommendations_language_index` (`language`),
  ADD KEY `l6_recommendations_status_index` (`status`),
  ADD KEY `l6_recommendations_expires_at_index` (`expires_at`),
  ADD KEY `l6_recommendations_revoked_at_index` (`revoked_at`);

--
-- Index pour la table `l6_recommendation_evaluations`
--
ALTER TABLE `l6_recommendation_evaluations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_recommendation_evaluations_recommendation_id_index` (`recommendation_id`);

--
-- Index pour la table `l6_reporting_jobs`
--
ALTER TABLE `l6_reporting_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_reporting_jobs_external_job_id_unique` (`external_job_id`),
  ADD KEY `l6_reporting_jobs_channel_code_index` (`channel_code`),
  ADD KEY `l6_reporting_jobs_report_type_id_index` (`report_type_id`);

--
-- Index pour la table `l6_reporting_reports`
--
ALTER TABLE `l6_reporting_reports`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_reporting_reports_external_report_id_unique` (`external_report_id`),
  ADD KEY `l6_reporting_reports_reporting_job_id_index` (`reporting_job_id`);

--
-- Index pour la table `l6_retention_points`
--
ALTER TABLE `l6_retention_points`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_retention_unique` (`video_id`,`captured_on`,`elapsed_ratio_bucket`),
  ADD KEY `l6_retention_points_video_id_index` (`video_id`),
  ADD KEY `l6_retention_points_captured_on_index` (`captured_on`);

--
-- Index pour la table `l6_social_attribution_events`
--
ALTER TABLE `l6_social_attribution_events`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_social_attribution_events_dedupe_key_unique` (`dedupe_key`),
  ADD KEY `l6_social_attribution_events_source_system_index` (`source_system`),
  ADD KEY `l6_social_attribution_events_contract_version_index` (`contract_version`),
  ADD KEY `l6_social_attribution_events_event_type_index` (`event_type`),
  ADD KEY `l6_social_attribution_events_platform_index` (`platform`),
  ADD KEY `l6_social_attribution_events_campaign_id_index` (`campaign_id`),
  ADD KEY `l6_social_attribution_events_content_id_index` (`content_id`),
  ADD KEY `l6_social_attribution_events_metric_date_index` (`metric_date`),
  ADD KEY `l6_social_attribution_events_metric_type_index` (`metric_type`);

--
-- Index pour la table `l6_state`
--
ALTER TABLE `l6_state`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_state_key_unique` (`key`);

--
-- Index pour la table `l6_strategy_feedback`
--
ALTER TABLE `l6_strategy_feedback`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_strategy_feedback_event_key_unique` (`event_key`),
  ADD KEY `l6_feedback_lookup` (`recommendation_id`,`contract_version`,`payload_hash`),
  ADD KEY `l6_strategy_feedback_recommendation_id_index` (`recommendation_id`);

--
-- Index pour la table `l6_system_runs`
--
ALTER TABLE `l6_system_runs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_system_runs_run_uuid_unique` (`run_uuid`),
  ADD KEY `l6_system_runs_component_channel_code_status_index` (`component`,`channel_code`,`status`),
  ADD KEY `l6_system_runs_component_index` (`component`),
  ADD KEY `l6_system_runs_channel_code_index` (`channel_code`),
  ADD KEY `l6_system_runs_status_index` (`status`),
  ADD KEY `l6_system_runs_scheduled_for_index` (`scheduled_for`);

--
-- Index pour la table `l6_thumbnail_analyses`
--
ALTER TABLE `l6_thumbnail_analyses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_thumbnail_analyses_video_id_index` (`video_id`);

--
-- Index pour la table `l6_traffic_source_metrics`
--
ALTER TABLE `l6_traffic_source_metrics`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_traffic_unique` (`channel_code`,`captured_on`,`traffic_source_type`),
  ADD KEY `l6_traffic_source_metrics_channel_code_index` (`channel_code`),
  ADD KEY `l6_traffic_source_metrics_captured_on_index` (`captured_on`),
  ADD KEY `l6_traffic_source_metrics_traffic_source_type_index` (`traffic_source_type`);

--
-- Index pour la table `l6_users`
--
ALTER TABLE `l6_users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_users_email_unique` (`email`);

--
-- Index pour la table `l6_videos`
--
ALTER TABLE `l6_videos`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_videos_upload_id_unique` (`upload_id`),
  ADD KEY `l6_videos_narration_job_id_index` (`narration_job_id`),
  ADD KEY `l6_videos_pipeline_run_id_index` (`pipeline_run_id`),
  ADD KEY `l6_videos_offer_id_index` (`offer_id`),
  ADD KEY `l6_videos_channel_code_index` (`channel_code`),
  ADD KEY `l6_videos_youtube_video_id_index` (`youtube_video_id`),
  ADD KEY `l6_videos_published_at_index` (`published_at`);

--
-- Index pour la table `l6_video_analyses`
--
ALTER TABLE `l6_video_analyses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `l6_video_analyses_video_id_index` (`video_id`);

--
-- Index pour la table `l6_video_scores`
--
ALTER TABLE `l6_video_scores`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `l6_score_unique` (`video_id`,`score_key`,`version`),
  ADD KEY `l6_video_scores_video_id_index` (`video_id`),
  ADD KEY `l6_video_scores_score_key_index` (`score_key`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `l6_action_audits`
--
ALTER TABLE `l6_action_audits`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_analytics_snapshots`
--
ALTER TABLE `l6_analytics_snapshots`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_api_events`
--
ALTER TABLE `l6_api_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_channel_connections`
--
ALTER TABLE `l6_channel_connections`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_device_metrics`
--
ALTER TABLE `l6_device_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_experiments`
--
ALTER TABLE `l6_experiments`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_failed_jobs`
--
ALTER TABLE `l6_failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_geography_metrics`
--
ALTER TABLE `l6_geography_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_ingestion_receipts`
--
ALTER TABLE `l6_ingestion_receipts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_jobs`
--
ALTER TABLE `l6_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_learning_observations`
--
ALTER TABLE `l6_learning_observations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_migrations`
--
ALTER TABLE `l6_migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_playback_location_metrics`
--
ALTER TABLE `l6_playback_location_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_quota_usage`
--
ALTER TABLE `l6_quota_usage`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_reach_metrics`
--
ALTER TABLE `l6_reach_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_recommendations`
--
ALTER TABLE `l6_recommendations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_recommendation_evaluations`
--
ALTER TABLE `l6_recommendation_evaluations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_reporting_jobs`
--
ALTER TABLE `l6_reporting_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_reporting_reports`
--
ALTER TABLE `l6_reporting_reports`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_retention_points`
--
ALTER TABLE `l6_retention_points`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_social_attribution_events`
--
ALTER TABLE `l6_social_attribution_events`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_state`
--
ALTER TABLE `l6_state`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_strategy_feedback`
--
ALTER TABLE `l6_strategy_feedback`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_system_runs`
--
ALTER TABLE `l6_system_runs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_thumbnail_analyses`
--
ALTER TABLE `l6_thumbnail_analyses`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_traffic_source_metrics`
--
ALTER TABLE `l6_traffic_source_metrics`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_users`
--
ALTER TABLE `l6_users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_videos`
--
ALTER TABLE `l6_videos`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_video_analyses`
--
ALTER TABLE `l6_video_analyses`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `l6_video_scores`
--
ALTER TABLE `l6_video_scores`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
