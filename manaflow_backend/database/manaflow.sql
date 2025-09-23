-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Sep 23, 2025 at 01:39 AM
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
-- Database: `manaflow`
--

-- --------------------------------------------------------

--
-- Table structure for table `meals`
--

CREATE TABLE `meals` (
  `id` bigint(20) NOT NULL,
  `meal_day_id` bigint(20) NOT NULL,
  `type` varchar(20) NOT NULL,
  `title` varchar(255) NOT NULL,
  `ingredients` text DEFAULT NULL,
  `steps` text DEFAULT NULL,
  `is_detox` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `meals`
--

INSERT INTO `meals` (`id`, `meal_day_id`, `type`, `title`, `ingredients`, `steps`, `is_detox`, `created_at`, `updated_at`) VALUES
(1, 1, 'breakfast', 'Porridge + Tea + Avocado', '[\"porridge\",\"tea\",\"avocado\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(2, 1, 'lunch', 'Ugali + Sukuma + Beans', '[\"ugali\",\"sukuma\",\"beans\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(3, 1, 'dinner', 'Rice + Fish + Cabbage', '[\"rice\",\"fish\",\"cabbage\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(4, 2, 'breakfast', 'Tea + Chapati', '[\"tea\",\"chapati\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(5, 2, 'lunch', 'Githeri + Cabbage', '[\"githeri\",\"cabbage\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(6, 2, 'dinner', 'Ugali + Omena + Sukuma', '[\"ugali\",\"omena\",\"sukuma\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(7, 3, 'breakfast', 'Coffee + Butternut Porridge', '[\"coffee\",\"butternut porridge\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(8, 3, 'lunch', 'Rice + Chicken Stew + Sukuma', '[\"rice\",\"chicken\",\"sukuma\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(9, 3, 'dinner', 'Chapati + Beans', '[\"chapati\",\"beans\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(10, 4, 'breakfast', 'Tea + Chapati', '[\"tea\",\"chapati\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(11, 4, 'lunch', 'Ugali + Pork Stew + Cabbage', '[\"ugali\",\"pork\",\"cabbage\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(12, 4, 'dinner', 'Rice + Fish', '[\"rice\",\"fish\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(13, 5, 'breakfast', 'Butternut Porridge + Tea', '[\"butternut porridge\",\"tea\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(14, 5, 'lunch', 'Githeri + Avocado', '[\"githeri\",\"avocado\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(15, 5, 'dinner', 'Ugali + Meat Stew + Sukuma', '[\"ugali\",\"beef\",\"sukuma\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(16, 6, 'breakfast', 'Tea + Chapati + Avocado', '[\"tea\",\"chapati\",\"avocado\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(17, 6, 'lunch', 'Rice + Chicken + Cabbage', '[\"rice\",\"chicken\",\"cabbage\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(18, 6, 'dinner', 'Ugali + Fish', '[\"ugali\",\"fish\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(19, 7, 'breakfast', 'Coffee + Porridge', '[\"coffee\",\"porridge\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(20, 7, 'lunch', 'Pilau Rice + Meat + Kachumbari', '[\"pilau rice\",\"beef\",\"kachumbari\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(21, 7, 'dinner', 'Chapati + Beans', '[\"chapati\",\"beans\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(22, 8, 'breakfast', 'Tea + Avocado + Porridge', '[\"tea\",\"avocado\",\"porridge\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(23, 8, 'lunch', 'Ugali + Sukuma + Beans', '[\"ugali\",\"sukuma\",\"beans\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(24, 8, 'dinner', 'Rice + Fish', '[\"rice\",\"fish\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(25, 9, 'breakfast', 'Tea + Chapati', '[\"tea\",\"chapati\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(26, 9, 'lunch', 'Githeri + Cabbage', '[\"githeri\",\"cabbage\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(27, 9, 'dinner', 'Ugali + Omena', '[\"ugali\",\"omena\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(28, 10, 'breakfast', 'Coffee + Porridge', '[\"coffee\",\"porridge\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(29, 10, 'lunch', 'Rice + Chicken + Sukuma', '[\"rice\",\"chicken\",\"sukuma\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(30, 10, 'dinner', 'Chapati + Beans', '[\"chapati\",\"beans\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(31, 11, 'breakfast', 'Tea + Chapati', '[\"tea\",\"chapati\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(32, 11, 'lunch', 'Ugali + Pork Stew + Sukuma', '[\"ugali\",\"pork\",\"sukuma\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(33, 11, 'dinner', 'Rice + Cabbage + Fish', '[\"rice\",\"cabbage\",\"fish\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(34, 12, 'breakfast', 'Porridge + Tea', '[\"porridge\",\"tea\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(35, 12, 'lunch', 'Githeri + Avocado', '[\"githeri\",\"avocado\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(36, 12, 'dinner', 'Ugali + Meat Stew', '[\"ugali\",\"beef\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(37, 13, 'breakfast', 'Tea + Chapati + Avocado', '[\"tea\",\"chapati\",\"avocado\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(38, 13, 'lunch', 'Rice + Chicken Stew + Cabbage', '[\"rice\",\"chicken\",\"cabbage\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(39, 13, 'dinner', 'Ugali + Omena', '[\"ugali\",\"omena\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(40, 14, 'breakfast', 'Coffee + Porridge', '[\"coffee\",\"porridge\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(41, 14, 'lunch', 'Pilau Rice + Pork + Kachumbari', '[\"pilau rice\",\"pork\",\"kachumbari\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(42, 14, 'dinner', 'Chapati + Sukuma', '[\"chapati\",\"sukuma\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(43, 15, 'breakfast', 'Tea + Porridge + Avocado', '[\"tea\",\"porridge\",\"avocado\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(44, 15, 'lunch', 'Ugali + Beans + Sukuma', '[\"ugali\",\"beans\",\"sukuma\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(45, 15, 'dinner', 'Rice + Fish', '[\"rice\",\"fish\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(46, 16, 'breakfast', 'Seamoss Smoothie + Fruit', '[\"seamoss\",\"cayenne\",\"fruit\"]', 'Blend/rinse seamoss; add cayenne and fruit; hydrate and sip mindfully.', 1, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(47, 16, 'lunch', 'Githeri + Sukuma', '[\"githeri\",\"sukuma\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(48, 16, 'dinner', 'Ugali + Omena', '[\"ugali\",\"omena\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(49, 17, 'breakfast', 'Tea + Chapati', '[\"tea\",\"chapati\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(50, 17, 'lunch', 'Rice + Chicken Stew', '[\"rice\",\"chicken\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(51, 17, 'dinner', 'Chapati + Beans', '[\"chapati\",\"beans\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(52, 18, 'breakfast', 'Coffee + Porridge', '[\"coffee\",\"porridge\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(53, 18, 'lunch', 'Ugali + Pork Stew + Cabbage', '[\"ugali\",\"pork\",\"cabbage\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(54, 18, 'dinner', 'Rice + Fish', '[\"rice\",\"fish\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(55, 19, 'breakfast', 'Tea + Porridge', '[\"tea\",\"porridge\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(56, 19, 'lunch', 'Githeri + Avocado', '[\"githeri\",\"avocado\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(57, 19, 'dinner', 'Ugali + Meat Stew', '[\"ugali\",\"beef\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(58, 20, 'breakfast', 'Tea + Chapati', '[\"tea\",\"chapati\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(59, 20, 'lunch', 'Rice + Chicken + Sukuma', '[\"rice\",\"chicken\",\"sukuma\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(60, 20, 'dinner', 'Ugali + Fish', '[\"ugali\",\"fish\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(61, 21, 'breakfast', 'Coffee + Porridge', '[\"coffee\",\"porridge\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(62, 21, 'lunch', 'Pilau Rice + Meat + Kachumbari', '[\"pilau rice\",\"beef\",\"kachumbari\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(63, 21, 'dinner', 'Chapati + Beans', '[\"chapati\",\"beans\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(64, 22, 'breakfast', 'Porridge + Tea', '[\"porridge\",\"tea\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(65, 22, 'lunch', 'Ugali + Sukuma + Beans', '[\"ugali\",\"sukuma\",\"beans\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(66, 22, 'dinner', 'Rice + Fish', '[\"rice\",\"fish\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(67, 23, 'breakfast', 'Tea + Chapati', '[\"tea\",\"chapati\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(68, 23, 'lunch', 'Githeri + Cabbage', '[\"githeri\",\"cabbage\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(69, 23, 'dinner', 'Ugali + Omena', '[\"ugali\",\"omena\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(70, 24, 'breakfast', 'Seamoss Water + Cayenne + Fruit', '[\"seamoss\",\"cayenne\",\"fruit\"]', 'Blend/rinse seamoss; add cayenne and fruit; hydrate and sip mindfully.', 1, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(71, 24, 'lunch', 'Rice + Chicken Stew', '[\"rice\",\"chicken\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(72, 24, 'dinner', 'Chapati + Sukuma', '[\"chapati\",\"sukuma\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(73, 25, 'breakfast', 'Tea + Chapati', '[\"tea\",\"chapati\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(74, 25, 'lunch', 'Ugali + Pork Stew', '[\"ugali\",\"pork\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(75, 25, 'dinner', 'Rice + Cabbage + Fish', '[\"rice\",\"cabbage\",\"fish\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(76, 26, 'breakfast', 'Porridge + Tea', '[\"porridge\",\"tea\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(77, 26, 'lunch', 'Githeri + Avocado', '[\"githeri\",\"avocado\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(78, 26, 'dinner', 'Ugali + Meat Stew', '[\"ugali\",\"beef\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(79, 27, 'breakfast', 'Tea + Chapati + Avocado', '[\"tea\",\"chapati\",\"avocado\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(80, 27, 'lunch', 'Rice + Chicken + Cabbage', '[\"rice\",\"chicken\",\"cabbage\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(81, 27, 'dinner', 'Ugali + Omena', '[\"ugali\",\"omena\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(82, 28, 'breakfast', 'Coffee + Porridge', '[\"coffee\",\"porridge\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(83, 28, 'lunch', 'Pilau Rice + Pork + Kachumbari', '[\"pilau rice\",\"pork\",\"kachumbari\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(84, 28, 'dinner', 'Chapati + Beans', '[\"chapati\",\"beans\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(85, 29, 'breakfast', 'Tea + Porridge + Avocado', '[\"tea\",\"porridge\",\"avocado\"]', 'Prepare beverage; pair with carb and healthy fat (e.g., avocado).', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(86, 29, 'lunch', 'Ugali + Sukuma + Beans', '[\"ugali\",\"sukuma\",\"beans\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(87, 29, 'dinner', 'Rice + Fish', '[\"rice\",\"fish\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(88, 30, 'breakfast', 'Seamoss Smoothie + Cayenne + Fruit', '[\"seamoss\",\"cayenne\",\"fruit\"]', 'Blend/rinse seamoss; add cayenne and fruit; hydrate and sip mindfully.', 1, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(89, 30, 'lunch', 'Githeri + Cabbage', '[\"githeri\",\"cabbage\"]', 'Cook staple (ugali/rice); prepare stew/veg; serve balanced plate.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(90, 30, 'dinner', 'Ugali + Omena', '[\"ugali\",\"omena\"]', 'Light evening meal; prioritize protein and greens.', 0, '2025-09-22 16:49:19', '2025-09-22 16:49:19');

-- --------------------------------------------------------

--
-- Table structure for table `meal_days`
--

CREATE TABLE `meal_days` (
  `id` bigint(20) NOT NULL,
  `day_number` int(11) NOT NULL,
  `label` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `meal_days`
--

INSERT INTO `meal_days` (`id`, `day_number`, `label`, `created_at`, `updated_at`) VALUES
(1, 1, 'Week 1 - Day 1 (Mon)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(2, 2, 'Week 1 - Day 2 (Tue)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(3, 3, 'Week 1 - Day 3 (Wed)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(4, 4, 'Week 1 - Day 4 (Thu)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(5, 5, 'Week 1 - Day 5 (Fri)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(6, 6, 'Week 1 - Day 6 (Sat)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(7, 7, 'Week 1 - Day 7 (Sun)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(8, 8, 'Week 2 - Day 8 (Mon)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(9, 9, 'Week 2 - Day 9 (Tue)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(10, 10, 'Week 2 - Day 10 (Wed)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(11, 11, 'Week 2 - Day 11 (Thu)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(12, 12, 'Week 2 - Day 12 (Fri)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(13, 13, 'Week 2 - Day 13 (Sat)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(14, 14, 'Week 2 - Day 14 (Sun)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(15, 15, 'Week 3 - Day 15 (Mon)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(16, 16, 'Week 3 - Day 16 (Tue) – Detox Day', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(17, 17, 'Week 3 - Day 17 (Wed)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(18, 18, 'Week 3 - Day 18 (Thu)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(19, 19, 'Week 3 - Day 19 (Fri)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(20, 20, 'Week 3 - Day 20 (Sat)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(21, 21, 'Week 3 - Day 21 (Sun)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(22, 22, 'Week 4 - Day 22 (Mon)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(23, 23, 'Week 4 - Day 23 (Tue)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(24, 24, 'Week 4 - Day 24 (Wed) – Detox Day', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(25, 25, 'Week 4 - Day 25 (Thu)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(26, 26, 'Week 4 - Day 26 (Fri)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(27, 27, 'Week 4 - Day 27 (Sat)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(28, 28, 'Week 4 - Day 28 (Sun)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(29, 29, 'Week 5 - Day 29 (Mon)', '2025-09-22 16:49:19', '2025-09-22 16:49:19'),
(30, 30, 'Week 5 - Day 30 (Tue) – Detox Day', '2025-09-22 16:49:19', '2025-09-22 16:49:19');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `meals`
--
ALTER TABLE `meals`
  ADD PRIMARY KEY (`id`),
  ADD KEY `meals_meal_day_id_index` (`meal_day_id`);

--
-- Indexes for table `meal_days`
--
ALTER TABLE `meal_days`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `meal_days_day_number_unique` (`day_number`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `meals`
--
ALTER TABLE `meals`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=91;

--
-- AUTO_INCREMENT for table `meal_days`
--
ALTER TABLE `meal_days`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `meals`
--
ALTER TABLE `meals`
  ADD CONSTRAINT `fk_meals_meal_day_id` FOREIGN KEY (`meal_day_id`) REFERENCES `meal_days` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
