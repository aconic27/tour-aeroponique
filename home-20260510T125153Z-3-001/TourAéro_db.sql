-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Hôte : 127.0.0.1
-- Généré le : mer. 08 avr. 2026 à 19:12
-- Version du serveur : 10.4.32-MariaDB
-- Version de PHP : 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de données : `touraero_db`
--

DELIMITER $$
--
-- Procédures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_all_mesures` (IN `p_temp` DECIMAL(7,2), IN `p_ph` DECIMAL(7,2), IN `p_humid` DECIMAL(7,2), IN `p_ec` DECIMAL(7,2))   BEGIN
  DECLARE v_now DATETIME DEFAULT NOW();
  INSERT INTO `mesures` (`sensor_id`, `value`, `measured_at`) VALUES
    (1, p_temp,  v_now),
    (2, p_ph,    v_now),
    (3, p_humid, v_now),
    (4, p_ec,    v_now);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_mesure` (IN `p_sensor_id` INT, IN `p_value` DECIMAL(7,2))   BEGIN
  INSERT INTO `mesures` (`sensor_id`, `value`, `measured_at`)
  VALUES (p_sensor_id, p_value, NOW());
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `purge_old_mesures` (IN `p_days` INT)   BEGIN
  DELETE FROM `mesures`
  WHERE `measured_at` < NOW() - INTERVAL p_days DAY;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Structure de la table `alertes`
--

CREATE TABLE `alertes` (
  `id` int(11) NOT NULL,
  `sensor_id` int(11) NOT NULL,
  `value` decimal(7,2) NOT NULL COMMENT 'Valeur lors du déclenchement',
  `type_alerte` enum('warning','critique') NOT NULL,
  `message` varchar(255) NOT NULL,
  `resolved` tinyint(1) NOT NULL DEFAULT 0 COMMENT '0 = active, 1 = résolue',
  `triggered_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `resolved_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Historique des alertes de dépassement de seuil';

-- --------------------------------------------------------

--
-- Structure de la table `capteurs`
--

CREATE TABLE `capteurs` (
  `id` int(11) NOT NULL,
  `name` varchar(50) NOT NULL COMMENT 'Nom lisible du capteur',
  `type` enum('temperature','ph','humidity','ec') NOT NULL,
  `unit` varchar(10) NOT NULL DEFAULT '' COMMENT 'Unité de mesure',
  `actif` tinyint(1) NOT NULL DEFAULT 1 COMMENT '1 = en service',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Capteurs physiques de la tour aéroponique';

--
-- Déchargement des données de la table `capteurs`
--

INSERT INTO `capteurs` (`id`, `name`, `type`, `unit`, `actif`, `created_at`) VALUES
(1, 'Capteur Température', 'temperature', '°C', 1, '2026-04-08 17:09:58'),
(2, 'Capteur pH', 'ph', '', 1, '2026-04-08 17:09:58'),
(3, 'Capteur Humidité', 'humidity', '%', 1, '2026-04-08 17:09:58'),
(4, 'Capteur EC', 'ec', 'mS/cm', 1, '2026-04-08 17:09:58');

-- --------------------------------------------------------

--
-- Doublure de structure pour la vue `daily_averages`
-- (Voir ci-dessous la vue réelle)
--
CREATE TABLE `daily_averages` (
`day` date
,`metric` enum('temperature','ph','humidity','ec')
,`daily_average` decimal(8,2)
,`daily_min` decimal(7,2)
,`daily_max` decimal(7,2)
);

-- --------------------------------------------------------

--
-- Doublure de structure pour la vue `latest_mesures`
-- (Voir ci-dessous la vue réelle)
--
CREATE TABLE `latest_mesures` (
`metric` enum('temperature','ph','humidity','ec')
,`value` decimal(7,2)
,`timestamp` datetime
);

-- --------------------------------------------------------

--
-- Doublure de structure pour la vue `latest_pivot`
-- (Voir ci-dessous la vue réelle)
--
CREATE TABLE `latest_pivot` (
`temp` decimal(7,2)
,`ph` decimal(7,2)
,`humid` decimal(7,2)
,`ec` decimal(7,2)
,`timestamp` datetime
);

-- --------------------------------------------------------

--
-- Structure de la table `mesures`
--

CREATE TABLE `mesures` (
  `id` bigint(20) NOT NULL,
  `sensor_id` int(11) NOT NULL,
  `value` decimal(7,2) NOT NULL COMMENT 'Valeur brute du capteur',
  `measured_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='Historique de toutes les mesures des capteurs';

--
-- Déchargement des données de la table `mesures`
--

INSERT INTO `mesures` (`id`, `sensor_id`, `value`, `measured_at`) VALUES
(1, 1, 22.10, '2026-01-26 08:00:00'),
(2, 1, 21.80, '2026-01-26 14:00:00'),
(3, 1, 22.50, '2026-01-26 20:00:00'),
(4, 1, 22.40, '2026-01-27 08:00:00'),
(5, 1, 23.10, '2026-01-27 14:00:00'),
(6, 1, 22.90, '2026-01-27 20:00:00'),
(7, 1, 23.20, '2026-01-28 08:00:00'),
(8, 1, 23.50, '2026-01-28 14:00:00'),
(9, 1, 23.00, '2026-01-28 20:00:00'),
(10, 1, 22.80, '2026-01-29 08:00:00'),
(11, 1, 24.00, '2026-01-29 14:00:00'),
(12, 1, 23.60, '2026-01-29 20:00:00'),
(13, 1, 24.10, '2026-01-30 08:00:00'),
(14, 1, 24.50, '2026-01-30 14:00:00'),
(15, 1, 24.20, '2026-01-30 20:00:00'),
(16, 1, 23.50, '2026-01-31 08:00:00'),
(17, 1, 23.80, '2026-01-31 14:00:00'),
(18, 1, 23.40, '2026-01-31 20:00:00'),
(19, 1, 23.80, '2026-02-01 08:00:00'),
(20, 1, 24.20, '2026-02-01 14:00:00'),
(21, 1, 23.90, '2026-02-01 20:00:00'),
(22, 2, 6.10, '2026-01-26 08:00:00'),
(23, 2, 6.00, '2026-01-26 14:00:00'),
(24, 2, 6.15, '2026-01-26 20:00:00'),
(25, 2, 6.00, '2026-01-27 08:00:00'),
(26, 2, 5.95, '2026-01-27 14:00:00'),
(27, 2, 6.05, '2026-01-27 20:00:00'),
(28, 2, 5.90, '2026-01-28 08:00:00'),
(29, 2, 5.85, '2026-01-28 14:00:00'),
(30, 2, 5.95, '2026-01-28 20:00:00'),
(31, 2, 6.20, '2026-01-29 08:00:00'),
(32, 2, 6.15, '2026-01-29 14:00:00'),
(33, 2, 6.25, '2026-01-29 20:00:00'),
(34, 2, 6.10, '2026-01-30 08:00:00'),
(35, 2, 6.05, '2026-01-30 14:00:00'),
(36, 2, 6.10, '2026-01-30 20:00:00'),
(37, 2, 5.80, '2026-01-31 08:00:00'),
(38, 2, 5.75, '2026-01-31 14:00:00'),
(39, 2, 5.85, '2026-01-31 20:00:00'),
(40, 2, 6.00, '2026-02-01 08:00:00'),
(41, 2, 6.05, '2026-02-01 14:00:00'),
(42, 2, 6.00, '2026-02-01 20:00:00'),
(43, 3, 68.50, '2026-01-26 08:00:00'),
(44, 3, 69.20, '2026-01-26 14:00:00'),
(45, 3, 70.00, '2026-01-26 20:00:00'),
(46, 3, 70.20, '2026-01-27 08:00:00'),
(47, 3, 70.50, '2026-01-27 14:00:00'),
(48, 3, 71.00, '2026-01-27 20:00:00'),
(49, 3, 69.80, '2026-01-28 08:00:00'),
(50, 3, 70.30, '2026-01-28 14:00:00'),
(51, 3, 69.50, '2026-01-28 20:00:00'),
(52, 3, 71.50, '2026-01-29 08:00:00'),
(53, 3, 72.00, '2026-01-29 14:00:00'),
(54, 3, 71.80, '2026-01-29 20:00:00'),
(55, 3, 70.00, '2026-01-30 08:00:00'),
(56, 3, 70.50, '2026-01-30 14:00:00'),
(57, 3, 69.80, '2026-01-30 20:00:00'),
(58, 3, 68.90, '2026-01-31 08:00:00'),
(59, 3, 69.40, '2026-01-31 14:00:00'),
(60, 3, 68.60, '2026-01-31 20:00:00'),
(61, 3, 72.10, '2026-02-01 08:00:00'),
(62, 3, 72.50, '2026-02-01 14:00:00'),
(63, 3, 71.90, '2026-02-01 20:00:00'),
(64, 4, 1.85, '2026-01-26 08:00:00'),
(65, 4, 1.88, '2026-01-26 14:00:00'),
(66, 4, 1.90, '2026-01-26 20:00:00'),
(67, 4, 1.92, '2026-01-27 08:00:00'),
(68, 4, 1.95, '2026-01-27 14:00:00'),
(69, 4, 1.93, '2026-01-27 20:00:00'),
(70, 4, 2.01, '2026-01-28 08:00:00'),
(71, 4, 2.05, '2026-01-28 14:00:00'),
(72, 4, 2.00, '2026-01-28 20:00:00'),
(73, 4, 1.98, '2026-01-29 08:00:00'),
(74, 4, 2.00, '2026-01-29 14:00:00'),
(75, 4, 1.97, '2026-01-29 20:00:00'),
(76, 4, 2.15, '2026-01-30 08:00:00'),
(77, 4, 2.18, '2026-01-30 14:00:00'),
(78, 4, 2.12, '2026-01-30 20:00:00'),
(79, 4, 2.08, '2026-01-31 08:00:00'),
(80, 4, 2.10, '2026-01-31 14:00:00'),
(81, 4, 2.06, '2026-01-31 20:00:00'),
(82, 4, 2.12, '2026-02-01 08:00:00'),
(83, 4, 2.15, '2026-02-01 14:00:00'),
(84, 4, 2.11, '2026-02-01 20:00:00');

-- --------------------------------------------------------

--
-- Doublure de structure pour la vue `weekly_averages`
-- (Voir ci-dessous la vue réelle)
--
CREATE TABLE `weekly_averages` (
`year` int(4)
,`week` int(2)
,`metric` enum('temperature','ph','humidity','ec')
,`weekly_average` decimal(8,2)
);

-- --------------------------------------------------------

--
-- Structure de la vue `daily_averages`
--
DROP TABLE IF EXISTS `daily_averages`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `daily_averages`  AS SELECT cast(`m`.`measured_at` as date) AS `day`, `c`.`type` AS `metric`, round(avg(`m`.`value`),2) AS `daily_average`, round(min(`m`.`value`),2) AS `daily_min`, round(max(`m`.`value`),2) AS `daily_max` FROM (`mesures` `m` join `capteurs` `c` on(`c`.`id` = `m`.`sensor_id`)) WHERE `m`.`measured_at` >= curdate() - interval 7 day GROUP BY cast(`m`.`measured_at` as date), `c`.`type` ORDER BY cast(`m`.`measured_at` as date) ASC ;

-- --------------------------------------------------------

--
-- Structure de la vue `latest_mesures`
--
DROP TABLE IF EXISTS `latest_mesures`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `latest_mesures`  AS SELECT `c`.`type` AS `metric`, `m`.`value` AS `value`, `m`.`measured_at` AS `timestamp` FROM (`mesures` `m` join `capteurs` `c` on(`c`.`id` = `m`.`sensor_id`)) WHERE `m`.`measured_at` = (select max(`m2`.`measured_at`) from `mesures` `m2` where `m2`.`sensor_id` = `m`.`sensor_id`) ORDER BY `c`.`id` ASC ;

-- --------------------------------------------------------

--
-- Structure de la vue `latest_pivot`
--
DROP TABLE IF EXISTS `latest_pivot`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `latest_pivot`  AS SELECT max(case when `c`.`type` = 'temperature' then `m`.`value` end) AS `temp`, max(case when `c`.`type` = 'ph' then `m`.`value` end) AS `ph`, max(case when `c`.`type` = 'humidity' then `m`.`value` end) AS `humid`, max(case when `c`.`type` = 'ec' then `m`.`value` end) AS `ec`, max(`m`.`measured_at`) AS `timestamp` FROM (`mesures` `m` join `capteurs` `c` on(`c`.`id` = `m`.`sensor_id`)) WHERE `m`.`measured_at` >= (select max(`mesures`.`measured_at`) - interval 5 minute from `mesures`) ;

-- --------------------------------------------------------

--
-- Structure de la vue `weekly_averages`
--
DROP TABLE IF EXISTS `weekly_averages`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `weekly_averages`  AS SELECT year(`m`.`measured_at`) AS `year`, week(`m`.`measured_at`,1) AS `week`, `c`.`type` AS `metric`, round(avg(`m`.`value`),2) AS `weekly_average` FROM (`mesures` `m` join `capteurs` `c` on(`c`.`id` = `m`.`sensor_id`)) GROUP BY year(`m`.`measured_at`), week(`m`.`measured_at`,1), `c`.`type` ;

--
-- Index pour les tables déchargées
--

--
-- Index pour la table `alertes`
--
ALTER TABLE `alertes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sensor` (`sensor_id`),
  ADD KEY `idx_resolved` (`resolved`);

--
-- Index pour la table `capteurs`
--
ALTER TABLE `capteurs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_capteur_type` (`type`);

--
-- Index pour la table `mesures`
--
ALTER TABLE `mesures`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sensor` (`sensor_id`),
  ADD KEY `idx_date` (`measured_at`),
  ADD KEY `idx_sensor_date` (`sensor_id`,`measured_at`);

--
-- AUTO_INCREMENT pour les tables déchargées
--

--
-- AUTO_INCREMENT pour la table `alertes`
--
ALTER TABLE `alertes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT pour la table `capteurs`
--
ALTER TABLE `capteurs`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT pour la table `mesures`
--
ALTER TABLE `mesures`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=85;

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `alertes`
--
ALTER TABLE `alertes`
  ADD CONSTRAINT `fk_alerte_capteur` FOREIGN KEY (`sensor_id`) REFERENCES `capteurs` (`id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `mesures`
--
ALTER TABLE `mesures`
  ADD CONSTRAINT `fk_mesure_capteur` FOREIGN KEY (`sensor_id`) REFERENCES `capteurs` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
