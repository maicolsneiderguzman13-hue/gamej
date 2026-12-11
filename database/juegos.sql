-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: gamebase
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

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
-- Table structure for table `juego_catalogo`
--

DROP TABLE IF EXISTS `juego_catalogo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `juego_catalogo` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `titulo` varchar(120) NOT NULL,
  `categoria` varchar(40) NOT NULL,
  `plataforma` varchar(40) NOT NULL,
  `precio` int(11) NOT NULL,
  `imagen` varchar(120) NOT NULL,
  `stock` int(11) NOT NULL DEFAULT 0,
  `proximamente` tinyint(1) NOT NULL DEFAULT 0,
  `activo` tinyint(1) NOT NULL DEFAULT 1,
  `banner` varchar(120) DEFAULT NULL,
  `jugadores` varchar(60) DEFAULT NULL,
  `generos` varchar(80) DEFAULT NULL,
  `clasificacion` varchar(40) DEFAULT NULL,
  `calificacion` decimal(2,1) DEFAULT NULL,
  `num_calificaciones` int(11) NOT NULL DEFAULT 0,
  `descuento` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `juego_catalogo`
--

LOCK TABLES `juego_catalogo` WRITE;
/*!40000 ALTER TABLE `juego_catalogo` DISABLE KEYS */;
INSERT INTO `juego_catalogo` VALUES (1,'Resident Evil: Requiem Edicion Base','Terror','PS5',210000,'img/rerq.jpg',3,0,1,NULL,'Una persona','Survival horror y accion','Mayores de +18',4.9,3200,0),(2,'Resident Evil 4: Remake','Terror','PS5',90000,'img/re4.jpg',5,0,1,NULL,'Una persona','Accion y aventura','Mayores de +18',5.0,5000,0),(3,'Lego: Batman Legacy of the Dark Night','Aventura','PC',190000,'img/lego.jpg',6,0,1,NULL,NULL,NULL,NULL,NULL,0,0),(4,'Subnautica 2','Aventura','PC',120000,'img/sub.jpg',10,0,1,NULL,NULL,NULL,NULL,NULL,0,0),(5,'Resident Evil 2: Remake','Terror','PS5',110000,'img/re2.jpg',10,0,1,NULL,NULL,NULL,NULL,NULL,0,0),(6,'Silent Hill F','Terror','PS5',200000,'img/f.jpg',10,0,1,NULL,NULL,NULL,NULL,NULL,0,0),(7,'Grand Theft Auto VI','Accion','PS5',300000,'img/gta.jpg',2,1,1,NULL,NULL,NULL,NULL,NULL,0,0),(8,'Marvel Spiderman','Accion','PS5',170000,'img/ps.jpg',10,0,1,NULL,NULL,NULL,NULL,NULL,0,0),(9,'Gears Of War 3','Accion','Xbox',90000,'img/gears.jpg',10,0,1,NULL,NULL,NULL,NULL,NULL,0,0),(10,'Doom: The Dark Age','Accion','PC',158359,'img/doom.jpg',5,0,1,NULL,NULL,NULL,NULL,NULL,0,0),(11,'Cuphead','Indie','PC',60000,'img/cuphead.jpg',3,0,1,NULL,NULL,NULL,NULL,NULL,0,0),(12,'God Of War','Accion','PS5',140000,'img/gow.jpg',10,0,1,NULL,NULL,NULL,NULL,NULL,0,0),(13,'Call Of Duty: Modern Warfare 4','Accion','PC',100000,'img/COD4.jpg',5,0,1,NULL,NULL,NULL,NULL,NULL,0,32);
/*!40000 ALTER TABLE `juego_catalogo` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-11 15:53:26
