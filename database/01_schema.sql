CREATE DATABASE IF NOT EXISTS karbon_ayak_izi
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE karbon_ayak_izi;

-- 1. Ana Tablolar
CREATE TABLE kullanicilar (
    kullanici_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    ad_soyad VARCHAR(120) NOT NULL,
    eposta VARCHAR(150) NOT NULL UNIQUE,
    sehir VARCHAR(80) NOT NULL,
    aylik_hedef_kg DECIMAL(10,2) NOT NULL DEFAULT 150.00,
    kayit_tarihi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE emisyon_kategorileri (
    kategori_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    kategori_adi VARCHAR(100) NOT NULL UNIQUE,
    aciklama TEXT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE rozetler (
    rozet_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    rozet_adi VARCHAR(100) NOT NULL UNIQUE,
    kosul VARCHAR(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. FK İçeren Tablolar
CREATE TABLE aktivite_turleri (
    tur_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    kategori_id INT UNSIGNED NOT NULL,
    tur_adi VARCHAR(120) NOT NULL,
    birim VARCHAR(30) NOT NULL,
    katsayi_kg_co2 DECIMAL(10,4) NOT NULL,
    UNIQUE KEY uq_kategori_tur (kategori_id, tur_adi),
    CONSTRAINT fk_aktivite_turleri_kategori
        FOREIGN KEY (kategori_id) REFERENCES emisyon_kategorileri (kategori_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE aktivite_kayitlari (
    kayit_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT UNSIGNED NOT NULL,
    tur_id INT UNSIGNED NOT NULL,
    miktar DECIMAL(10,2) NOT NULL,
    hesaplanan_emisyon_kg DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    tarih DATE NOT NULL,
    aciklama VARCHAR(255) NULL,
    CONSTRAINT fk_aktivite_kayitlari_kullanici
        FOREIGN KEY (kullanici_id) REFERENCES kullanicilar (kullanici_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_aktivite_kayitlari_tur
        FOREIGN KEY (tur_id) REFERENCES aktivite_turleri (tur_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE kullanici_rozetleri (
    kullanici_id INT UNSIGNED NOT NULL,
    rozet_id INT UNSIGNED NOT NULL,
    kazanilma_tarihi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (kullanici_id, rozet_id),
    CONSTRAINT fk_kullanici_rozetleri_kullanici
        FOREIGN KEY (kullanici_id) REFERENCES kullanicilar (kullanici_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_kullanici_rozetleri_rozet
        FOREIGN KEY (rozet_id) REFERENCES rozetler (rozet_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE aylik_hedefler (
    hedef_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT UNSIGNED NOT NULL,
    hedef_kg_co2 DECIMAL(10,2) NOT NULL,
    yil INT NOT NULL,
    ay TINYINT UNSIGNED NOT NULL,
    gerceklesen_kg DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    UNIQUE KEY uq_kullanici_donem (kullanici_id, yil, ay),
    CONSTRAINT fk_aylik_hedefler_kullanici
        FOREIGN KEY (kullanici_id) REFERENCES kullanicilar (kullanici_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE emisyon_loglari (
    log_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT UNSIGNED NULL,
    islem_tipi VARCHAR(50) NOT NULL,
    detay TEXT NULL,
    islem_tarihi DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_emisyon_loglari_kullanici
        FOREIGN KEY (kullanici_id) REFERENCES kullanicilar (kullanici_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;