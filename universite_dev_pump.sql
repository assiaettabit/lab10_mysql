-- Dump created by MySQL pump utility, version: 8.0.46, Win64 (x86_64)
-- Dump start time: Mon Dec 28 08:48:12 2026
-- Server version: 8.0.46

SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE;
SET SQL_MODE="NO_AUTO_VALUE_ON_ZERO";
SET @@SESSION.SQL_LOG_BIN= 0;
SET @OLD_TIME_ZONE=@@TIME_ZONE;
SET TIME_ZONE='+00:00';
SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT;
SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS;
SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION;
SET NAMES utf8mb4;
CREATE DATABASE /*!32312 IF NOT EXISTS*/ `universite_dev` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
CREATE TABLE `universite_dev`.`cours` (
`id_cours` int NOT NULL AUTO_INCREMENT,
`titre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
`credits` int NOT NULL,
PRIMARY KEY (`id_cours`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
;
CREATE TABLE `universite_dev`.`etudiant` (
`id_etudiant` int NOT NULL AUTO_INCREMENT,
`nom` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
`prenom` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
`email` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
PRIMARY KEY (`id_etudiant`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
;
INSERT INTO `universite_dev`.`cours` VALUES (1,"Bases de données",6),(2,"Algorithmique",5),(3,"Réseaux",4);
CREATE TABLE `universite_dev`.`inscription` (
`id_etudiant` int NOT NULL,
`id_cours` int NOT NULL,
`date_inscription` date DEFAULT NULL,
PRIMARY KEY (`id_etudiant`,`id_cours`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
;
DELIMITER //
CREATE DEFINER=`root`@`localhost` PROCEDURE `universite_dev`.`liste_etudiants`()
SELECT * FROM ETUDIANT//
DELIMITER ;
;
DELIMITER //
CREATE DEFINER=`root`@`localhost` EVENT `universite_dev`.`ev_nettoyage` ON SCHEDULE EVERY 1 DAY STARTS '2026-12-28 00:27:41' ON COMPLETION NOT PRESERVE ENABLE DO DELETE FROM INSCRIPTION
WHERE date_inscription < CURDATE() - INTERVAL 10 YEAR//
DELIMITER ;
;
INSERT INTO `universite_dev`.`etudiant` VALUES (1,"Alami","Sara","sara@univ.ma"),(2,"Bennani","Youssef","youssef@univ.ma"),(3,"Idrissi","Salma","salma@univ.ma");
INSERT INTO `universite_dev`.`inscription` VALUES (1,1,"2026-09-15"),(2,1,"2026-09-16"),(3,2,"2026-09-17");
USE `universite_dev`;
ALTER TABLE `universite_dev`.`etudiant` ADD UNIQUE KEY `email` (`email`);
DELIMITER //
/*!50017 CREATE*/ /*!50003 DEFINER=`root`@`localhost`*/ /*!50017 TRIGGER `universite_dev`.`trg_email` BEFORE INSERT ON `etudiant` FOR EACH ROW SET NEW.email = LOWER(NEW.email) */
//
DELIMITER ;
;
USE `universite_dev`;
ALTER TABLE `universite_dev`.`inscription` ADD KEY `id_cours` (`id_cours`);
ALTER TABLE `universite_dev`.`inscription` ADD CONSTRAINT `inscription_ibfk_1` FOREIGN KEY (`id_etudiant`) REFERENCES `etudiant` (`id_etudiant`);
ALTER TABLE `universite_dev`.`inscription` ADD CONSTRAINT `inscription_ibfk_2` FOREIGN KEY (`id_cours`) REFERENCES `cours` (`id_cours`);
SET TIME_ZONE=@OLD_TIME_ZONE;
SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT;
SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS;
SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;
SET SQL_MODE=@OLD_SQL_MODE;
-- Dump end time: Mon Dec 28 08:48:12 2026
