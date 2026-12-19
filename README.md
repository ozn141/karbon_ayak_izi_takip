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

> **TODO:** `app.diagrams.net` (draw.io) ile çizdiğiniz diyagramı `docs/er-diyagrami.drawio` ve `docs/er-diyagrami.png` olarak kaydedin.

![ER Diyagramı](docs/er-diyagrami.png)

## 4. Normalizasyon Açıklaması (1NF → 2NF → 3NF)

> **TODO:** Tasarladığınız tablolardan en az birinin 1NF, 2NF ve 3NF normalizasyon adımlarını (örneğin ham aktivite/kullanıcı kaydının nasıl ayrıştırıldığını) buraya yazın.

- **1NF (Birinci Normal Form):** *(Doldurulacak)*
- **2NF (İkinci Normal Form):** *(Doldurulacak)*
- **3NF (Üçüncü Normal Form):** *(Doldurulacak)*

## 5. Stored Procedure Listesi

> **TODO:** `database/03_procedures.sql` dosyasında yazdığınız en az 10 stored procedure'ü (en az 4 parametreli, 4 parametresiz) aşağıdaki tabloya ekleyin.

| Procedure Adı | Parametreler | Açıklama |
|---|---|---|
| `sp_...` | `...` | *(Bir cümlelik açıklama)* |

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
