CREATE DATABASE IF NOT EXISTS karbon_ayak_izi CHARACTER SET utf8mb4;
USE karbon_ayak_izi;

CREATE TABLE kullanicilar (
    kullanici_id INT AUTO_INCREMENT PRIMARY KEY,
    ad_soyad VARCHAR(120) NOT NULL,
    eposta VARCHAR(150) NOT NULL UNIQUE,
    sehir VARCHAR(80) NOT NULL,
    aylik_hedef_kg DECIMAL(10,2) DEFAULT 150.00,
    kayit_tarihi DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE emisyon_kategorileri (
    kategori_id INT AUTO_INCREMENT PRIMARY KEY,
    kategori_adi VARCHAR(100) NOT NULL UNIQUE,
    aciklama TEXT
);

CREATE TABLE rozetler (
    rozet_id INT AUTO_INCREMENT PRIMARY KEY,
    rozet_adi VARCHAR(100) NOT NULL UNIQUE,
    kosul VARCHAR(255) NOT NULL
);

CREATE TABLE aktivite_turleri (
    tur_id INT AUTO_INCREMENT PRIMARY KEY,
    kategori_id INT NOT NULL,
    tur_adi VARCHAR(120) NOT NULL,
    birim VARCHAR(30) NOT NULL,
    katsayi_kg_co2 DECIMAL(10,4) NOT NULL,
    FOREIGN KEY (kategori_id) REFERENCES emisyon_kategorileri(kategori_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE aktivite_kayitlari (
    kayit_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT NOT NULL,
    tur_id INT NOT NULL,
    miktar DECIMAL(10,2) NOT NULL,
    hesaplanan_emisyon_kg DECIMAL(10,2) DEFAULT 0.00,
    tarih DATE NOT NULL,
    aciklama VARCHAR(255),
    FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id)
        ON DELETE CASCADE,
    FOREIGN KEY (tur_id) REFERENCES aktivite_turleri(tur_id)
        ON DELETE RESTRICT
);

CREATE TABLE kullanici_rozetleri (
    kullanici_id INT NOT NULL,
    rozet_id INT NOT NULL,
    kazanilma_tarihi DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (kullanici_id, rozet_id),
    FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id)
        ON DELETE CASCADE,
    FOREIGN KEY (rozet_id) REFERENCES rozetler(rozet_id)
        ON DELETE CASCADE
);

CREATE TABLE aylik_hedefler (
    hedef_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT NOT NULL,
    hedef_kg_co2 DECIMAL(10,2) NOT NULL,
    yil INT NOT NULL,
    ay TINYINT NOT NULL,
    gerceklesen_kg DECIMAL(10,2) DEFAULT 0.00,
    UNIQUE (kullanici_id, yil, ay),
    FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id)
        ON DELETE CASCADE
);

CREATE TABLE emisyon_loglari (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT NULL,
    islem_tipi VARCHAR(50) NOT NULL,
    detay TEXT,
    islem_tarihi DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id)
        ON DELETE SET NULL
);