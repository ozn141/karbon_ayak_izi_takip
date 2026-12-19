# Veri Tabanı Geliştirme Yol Haritası (Ekip Rehberi)

> **Not:** Bu dosya yalnızca ekip içi çalışma rehberidir. Teslim öncesi isterseniz silebilirsiniz.
> Ödev kuralları gereği `database/` altındaki tüm `.sql` dosyaları ve `docs/er-diyagrami.drawio` **ekip üyeleri tarafından** yazılmalıdır.

---

## 1. Önerilen 8+ Tablolu 3NF Tasarım Fikri

Aşağıdaki varlıklar hem 1:N hem M:N ilişkileri ve 3NF kurallarını doğal olarak karşılar:

1. **`kullanicilar`** — Kullanıcı profili (ad soyad, e-posta `UNIQUE`, şehir, aylık emisyon hedefi `DEFAULT`, kayıt tarihi).
2. **`emisyon_kategorileri`** — Ana kategoriler (Ulaşım, Elektrik/Enerji, Beslenme, Alışveriş vb., kategori adı `UNIQUE`).
3. **`aktivite_turleri`** — Her kategorinin altındaki emisyon katsayıları (1:N `emisyon_kategorileri` → `aktivite_turleri`). Örn: Benzinli Araç (`0.21 kg CO2/km`), Otobüs (`0.08 kg CO2/km`), Elektrik (`0.43 kg CO2/kWh`).
4. **`aktivite_kayitlari`** — Kullanıcının günlük aktivite kayıtları (`kullanici_id`, `aktivite_turu_id`, `miktar`, `hesaplanan_emisyon_kg`, `tarih`, `aciklama`).
5. **`rozetler`** — Kazanılabilir rozet tanımları (örn. *Düşük Emisyon*, *Toplu Taşıma Dostu*, *Hedef Şampiyonu*, eşik değeri).
6. **`kullanici_rozetleri`** — **M:N ara tablo** (`kullanicilar` ↔ `rozetler`, `kazanilma_tarihi`, `(kullanici_id, rozet_id)` `UNIQUE` veya bileşik `PRIMARY KEY`).
7. **`aylik_hedefler`** — Kullanıcının ay/yıl bazlı hedef takibi (`kullanici_id`, `yil`, `ay`, `hedef_kg`, `gerceklesen_kg`, `durum`).
8. **`emisyon_loglari`** — Trigger'ların `INSERT`/`UPDATE`/`DELETE` işlemlerini veya silinen kayıtları arşivlediği denetim/log tablosu.

### Kısıtlama ve İlişki Kontrol Listesi
- [ ] En az 8 tablo var.
- [ ] En az bir `1:N` ve en az bir `M:N` (ara tablolu) ilişki var.
- [ ] `PRIMARY KEY`, `FOREIGN KEY`, `NOT NULL`, `UNIQUE`, `DEFAULT` hepsi kullanıldı.
- [ ] En az **iki farklı** `ON DELETE` / `ON UPDATE` kuralı kullanıldı (örn. `ON DELETE CASCADE`, `ON DELETE RESTRICT`, `ON DELETE SET NULL`).
- [ ] Ana tablolarda en az **10'ar anlamlı kayıt** var (`02_data.sql`).

---

## 2. Arayüzün (`app/`) Beklediği Stored Procedure İmzaları

`app/api.php` dosyası veri tabanına doğrudan SQL göndermez; yalnızca aşağıdaki 9 stored procedure'ü `CALL` ile çağırır. `03_procedures.sql` dosyanızı yazarken bu isim ve parametre sırasını kullanırsanız arayüz doğrudan çalışır (farklı isim verirseniz `app/api.php` içindeki `CALL` satırlarını kendi isimlerinize göre güncelleyebilirsiniz):

| # | Procedure Adı | Parametreler | Beklenen Dönüş Sütunları / İşlev |
|---|---|---|---|
| 1 | `sp_kullanicilari_listele()` | *(parametresiz)* | `kullanici_id, ad_soyad, eposta, sehir, aylik_hedef_kg, kayit_tarihi` |
| 2 | `sp_kullanici_ekle(p_ad_soyad, p_eposta, p_sehir, p_aylik_hedef_kg)` | 4 parametre | Yeni kullanıcı ekler (`INSERT`) |
| 3 | `sp_kullanici_hedef_guncelle(p_kullanici_id, p_yeni_hedef_kg)` | 2 parametre | Kullanıcının aylık hedefini günceller (`UPDATE`) |
| 4 | `sp_aktivite_turleri_listele()` | *(parametresiz)* | `aktivite_turu_id, kategori_adi, tur_adi, birim, katsayi_kg_co2` (`INNER JOIN`) |
| 5 | `sp_aktiviteleri_listele(p_kullanici_id)` | 1 parametre | `kayit_id, kullanici_id, ad_soyad, kategori_adi, tur_adi, birim, miktar, hesaplanan_emisyon_kg, tarih, aciklama` (`INNER JOIN`) |
| 6 | `sp_aktivite_ekle(p_kullanici_id, p_aktivite_turu_id, p_miktar, p_tarih, p_aciklama)` | 5 parametre | Yeni aktivite kaydı ekler (`INSERT` — `hesaplanan_emisyon_kg` trigger ile otomatik hesaplanabilir) |
| 7 | `sp_aktivite_sil(p_kayit_id)` | 1 parametre | Aktivite kaydını siler (`DELETE`) |
| 8 | `sp_kullanici_ozet_rapor()` | *(parametresiz)* | `kullanici_id, ad_soyad, sehir, aylik_hedef_kg, toplam_kayit, toplam_emisyon_kg, rozet_sayisi` (`LEFT JOIN`, `GROUP BY`) |
| 9 | `sp_kullanici_rozetleri(p_kullanici_id)` | 1 parametre | `rozet_id, rozet_adi, aciklama, kazanilma_tarihi` (`INNER JOIN`) |

> **Ek Procedure Gereksinimi:** Rubrikte en az **10 procedure** (en az 4 parametreli, 4 parametresiz) isteniyor. Yukarıdaki 9 taneye ek olarak;
> - `GROUP BY` + `HAVING` içeren bir rapor procedure'ü (örn. hedefini aşan kullanıcıları listeleyen parametresiz bir procedure),
> - **Alt sorgu (subquery)** içeren bir procedure (örn. ortalama emisyonun altında kalan kullanıcılar),
> - **`START TRANSACTION` / `COMMIT` / `ROLLBACK`** içeren bir procedure (örn. kullanıcı silerken arşivleme veya hedef + rozet güncelleme işlemi)
> ekleyerek 10+ procedure ve tüm rubrik şartlarını eksiksiz tamamlayabilirsiniz.

---

## 3. Trigger Fikirleri (En Az 6 Adet — `04_triggers.sql`)

Rubrik için hem `BEFORE` hem `AFTER`, hem de `INSERT`, `UPDATE`, `DELETE` olaylarının tamamı yer almalıdır:

1. **`BEFORE INSERT ON aktivite_kayitlari`:** Miktar ≤ 0 ise `SIGNAL SQLSTATE '45000'` ile engelle ve `hesaplanan_emisyon_kg` değerini `aktivite_turleri.katsayi_kg_co2 * NEW.miktar` olarak otomatik hesapla.
2. **`AFTER INSERT ON aktivite_kayitlari`:** Kullanıcının aylık toplam emisyonu hedefin altındaysa / belirli koşulu sağlıyorsa `kullanici_rozetleri` tablosuna otomatik rozet ekle (seçim tablosundaki örnek trigger!).
3. **`BEFORE UPDATE ON aktivite_kayitlari`:** Miktar veya aktivite türü güncellendiğinde yeni miktarı doğrula ve `hesaplanan_emisyon_kg` değerini yeniden hesapla.
4. **`AFTER UPDATE ON kullanicilar`:** Aylık hedef değiştiğinde `emisyon_loglari` tablosuna eski ve yeni hedefi kaydet.
5. **`BEFORE DELETE ON aktivite_kayitlari`:** Silinecek kaydın özetini `emisyon_loglari` arşiv tablosuna yaz.
6. **`AFTER DELETE ON aktivite_kayitlari`:** Kullanıcının ilgili ay özetini (`aylik_hedefler.gerceklesen_kg`) güncelle.

---

## 4. View, Index, Kullanıcı Yetkilendirme ve Yedek (`05_views_indexes.sql`, `06_users.sql`, `backup.sql`)

- **En az 2 VIEW:** Örn. `vw_kullanici_emisyon_ozeti`, `vw_kategori_bazli_emisyon`.
- **En az 2 INDEX:** Örn. `aktivite_kayitlari(kullanici_id, tarih)` (kullanıcı bazlı tarih filtrelemelerini hızlandırmak için) ve `aktivite_turleri(kategori_id)` (JOIN performansını artırmak için). Seçim gerekçelerini `README.md` Bölüm 7'ye yazın.
- **Sınırlı Yetkili Kullanıcı (`06_users.sql`):** `CREATE USER 'karbon_app'@'localhost' IDENTIFIED BY '...';` ve yalnızca `EXECUTE` (ve gerekiyorsa `SELECT`) yetkisi veren `GRANT` komutu.
- **Tam Yedek (`backup.sql`):** MAMP phpMyAdmin veya `mysqldump --routines --triggers` ile tam yedeği alın.

---

## 5. GitHub ve Commit Hatırlatması

- Repo **public** olmalı: `https://github.com/ozn141/karbon_ayak_izi_takip`
- Tek commit ile yüklemeyin; **hem Ozan hem Oğuzhan** düzenli commit atmalı.
- Teslim tarihi: **20 Aralık 2026, 23:59** (İEÜ Learn'e repo linki).
