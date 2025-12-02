-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 02, 2025 at 04:52 PM
-- Server version: 8.0.30
-- PHP Version: 8.1.10

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `sentimen_app`
--

-- --------------------------------------------------------

--
-- Table structure for table `datasets`
--

CREATE TABLE `datasets` (
  `id` int UNSIGNED NOT NULL,
  `user_id` int UNSIGNED DEFAULT NULL,
  `name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `storage_path` varchar(400) COLLATE utf8mb4_unicode_ci NOT NULL,
  `checksum` char(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kind` enum('train','test','raw') COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `n_rows` int DEFAULT NULL,
  `note` text COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `datasets`
--

INSERT INTO `datasets` (`id`, `user_id`, `name`, `storage_path`, `checksum`, `kind`, `n_rows`, `note`, `created_at`, `updated_at`) VALUES
(8, 1, 'all_weeks_labeled.csv', 'D:\\Skripsi\\apk\\uploads\\user_1\\20251010_005550_all_weeks_labeled.csv', 'e8e2afda96f1daf8ec8d0a4bd22057c5586815975678fff325d5308427c4567e', 'train', 2477, 'Upload dataset', '2025-10-09 17:55:50', '2025-10-09 17:55:50'),
(9, 1, 'dpr_labeledv2.csv', 'D:\\Skripsi\\apk\\uploads\\user_1\\20251010_005710_dpr_labeledv2.csv', 'a447ac09b6c3b4e2f51590d8792224edff81e18cfaded6f842dc06cd03470108', 'train', 990, 'Upload dataset', '2025-10-09 17:57:11', '2025-10-09 17:57:11'),
(10, 1, 'all_weeks_labeled_10pct.csv', 'D:\\Skripsi\\apk\\uploads\\user_1\\20251014_021320_all_weeks_labeled_10pct.csv', '8f4ec0c53ea021f9f67a561a19d0c01181e7742da8e551e8764d29d34be51b94', 'train', 248, 'Upload dataset', '2025-10-13 19:13:20', '2025-10-13 19:13:20'),
(11, 1, 'dpr_labeledv2.csv', 'D:\\Skripsi\\apk\\uploads\\user_1\\20251015_112743_dpr_labeledv2.csv', 'b08a8cf58645984c2626e833eb0100d7b2e1c2376356dc43be31697876b01572', 'train', 990, 'Upload dataset', '2025-10-15 04:27:44', '2025-10-15 04:27:44'),
(12, 1, 'all_weeks_labeled_10pct.csv', 'D:\\Skripsi\\apk\\uploads\\user_1\\20251015_113443_all_weeks_labeled_10pct.csv', 'c7213c6ddf220e25db0103bd767e278971c70a0be5f66ef2738b7c31dd116c9b', 'train', 248, 'Upload dataset', '2025-10-15 04:34:43', '2025-10-15 04:34:43'),
(13, 1, 'all_weeks_labeled.csv', 'D:\\Skripsi\\apk\\uploads\\user_1\\20251015_013921_all_weeks_labeled.csv', '394af1ced5f10b743422217bed5b4fc83c0bf3cf931c62f595af055c2482522d', 'train', 2477, 'Upload dataset', '2025-10-15 06:39:21', '2025-10-15 06:39:21'),
(14, 1, 'all_weeks_labeled.csv', 'D:\\Skripsi\\apk\\uploads\\user_1\\20251019_000210_all_weeks_labeled.csv', '28889b6c2cd384072f88ae315b3a480e9860b58d286874cddeccd4a2239e9b1b', 'train', 2477, 'Upload dataset', '2025-10-18 17:02:10', '2025-10-18 17:02:10'),
(15, 1, 'all_weeks_labeled_10pct.csv', 'D:\\Skripsi\\apk\\uploads\\user_1\\20251020_142415_all_weeks_labeled_10pct.csv', '04107e65ff52107060d580aaa271e75e0845bde1dc50c1fd6852e9324e6a0657', 'train', 248, 'Upload dataset', '2025-10-20 07:24:15', '2025-10-20 07:24:15'),
(16, 1, 'Dataset1.csv', 'D:\\Skripsi\\apk\\uploads\\user_1\\20251109_232946_Dataset1.csv', 'e5b7082115e3d56112f953d12d64e7c7718bc62435cc01fcef4fd9c688c18c65', 'train', 3222, 'Upload dataset', '2025-11-09 16:29:47', '2025-11-09 16:29:47'),
(17, 1, 'Dataset_September.csv', 'D:\\Skripsi\\apk\\uploads\\user_1\\20251110_085544_Dataset_September.csv', '1297983480dfa063d21f545793a13f7526cbd0d7bfad9b867be6e7d5a011de8f', 'train', 745, 'Upload dataset', '2025-11-10 01:55:44', '2025-11-10 01:55:44');

-- --------------------------------------------------------

--
-- Table structure for table `models_registry`
--

CREATE TABLE `models_registry` (
  `id` int NOT NULL,
  `user_id` int UNSIGNED DEFAULT NULL,
  `algo` enum('nb','svm') COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_path` varchar(400) COLLATE utf8mb4_unicode_ci NOT NULL,
  `params_json` longtext COLLATE utf8mb4_unicode_ci,
  `is_active` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `models_registry`
--

INSERT INTO `models_registry` (`id`, `user_id`, `algo`, `model_path`, `params_json`, `is_active`, `created_at`) VALUES
(1, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 11:26:16'),
(2, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-09 11:26:21'),
(3, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 16:44:55'),
(4, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-09 16:45:04'),
(5, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 16:45:10'),
(6, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-09 16:45:16'),
(7, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-09 16:45:19'),
(8, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-09 16:45:22'),
(9, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 16:45:28'),
(10, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 16:45:32'),
(11, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 16:45:36'),
(12, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 16:45:39'),
(13, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 16:45:42'),
(14, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 16:45:54'),
(15, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 16:45:58'),
(16, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-09 16:46:03'),
(17, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-09 16:46:06'),
(18, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-09 16:46:10'),
(19, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 17:29:08'),
(20, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-09 17:29:13'),
(21, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-09 17:29:24'),
(22, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-09 17:29:28'),
(23, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-10 01:27:12'),
(24, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-10 01:27:31'),
(25, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-10 01:37:05'),
(26, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-10 01:37:13'),
(27, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-10 01:37:22'),
(28, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-10 17:55:22'),
(29, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-10 17:55:34'),
(30, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-10 17:55:40'),
(31, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-10 17:56:58'),
(32, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-10 17:57:05'),
(33, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 11:37:17'),
(34, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 11:37:21'),
(35, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 11:40:21'),
(36, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 11:40:24'),
(37, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 14:34:20'),
(38, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 14:34:26'),
(39, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 14:34:39'),
(40, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 14:35:14'),
(41, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 16:28:57'),
(42, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 16:29:19'),
(43, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 16:29:21'),
(44, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 16:29:25'),
(45, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:02:57'),
(46, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:03:00'),
(47, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:03:05'),
(48, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:03:09'),
(49, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:03:14'),
(50, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:03:17'),
(51, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:09:46'),
(52, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 17:24:05'),
(53, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 17:26:39'),
(54, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 17:27:49'),
(55, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 17:28:55'),
(56, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 17:29:53'),
(57, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 17:30:21'),
(58, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:30:54'),
(59, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:31:38'),
(60, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:32:04'),
(61, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:32:43'),
(62, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:33:14'),
(63, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:36:38'),
(64, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:37:09'),
(65, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:44:47'),
(66, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:46:31'),
(67, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:48:23'),
(68, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-11 17:49:43'),
(69, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 17:54:22'),
(70, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 17:56:49'),
(71, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 17:57:02'),
(72, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 17:57:15'),
(73, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 17:57:28'),
(74, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 19:20:37'),
(75, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 19:29:04'),
(76, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 19:45:34'),
(77, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-11 19:49:42'),
(78, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-12 02:10:02'),
(79, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-12 02:11:41'),
(80, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-13 01:58:09'),
(81, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-14 03:02:41'),
(82, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-14 19:38:28'),
(83, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-14 19:38:44'),
(84, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-14 19:38:52'),
(85, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-14 19:38:59'),
(86, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-14 19:39:04'),
(87, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-14 19:39:29'),
(88, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-14 19:39:35'),
(89, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:17:54'),
(90, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:22:11'),
(91, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-17 13:22:42'),
(92, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-17 13:22:47'),
(93, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-17 13:22:52'),
(94, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:34:25'),
(95, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:35:20'),
(96, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:35:23'),
(97, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-17 13:35:27'),
(98, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:35:31'),
(99, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:35:56'),
(100, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:37:29'),
(101, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:37:32'),
(102, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:37:47'),
(103, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:41:16'),
(104, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:41:17'),
(105, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 13:43:56'),
(106, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 14:00:52'),
(107, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 14:01:13'),
(108, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 14:03:27'),
(109, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 14:03:30'),
(110, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 14:03:34'),
(111, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 14:03:43'),
(112, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 14:03:46'),
(113, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 14:20:14'),
(114, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 14:20:16'),
(115, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 15:23:08'),
(116, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 15:23:13'),
(117, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 18:59:35'),
(118, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 18:59:38'),
(119, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 18:59:41'),
(120, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 18:59:44'),
(121, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 18:59:47'),
(122, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-17 18:59:52'),
(123, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-17 18:59:59'),
(124, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 0, '2025-11-17 19:00:05'),
(125, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 0, '2025-11-18 00:53:54'),
(126, 1, 'svm', 'D:\\Skripsi\\apk\\models\\svm_model.pkl', '{\"algo\": \"svm\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"svm_params\": {\"epochs\": 8, \"lr\": 0.1, \"reg\": 0.0001}}', 1, '2025-11-18 00:54:00'),
(127, 1, 'nb', 'D:\\Skripsi\\apk\\models\\nb_model.pkl', '{\"algo\": \"nb\", \"max_features\": 20000, \"ngram_range\": [1, 2], \"alpha\": 1.0}', 1, '2025-11-18 02:11:47');

-- --------------------------------------------------------

--
-- Table structure for table `preprocess_results`
--

CREATE TABLE `preprocess_results` (
  `id` int UNSIGNED NOT NULL,
  `dataset_id` int UNSIGNED NOT NULL,
  `pipeline_version` varchar(32) NOT NULL,
  `path_xlsx` varchar(400) NOT NULL,
  `n_rows` int DEFAULT NULL,
  `counts_json` text,
  `seconds` double DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `preprocess_results`
--

INSERT INTO `preprocess_results` (`id`, `dataset_id`, `pipeline_version`, `path_xlsx`, `n_rows`, `counts_json`, `seconds`, `created_at`, `updated_at`) VALUES
(1, 10, 'pre-v1', 'D:\\Skripsi\\apk\\outputs\\preprocessed_ds10_20251015_104559.xlsx', 248, '{\"negatif\": 140, \"netral\": 91, \"positif\": 17}', 70.0077223999997, '2025-10-14 19:30:17', '2025-10-15 03:45:59'),
(2, 12, 'pre-v1', 'D:\\Skripsi\\apk\\outputs\\preprocessed_ds12_20251015_113726.xlsx', 248, '{\"negatif\": 140, \"netral\": 91, \"positif\": 17}', 156.19828360000247, '2025-10-15 04:37:33', '2025-10-15 04:37:33'),
(3, 11, 'pre-v1', 'D:\\Skripsi\\apk\\outputs\\preprocessed_ds11_20251015_114909.xlsx', 990, '{\"negatif\": 638, \"netral\": 240, \"positif\": 112}', 564.1686418999998, '2025-10-15 04:49:10', '2025-10-15 04:49:10'),
(6, 13, 'pre-v1', 'D:\\Skripsi\\apk\\outputs\\preprocessed_ds13_20251018_025715.xlsx', 2477, '{\"negatif\": 1400, \"netral\": 913, \"positif\": 164}', 386.8655304000131, '2025-10-17 19:57:16', '2025-10-17 19:57:16'),
(7, 14, 'pre-v1', 'D:\\Skripsi\\apk\\outputs\\preprocessed_ds14_20251117_212947.xlsx', 2472, '{\"negatif\": 1396, \"netral\": 912, \"positif\": 164}', 564.4871260999935, '2025-10-18 17:22:47', '2025-11-17 14:29:48'),
(9, 15, 'pre-v1', 'D:\\Skripsi\\apk\\outputs\\preprocessed_ds15_20251105_015722.xlsx', 248, '{\"negatif\": 140, \"netral\": 91, \"positif\": 17}', 73.06769180000992, '2025-11-04 18:57:22', '2025-11-04 18:57:22'),
(10, 16, 'pre-v1', 'D:\\Skripsi\\apk\\outputs\\preprocessed_ds16_20251110_013415.xlsx', 3217, '{\"negatif\": 1798, \"netral\": 1234, \"positif\": 185}', 796.3723067000101, '2025-11-09 16:42:11', '2025-11-09 18:34:17'),
(11, 17, 'pre-v1', 'D:\\Skripsi\\apk\\outputs\\preprocessed_ds17_20251110_090254.xlsx', 745, '{\"negatif\": 402, \"netral\": 322, \"positif\": 21}', 399.3680244999996, '2025-11-10 02:02:55', '2025-11-10 02:02:55');

-- --------------------------------------------------------

--
-- Table structure for table `test_runs`
--

CREATE TABLE `test_runs` (
  `id` int NOT NULL,
  `user_id` int UNSIGNED DEFAULT NULL,
  `algo` enum('nb','svm') COLLATE utf8mb4_unicode_ci NOT NULL,
  `n_rows` int DEFAULT NULL,
  `dist_json` longtext COLLATE utf8mb4_unicode_ci,
  `out_path` varchar(400) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `weeks_json` longtext COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `test_runs`
--

INSERT INTO `test_runs` (`id`, `user_id`, `algo`, `n_rows`, `dist_json`, `out_path`, `weeks_json`, `created_at`) VALUES
(1, 1, 'nb', 100, '{\"negatif\": 64, \"netral\": 33, \"positif\": 3}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251110_083545.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-10 01:35:46'),
(2, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251111_183815.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-11 11:38:16'),
(3, 1, 'svm', 100, '{\"negatif\": 59, \"netral\": 35, \"positif\": 6}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251111_183847.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-11 11:38:48'),
(4, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251111_184120.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-11 11:41:20'),
(5, 1, 'svm', 100, '{\"negatif\": 59, \"netral\": 35, \"positif\": 6}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251111_184154.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-11 11:41:55'),
(6, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251111_213600.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-11 14:36:00'),
(7, 1, 'svm', 100, '{\"negatif\": 59, \"netral\": 35, \"positif\": 6}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251111_214437.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-11 14:44:37'),
(8, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251112_023028.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-11 19:30:29'),
(9, 1, 'svm', 100, '{\"negatif\": 58, \"netral\": 37, \"positif\": 5}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251112_023337.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-11 19:33:38'),
(10, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251112_025105.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-11 19:51:05'),
(11, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251112_090538.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-12 02:05:39'),
(12, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251113_083345.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-13 01:33:46'),
(13, 1, 'svm', 100, '{\"negatif\": 59, \"netral\": 35, \"positif\": 6}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251113_083452.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-13 01:34:53'),
(14, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251113_085829.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-13 01:58:30'),
(15, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251114_095322.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-14 02:53:22'),
(16, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251114_100100.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-14 03:01:01'),
(17, 1, 'svm', 100, '{\"negatif\": 59, \"netral\": 35, \"positif\": 6}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251114_100337.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-14 03:03:38'),
(18, 1, 'nb', 100, '{\"negatif\": 67, \"netral\": 32, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251117_222602.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-17 15:26:02'),
(19, 1, 'nb', 100, '{\"negatif\": 67, \"netral\": 32, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251117_222622.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-17 15:26:23'),
(20, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251118_020109.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-17 19:01:09'),
(21, 1, 'nb', 100, '{\"negatif\": 68, \"netral\": 31, \"positif\": 1}', 'D:\\Skripsi\\apk\\outputs\\testing_pred_20251118_075506.xlsx', '{\"weeks\": [], \"positif\": [], \"negatif\": [], \"netral\": []}', '2025-11-18 00:55:07');

-- --------------------------------------------------------

--
-- Table structure for table `train_runs`
--

CREATE TABLE `train_runs` (
  `id` int NOT NULL,
  `user_id` int UNSIGNED DEFAULT NULL,
  `algo` enum('nb','svm') COLLATE utf8mb4_unicode_ci NOT NULL,
  `split_ratio` decimal(4,3) NOT NULL,
  `n_train` int DEFAULT NULL,
  `n_val` int DEFAULT NULL,
  `accuracy` decimal(6,4) DEFAULT NULL,
  `report` longtext COLLATE utf8mb4_unicode_ci,
  `val_path` varchar(400) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `train_runs`
--

INSERT INTO `train_runs` (`id`, `user_id`, `algo`, `split_ratio`, `n_train`, `n_val`, `accuracy`, `report`, `val_path`, `created_at`) VALUES
(1, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_182615.xlsx', '2025-11-09 11:26:16'),
(2, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_182620.xlsx', '2025-11-09 11:26:21'),
(3, 1, 'nb', '0.800', 2574, 643, '0.7838', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.94    0.84      359\nnetral          0.82    0.60    0.70      248\npositif         1.00    0.47    0.64       36\n---------------------------------------------\nmacro avg       0.86    0.67    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234455.xlsx', '2025-11-09 16:44:55'),
(4, 1, 'svm', '0.800', 2574, 643, '0.7823', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.82    0.84    0.83      359\nnetral          0.73    0.74    0.73      248\npositif         0.79    0.53    0.63       36\n---------------------------------------------\nmacro avg       0.78    0.70    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234503.xlsx', '2025-11-09 16:45:04'),
(5, 1, 'nb', '0.800', 2574, 643, '0.7838', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.94    0.84      359\nnetral          0.82    0.60    0.70      248\npositif         1.00    0.47    0.64       36\n---------------------------------------------\nmacro avg       0.86    0.67    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234509.xlsx', '2025-11-09 16:45:10'),
(6, 1, 'svm', '0.800', 2574, 643, '0.7823', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.82    0.84    0.83      359\nnetral          0.73    0.74    0.73      248\npositif         0.79    0.53    0.63       36\n---------------------------------------------\nmacro avg       0.78    0.70    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234515.xlsx', '2025-11-09 16:45:16'),
(7, 1, 'svm', '0.900', 2896, 321, '0.7664', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.80    0.85    0.83      178\nnetral          0.71    0.71    0.71      122\npositif         0.80    0.38    0.52       21\n---------------------------------------------\nmacro avg       0.77    0.65    0.68      321', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234518.xlsx', '2025-11-09 16:45:19'),
(8, 1, 'svm', '0.900', 2896, 321, '0.7664', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.80    0.85    0.83      178\nnetral          0.71    0.71    0.71      122\npositif         0.80    0.38    0.52       21\n---------------------------------------------\nmacro avg       0.77    0.65    0.68      321', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234522.xlsx', '2025-11-09 16:45:22'),
(9, 1, 'nb', '0.900', 2896, 321, '0.7632', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.94    0.83      178\nnetral          0.79    0.57    0.66      122\npositif         1.00    0.38    0.55       21\n---------------------------------------------\nmacro avg       0.85    0.63    0.68      321', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234527.xlsx', '2025-11-09 16:45:28'),
(10, 1, 'nb', '0.800', 2574, 643, '0.7838', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.94    0.84      359\nnetral          0.82    0.60    0.70      248\npositif         1.00    0.47    0.64       36\n---------------------------------------------\nmacro avg       0.86    0.67    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234531.xlsx', '2025-11-09 16:45:32'),
(11, 1, 'nb', '0.750', 2413, 804, '0.7811', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.94    0.84      461\nnetral          0.81    0.59    0.68      300\npositif         1.00    0.47    0.63       43\n---------------------------------------------\nmacro avg       0.86    0.66    0.72      804', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234535.xlsx', '2025-11-09 16:45:36'),
(12, 1, 'nb', '0.700', 2252, 965, '0.7762', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.75    0.93    0.83      550\nnetral          0.82    0.58    0.68      366\npositif         0.96    0.47    0.63       49\n---------------------------------------------\nmacro avg       0.84    0.66    0.71      965', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234538.xlsx', '2025-11-09 16:45:39'),
(13, 1, 'nb', '0.600', 1931, 1286, '0.7745', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.92    0.83      731\nnetral          0.81    0.60    0.69      491\npositif         0.97    0.44    0.60       64\n---------------------------------------------\nmacro avg       0.84    0.65    0.71     1286', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234541.xlsx', '2025-11-09 16:45:42'),
(14, 1, 'nb', '0.900', 2896, 321, '0.7632', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.94    0.83      178\nnetral          0.79    0.57    0.66      122\npositif         1.00    0.38    0.55       21\n---------------------------------------------\nmacro avg       0.85    0.63    0.68      321', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234554.xlsx', '2025-11-09 16:45:54'),
(15, 1, 'nb', '0.800', 2574, 643, '0.7838', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.94    0.84      359\nnetral          0.82    0.60    0.70      248\npositif         1.00    0.47    0.64       36\n---------------------------------------------\nmacro avg       0.86    0.67    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234557.xlsx', '2025-11-09 16:45:58'),
(16, 1, 'svm', '0.900', 2896, 321, '0.7664', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.80    0.85    0.83      178\nnetral          0.71    0.71    0.71      122\npositif         0.80    0.38    0.52       21\n---------------------------------------------\nmacro avg       0.77    0.65    0.68      321', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234602.xlsx', '2025-11-09 16:46:03'),
(17, 1, 'svm', '0.800', 2574, 643, '0.7823', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.82    0.84    0.83      359\nnetral          0.73    0.74    0.73      248\npositif         0.79    0.53    0.63       36\n---------------------------------------------\nmacro avg       0.78    0.70    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234606.xlsx', '2025-11-09 16:46:06'),
(18, 1, 'svm', '0.800', 2574, 643, '0.7823', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.82    0.84    0.83      359\nnetral          0.73    0.74    0.73      248\npositif         0.79    0.53    0.63       36\n---------------------------------------------\nmacro avg       0.78    0.70    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251109_234609.xlsx', '2025-11-09 16:46:10'),
(19, 1, 'nb', '0.800', 2574, 643, '0.7838', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.94    0.84      359\nnetral          0.82    0.60    0.70      248\npositif         1.00    0.47    0.64       36\n---------------------------------------------\nmacro avg       0.86    0.67    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251110_002908.xlsx', '2025-11-09 17:29:08'),
(20, 1, 'svm', '0.800', 2574, 643, '0.7823', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.82    0.84    0.83      359\nnetral          0.73    0.74    0.73      248\npositif         0.79    0.53    0.63       36\n---------------------------------------------\nmacro avg       0.78    0.70    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251110_002912.xlsx', '2025-11-09 17:29:13'),
(21, 1, 'nb', '0.800', 2574, 643, '0.7838', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.94    0.84      359\nnetral          0.82    0.60    0.70      248\npositif         1.00    0.47    0.64       36\n---------------------------------------------\nmacro avg       0.86    0.67    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251110_002923.xlsx', '2025-11-09 17:29:24'),
(22, 1, 'svm', '0.800', 2574, 643, '0.7823', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.82    0.84    0.83      359\nnetral          0.73    0.74    0.73      248\npositif         0.79    0.53    0.63       36\n---------------------------------------------\nmacro avg       0.78    0.70    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251110_002928.xlsx', '2025-11-09 17:29:28'),
(23, 1, 'nb', '0.800', 2574, 643, '0.7838', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.94    0.84      359\nnetral          0.82    0.60    0.70      248\npositif         1.00    0.47    0.64       36\n---------------------------------------------\nmacro avg       0.86    0.67    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251110_082711.xlsx', '2025-11-10 01:27:12'),
(24, 1, 'nb', '0.900', 2896, 321, '0.7632', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.94    0.83      178\nnetral          0.79    0.57    0.66      122\npositif         1.00    0.38    0.55       21\n---------------------------------------------\nmacro avg       0.85    0.63    0.68      321', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251110_082730.xlsx', '2025-11-10 01:27:31'),
(25, 1, 'svm', '0.800', 2574, 643, '0.7823', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.82    0.84    0.83      359\nnetral          0.73    0.74    0.73      248\npositif         0.79    0.53    0.63       36\n---------------------------------------------\nmacro avg       0.78    0.70    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251110_083704.xlsx', '2025-11-10 01:37:05'),
(26, 1, 'svm', '0.800', 2574, 643, '0.7823', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.82    0.84    0.83      359\nnetral          0.73    0.74    0.73      248\npositif         0.79    0.53    0.63       36\n---------------------------------------------\nmacro avg       0.78    0.70    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251110_083712.xlsx', '2025-11-10 01:37:13'),
(27, 1, 'nb', '0.800', 2574, 643, '0.7838', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.94    0.84      359\nnetral          0.82    0.60    0.70      248\npositif         1.00    0.47    0.64       36\n---------------------------------------------\nmacro avg       0.86    0.67    0.73      643', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251110_083721.xlsx', '2025-11-10 01:37:22'),
(28, 1, 'nb', '0.800', 597, 148, '0.7027', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.66    0.87    0.75       77\nnetral          0.79    0.54    0.64       68\npositif         0.00    0.00    0.00        3\n---------------------------------------------\nmacro avg       0.48    0.47    0.47      148', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_005522.xlsx', '2025-11-10 17:55:22'),
(29, 1, 'svm', '0.800', 597, 148, '0.7095', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.69    0.83    0.75       77\nnetral          0.74    0.59    0.66       68\npositif         1.00    0.33    0.50        3\n---------------------------------------------\nmacro avg       0.81    0.58    0.64      148', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_005534.xlsx', '2025-11-10 17:55:34'),
(30, 1, 'nb', '0.800', 597, 148, '0.7027', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.66    0.87    0.75       77\nnetral          0.79    0.54    0.64       68\npositif         0.00    0.00    0.00        3\n---------------------------------------------\nmacro avg       0.48    0.47    0.47      148', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_005539.xlsx', '2025-11-10 17:55:40'),
(31, 1, 'nb', '0.800', 597, 148, '0.7027', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.66    0.87    0.75       77\nnetral          0.79    0.54    0.64       68\npositif         0.00    0.00    0.00        3\n---------------------------------------------\nmacro avg       0.48    0.47    0.47      148', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_005657.xlsx', '2025-11-10 17:56:58'),
(32, 1, 'svm', '0.800', 597, 148, '0.7095', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.69    0.83    0.75       77\nnetral          0.74    0.59    0.66       68\npositif         1.00    0.33    0.50        3\n---------------------------------------------\nmacro avg       0.81    0.58    0.64      148', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_005704.xlsx', '2025-11-10 17:57:05'),
(33, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_183717.xlsx', '2025-11-11 11:37:17'),
(34, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_183720.xlsx', '2025-11-11 11:37:21'),
(35, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_184020.xlsx', '2025-11-11 11:40:21'),
(36, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_184024.xlsx', '2025-11-11 11:40:24'),
(37, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_213419.xlsx', '2025-11-11 14:34:20'),
(38, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_213425.xlsx', '2025-11-11 14:34:26'),
(39, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_213439.xlsx', '2025-11-11 14:34:39'),
(40, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_213513.xlsx', '2025-11-11 14:35:14'),
(41, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_232857.xlsx', '2025-11-11 16:28:57'),
(42, 1, 'nb', '0.900', 2225, 247, '0.7611', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.91    0.83      145\nnetral          0.75    0.57    0.65       88\npositif         1.00    0.43    0.60       14\n---------------------------------------------\nmacro avg       0.83    0.64    0.69      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_232918.xlsx', '2025-11-11 16:29:19'),
(43, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_232921.xlsx', '2025-11-11 16:29:21'),
(44, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251111_232924.xlsx', '2025-11-11 16:29:25'),
(45, 1, 'svm', '0.900', 2225, 247, '0.8219', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.87    0.88    0.88      145\nnetral          0.76    0.77    0.76       88\npositif         0.70    0.50    0.58       14\n---------------------------------------------\nmacro avg       0.78    0.72    0.74      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_000257.xlsx', '2025-11-11 17:02:57'),
(46, 1, 'svm', '0.600', 1484, 988, '0.7955', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.83    0.86    0.84      568\nnetral          0.74    0.74    0.74      364\npositif         0.72    0.52    0.60       56\n---------------------------------------------\nmacro avg       0.77    0.71    0.73      988', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_000300.xlsx', '2025-11-11 17:03:00'),
(47, 1, 'svm', '0.700', 1731, 741, '0.7962', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.83    0.87    0.85      425\nnetral          0.75    0.73    0.74      270\npositif         0.77    0.50    0.61       46\n---------------------------------------------\nmacro avg       0.78    0.70    0.73      741', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_000305.xlsx', '2025-11-11 17:03:05'),
(48, 1, 'svm', '0.750', 1854, 618, '0.7929', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.82    0.87    0.85      351\nnetral          0.74    0.73    0.74      227\npositif         0.79    0.47    0.59       40\n---------------------------------------------\nmacro avg       0.79    0.69    0.73      618', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_000308.xlsx', '2025-11-11 17:03:09'),
(49, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_000313.xlsx', '2025-11-11 17:03:14'),
(50, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_000317.xlsx', '2025-11-11 17:03:17'),
(51, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_000946.xlsx', '2025-11-11 17:09:46'),
(52, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_002404.xlsx', '2025-11-11 17:24:05'),
(53, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_002638.xlsx', '2025-11-11 17:26:39'),
(54, 1, 'nb', '0.900', 2225, 247, '0.7611', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.91    0.83      145\nnetral          0.75    0.57    0.65       88\npositif         1.00    0.43    0.60       14\n---------------------------------------------\nmacro avg       0.83    0.64    0.69      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_002749.xlsx', '2025-11-11 17:27:49'),
(55, 1, 'nb', '0.750', 1854, 618, '0.7718', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.93    0.83      351\nnetral          0.78    0.59    0.67      227\npositif         0.95    0.45    0.61       40\n---------------------------------------------\nmacro avg       0.83    0.66    0.71      618', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_002854.xlsx', '2025-11-11 17:28:55'),
(56, 1, 'nb', '0.700', 1731, 741, '0.7800', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.77    0.93    0.84      425\nnetral          0.79    0.60    0.68      270\npositif         0.91    0.46    0.61       46\n---------------------------------------------\nmacro avg       0.82    0.66    0.71      741', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_002952.xlsx', '2025-11-11 17:29:53'),
(57, 1, 'nb', '0.600', 1484, 988, '0.7824', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.77    0.92    0.84      568\nnetral          0.80    0.61    0.69      364\npositif         0.82    0.48    0.61       56\n---------------------------------------------\nmacro avg       0.80    0.67    0.71      988', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_003020.xlsx', '2025-11-11 17:30:21'),
(58, 1, 'svm', '0.900', 2225, 247, '0.8219', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.87    0.88    0.88      145\nnetral          0.76    0.77    0.76       88\npositif         0.70    0.50    0.58       14\n---------------------------------------------\nmacro avg       0.78    0.72    0.74      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_003054.xlsx', '2025-11-11 17:30:54'),
(59, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_003137.xlsx', '2025-11-11 17:31:38'),
(60, 1, 'svm', '0.750', 1854, 618, '0.7929', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.82    0.87    0.85      351\nnetral          0.74    0.73    0.74      227\npositif         0.79    0.47    0.59       40\n---------------------------------------------\nmacro avg       0.79    0.69    0.73      618', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_003203.xlsx', '2025-11-11 17:32:04'),
(61, 1, 'svm', '0.700', 1731, 741, '0.7962', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.83    0.87    0.85      425\nnetral          0.75    0.73    0.74      270\npositif         0.77    0.50    0.61       46\n---------------------------------------------\nmacro avg       0.78    0.70    0.73      741', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_003242.xlsx', '2025-11-11 17:32:43'),
(62, 1, 'svm', '0.600', 1484, 988, '0.7955', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.83    0.86    0.84      568\nnetral          0.74    0.74    0.74      364\npositif         0.72    0.52    0.60       56\n---------------------------------------------\nmacro avg       0.77    0.71    0.73      988', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_003313.xlsx', '2025-11-11 17:33:14'),
(63, 1, 'svm', '0.900', 2225, 247, '0.8219', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.87    0.88    0.88      145\nnetral          0.76    0.77    0.76       88\npositif         0.70    0.50    0.58       14\n---------------------------------------------\nmacro avg       0.78    0.72    0.74      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_003638.xlsx', '2025-11-11 17:36:38'),
(64, 1, 'svm', '0.900', 2225, 247, '0.8219', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.87    0.88    0.88      145\nnetral          0.76    0.77    0.76       88\npositif         0.70    0.50    0.58       14\n---------------------------------------------\nmacro avg       0.78    0.72    0.74      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_003708.xlsx', '2025-11-11 17:37:09'),
(65, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_004447.xlsx', '2025-11-11 17:44:47'),
(66, 1, 'svm', '0.750', 1854, 618, '0.7929', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.82    0.87    0.85      351\nnetral          0.74    0.73    0.74      227\npositif         0.79    0.47    0.59       40\n---------------------------------------------\nmacro avg       0.79    0.69    0.73      618', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_004631.xlsx', '2025-11-11 17:46:31'),
(67, 1, 'svm', '0.700', 1731, 741, '0.7962', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.83    0.87    0.85      425\nnetral          0.75    0.73    0.74      270\npositif         0.77    0.50    0.61       46\n---------------------------------------------\nmacro avg       0.78    0.70    0.73      741', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_004822.xlsx', '2025-11-11 17:48:23'),
(68, 1, 'svm', '0.600', 1484, 988, '0.7955', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.83    0.86    0.84      568\nnetral          0.74    0.74    0.74      364\npositif         0.72    0.52    0.60       56\n---------------------------------------------\nmacro avg       0.77    0.71    0.73      988', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_004943.xlsx', '2025-11-11 17:49:43'),
(69, 1, 'nb', '0.900', 2225, 247, '0.7611', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.91    0.83      145\nnetral          0.75    0.57    0.65       88\npositif         1.00    0.43    0.60       14\n---------------------------------------------\nmacro avg       0.83    0.64    0.69      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_005422.xlsx', '2025-11-11 17:54:22'),
(70, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_005649.xlsx', '2025-11-11 17:56:49'),
(71, 1, 'nb', '0.750', 1854, 618, '0.7718', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.93    0.83      351\nnetral          0.78    0.59    0.67      227\npositif         0.95    0.45    0.61       40\n---------------------------------------------\nmacro avg       0.83    0.66    0.71      618', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_005701.xlsx', '2025-11-11 17:57:02'),
(72, 1, 'nb', '0.700', 1731, 741, '0.7800', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.77    0.93    0.84      425\nnetral          0.79    0.60    0.68      270\npositif         0.91    0.46    0.61       46\n---------------------------------------------\nmacro avg       0.82    0.66    0.71      741', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_005715.xlsx', '2025-11-11 17:57:15'),
(73, 1, 'nb', '0.600', 1484, 988, '0.7824', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.77    0.92    0.84      568\nnetral          0.80    0.61    0.69      364\npositif         0.82    0.48    0.61       56\n---------------------------------------------\nmacro avg       0.80    0.67    0.71      988', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_005728.xlsx', '2025-11-11 17:57:28'),
(74, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_022037.xlsx', '2025-11-11 19:20:37'),
(75, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_022903.xlsx', '2025-11-11 19:29:04'),
(76, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_024533.xlsx', '2025-11-11 19:45:34'),
(77, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_024941.xlsx', '2025-11-11 19:49:42'),
(78, 1, 'svm', '0.800', 597, 148, '0.7095', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.69    0.83    0.75       77\nnetral          0.74    0.59    0.66       68\npositif         1.00    0.33    0.50        3\n---------------------------------------------\nmacro avg       0.81    0.58    0.64      148', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_091002.xlsx', '2025-11-12 02:10:02'),
(79, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251112_091141.xlsx', '2025-11-12 02:11:41'),
(80, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251113_085808.xlsx', '2025-11-13 01:58:09'),
(81, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251114_100240.xlsx', '2025-11-14 03:02:41'),
(82, 1, 'nb', '0.800', 597, 148, '0.7027', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.66    0.87    0.75       77\nnetral          0.79    0.54    0.64       68\npositif         0.00    0.00    0.00        3\n---------------------------------------------\nmacro avg       0.48    0.47    0.47      148', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251115_023827.xlsx', '2025-11-14 19:38:28'),
(83, 1, 'nb', '0.900', 671, 74, '0.7973', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.75    0.95    0.84       42\nnetral          0.90    0.63    0.75       30\npositif         0.00    0.00    0.00        2\n---------------------------------------------\nmacro avg       0.55    0.53    0.53       74', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251115_023844.xlsx', '2025-11-14 19:38:44'),
(84, 1, 'svm', '0.800', 597, 148, '0.7095', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.69    0.83    0.75       77\nnetral          0.74    0.59    0.66       68\npositif         1.00    0.33    0.50        3\n---------------------------------------------\nmacro avg       0.81    0.58    0.64      148', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251115_023851.xlsx', '2025-11-14 19:38:52'),
(85, 1, 'svm', '0.900', 671, 74, '0.7432', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.72    0.90    0.80       42\nnetral          0.80    0.53    0.64       30\npositif         1.00    0.50    0.67        2\n---------------------------------------------\nmacro avg       0.84    0.65    0.70       74', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251115_023859.xlsx', '2025-11-14 19:38:59'),
(86, 1, 'svm', '0.800', 597, 148, '0.7095', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.69    0.83    0.75       77\nnetral          0.74    0.59    0.66       68\npositif         1.00    0.33    0.50        3\n---------------------------------------------\nmacro avg       0.81    0.58    0.64      148', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251115_023903.xlsx', '2025-11-14 19:39:04'),
(87, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251115_023929.xlsx', '2025-11-14 19:39:29'),
(88, 1, 'nb', '0.900', 2225, 247, '0.7611', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.91    0.83      145\nnetral          0.75    0.57    0.65       88\npositif         1.00    0.43    0.60       14\n---------------------------------------------\nmacro avg       0.83    0.64    0.69      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251115_023934.xlsx', '2025-11-14 19:39:35'),
(89, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_201753.xlsx', '2025-11-17 13:17:54'),
(90, 1, 'nb', '0.900', 2225, 247, '0.7611', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.91    0.83      145\nnetral          0.75    0.57    0.65       88\npositif         1.00    0.43    0.60       14\n---------------------------------------------\nmacro avg       0.83    0.64    0.69      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_202211.xlsx', '2025-11-17 13:22:11'),
(91, 1, 'svm', '0.900', 2225, 247, '0.8219', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.87    0.88    0.88      145\nnetral          0.76    0.77    0.76       88\npositif         0.70    0.50    0.58       14\n---------------------------------------------\nmacro avg       0.78    0.72    0.74      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_202241.xlsx', '2025-11-17 13:22:42'),
(92, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_202246.xlsx', '2025-11-17 13:22:47'),
(93, 1, 'svm', '0.900', 2225, 247, '0.8219', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.87    0.88    0.88      145\nnetral          0.76    0.77    0.76       88\npositif         0.70    0.50    0.58       14\n---------------------------------------------\nmacro avg       0.78    0.72    0.74      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_202251.xlsx', '2025-11-17 13:22:52'),
(94, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_203425.xlsx', '2025-11-17 13:34:25'),
(95, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_203519.xlsx', '2025-11-17 13:35:20'),
(96, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_203522.xlsx', '2025-11-17 13:35:23'),
(97, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_203526.xlsx', '2025-11-17 13:35:27'),
(98, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_203531.xlsx', '2025-11-17 13:35:31'),
(99, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_203556.xlsx', '2025-11-17 13:35:56'),
(100, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_203728.xlsx', '2025-11-17 13:37:29'),
(101, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_203732.xlsx', '2025-11-17 13:37:32'),
(102, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_203747.xlsx', '2025-11-17 13:37:47'),
(103, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_204115.xlsx', '2025-11-17 13:41:16'),
(104, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_204117.xlsx', '2025-11-17 13:41:17'),
(105, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_204356.xlsx', '2025-11-17 13:43:56'),
(106, 1, 'nb', '0.800', 1978, 494, '0.7632', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.93    0.83      269\nnetral          0.79    0.59    0.67      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.70      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_210051.xlsx', '2025-11-17 14:00:52'),
(107, 1, 'nb', '0.900', 2225, 247, '0.7611', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.90    0.83      145\nnetral          0.74    0.58    0.65       88\npositif         1.00    0.43    0.60       14\n---------------------------------------------\nmacro avg       0.83    0.64    0.69      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_210112.xlsx', '2025-11-17 14:01:13');
INSERT INTO `train_runs` (`id`, `user_id`, `algo`, `split_ratio`, `n_train`, `n_val`, `accuracy`, `report`, `val_path`, `created_at`) VALUES
(108, 1, 'nb', '0.900', 2225, 247, '0.7611', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.90    0.83      145\nnetral          0.74    0.58    0.65       88\npositif         1.00    0.43    0.60       14\n---------------------------------------------\nmacro avg       0.83    0.64    0.69      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_210327.xlsx', '2025-11-17 14:03:27'),
(109, 1, 'nb', '0.800', 1978, 494, '0.7632', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.93    0.83      269\nnetral          0.79    0.59    0.67      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.70      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_210330.xlsx', '2025-11-17 14:03:30'),
(110, 1, 'nb', '0.800', 1978, 494, '0.7632', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.93    0.83      269\nnetral          0.79    0.59    0.67      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.70      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_210333.xlsx', '2025-11-17 14:03:34'),
(111, 1, 'nb', '0.750', 1854, 618, '0.7783', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.93    0.84      351\nnetral          0.80    0.59    0.68      227\npositif         0.95    0.45    0.61       40\n---------------------------------------------\nmacro avg       0.84    0.66    0.71      618', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_210342.xlsx', '2025-11-17 14:03:43'),
(112, 1, 'nb', '0.800', 1978, 494, '0.7632', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.93    0.83      269\nnetral          0.79    0.59    0.67      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.70      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_210345.xlsx', '2025-11-17 14:03:46'),
(113, 1, 'nb', '0.800', 1978, 494, '0.7632', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.93    0.83      269\nnetral          0.79    0.59    0.67      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.70      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_212014.xlsx', '2025-11-17 14:20:14'),
(114, 1, 'nb', '0.800', 1978, 494, '0.7632', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.93    0.83      269\nnetral          0.79    0.59    0.67      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.70      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_212016.xlsx', '2025-11-17 14:20:16'),
(115, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_222307.xlsx', '2025-11-17 15:23:08'),
(116, 1, 'nb', '0.900', 2225, 247, '0.7611', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.91    0.83      145\nnetral          0.75    0.57    0.65       88\npositif         1.00    0.43    0.60       14\n---------------------------------------------\nmacro avg       0.83    0.64    0.69      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251117_222312.xlsx', '2025-11-17 15:23:13'),
(117, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251118_015934.xlsx', '2025-11-17 18:59:35'),
(118, 1, 'nb', '0.900', 2225, 247, '0.7611', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.91    0.83      145\nnetral          0.75    0.57    0.65       88\npositif         1.00    0.43    0.60       14\n---------------------------------------------\nmacro avg       0.83    0.64    0.69      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251118_015937.xlsx', '2025-11-17 18:59:38'),
(119, 1, 'nb', '0.600', 1484, 988, '0.7824', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.77    0.92    0.84      568\nnetral          0.80    0.61    0.69      364\npositif         0.82    0.48    0.61       56\n---------------------------------------------\nmacro avg       0.80    0.67    0.71      988', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251118_015940.xlsx', '2025-11-17 18:59:41'),
(120, 1, 'nb', '0.700', 1731, 741, '0.7800', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.77    0.93    0.84      425\nnetral          0.79    0.60    0.68      270\npositif         0.91    0.46    0.61       46\n---------------------------------------------\nmacro avg       0.82    0.66    0.71      741', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251118_015943.xlsx', '2025-11-17 18:59:44'),
(121, 1, 'nb', '0.750', 1854, 618, '0.7718', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.76    0.93    0.83      351\nnetral          0.78    0.59    0.67      227\npositif         0.95    0.45    0.61       40\n---------------------------------------------\nmacro avg       0.83    0.66    0.71      618', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251118_015947.xlsx', '2025-11-17 18:59:47'),
(122, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251118_015952.xlsx', '2025-11-17 18:59:52'),
(123, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251118_015959.xlsx', '2025-11-17 18:59:59'),
(124, 1, 'svm', '0.900', 2225, 247, '0.8219', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.87    0.88    0.88      145\nnetral          0.76    0.77    0.76       88\npositif         0.70    0.50    0.58       14\n---------------------------------------------\nmacro avg       0.78    0.72    0.74      247', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251118_020005.xlsx', '2025-11-17 19:00:05'),
(125, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251118_075353.xlsx', '2025-11-18 00:53:54'),
(126, 1, 'svm', '0.800', 1978, 494, '0.7814', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.81    0.86    0.83      269\nnetral          0.74    0.73    0.74      191\npositif         0.77    0.50    0.61       34\n---------------------------------------------\nmacro avg       0.77    0.69    0.72      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251118_075400.xlsx', '2025-11-18 00:54:00'),
(127, 1, 'nb', '0.800', 1978, 494, '0.7551', 'label           prec     rec      f1  support\n---------------------------------------------\nnegatif         0.74    0.92    0.82      269\nnetral          0.78    0.58    0.66      191\npositif         0.94    0.44    0.60       34\n---------------------------------------------\nmacro avg       0.82    0.65    0.69      494', 'D:\\Skripsi\\apk\\outputs\\train_validation_20251118_091146.xlsx', '2025-11-18 02:11:47');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int UNSIGNED NOT NULL,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('user','admin') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'user',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `last_login_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password_hash`, `role`, `is_active`, `last_login_at`, `created_at`, `updated_at`) VALUES
(1, 'test', 'testing@gmail.com', 'scrypt:32768:8:1$W5id1KTHB9068PKL$dcb3eede58e1e76aedd23a7c55e45ef229ea5a71b9c4de045a066260249c286847c1fcabf66713661d8ffdf44e00e405b3f9180bd2d2aac11fdad761bb22abbc', 'user', 1, NULL, '2025-10-08 20:12:49', '2025-10-08 20:12:49');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `datasets`
--
ALTER TABLE `datasets`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_user_checksum` (`user_id`,`checksum`),
  ADD KEY `idx_datasets_user_id` (`user_id`);

--
-- Indexes for table `models_registry`
--
ALTER TABLE `models_registry`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_models_user` (`user_id`,`algo`);

--
-- Indexes for table `preprocess_results`
--
ALTER TABLE `preprocess_results`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_preproc_ds_ver` (`dataset_id`,`pipeline_version`);

--
-- Indexes for table `test_runs`
--
ALTER TABLE `test_runs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_test_runs_user` (`user_id`);

--
-- Indexes for table `train_runs`
--
ALTER TABLE `train_runs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_train_runs_user` (`user_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_users_email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `datasets`
--
ALTER TABLE `datasets`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT for table `models_registry`
--
ALTER TABLE `models_registry`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=128;

--
-- AUTO_INCREMENT for table `preprocess_results`
--
ALTER TABLE `preprocess_results`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `test_runs`
--
ALTER TABLE `test_runs`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- AUTO_INCREMENT for table `train_runs`
--
ALTER TABLE `train_runs`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=128;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `datasets`
--
ALTER TABLE `datasets`
  ADD CONSTRAINT `fk_datasets_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `models_registry`
--
ALTER TABLE `models_registry`
  ADD CONSTRAINT `fk_models_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `preprocess_results`
--
ALTER TABLE `preprocess_results`
  ADD CONSTRAINT `fk_preproc_dataset` FOREIGN KEY (`dataset_id`) REFERENCES `datasets` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `test_runs`
--
ALTER TABLE `test_runs`
  ADD CONSTRAINT `fk_test_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `train_runs`
--
ALTER TABLE `train_runs`
  ADD CONSTRAINT `fk_train_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
