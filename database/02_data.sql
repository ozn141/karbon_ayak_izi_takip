USE karbon_ayak_izi;

-- 1. kullanicilar (10 kayıt)
INSERT INTO kullanicilar (ad_soyad, eposta, sehir, aylik_hedef_kg) VALUES
('Oğuzhan Fişek', 'oguzhan.fisek@ornek.com', 'İzmir', 140.00),
('Ayşe Yılmaz', 'ayse.yilmaz@ornek.com', 'İstanbul', 150.00),
('Mehmet Kaya', 'mehmet.kaya@ornek.com', 'Ankara', 160.00),
('Zeynep Demir', 'zeynep.demir@ornek.com', 'Bursa', 130.00),
('Caner Şahin', 'caner.sahin@ornek.com', 'Antalya', 145.00),
('Elif Çelik', 'elif.celik@ornek.com', 'İzmir', 120.00),
('Burak Aydın', 'burak.aydin@ornek.com', 'Eskişehir', 155.00),
('Selin Arslan', 'selin.arslan@ornek.com', 'Adana', 170.00),
('Emre Öztürk', 'emre.ozturk@ornek.com', 'Trabzon', 135.00),
('Deniz Koç', 'deniz.koc@ornek.com', 'Konya', 150.00);

-- 2. emisyon_kategorileri (5 kayıt)
INSERT INTO emisyon_kategorileri (kategori_adi, aciklama) VALUES
('Ulaşım', 'Araç kullanımı, toplu taşıma ve uçuş kaynaklı emisyonlar'),
('Enerji', 'Elektrik, doğalgaz ve ısınma tüketiminden doğan emisyonlar'),
('Beslenme', 'Et, süt ürünleri ve gıda tüketimi kaynaklı emisyonlar'),
('Alışveriş', 'Giyim, elektronik ve günlük ürün satın alımları'),
('Su/Atık', 'Su tüketimi ve geri dönüştürülmeyen evsel atık emisyonları');

-- 3. rozetler (5 kayıt)
INSERT INTO rozetler (rozet_adi, kosul) VALUES
('İlk Adım', 'İlk aktivite kaydını başarıyla oluşturmak'),
('Toplu Taşıma Dostu', 'Bir ayda en az 3 kez toplu taşıma veya bisiklet kullanmak'),
('Düşük Emisyon', 'Aylık toplam emisyonu 100 kg CO2 altında tutmak'),
('Hedef Şampiyonu', 'Aylık belirlenen karbon hedefinin altında kalmak'),
('Yeşil Enerji', 'Enerji kategorisinde tasarruflu tüketim kaydı girmek');

-- 4. aktivite_turleri (12 kayıt)
INSERT INTO aktivite_turleri (kategori_id, tur_adi, birim, katsayi_kg_co2) VALUES
(1, 'Benzinli Araç', 'km', 0.1920),
(1, 'Dizel Araç', 'km', 0.1710),
(1, 'Metro / Tramvay', 'km', 0.0350),
(1, 'Şehir İçi Otobüs', 'km', 0.0890),
(2, 'Elektrik Tüketimi', 'kWh', 0.4400),
(2, 'Doğalgaz Tüketimi', 'm3', 2.0200),
(3, 'Kırmızı Et Tüketimi', 'kg', 27.0000),
(3, 'Tavuk Eti Tüketimi', 'kg', 6.9000),
(3, 'Bitkisel Öğün', 'porsiyon', 0.7000),
(4, 'Tekstil / Giyim Ürünü', 'adet', 12.0000),
(5, 'Su Tüketimi', 'm3', 0.3440),
(5, 'Evsel Atık', 'kg', 0.5800);

-- 5. aktivite_kayitlari (15 kayıt — hesaplanan_emisyon_kg = miktar * katsayi_kg_co2)
INSERT INTO aktivite_kayitlari (kullanici_id, tur_id, miktar, hesaplanan_emisyon_kg, tarih, aciklama) VALUES
(1, 3, 20.00, 0.70, '2026-12-01', 'Bornova - Konak metro gidiş dönüş'),
(1, 5, 120.00, 52.80, '2026-12-03', 'Aylık ev elektrik tüketimi'),
(2, 1, 50.00, 9.60, '2026-12-02', 'Şehir içi işe gidiş'),
(2, 6, 30.00, 60.60, '2026-12-04', 'Aralık doğalgaz faturası payı'),
(3, 4, 40.00, 3.56, '2026-12-02', 'Haftalık otobüs kullanımı'),
(3, 7, 1.50, 40.50, '2026-12-05', 'Haftalık kırmızı et alışverişi'),
(4, 9, 10.00, 7.00, '2026-12-03', 'Bitkisel öğün tercihleri'),
(4, 10, 2.00, 24.00, '2026-12-06', 'Kışlık kazak ve pantolon'),
(5, 2, 80.00, 13.68, '2026-12-04', 'Hafta sonu şehir dışı gezi'),
(6, 5, 90.00, 39.60, '2026-12-05', 'Tasarruflu elektrik tüketimi'),
(7, 8, 2.00, 13.80, '2026-12-06', 'Haftalık tavuk tüketimi'),
(8, 11, 15.00, 5.16, '2026-12-07', 'Aylık su tüketimi'),
(9, 12, 10.00, 5.80, '2026-12-07', 'Haftalık evsel atık'),
(10, 1, 100.00, 19.20, '2026-12-08', 'Şehir içi araç kullanımı'),
(1, 8, 1.00, 6.90, '2026-12-08', 'Öğle yemeği tavuk ızgara');

-- 6. kullanici_rozetleri (10 kayıt — benzersiz ikililer)
INSERT INTO kullanici_rozetleri (kullanici_id, rozet_id) VALUES
(1, 1),
(1, 2),
(2, 1),
(3, 1),
(3, 2),
(4, 3),
(5, 1),
(6, 5),
(7, 4),
(8, 1);

-- 7. aylik_hedefler (10 kayıt — yil = 2026, ay = 12)
INSERT INTO aylik_hedefler (kullanici_id, hedef_kg_co2, yil, ay, gerceklesen_kg) VALUES
(1, 140.00, 2026, 12, 60.40),
(2, 150.00, 2026, 12, 70.20),
(3, 160.00, 2026, 12, 44.06),
(4, 130.00, 2026, 12, 31.00),
(5, 145.00, 2026, 12, 13.68),
(6, 120.00, 2026, 12, 39.60),
(7, 155.00, 2026, 12, 13.80),
(8, 170.00, 2026, 12, 5.16),
(9, 135.00, 2026, 12, 5.80),
(10, 150.00, 2026, 12, 19.20);

-- 8. emisyon_loglari (8 kayıt)
INSERT INTO emisyon_loglari (kullanici_id, islem_tipi, detay) VALUES
(1, 'KAYIT_EKLENDI', 'Metro / Tramvay aktivitesi eklendi (0.70 kg CO2)'),
(1, 'KAYIT_EKLENDI', 'Elektrik tüketimi eklendi (52.80 kg CO2)'),
(2, 'HEDEF_GUNCELLEME', 'Aralık 2026 gerçekleşen emisyon güncellendi: 70.20 kg'),
(3, 'ROZET_KAZANILDI', 'Toplu Taşıma Dostu rozeti kazanıldı'),
(4, 'KAYIT_EKLENDI', 'Bitkisel öğün kaydı eklendi (7.00 kg CO2)'),
(6, 'ROZET_KAZANILDI', 'Yeşil Enerji rozeti kazanıldı'),
(10, 'KAYIT_EKLENDI', 'Benzinli araç kaydı eklendi (19.20 kg CO2)'),
(NULL, 'SISTEM', '2026 Aralık dönemi başlangıç verileri yüklendi');