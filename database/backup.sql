SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT;
SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS;
SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION;
SET NAMES utf8mb4;
SET @OLD_TIME_ZONE=@@TIME_ZONE;
SET TIME_ZONE='+00:00';
SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0;
SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0;
SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO';
SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0;

CREATE DATABASE IF NOT EXISTS `karbon_ayak_izi` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT ENCRYPTION='N';

USE `karbon_ayak_izi`;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
CREATE TABLE `aktivite_kayitlari` (
  `kayit_id` int NOT NULL AUTO_INCREMENT,
  `kullanici_id` int NOT NULL,
  `tur_id` int NOT NULL,
  `miktar` decimal(10,2) NOT NULL,
  `hesaplanan_emisyon_kg` decimal(10,2) DEFAULT '0.00',
  `tarih` date NOT NULL,
  `aciklama` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`kayit_id`),
  KEY `tur_id` (`tur_id`),
  KEY `kullanici_tarih_indeksi` (`kullanici_id`,`tarih`),
  CONSTRAINT `aktivite_kayitlari_ibfk_1` FOREIGN KEY (`kullanici_id`) REFERENCES `kullanicilar` (`kullanici_id`) ON DELETE CASCADE,
  CONSTRAINT `aktivite_kayitlari_ibfk_2` FOREIGN KEY (`tur_id`) REFERENCES `aktivite_turleri` (`tur_id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
SET character_set_client = @saved_cs_client;

LOCK TABLES `aktivite_kayitlari` WRITE;
ALTER TABLE `aktivite_kayitlari` DISABLE KEYS;
INSERT INTO `aktivite_kayitlari` VALUES (1,1,3,20.00,0.70,'2026-12-01','Metro gidiş dönüş'),(2,1,5,100.00,44.00,'2026-12-03','Aylık elektrik'),(3,2,1,50.00,9.60,'2026-12-02','Şehir içi araç'),(4,2,6,30.00,60.60,'2026-12-04','Doğalgaz tüketimi'),(5,3,4,40.00,3.56,'2026-12-02','Haftalık otobüs'),(6,3,7,1.00,27.00,'2026-12-05','Kırmızı et'),(7,4,9,2.00,24.00,'2026-12-06','Kışlık giyim'),(8,5,2,100.00,17.10,'2026-12-04','Şehir dışı yol'),(9,6,5,80.00,35.20,'2026-12-05','Elektrik kullanımı'),(10,7,8,2.00,13.80,'2026-12-06','Tavuk tüketimi'),(11,8,10,10.00,3.44,'2026-12-07','Su tüketimi'),(12,9,1,100.00,19.20,'2026-12-08','Araç kullanımı');
ALTER TABLE `aktivite_kayitlari` ENABLE KEYS;
UNLOCK TABLES;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE TRIGGER `aktivite_eklemeden_once` BEFORE INSERT ON `aktivite_kayitlari` FOR EACH ROW BEGIN
    IF NEW.miktar IS NULL OR NEW.miktar <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Miktar sıfırdan büyük olmalıdır.';
    END IF;

    SET NEW.hesaplanan_emisyon_kg = NEW.miktar * (
        SELECT katsayi_kg_co2
        FROM aktivite_turleri
        WHERE tur_id = NEW.tur_id
    );
END;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE TRIGGER `aktivite_eklendikten_sonra` AFTER INSERT ON `aktivite_kayitlari` FOR EACH ROW BEGIN
    UPDATE aylik_hedefler
    SET gerceklesen_kg = (
        SELECT COALESCE(SUM(hesaplanan_emisyon_kg), 0)
        FROM aktivite_kayitlari
        WHERE kullanici_id = NEW.kullanici_id
          AND YEAR(tarih) = YEAR(NEW.tarih)
          AND MONTH(tarih) = MONTH(NEW.tarih)
    )
    WHERE kullanici_id = NEW.kullanici_id
      AND yil = YEAR(NEW.tarih)
      AND ay = MONTH(NEW.tarih);

    INSERT INTO kullanici_rozetleri (kullanici_id, rozet_id)
    SELECT NEW.kullanici_id, rozet_id
    FROM rozetler
    WHERE rozet_adi = 'Düşük Emisyon'
      AND (
          SELECT SUM(hesaplanan_emisyon_kg)
          FROM aktivite_kayitlari
          WHERE kullanici_id = NEW.kullanici_id
            AND YEAR(tarih) = YEAR(NEW.tarih)
            AND MONTH(tarih) = MONTH(NEW.tarih)
      ) < 100
    ON DUPLICATE KEY UPDATE kazanilma_tarihi = kullanici_rozetleri.kazanilma_tarihi;
END;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE TRIGGER `aktivite_guncellemeden_once` BEFORE UPDATE ON `aktivite_kayitlari` FOR EACH ROW BEGIN
    IF NEW.miktar IS NULL OR NEW.miktar <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Miktar sıfırdan büyük olmalıdır.';
    END IF;

    IF NEW.miktar <> OLD.miktar OR NEW.tur_id <> OLD.tur_id THEN
        SET NEW.hesaplanan_emisyon_kg = NEW.miktar * (
            SELECT katsayi_kg_co2
            FROM aktivite_turleri
            WHERE tur_id = NEW.tur_id
        );
    ELSE
        SET NEW.hesaplanan_emisyon_kg = OLD.hesaplanan_emisyon_kg;
    END IF;
END;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE TRIGGER `aktivite_guncellendikten_sonra` AFTER UPDATE ON `aktivite_kayitlari` FOR EACH ROW BEGIN
    UPDATE aylik_hedefler
    SET gerceklesen_kg = (
        SELECT COALESCE(SUM(hesaplanan_emisyon_kg), 0)
        FROM aktivite_kayitlari
        WHERE kullanici_id = aylik_hedefler.kullanici_id
          AND YEAR(tarih) = aylik_hedefler.yil
          AND MONTH(tarih) = aylik_hedefler.ay
    )
    WHERE (kullanici_id = OLD.kullanici_id AND yil = YEAR(OLD.tarih) AND ay = MONTH(OLD.tarih))
       OR (kullanici_id = NEW.kullanici_id AND yil = YEAR(NEW.tarih) AND ay = MONTH(NEW.tarih));
END;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE TRIGGER `aktivite_silmeden_once` BEFORE DELETE ON `aktivite_kayitlari` FOR EACH ROW BEGIN
    INSERT INTO emisyon_loglari (kullanici_id, islem_tipi, detay)
    VALUES (
        OLD.kullanici_id,
        'KAYIT_SILINDI',
        CONCAT(
            'Kayıt numarası: ', OLD.kayit_id,
            ', tür numarası: ', OLD.tur_id,
            ', tarih: ', OLD.tarih,
            ', miktar: ', OLD.miktar,
            ', emisyon: ', COALESCE(OLD.hesaplanan_emisyon_kg, 0), ' kg',
            ', açıklama: ', COALESCE(OLD.aciklama, '')
        )
    );
END;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE TRIGGER `aktivite_silindikten_sonra` AFTER DELETE ON `aktivite_kayitlari` FOR EACH ROW BEGIN
    UPDATE aylik_hedefler
    SET gerceklesen_kg = (
        SELECT COALESCE(SUM(hesaplanan_emisyon_kg), 0)
        FROM aktivite_kayitlari
        WHERE kullanici_id = OLD.kullanici_id
          AND YEAR(tarih) = YEAR(OLD.tarih)
          AND MONTH(tarih) = MONTH(OLD.tarih)
    )
    WHERE kullanici_id = OLD.kullanici_id
      AND yil = YEAR(OLD.tarih)
      AND ay = MONTH(OLD.tarih);
END;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
CREATE TABLE `aktivite_turleri` (
  `tur_id` int NOT NULL AUTO_INCREMENT,
  `kategori_id` int NOT NULL,
  `tur_adi` varchar(120) NOT NULL,
  `birim` varchar(30) NOT NULL,
  `katsayi_kg_co2` decimal(10,4) NOT NULL,
  PRIMARY KEY (`tur_id`),
  KEY `kategori_id` (`kategori_id`),
  CONSTRAINT `aktivite_turleri_ibfk_1` FOREIGN KEY (`kategori_id`) REFERENCES `emisyon_kategorileri` (`kategori_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
SET character_set_client = @saved_cs_client;

LOCK TABLES `aktivite_turleri` WRITE;
ALTER TABLE `aktivite_turleri` DISABLE KEYS;
INSERT INTO `aktivite_turleri` VALUES (1,1,'Benzinli Araç','km',0.1920),(2,1,'Dizel Araç','km',0.1710),(3,1,'Metro / Tramvay','km',0.0350),(4,1,'Otobüs','km',0.0890),(5,2,'Elektrik','kWh',0.4400),(6,2,'Doğalgaz','m3',2.0200),(7,3,'Kırmızı Et','kg',27.0000),(8,3,'Tavuk Eti','kg',6.9000),(9,4,'Giyim Ürünü','adet',12.0000),(10,5,'Su Tüketimi','m3',0.3440);
ALTER TABLE `aktivite_turleri` ENABLE KEYS;
UNLOCK TABLES;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
CREATE TABLE `aylik_hedefler` (
  `hedef_id` int NOT NULL AUTO_INCREMENT,
  `kullanici_id` int NOT NULL,
  `hedef_kg_co2` decimal(10,2) NOT NULL,
  `yil` int NOT NULL,
  `ay` tinyint NOT NULL,
  `gerceklesen_kg` decimal(10,2) DEFAULT '0.00',
  PRIMARY KEY (`hedef_id`),
  UNIQUE KEY `kullanici_id` (`kullanici_id`,`yil`,`ay`),
  CONSTRAINT `aylik_hedefler_ibfk_1` FOREIGN KEY (`kullanici_id`) REFERENCES `kullanicilar` (`kullanici_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
SET character_set_client = @saved_cs_client;

LOCK TABLES `aylik_hedefler` WRITE;
ALTER TABLE `aylik_hedefler` DISABLE KEYS;
INSERT INTO `aylik_hedefler` VALUES (1,1,140.00,2026,12,44.70),(2,2,150.00,2026,12,70.20),(3,3,160.00,2026,12,30.56),(4,4,130.00,2026,12,24.00),(5,5,145.00,2026,12,17.10),(6,6,120.00,2026,12,35.20),(7,7,155.00,2026,12,13.80),(8,8,170.00,2026,12,3.44),(9,9,135.00,2026,12,19.20),(10,10,150.00,2026,12,0.00);
ALTER TABLE `aylik_hedefler` ENABLE KEYS;
UNLOCK TABLES;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
CREATE TABLE `emisyon_kategorileri` (
  `kategori_id` int NOT NULL AUTO_INCREMENT,
  `kategori_adi` varchar(100) NOT NULL,
  `aciklama` text,
  PRIMARY KEY (`kategori_id`),
  UNIQUE KEY `kategori_adi` (`kategori_adi`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
SET character_set_client = @saved_cs_client;

LOCK TABLES `emisyon_kategorileri` WRITE;
ALTER TABLE `emisyon_kategorileri` DISABLE KEYS;
INSERT INTO `emisyon_kategorileri` VALUES (1,'Ulaşım','Araç ve toplu taşıma emisyonları'),(2,'Enerji','Elektrik ve doğalgaz tüketimi'),(3,'Beslenme','Gıda tüketimi kaynaklı emisyonlar'),(4,'Alışveriş','Giyim ve günlük ürün alımları'),(5,'Su/Atık','Su ve evsel atık emisyonları');
ALTER TABLE `emisyon_kategorileri` ENABLE KEYS;
UNLOCK TABLES;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
CREATE TABLE `emisyon_loglari` (
  `log_id` int NOT NULL AUTO_INCREMENT,
  `kullanici_id` int DEFAULT NULL,
  `islem_tipi` varchar(50) NOT NULL,
  `detay` text,
  `islem_tarihi` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`),
  KEY `kullanici_id` (`kullanici_id`),
  KEY `islem_tipi_tarih_indeksi` (`islem_tipi`,`islem_tarihi`),
  CONSTRAINT `emisyon_loglari_ibfk_1` FOREIGN KEY (`kullanici_id`) REFERENCES `kullanicilar` (`kullanici_id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
SET character_set_client = @saved_cs_client;

LOCK TABLES `emisyon_loglari` WRITE;
ALTER TABLE `emisyon_loglari` DISABLE KEYS;
INSERT INTO `emisyon_loglari` VALUES (1,1,'KAYIT_EKLENDI','Metro kaydı eklendi','2026-12-20 16:47:55'),(2,2,'KAYIT_EKLENDI','Doğalgaz kaydı eklendi','2026-12-20 16:47:55'),(3,3,'ROZET_KAZANILDI','Toplu Taşıma Dostu rozeti','2026-12-20 16:47:55'),(4,6,'ROZET_KAZANILDI','Yeşil Enerji rozeti','2026-12-20 16:47:55'),(5,NULL,'SISTEM','Başlangıç verileri yüklendi','2026-12-20 16:47:55');
ALTER TABLE `emisyon_loglari` ENABLE KEYS;
UNLOCK TABLES;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
CREATE VIEW `kategori_emisyon_ozeti` AS SELECT
 1 AS `kategori_id`,
 1 AS `kategori_adi`,
 1 AS `toplam_kayit`,
 1 AS `toplam_emisyon_kg`;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
CREATE VIEW `kullanici_emisyon_ozeti` AS SELECT
 1 AS `kullanici_id`,
 1 AS `ad_soyad`,
 1 AS `toplam_kayit`,
 1 AS `toplam_emisyon_kg`;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
CREATE TABLE `kullanici_rozetleri` (
  `kullanici_id` int NOT NULL,
  `rozet_id` int NOT NULL,
  `kazanilma_tarihi` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`kullanici_id`,`rozet_id`),
  KEY `rozet_id` (`rozet_id`),
  CONSTRAINT `kullanici_rozetleri_ibfk_1` FOREIGN KEY (`kullanici_id`) REFERENCES `kullanicilar` (`kullanici_id`) ON DELETE CASCADE,
  CONSTRAINT `kullanici_rozetleri_ibfk_2` FOREIGN KEY (`rozet_id`) REFERENCES `rozetler` (`rozet_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
SET character_set_client = @saved_cs_client;

LOCK TABLES `kullanici_rozetleri` WRITE;
ALTER TABLE `kullanici_rozetleri` DISABLE KEYS;
INSERT INTO `kullanici_rozetleri` VALUES (1,1,'2026-12-20 16:47:55'),(1,2,'2026-12-20 16:47:55'),(2,1,'2026-12-20 16:47:55'),(3,1,'2026-12-20 16:47:55'),(3,2,'2026-12-20 16:47:55'),(4,3,'2026-12-20 16:47:55'),(5,1,'2026-12-20 16:47:55'),(6,5,'2026-12-20 16:47:55'),(7,4,'2026-12-20 16:47:55'),(8,1,'2026-12-20 16:47:55');
ALTER TABLE `kullanici_rozetleri` ENABLE KEYS;
UNLOCK TABLES;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
CREATE TABLE `kullanicilar` (
  `kullanici_id` int NOT NULL AUTO_INCREMENT,
  `ad_soyad` varchar(120) NOT NULL,
  `eposta` varchar(150) NOT NULL,
  `sehir` varchar(80) NOT NULL,
  `aylik_hedef_kg` decimal(10,2) DEFAULT '150.00',
  `kayit_tarihi` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`kullanici_id`),
  UNIQUE KEY `eposta` (`eposta`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
SET character_set_client = @saved_cs_client;

LOCK TABLES `kullanicilar` WRITE;
ALTER TABLE `kullanicilar` DISABLE KEYS;
INSERT INTO `kullanicilar` VALUES (1,'Oğuzhan Fişek','oguzhan@ornek.com','İzmir',140.00,'2026-12-20 16:47:55'),(2,'Ayşe Yılmaz','ayse@ornek.com','İstanbul',150.00,'2026-12-20 16:47:55'),(3,'Mehmet Kaya','mehmet@ornek.com','Ankara',160.00,'2026-12-20 16:47:55'),(4,'Zeynep Demir','zeynep@ornek.com','Bursa',130.00,'2026-12-20 16:47:55'),(5,'Caner Şahin','caner@ornek.com','Antalya',145.00,'2026-12-20 16:47:55'),(6,'Elif Çelik','elif@ornek.com','İzmir',120.00,'2026-12-20 16:47:55'),(7,'Burak Aydın','burak@ornek.com','Eskişehir',155.00,'2026-12-20 16:47:55'),(8,'Selin Arslan','selin@ornek.com','Adana',170.00,'2026-12-20 16:47:55'),(9,'Emre Öztürk','emre@ornek.com','Trabzon',135.00,'2026-12-20 16:47:55'),(10,'Deniz Koç','deniz@ornek.com','Konya',150.00,'2026-12-20 16:47:55');
ALTER TABLE `kullanicilar` ENABLE KEYS;
UNLOCK TABLES;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE TRIGGER `kullanici_guncellendikten_sonra` AFTER UPDATE ON `kullanicilar` FOR EACH ROW BEGIN
    IF NOT (OLD.aylik_hedef_kg <=> NEW.aylik_hedef_kg) THEN
        INSERT INTO emisyon_loglari (kullanici_id, islem_tipi, detay)
        VALUES (
            NEW.kullanici_id,
            'HEDEF_DEGISTI',
            CONCAT(
                'Eski hedef: ', COALESCE(OLD.aylik_hedef_kg, 'belirtilmedi'),
                ', yeni hedef: ', COALESCE(NEW.aylik_hedef_kg, 'belirtilmedi')
            )
        );
    END IF;
END;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
CREATE TABLE `rozetler` (
  `rozet_id` int NOT NULL AUTO_INCREMENT,
  `rozet_adi` varchar(100) NOT NULL,
  `kosul` varchar(255) NOT NULL,
  PRIMARY KEY (`rozet_id`),
  UNIQUE KEY `rozet_adi` (`rozet_adi`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
SET character_set_client = @saved_cs_client;

LOCK TABLES `rozetler` WRITE;
ALTER TABLE `rozetler` DISABLE KEYS;
INSERT INTO `rozetler` VALUES (1,'İlk Adım','İlk aktivite kaydını oluşturmak'),(2,'Toplu Taşıma Dostu','Toplu taşıma veya bisiklet kullanmak'),(3,'Düşük Emisyon','Aylık emisyonu 100 kg altında tutmak'),(4,'Hedef Şampiyonu','Aylık karbon hedefini aşmamak'),(5,'Yeşil Enerji','Tasarruflu enerji kaydı girmek');
ALTER TABLE `rozetler` ENABLE KEYS;
UNLOCK TABLES;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_aktiviteleri_listele`(
    IN p_kullanici_id INT UNSIGNED
)
BEGIN
    SELECT a.kayit_id, a.tur_id AS aktivite_turu_id, k.kategori_adi, t.tur_adi, t.birim,
           a.miktar, a.hesaplanan_emisyon_kg, a.tarih, a.aciklama
    FROM aktivite_kayitlari a
    INNER JOIN aktivite_turleri t ON a.tur_id = t.tur_id
    INNER JOIN emisyon_kategorileri k ON t.kategori_id = k.kategori_id
    WHERE a.kullanici_id = p_kullanici_id
    ORDER BY a.tarih DESC;
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_aktivite_ekle`(
    IN p_kullanici_id INT UNSIGNED,
    IN p_aktivite_turu_id INT UNSIGNED,
    IN p_miktar DECIMAL(10,2),
    IN p_tarih DATE,
    IN p_aciklama VARCHAR(255)
)
BEGIN
    DECLARE v_katsayi DECIMAL(10,4);
    DECLARE v_emisyon DECIMAL(10,2);

    SELECT katsayi_kg_co2 INTO v_katsayi
    FROM aktivite_turleri
    WHERE tur_id = p_aktivite_turu_id;

    SET v_emisyon = p_miktar * v_katsayi;

    INSERT INTO aktivite_kayitlari (kullanici_id, tur_id, miktar, hesaplanan_emisyon_kg, tarih, aciklama)
    VALUES (p_kullanici_id, p_aktivite_turu_id, p_miktar, v_emisyon, p_tarih, p_aciklama);
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_aktivite_sil`(
    IN p_kayit_id INT UNSIGNED
)
BEGIN
    DELETE FROM aktivite_kayitlari WHERE kayit_id = p_kayit_id;
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_aktivite_turleri_listele`()
BEGIN
    SELECT t.tur_id AS aktivite_turu_id, k.kategori_adi, t.tur_adi, t.birim, t.katsayi_kg_co2
    FROM aktivite_turleri t
    INNER JOIN emisyon_kategorileri k ON t.kategori_id = k.kategori_id
    ORDER BY k.kategori_adi, t.tur_adi;
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_kullanicilari_listele`()
BEGIN
    SELECT kullanici_id, ad_soyad, eposta, sehir, aylik_hedef_kg, kayit_tarihi
    FROM kullanicilar
    ORDER BY ad_soyad;
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_kullanici_ekle`(
    IN p_ad_soyad VARCHAR(120),
    IN p_eposta VARCHAR(150),
    IN p_sehir VARCHAR(80),
    IN p_aylik_hedef_kg DECIMAL(10,2)
)
BEGIN
    INSERT INTO kullanicilar (ad_soyad, eposta, sehir, aylik_hedef_kg)
    VALUES (p_ad_soyad, p_eposta, p_sehir, p_aylik_hedef_kg);
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_kullanici_hedef_guncelle`(
    IN p_kullanici_id INT UNSIGNED,
    IN p_yeni_hedef_kg DECIMAL(10,2)
)
BEGIN
    UPDATE kullanicilar
    SET aylik_hedef_kg = p_yeni_hedef_kg
    WHERE kullanici_id = p_kullanici_id;
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_kullanici_hedef_ve_log_guncelle`(
    IN p_kullanici_id INT UNSIGNED,
    IN p_yeni_hedef_kg DECIMAL(10,2),
    IN p_yil INT,
    IN p_ay TINYINT UNSIGNED
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION ROLLBACK;

    START TRANSACTION;
        UPDATE kullanicilar SET aylik_hedef_kg = p_yeni_hedef_kg WHERE kullanici_id = p_kullanici_id;
        INSERT INTO emisyon_loglari (kullanici_id, islem_tipi, detay)
        VALUES (p_kullanici_id, 'HEDEF_GUNCELLE', CONCAT(p_yil, '/', p_ay, ' hedef: ', p_yeni_hedef_kg));
    COMMIT;
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_kullanici_ozet_rapor`()
BEGIN
    SELECT u.kullanici_id, u.ad_soyad, u.sehir, u.aylik_hedef_kg,
           COUNT(a.kayit_id) AS toplam_kayit,
           (SELECT COUNT(*) FROM kullanici_rozetleri kr WHERE kr.kullanici_id = u.kullanici_id) AS rozet_sayisi,
           COALESCE(SUM(a.hesaplanan_emisyon_kg), 0) AS toplam_emisyon_kg,
           COALESCE(SUM(CASE
               WHEN YEAR(a.tarih) = YEAR(CURRENT_DATE) AND MONTH(a.tarih) = MONTH(CURRENT_DATE)
               THEN a.hesaplanan_emisyon_kg
               ELSE 0
           END), 0) AS bu_ay_emisyon_kg
    FROM kullanicilar u
    LEFT JOIN aktivite_kayitlari a ON u.kullanici_id = a.kullanici_id
    GROUP BY u.kullanici_id, u.ad_soyad, u.sehir, u.aylik_hedef_kg
    ORDER BY toplam_emisyon_kg DESC;
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_kullanici_rozetleri`(
    IN p_kullanici_id INT UNSIGNED
)
BEGIN
    SELECT r.rozet_id, r.rozet_adi, r.kosul AS aciklama, kr.kazanilma_tarihi
    FROM kullanici_rozetleri kr
    INNER JOIN rozetler r ON kr.rozet_id = r.rozet_id
    WHERE kr.kullanici_id = p_kullanici_id;
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_ortalamanin_altindaki_kullanicilar`()
BEGIN
    SELECT kullanici_id, ad_soyad, aylik_hedef_kg
    FROM kullanicilar
    WHERE aylik_hedef_kg < (SELECT AVG(aylik_hedef_kg) FROM kullanicilar);
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;
SET @saved_cs_client      = @@character_set_client ;
SET @saved_cs_results     = @@character_set_results ;
SET @saved_col_connection = @@collation_connection ;
SET character_set_client  = utf8mb4 ;
SET character_set_results = utf8mb4 ;
SET collation_connection  = utf8mb4_0900_ai_ci ;
SET @saved_sql_mode       = @@sql_mode ;
SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' ;
DELIMITER ;;
CREATE PROCEDURE `sp_yuksek_emisyonlu_kullanicilar`()
BEGIN
    SELECT u.ad_soyad, SUM(a.hesaplanan_emisyon_kg) AS toplam_emisyon_kg
    FROM kullanicilar u
    INNER JOIN aktivite_kayitlari a ON u.kullanici_id = a.kullanici_id
    GROUP BY u.kullanici_id, u.ad_soyad
    HAVING SUM(a.hesaplanan_emisyon_kg) >= 30;
END ;;
DELIMITER ;
SET sql_mode              = @saved_sql_mode ;
SET character_set_client  = @saved_cs_client ;
SET character_set_results = @saved_cs_results ;
SET collation_connection  = @saved_col_connection ;

USE `karbon_ayak_izi`;
DROP VIEW IF EXISTS `kategori_emisyon_ozeti`;
SET @saved_cs_client          = @@character_set_client;
SET @saved_cs_results         = @@character_set_results;
SET @saved_col_connection     = @@collation_connection;
SET character_set_client      = utf8mb4;
SET character_set_results     = utf8mb4;
SET collation_connection      = utf8mb4_0900_ai_ci;
CREATE ALGORITHM=UNDEFINED
SQL SECURITY DEFINER
VIEW `kategori_emisyon_ozeti` AS select `kategori`.`kategori_id` AS `kategori_id`,`kategori`.`kategori_adi` AS `kategori_adi`,count(`kayit`.`kayit_id`) AS `toplam_kayit`,coalesce(sum(`kayit`.`hesaplanan_emisyon_kg`),0) AS `toplam_emisyon_kg` from ((`emisyon_kategorileri` `kategori` left join `aktivite_turleri` `tur` on((`tur`.`kategori_id` = `kategori`.`kategori_id`))) left join `aktivite_kayitlari` `kayit` on((`kayit`.`tur_id` = `tur`.`tur_id`))) group by `kategori`.`kategori_id`,`kategori`.`kategori_adi`;
SET character_set_client      = @saved_cs_client;
SET character_set_results     = @saved_cs_results;
SET collation_connection      = @saved_col_connection;
DROP VIEW IF EXISTS `kullanici_emisyon_ozeti`;
SET @saved_cs_client          = @@character_set_client;
SET @saved_cs_results         = @@character_set_results;
SET @saved_col_connection     = @@collation_connection;
SET character_set_client      = utf8mb4;
SET character_set_results     = utf8mb4;
SET collation_connection      = utf8mb4_0900_ai_ci;
CREATE ALGORITHM=UNDEFINED
SQL SECURITY DEFINER
VIEW `kullanici_emisyon_ozeti` AS select `kullanici`.`kullanici_id` AS `kullanici_id`,`kullanici`.`ad_soyad` AS `ad_soyad`,count(`kayit`.`kayit_id`) AS `toplam_kayit`,coalesce(sum(`kayit`.`hesaplanan_emisyon_kg`),0) AS `toplam_emisyon_kg` from (`kullanicilar` `kullanici` left join `aktivite_kayitlari` `kayit` on((`kayit`.`kullanici_id` = `kullanici`.`kullanici_id`))) group by `kullanici`.`kullanici_id`,`kullanici`.`ad_soyad`;
SET character_set_client      = @saved_cs_client;
SET character_set_results     = @saved_cs_results;
SET collation_connection      = @saved_col_connection;
SET TIME_ZONE=@OLD_TIME_ZONE;

SET SQL_MODE=@OLD_SQL_MODE;
SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS;
SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS;
SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT;
SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS;
SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION;
SET SQL_NOTES=@OLD_SQL_NOTES;
