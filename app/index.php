<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Karbon Ayak İzi Takip Uygulaması</title>
  <link rel="stylesheet" href="style.css" />
</head>
<body>
  <header class="topbar">
    <div class="topbar-inner">
      <div class="brand">
        <div class="brand-icon" aria-hidden="true">🌿</div>
        <div>
          <h1>Karbon Ayak İzi Takip Uygulaması</h1>
          <p class="subtitle">MBP 203 Veri Tabanı · Grup 2 (Ozan Batı Yıldız &amp; Oğuzhan Fişek)</p>
        </div>
      </div>
      <div class="topbar-actions">
        <span class="badge-pill" id="dbStatus">Bağlanıyor...</span>
        <button type="button" class="btn btn-secondary" id="btnRefresh">↻ Yenile</button>
      </div>
    </div>
  </header>

  <main class="container">
    <div id="alertBox" class="alert hidden" role="alert"></div>

    <!-- KPI Kartları -->
    <section class="kpi-grid" aria-label="Genel Özet">
      <article class="kpi-card">
        <span class="kpi-label">Toplam Kullanıcı</span>
        <strong class="kpi-value" id="kpiUsers">0</strong>
      </article>
      <article class="kpi-card">
        <span class="kpi-label">Toplam Aktivite Kaydı</span>
        <strong class="kpi-value" id="kpiRecords">0</strong>
      </article>
      <article class="kpi-card">
        <span class="kpi-label">Toplam Emisyon</span>
        <strong class="kpi-value" id="kpiEmission">0 kg CO₂e</strong>
      </article>
      <article class="kpi-card">
        <span class="kpi-label">Kazanılan Rozet</span>
        <strong class="kpi-value" id="kpiBadges">0</strong>
      </article>
    </section>

    <!-- Üst Grid: Özet Tablo + İşlem Formları -->
    <section class="main-grid">
      <div class="card">
        <div class="card-header">
          <div>
            <h2>Kullanıcı Emisyon Özeti</h2>
            <p class="muted"><code>CALL sp_kullanici_ozet_rapor()</code> — Detay için satıra tıklayın</p>
          </div>
        </div>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Kullanıcı</th>
                <th>Şehir</th>
                <th>Kayıt</th>
                <th>Toplam Emisyon</th>
                <th>Aylık Hedef</th>
                <th>Durum</th>
                <th>Rozet</th>
              </tr>
            </thead>
            <tbody id="summaryTableBody">
              <tr><td colspan="7" class="empty-cell">Veriler yükleniyor...</td></tr>
            </tbody>
          </table>
        </div>
      </div>

      <div class="card">
        <div class="tabs" role="tablist">
          <button type="button" class="tab active" data-tab="tabActivity" role="tab">Aktivite Ekle</button>
          <button type="button" class="tab" data-tab="tabUser" role="tab">Yeni Kullanıcı</button>
          <button type="button" class="tab" data-tab="tabGoal" role="tab">Hedef Güncelle</button>
        </div>

        <!-- Sekme 1: Aktivite Ekle -->
        <form id="formActivity" class="tab-panel active" data-panel="tabActivity">
          <p class="muted small"><code>CALL sp_aktivite_ekle(...)</code></p>
          <label>
            Kullanıcı
            <select name="kullanici_id" id="actUserSelect" required></select>
          </label>
          <label>
            Aktivite Türü
            <select name="aktivite_turu_id" id="actTypeSelect" required></select>
          </label>
          <div class="form-row">
            <label>
              Miktar <span id="actUnitLabel" class="muted"></span>
              <input type="number" name="miktar" id="actAmount" step="0.01" min="0.01" placeholder="Örn: 25" required />
            </label>
            <label>
              Tarih
              <input type="date" name="tarih" id="actDate" required />
            </label>
          </div>
          <div class="estimate-box" id="estimateBox">
            Tahmini emisyon: <strong>0.00 kg CO₂e</strong>
          </div>
          <label>
            Açıklama
            <input type="text" name="aciklama" maxlength="200" placeholder="Örn: Kampüse otobüs ile ulaşım" />
          </label>
          <button type="submit" class="btn btn-primary full-width">Aktiviteyi Kaydet</button>
        </form>

        <!-- Sekme 2: Yeni Kullanıcı -->
        <form id="formUser" class="tab-panel" data-panel="tabUser">
          <p class="muted small"><code>CALL sp_kullanici_ekle(...)</code></p>
          <label>
            Ad Soyad
            <input type="text" name="ad_soyad" maxlength="100" placeholder="Örn: Ayşe Demir" required />
          </label>
          <label>
            E-posta
            <input type="email" name="eposta" maxlength="120" placeholder="ayse@ornek.com" required />
          </label>
          <div class="form-row">
            <label>
              Şehir
              <input type="text" name="sehir" maxlength="60" placeholder="İzmir" required />
            </label>
            <label>
              Aylık Hedef (kg CO₂)
              <input type="number" name="aylik_hedef_kg" step="0.5" min="1" value="150" required />
            </label>
          </div>
          <button type="submit" class="btn btn-primary full-width">Kullanıcı Oluştur</button>
        </form>

        <!-- Sekme 3: Hedef Güncelle -->
        <form id="formGoal" class="tab-panel" data-panel="tabGoal">
          <p class="muted small"><code>CALL sp_kullanici_hedef_guncelle(...)</code></p>
          <label>
            Kullanıcı
            <select name="kullanici_id" id="goalUserSelect" required></select>
          </label>
          <label>
            Yeni Aylık Emisyon Hedefi (kg CO₂)
            <input type="number" name="yeni_hedef_kg" id="goalAmount" step="0.5" min="1" placeholder="Örn: 120" required />
          </label>
          <button type="submit" class="btn btn-primary full-width">Hedefi Güncelle</button>
        </form>
      </div>
    </section>

    <!-- Alt Grid: Seçili Kullanıcının Aktiviteleri ve Rozetleri -->
    <section class="detail-grid">
      <div class="card">
        <div class="card-header">
          <div>
            <h2>Kullanıcı Aktivite Kayıtları</h2>
            <p class="muted"><code>CALL sp_aktiviteleri_listele(kullanici_id)</code> &amp; <code>CALL sp_aktivite_sil(kayit_id)</code></p>
          </div>
          <select id="detailUserSelect" class="inline-select" aria-label="Kullanıcı seç"></select>
        </div>
        <div class="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Tarih</th>
                <th>Kategori</th>
                <th>Aktivite Türü</th>
                <th>Miktar</th>
                <th>Emisyon</th>
                <th>Açıklama</th>
                <th>İşlem</th>
              </tr>
            </thead>
            <tbody id="activitiesTableBody">
              <tr><td colspan="7" class="empty-cell">Kullanıcı seçiniz.</td></tr>
            </tbody>
          </table>
        </div>
      </div>

      <div class="card">
        <div class="card-header">
          <div>
            <h2>Kazanılan Rozetler</h2>
            <p class="muted"><code>CALL sp_kullanici_rozetleri(kullanici_id)</code></p>
          </div>
        </div>
        <div id="badgesList" class="badges-list">
          <p class="empty-cell">Kullanıcı seçiniz.</p>
        </div>
      </div>
    </section>
  </main>

  <div id="toast" class="toast hidden" role="status" aria-live="polite"></div>

  <script src="app.js"></script>
</body>
</html>
