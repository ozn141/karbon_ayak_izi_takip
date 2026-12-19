# Karbon Ayak İzi Takip Uygulaması

MBP 203 Veri Tabanı Dersi Dönem Sonu Projesi

## 1. Ekip Üyeleri ve Seçilen Senaryo

- **Grup:** Grup 2
- **Seçilen Senaryo:** Karbon ayak izi takip uygulaması (No: 4)
- **Ekip Üyeleri:**
  - Ozan Batı Yıldız – `20252425215`
  - Oğuzhan Fişek – `20252425214`
- **GitHub Repo:** https://github.com/ozn141/karbon_ayak_izi_takip

## 2. Senaryonun Kısa Tanımı

Karbon ayak izi takip uygulaması; bireysel kullanıcıların günlük ulaşım, enerji tüketimi, beslenme ve alışveriş gibi faaliyetlerini kaydetmelerini, her faaliyet türüne ait emisyon katsayıları üzerinden $\text{CO}_2$ eşdeğeri (kg $\text{CO}_2$e) hesaplamalarını, aylık emisyon hedefleri belirlemelerini ve bu hedefleri tutturduklarında otomatik olarak rozet kazanmalarını sağlayan bir veri tabanı uygulamasıdır.

## 3. ER Diyagramı

![ER Diyagramı](docs/er-diyagrami.png)

## 4. Normalizasyon Açıklaması (1NF → 2NF → 3NF)

- **1NF (Birinci Normal Form):** Bütün sütunlar tek bir değer tutacak şekilde düzenlendi, tekrar eden alanlar ayrı tablolara alındı. Örneğin bir kullanıcının birden fazla rozeti olabileceği için bu bilgi `kullanici_rozetleri` tablosuna taşındı.
- **2NF (İkinci Normal Form):** Birden fazla sütundan oluşan birincil anahtara sahip `kullanici_rozetleri` tablosunda, sadece tek bir anahtara bağlı alan bırakılmadı; `kazanilma_tarihi` hem kullanıcıya hem rozete bağlı olarak tutuldu.
- **3NF (Üçüncü Normal Form):** Birbirini dolaylı etkileyen sütunlar ayrıldı. Kategori bilgileri `emisyon_kategorileri` tablosuna, birim ve emisyon katsayısı da `aktivite_turleri` tablosuna alındı. Böylece bir katsayı değiştiğinde eski kayıtları tek tek güncellemek gerekmiyor.

## 5. Stored Procedure Listesi

| Procedure Adı | Parametreler | Açıklama |
|---|---|---|
| `sp_kullanicilari_listele` | Yok | Kullanıcıları ad sırasına göre listeler. |
| `sp_kullanici_ekle` | `p_ad_soyad, p_eposta, p_sehir, p_aylik_hedef_kg` | Yeni kullanıcı ekler. |
| `sp_kullanici_hedef_guncelle` | `p_kullanici_id, p_yeni_hedef_kg` | Kullanıcının aylık hedefini değiştirir. |
| `sp_aktivite_turleri_listele` | Yok | Aktivite türlerini kategori adlarıyla birlikte getirir. |
| `sp_aktiviteleri_listele` | `p_kullanici_id` | Seçilen kullanıcının aktivitelerini listeler. |
| `sp_aktivite_ekle` | `p_kullanici_id, p_aktivite_turu_id, p_miktar, p_tarih, p_aciklama` | Emisyonu hesaplayıp yeni aktivite kaydı ekler. |
| `sp_aktivite_sil` | `p_kayit_id` | Seçilen aktivite kaydını siler. |
| `sp_kullanici_ozet_rapor` | Yok | Her kullanıcı için kayıt sayısı, rozet sayısı ve toplam emisyonu gösterir. |
| `sp_kullanici_rozetleri` | `p_kullanici_id` | Kullanıcının kazandığı rozetleri listeler. |
| `sp_yuksek_emisyonlu_kullanicilar` | Yok | Toplam emisyonu belirli sınırın üstünde olan kullanıcıları getirir. |
| `sp_ortalamanin_altindaki_kullanicilar` | Yok | Aylık hedefi ortalamanın altında kalan kullanıcıları listeler. |
| `sp_kullanici_hedef_ve_log_guncelle` | `p_kullanici_id, p_yeni_hedef_kg, p_yil, p_ay` | Hedef güncelleme ve log ekleme işlemini birlikte yapar; hata olursa geri alır. |

## 6. Trigger Listesi

> **TODO:** `database/04_triggers.sql` dosyasında yazdığınız en az 6 trigger'ı (`BEFORE`/`AFTER` ve `INSERT`/`UPDATE`/`DELETE` çeşitliliğiyle) aşağıdaki tabloya ekleyin.

| Trigger Adı | Çalıştığı Olay | Açıklama |
|---|---|---|
| `trg_...` | `BEFORE/AFTER INSERT/UPDATE/DELETE ON ...` | *(Bir cümlelik açıklama)* |

## 7. View ve Index Açıklamaları

> **TODO:** `database/05_views_indexes.sql` dosyasında oluşturduğunuz en az 2 VIEW ve en az 2 INDEX'i, **index sütunlarının neden seçildiğini** belirterek açıklayın.

### View'ler
- `vw_...`: *(Açıklama)*

### Index'ler
- `idx_...`: *(Hangi tablo/sütun ve neden seçildiği)*

## 8. Kurulum Adımları (MAMP)

1. MAMP uygulamasını başlatın (Apache ve MySQL servislerinin çalıştığından emin olun).
2. phpMyAdmin'i açın ve `database/` klasöründeki SQL dosyalarını **numara sırasıyla** çalıştırın:
   1. `01_schema.sql`
   2. `02_data.sql`
   3. `03_procedures.sql`
   4. `04_triggers.sql`
   5. `05_views_indexes.sql`
   6. `06_users.sql`
   *(Alternatif olarak tek seferde tam kurulum için `backup.sql` dosyasını içe aktarabilirsiniz.)*
3. `app/config.php` dosyasındaki veri tabanı bağlantı ayarlarını (port `8889` veya `3306`, kullanıcı adı ve şifre) MAMP ayarlarınıza göre kontrol edin.
4. `app/` klasörünü MAMP `htdocs/` dizinine kopyalayın (veya MAMP Web Server kök dizinini bu projenin `app/` klasörüne yönlendirin).
5. Tarayıcıdan `http://localhost:8888/karbon_ayak_izi_takip/` (veya ayarladığınız port) adresine gidin.

## 9. Arayüz Ekran Görüntüleri

> **TODO:** Uygulamayı çalıştırdıktan sonra aldığınız ekran görüntülerini `docs/ekran-goruntuleri/` klasörüne koyup burada gösterin.

<!--
![Ana Panel](docs/ekran-goruntuleri/ana-panel.png)
![Aktivite Ekleme](docs/ekran-goruntuleri/aktivite-ekleme.png)
-->

## 10. Kullanılan Yapay Zekâ Araçları

- **Araç:** Google Antigravity
- **Kullanım Amacı:** Yalnızca ödev kurallarında serbest bırakılan web arayüzü (`app/` klasöründeki HTML, CSS, JavaScript ve yalnızca stored procedure çağıran PHP katmanı) ve README dokümantasyon şablonunun oluşturulması için kullanılmıştır. ER diyagramı, normalizasyon, tablo yapıları, kısıtlamalar, örnek veriler, stored procedure'ler, trigger'lar, view ve index'ler tamamen ekip üyeleri tarafından yazılmıştır.