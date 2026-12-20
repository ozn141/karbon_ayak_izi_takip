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

Karbon ayak izi takip uygulaması, kullanıcıların günlük ulaşım, enerji tüketimi, beslenme ve alışveriş faaliyetlerini kaydetmelerini, emisyon katsayıları üzerinden karbon ayak izlerini hesaplamalarını, aylık emisyon hedeflerini takip etmelerini ve belirlenen koşulları sağladıklarında rozet kazanmalarını sağlayan bir veri tabanı uygulamasıdır.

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
| `sp_kullanici_ozet_rapor` | Yok | Her kullanıcı için kayıt sayısını, rozet sayısını, toplam emisyonu ve içinde bulunulan aya ait emisyon miktarını gösterir. |
| `sp_kullanici_rozetleri` | `p_kullanici_id` | Kullanıcının kazandığı rozetleri listeler. |
| `sp_yuksek_emisyonlu_kullanicilar` | Yok | Toplam emisyonu belirli sınırın üstünde olan kullanıcıları getirir. |
| `sp_ortalamanin_altindaki_kullanicilar` | Yok | Aylık hedefi ortalamanın altında kalan kullanıcıları listeler. |
| `sp_kullanici_hedef_ve_log_guncelle` | `p_kullanici_id, p_yeni_hedef_kg, p_yil, p_ay` | Hedef güncelleme ve log ekleme işlemini birlikte yapar; hata olursa geri alır. |

## 6. Trigger Listesi

| Trigger Adı | Çalıştığı Olay | Açıklama |
|---|---|---|
| `aktivite_eklemeden_once` | BEFORE INSERT | Aktivite miktarını doğrular ve emisyon değerini otomatik hesaplar. |
| `aktivite_eklendikten_sonra` | AFTER INSERT | Kullanıcının ilgili aydaki gerçekleşen emisyon toplamını günceller ve aylık emisyonu 100 kg altında olduğunda Düşük Emisyon rozeti kazandırır. |
| `aktivite_guncellemeden_once` | BEFORE UPDATE | Aktivite miktarını doğrular ve miktar veya tür değiştiğinde emisyonu yeniden hesaplar. |
| `aktivite_guncellendikten_sonra` | AFTER UPDATE | Aktivite değişikliklerinde ilgili kullanıcıların ve ayların gerçekleşen emisyon toplamlarını günceller. |
| `kullanici_guncellendikten_sonra` | AFTER UPDATE | Kullanıcının aylık hedefindeki değişiklikleri log tablosuna kaydeder. |
| `aktivite_silmeden_once` | BEFORE DELETE | Silinecek aktivitenin bilgilerini log tablosuna kaydeder. |
| `aktivite_silindikten_sonra` | AFTER DELETE | Kullanıcının ilgili aydaki mevcut hedef kaydının gerçekleşen emisyon değerini günceller. |

## 7. View ve Index Açıklamaları

### View'ler

- `kullanici_emisyon_ozeti`: Her kullanıcının toplam aktivite sayısını ve toplam emisyon miktarını gösterir.
- `kategori_emisyon_ozeti`: Her emisyon kategorisinin toplam aktivite sayısını ve toplam emisyon miktarını gösterir.

### Index'ler

- `kullanici_tarih_indeksi`: `aktivite_kayitlari` tablosundaki `kullanici_id` ve `tarih` sütunlarında oluşturulmuştur. Kullanıcıya ve tarih aralığına göre yapılan sorguları hızlandırmak amacıyla seçilmiştir.
- `islem_tipi_tarih_indeksi`: `emisyon_loglari` tablosundaki `islem_tipi` ve `islem_tarihi` sütunlarında oluşturulmuştur. Log kayıtlarının işlem türüne ve tarih aralığına göre filtrelenmesini hızlandırmak amacıyla seçilmiştir.

## 8. Kurulum Adımları (MAMP)

## 8. Kurulum Adımları

### 8.1. Veri Tabanının Kurulumu

1. MySQL 8.0 servisini başlatın. Windows veya macOS üzerinde MAMP, Linux üzerinde yerel MySQL kurulumu kullanılabilir.
2. phpMyAdmin üzerinden `database/` klasöründeki SQL dosyalarını aşağıdaki sırayla çalıştırın:
   - `01_schema.sql`
   - `02_data.sql`
   - `03_procedures.sql`
   - `04_triggers.sql`
   - `05_views_indexes.sql`
   - `06_users.sql`
3. `06_users.sql` çalıştırıldığında `karbon_uygulama` kullanıcısı için oluşturulan rastgele parolayı güvenli bir yerde saklayın. Oluşturulan parolayı görmek için bu dosyayı MySQL komut satırı üzerinden de çalıştırabilirsiniz.

Alternatif olarak boş bir MySQL ortamına `backup.sql` dosyasını içe aktarabilir, ardından uygulama kullanıcısını oluşturmak için `06_users.sql` dosyasını çalıştırabilirsiniz.

### 8.2. Linux Üzerinde Arayüzün Çalıştırılması

Proje dizininde terminali açın ve aşağıdaki komutları çalıştırın:

```bash
read -rsp "Veri tabani parolasi: " KARBON_VERITABANI_PAROLASI
echo
export KARBON_VERITABANI_PAROLASI
export KARBON_VERITABANI_PORTU=3306
php -S 127.0.0.1:8000 -t app
```

Tarayıcıdan `http://localhost:8000` adresine gidin.

### 8.3. Windows / MAMP Üzerinde Arayüzün Çalıştırılması

MAMP üzerinden MySQL servisini başlatın. MySQL portunu MAMP ayarlarından kontrol edin.

Proje dizininde PowerShell'i açın:

```powershell
$parola = Read-Host "Veri tabani parolasi" -AsSecureString
$env:KARBON_VERITABANI_PAROLASI = [System.Net.NetworkCredential]::new("", $parola).Password
$env:KARBON_VERITABANI_PORTU = "8889"
php -S 127.0.0.1:8000 -t app
```

PHP komutu sistem PATH değişkeninde tanımlı değilse MAMP kurulumundaki `php.exe` dosyasının tam yolunu kullanın.

Tarayıcıdan `http://localhost:8000` adresine gidin.

### 8.4. Bağlantı Ayarları

- Veri tabanı: `karbon_ayak_izi`
- Kullanıcı: `karbon_uygulama`
- Parola: `KARBON_VERITABANI_PAROLASI` ortam değişkeni
- MySQL portu: `KARBON_VERITABANI_PORTU` ortam değişkeni (varsayılan: `3306`)

MySQL portu farklıysa ilgili ortam değişkenini güncelleyin. Parolalar güvenlik amacıyla proje dosyalarına eklenmemiştir.

## 9. Arayüz Ekran Görüntüleri

### Ana Panel

![Ana Panel](docs/ekran-goruntuleri/ana-panel.jpg)

### Aktivite Ekleme

![Aktivite Ekleme](docs/ekran-goruntuleri/aktivite-ekleme.jpg)

## 10. Kullanılan Yapay Zekâ Araçları

- **Araç:** Google Antigravity, ChatGPT
- **Kullanım Amacı:** Yalnızca ödev kurallarında serbest bırakılan web arayüzü (`app/` klasöründeki HTML, CSS, JavaScript ve yalnızca stored procedure çağıran PHP katmanı) ve README dokümantasyon şablonunun oluşturulması için kullanılmıştır. ER diyagramı, normalizasyon, tablo yapıları, kısıtlamalar, örnek veriler, stored procedure'ler, trigger'lar, view ve index'ler tamamen ekip üyeleri tarafından yazılmıştır.
