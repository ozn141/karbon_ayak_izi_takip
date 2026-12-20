USE karbon_ayak_izi;

DELIMITER //

CREATE PROCEDURE sp_kullanicilari_listele()
BEGIN
    SELECT kullanici_id, ad_soyad, eposta, sehir, aylik_hedef_kg, kayit_tarihi
    FROM kullanicilar
    ORDER BY ad_soyad;
END //

CREATE PROCEDURE sp_kullanici_ekle(
    IN p_ad_soyad VARCHAR(120),
    IN p_eposta VARCHAR(150),
    IN p_sehir VARCHAR(80),
    IN p_aylik_hedef_kg DECIMAL(10,2)
)
BEGIN
    INSERT INTO kullanicilar (ad_soyad, eposta, sehir, aylik_hedef_kg)
    VALUES (p_ad_soyad, p_eposta, p_sehir, p_aylik_hedef_kg);
END //

CREATE PROCEDURE sp_kullanici_hedef_guncelle(
    IN p_kullanici_id INT UNSIGNED,
    IN p_yeni_hedef_kg DECIMAL(10,2)
)
BEGIN
    UPDATE kullanicilar
    SET aylik_hedef_kg = p_yeni_hedef_kg
    WHERE kullanici_id = p_kullanici_id;
END //

CREATE PROCEDURE sp_aktivite_turleri_listele()
BEGIN
    SELECT t.tur_id AS aktivite_turu_id, k.kategori_adi, t.tur_adi, t.birim, t.katsayi_kg_co2
    FROM aktivite_turleri t
    INNER JOIN emisyon_kategorileri k ON t.kategori_id = k.kategori_id
    ORDER BY k.kategori_adi, t.tur_adi;
END //

CREATE PROCEDURE sp_aktiviteleri_listele(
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
END //

CREATE PROCEDURE sp_aktivite_ekle(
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
END //

CREATE PROCEDURE sp_aktivite_sil(
    IN p_kayit_id INT UNSIGNED
)
BEGIN
    DELETE FROM aktivite_kayitlari WHERE kayit_id = p_kayit_id;
END //

DROP PROCEDURE IF EXISTS sp_kullanici_ozet_rapor //

CREATE PROCEDURE sp_kullanici_ozet_rapor()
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
END //

CREATE PROCEDURE sp_kullanici_rozetleri(
    IN p_kullanici_id INT UNSIGNED
)
BEGIN
    SELECT r.rozet_id, r.rozet_adi, r.kosul AS aciklama, kr.kazanilma_tarihi
    FROM kullanici_rozetleri kr
    INNER JOIN rozetler r ON kr.rozet_id = r.rozet_id
    WHERE kr.kullanici_id = p_kullanici_id;
END //

CREATE PROCEDURE sp_yuksek_emisyonlu_kullanicilar()
BEGIN
    SELECT u.ad_soyad, SUM(a.hesaplanan_emisyon_kg) AS toplam_emisyon_kg
    FROM kullanicilar u
    INNER JOIN aktivite_kayitlari a ON u.kullanici_id = a.kullanici_id
    GROUP BY u.kullanici_id, u.ad_soyad
    HAVING SUM(a.hesaplanan_emisyon_kg) >= 30;
END //

CREATE PROCEDURE sp_ortalamanin_altindaki_kullanicilar()
BEGIN
    SELECT kullanici_id, ad_soyad, aylik_hedef_kg
    FROM kullanicilar
    WHERE aylik_hedef_kg < (SELECT AVG(aylik_hedef_kg) FROM kullanicilar);
END //

CREATE PROCEDURE sp_kullanici_hedef_ve_log_guncelle(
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
END //

DELIMITER ;
