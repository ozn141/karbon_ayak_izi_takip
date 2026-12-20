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

DELIMITER ;
