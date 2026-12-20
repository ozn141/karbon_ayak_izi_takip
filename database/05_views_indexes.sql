USE karbon_ayak_izi;

CREATE VIEW kullanici_emisyon_ozeti AS
SELECT kullanici.kullanici_id,
       kullanici.ad_soyad,
       COUNT(kayit.kayit_id) AS toplam_kayit,
       COALESCE(SUM(kayit.hesaplanan_emisyon_kg), 0) AS toplam_emisyon_kg
FROM kullanicilar AS kullanici
LEFT JOIN aktivite_kayitlari AS kayit ON kayit.kullanici_id = kullanici.kullanici_id
GROUP BY kullanici.kullanici_id, kullanici.ad_soyad;

CREATE VIEW kategori_emisyon_ozeti AS
SELECT kategori.kategori_id,
       kategori.kategori_adi,
       COUNT(kayit.kayit_id) AS toplam_kayit,
       COALESCE(SUM(kayit.hesaplanan_emisyon_kg), 0) AS toplam_emisyon_kg
FROM emisyon_kategorileri AS kategori
LEFT JOIN aktivite_turleri AS tur ON tur.kategori_id = kategori.kategori_id
LEFT JOIN aktivite_kayitlari AS kayit ON kayit.tur_id = tur.tur_id
GROUP BY kategori.kategori_id, kategori.kategori_adi;

CREATE INDEX kullanici_tarih_indeksi
ON aktivite_kayitlari (kullanici_id, tarih);

CREATE INDEX islem_tipi_tarih_indeksi
ON emisyon_loglari (islem_tipi, islem_tarihi);
