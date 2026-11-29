/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19-11.8.6-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: travel_map
-- ------------------------------------------------------
-- Server version	11.8.6-MariaDB-5ubuntu0.1 from Ubuntu

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Table structure for table `messages`
--

DROP TABLE IF EXISTS `messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `messages` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `region_id` int(11) NOT NULL,
  `nickname` varchar(30) NOT NULL,
  `content` varchar(300) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `region_id` (`region_id`),
  CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`region_id`) REFERENCES `regions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `messages`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `messages` WRITE;
/*!40000 ALTER TABLE `messages` DISABLE KEYS */;
/*!40000 ALTER TABLE `messages` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `photo_comments`
--

DROP TABLE IF EXISTS `photo_comments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `photo_comments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `photo_id` int(11) NOT NULL,
  `nickname` varchar(50) NOT NULL,
  `content` varchar(500) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `photo_id` (`photo_id`),
  CONSTRAINT `photo_comments_ibfk_1` FOREIGN KEY (`photo_id`) REFERENCES `region_photos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `photo_comments`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `photo_comments` WRITE;
/*!40000 ALTER TABLE `photo_comments` DISABLE KEYS */;
INSERT INTO `photo_comments` VALUES
(1,3,'인천둥이','대박~~~ 넘재밌었다'),
(2,4,'나는손흥민이다','손흥민 카페에서 공 대신 커피 다 흘린 날'),
(5,11,'나는이정현이다','플레이오프 또 갈 수 있겠지...'),
(6,15,'나는김도영이다','비 맞으면서 봤던,,,'),
(7,17,'얼레?예거','진격거 시청 투어의 시발점'),
(8,13,'캣냅','이건 신씨의 피아노 연주까지 봐야 하는데'),
(9,14,'동백꽃','폰 도둑들의 상황극이 인상깊었네요^^');
/*!40000 ALTER TABLE `photo_comments` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `region_photos`
--

DROP TABLE IF EXISTS `region_photos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `region_photos` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `region_slug` varchar(50) NOT NULL,
  `city` varchar(100) NOT NULL,
  `image_url` text NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `region_photos`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `region_photos` WRITE;
/*!40000 ALTER TABLE `region_photos` DISABLE KEYS */;
INSERT INTO `region_photos` VALUES
(3,'incheon','인천','https://i.ibb.co/0RCzDwNS/Kakao-Talk-20261127-191010347-01.jpg','2026-11-28 15:04:28'),
(4,'gangwon','춘천','https://i.ibb.co/GQRjdqT3/Kakao-Talk-20261127-191010347.jpg','2026-11-28 15:10:29'),
(5,'gyeonggi','수원','https://i.ibb.co/Gvr3Mp3f/Kakao-Talk-20261127-191010347-02.jpg','2026-11-28 15:13:08'),
(6,'gyeonggi','안양','https://i.ibb.co/N27sX86s/Kakao-Talk-20261127-191010347-10.jpg','2026-11-28 15:13:27'),
(7,'gyeonggi','성남','https://i.ibb.co/rRVXSPVq/Kakao-Talk-20261127-191010347-14.jpg','2026-11-28 15:14:00'),
(9,'chungnam','천안','https://i.ibb.co/SwtYxJ3k/Kakao-Talk-20261127-191010347-12.jpg','2026-11-28 15:19:35'),
(11,'gyeongnam','창원','https://i.ibb.co/Psy5Zwst/Kakao-Talk-20261127-191010347-07.jpg','2026-11-28 15:20:58'),
(12,'gyeonggi','고양','https://i.ibb.co/GQYFGBsM/Kakao-Talk-20261127-191010347-13.jpg','2026-11-28 15:22:13'),
(13,'busan','부산','https://i.ibb.co/4wbJ2rGD/Kakao-Talk-20261127-191010347-04.jpg','2026-11-28 15:22:35'),
(14,'jeonnam','여수','https://i.ibb.co/8nBHXYCm/Kakao-Talk-20261127-191010347-05.jpg','2026-11-28 15:22:51'),
(15,'gwangju','광주','https://i.ibb.co/d4jVHwDQ/Kakao-Talk-20261127-191010347-08.jpg','2026-11-28 15:23:31'),
(16,'gyeongbuk','경주','https://i.ibb.co/gL13D6JJ/Kakao-Talk-20261127-191010347-06.jpg','2026-11-28 15:24:33'),
(17,'daejeon','대전','https://i.ibb.co/7dd9bxv0/Kakao-Talk-20261127-191010347-09.jpg','2026-11-28 15:36:57'),
(18,'gangwon','강릉','https://i.ibb.co/L7pnNBg/Kakao-Talk-20261127-191010347-03.jpg','2026-11-28 15:37:34'),
(19,'seoul','서울','https://i.ibb.co/qYVYC2sz/Kakao-Talk-20261127-191010347-11.jpg','2026-11-28 15:45:56');
/*!40000 ALTER TABLE `region_photos` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `regions`
--

DROP TABLE IF EXISTS `regions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `regions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `image_path` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `regions`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `regions` WRITE;
/*!40000 ALTER TABLE `regions` DISABLE KEYS */;
INSERT INTO `regions` VALUES
(1,'서울',NULL),
(2,'인천',NULL),
(3,'경기북부',NULL),
(4,'경기남부',NULL),
(5,'강원북부',NULL),
(6,'강원남부',NULL),
(7,'충청북도',NULL),
(8,'충청남도',NULL),
(9,'대전',NULL),
(10,'세종',NULL),
(11,'전북',NULL),
(12,'전남',NULL),
(13,'광주',NULL),
(14,'경북',NULL),
(15,'경남',NULL),
(16,'대구',NULL),
(17,'부산',NULL),
(18,'울산',NULL),
(19,'제주',NULL);
/*!40000 ALTER TABLE `regions` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

-- Dump completed on 2026-11-29  5:14:25
