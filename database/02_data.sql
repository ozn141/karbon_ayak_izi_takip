USE karbon_ayak_izi;

INSERT INTO kullanicilar (ad_soyad, eposta, sehir, aylik_hedef_kg) VALUES
('Oğuzhan Fişek', 'oguzhan@ornek.com', 'İzmir', 140.00),
('Ayşe Yılmaz', 'ayse@ornek.com', 'İstanbul', 150.00),
('Mehmet Kaya', 'mehmet@ornek.com', 'Ankara', 160.00),
('Zeynep Demir', 'zeynep@ornek.com', 'Bursa', 130.00),
('Caner Şahin', 'caner@ornek.com', 'Antalya', 145.00),
('Elif Çelik', 'elif@ornek.com', 'İzmir', 120.00),
('Burak Aydın', 'burak@ornek.com', 'Eskişehir', 155.00),
('Selin Arslan', 'selin@ornek.com', 'Adana', 170.00),
('Emre Öztürk', 'emre@ornek.com', 'Trabzon', 135.00),
('Deniz Koç', 'deniz@ornek.com', 'Konya', 150.00);

INSERT INTO emisyon_kategorileri (kategori_adi, aciklama) VALUES
('Ulaşım', 'Araç ve toplu taşıma emisyonları'),
('Enerji', 'Elektrik ve doğalgaz tüketimi'),
('Beslenme', 'Gıda tüketimi kaynaklı emisyonlar'),
('Alışveriş', 'Giyim ve günlük ürün alımları'),
('Su/Atık', 'Su ve evsel atık emisyonları');

INSERT INTO rozetler (rozet_adi, kosul) VALUES
('İlk Adım', 'İlk aktivite kaydını oluşturmak'),
('Toplu Taşıma Dostu', 'Toplu taşıma veya bisiklet kullanmak'),
('Düşük Emisyon', 'Aylık emisyonu 100 kg altında tutmak'),
('Hedef Şampiyonu', 'Aylık karbon hedefini aşmamak'),
('Yeşil Enerji', 'Tasarruflu enerji kaydı girmek');

INSERT INTO aktivite_turleri (kategori_id, tur_adi, birim, katsayi_kg_co2) VALUES
(1, 'Benzinli Araç', 'km', 0.1920),
(1, 'Dizel Araç', 'km', 0.1710),
(1, 'Metro / Tramvay', 'km', 0.0350),
(1, 'Otobüs', 'km', 0.0890),
(2, 'Elektrik', 'kWh', 0.4400),
(2, 'Doğalgaz', 'm3', 2.0200),
(3, 'Kırmızı Et', 'kg', 27.0000),
(3, 'Tavuk Eti', 'kg', 6.9000),
(4, 'Giyim Ürünü', 'adet', 12.0000),
(5, 'Su Tüketimi', 'm3', 0.3440);

INSERT INTO aktivite_kayitlari (kullanici_id, tur_id, miktar, hesaplanan_emisyon_kg, tarih, aciklama) VALUES
(1, 3, 20, 0.70, '2026-12-01', 'Metro gidiş dönüş'),
(1, 5, 100, 44.00, '2026-12-03', 'Aylık elektrik'),
(2, 1, 50, 9.60, '2026-12-02', 'Şehir içi araç'),
(2, 6, 30, 60.60, '2026-12-04', 'Doğalgaz tüketimi'),
(3, 4, 40, 3.56, '2026-12-02', 'Haftalık otobüs'),
(3, 7, 1, 27.00, '2026-12-05', 'Kırmızı et'),
(4, 9, 2, 24.00, '2026-12-06', 'Kışlık giyim'),
(5, 2, 100, 17.10, '2026-12-04', 'Şehir dışı yol'),
(6, 5, 80, 35.20, '2026-12-05', 'Elektrik kullanımı'),
(7, 8, 2, 13.80, '2026-12-06', 'Tavuk tüketimi'),
(8, 10, 10, 3.44, '2026-12-07', 'Su tüketimi'),
(9, 1, 100, 19.20, '2026-12-08', 'Araç kullanımı');

INSERT INTO kullanici_rozetleri (kullanici_id, rozet_id) VALUES
(1, 1), (1, 2), (2, 1), (3, 1), (3, 2),
(4, 3), (5, 1), (6, 5), (7, 4), (8, 1);

INSERT INTO aylik_hedefler (kullanici_id, hedef_kg_co2, yil, ay, gerceklesen_kg) VALUES
(1, 140.00, 2026, 12, 44.70),
(2, 150.00, 2026, 12, 70.20),
(3, 160.00, 2026, 12, 30.56),
(4, 130.00, 2026, 12, 24.00),
(5, 145.00, 2026, 12, 17.10),
(6, 120.00, 2026, 12, 35.20),
(7, 155.00, 2026, 12, 13.80),
(8, 170.00, 2026, 12, 3.44),
(9, 135.00, 2026, 12, 19.20),
(10, 150.00, 2026, 12, 0.00);

INSERT INTO emisyon_loglari (kullanici_id, islem_tipi, detay) VALUES
(1, 'KAYIT_EKLENDI', 'Metro kaydı eklendi'),
(2, 'KAYIT_EKLENDI', 'Doğalgaz kaydı eklendi'),
(3, 'ROZET_KAZANILDI', 'Toplu Taşıma Dostu rozeti'),
(6, 'ROZET_KAZANILDI', 'Yeşil Enerji rozeti'),
(NULL, 'SISTEM', 'Başlangıç verileri yüklendi');