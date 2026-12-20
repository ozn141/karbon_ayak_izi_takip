USE karbon_ayak_izi;

DELIMITER //

CREATE TRIGGER aktivite_eklemeden_once
BEFORE INSERT ON aktivite_kayitlari
FOR EACH ROW
BEGIN
    IF NEW.miktar IS NULL OR NEW.miktar <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Miktar sıfırdan büyük olmalıdır.';
    END IF;

    SET NEW.hesaplanan_emisyon_kg = NEW.miktar * (
        SELECT katsayi_kg_co2
        FROM aktivite_turleri
        WHERE tur_id = NEW.tur_id
    );
END //

CREATE TRIGGER aktivite_eklendikten_sonra
AFTER INSERT ON aktivite_kayitlari
FOR EACH ROW
BEGIN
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
END //

CREATE TRIGGER aktivite_guncellemeden_once
BEFORE UPDATE ON aktivite_kayitlari
FOR EACH ROW
BEGIN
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
END //

CREATE TRIGGER kullanici_guncellendikten_sonra
AFTER UPDATE ON kullanicilar
FOR EACH ROW
BEGIN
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
END //

CREATE TRIGGER aktivite_silmeden_once
BEFORE DELETE ON aktivite_kayitlari
FOR EACH ROW
BEGIN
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
END //

CREATE TRIGGER aktivite_silindikten_sonra
AFTER DELETE ON aktivite_kayitlari
FOR EACH ROW
BEGIN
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
END //

DELIMITER ;
