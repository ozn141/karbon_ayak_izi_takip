'use strict';

const state = {
  users: [],
  summary: [],
  types: [],
  selectedUserId: null,
};

const el = {
  dbStatus: document.getElementById('dbStatus'),
  alertBox: document.getElementById('alertBox'),
  btnRefresh: document.getElementById('btnRefresh'),
  kpiUsers: document.getElementById('kpiUsers'),
  kpiRecords: document.getElementById('kpiRecords'),
  kpiEmission: document.getElementById('kpiEmission'),
  kpiBadges: document.getElementById('kpiBadges'),
  summaryTableBody: document.getElementById('summaryTableBody'),
  activitiesTableBody: document.getElementById('activitiesTableBody'),
  badgesList: document.getElementById('badgesList'),
  actUserSelect: document.getElementById('actUserSelect'),
  actTypeSelect: document.getElementById('actTypeSelect'),
  actUnitLabel: document.getElementById('actUnitLabel'),
  actAmount: document.getElementById('actAmount'),
  actDate: document.getElementById('actDate'),
  estimateBox: document.getElementById('estimateBox'),
  goalUserSelect: document.getElementById('goalUserSelect'),
  goalAmount: document.getElementById('goalAmount'),
  detailUserSelect: document.getElementById('detailUserSelect'),
  formActivity: document.getElementById('formActivity'),
  formUser: document.getElementById('formUser'),
  formGoal: document.getElementById('formGoal'),
  toast: document.getElementById('toast'),
};

function escapeHtml(value) {
  return String(value ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

let toastTimer = null;
function showToast(message, isError = false) {
  el.toast.textContent = message;
  el.toast.classList.toggle('error', isError);
  el.toast.classList.remove('hidden');
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => el.toast.classList.add('hidden'), 3500);
}

function showConnectionAlert(message) {
  el.alertBox.innerHTML =
    `<strong>Veri tabanı bağlantısı veya yordam çağrısı başarısız.</strong> ${escapeHtml(message)}<br>` +
    `MySQL servisinin açık olduğunu, <code>06_users.sql</code> dosyasının çalıştırıldığını ve <code>KARBON_VERITABANI_PAROLASI</code> ayarının PHP sunucusuna verildiğini kontrol edin.`;
  el.alertBox.classList.remove('hidden');
  el.dbStatus.textContent = 'Bağlantı Hatası';
  el.dbStatus.className = 'badge-pill err';
}

function hideConnectionAlert() {
  el.alertBox.classList.add('hidden');
  el.dbStatus.textContent = 'MySQL Bağlı';
  el.dbStatus.className = 'badge-pill ok';
}

async function apiGet(action, params = {}) {
  const query = new URLSearchParams({ action, ...params });
  const res = await fetch(`api.php?${query.toString()}`);
  const data = await res.json();
  if (!res.ok || !data.ok) {
    throw new Error(data.error || `HTTP ${res.status}`);
  }
  return data.data;
}

async function apiPost(action, payload) {
  const res = await fetch(`api.php?action=${encodeURIComponent(action)}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  });
  const data = await res.json();
  if (!res.ok || !data.ok) {
    throw new Error(data.error || `HTTP ${res.status}`);
  }
  return data;
}

function populateSelects() {
  const userOptions = state.users
    .map(
      (u) =>
        `<option value="${u.kullanici_id}">${escapeHtml(u.ad_soyad)} (${escapeHtml(u.sehir)})</option>`
    )
    .join('');

  el.actUserSelect.innerHTML = userOptions || '<option value="">Kullanıcı yok</option>';
  el.goalUserSelect.innerHTML = userOptions || '<option value="">Kullanıcı yok</option>';
  el.detailUserSelect.innerHTML = userOptions || '<option value="">Kullanıcı yok</option>';

  if (state.selectedUserId) {
    el.detailUserSelect.value = String(state.selectedUserId);
    el.actUserSelect.value = String(state.selectedUserId);
    el.goalUserSelect.value = String(state.selectedUserId);
  }

  el.actTypeSelect.innerHTML = state.types
    .map(
      (t) =>
        `<option value="${t.aktivite_turu_id}" data-unit="${escapeHtml(t.birim)}" data-factor="${t.katsayi_kg_co2}">` +
        `${escapeHtml(t.kategori_adi)} — ${escapeHtml(t.tur_adi)} (${Number(t.katsayi_kg_co2).toFixed(2)} kg/${escapeHtml(t.birim)})` +
        `</option>`
    )
    .join('');

  updateEmissionPreview();
  syncGoalInput();
}

function updateEmissionPreview() {
  const opt = el.actTypeSelect.selectedOptions[0];
  const factor = opt ? Number(opt.dataset.factor || 0) : 0;
  const unit = opt ? opt.dataset.unit || '' : '';
  const amount = Number(el.actAmount.value || 0);
  const estimate = amount > 0 ? amount * factor : 0;

  el.actUnitLabel.textContent = unit ? `(${unit})` : '';
  el.estimateBox.innerHTML = `Tahmini emisyon: <strong>${estimate.toFixed(2)} kg CO₂e</strong>`;
}

function syncGoalInput() {
  const userId = Number(el.goalUserSelect.value);
  const user = state.users.find((u) => Number(u.kullanici_id) === userId);
  if (user) {
    el.goalAmount.value = Number(user.aylik_hedef_kg);
  }
}

function renderSummary() {
  const totalUsers = state.summary.length;
  const totalRecords = state.summary.reduce((acc, r) => acc + Number(r.toplam_kayit || 0), 0);
  const totalEmission = state.summary.reduce((acc, r) => acc + Number(r.toplam_emisyon_kg || 0), 0);
  const totalBadges = state.summary.reduce((acc, r) => acc + Number(r.rozet_sayisi || 0), 0);

  el.kpiUsers.textContent = String(totalUsers);
  el.kpiRecords.textContent = String(totalRecords);
  el.kpiEmission.textContent = `${totalEmission.toFixed(2)} kg CO₂e`;
  el.kpiBadges.textContent = String(totalBadges);

  if (state.summary.length === 0) {
    el.summaryTableBody.innerHTML = '<tr><td colspan="8" class="empty-cell">Henüz kayıt bulunamadı.</td></tr>';
    return;
  }

  el.summaryTableBody.innerHTML = state.summary
    .map((row) => {
      const emisyon = Number(row.toplam_emisyon_kg || 0);
      const aylikEmisyon = Number(row.bu_ay_emisyon_kg);
      const aylikRaporVar = Number.isFinite(aylikEmisyon);
      const hedef = Number(row.aylik_hedef_kg || 0);
      const hedefIcinde = aylikEmisyon <= hedef;
      const hedefDurumu = hedefIcinde ? 'Hedef İçinde' : 'Hedef Aşıldı';
      const hedefSinifi = hedefIcinde ? 'status-ok' : 'status-over';
      const isSelected = Number(row.kullanici_id) === Number(state.selectedUserId);

      return `
        <tr class="clickable ${isSelected ? 'selected' : ''}" data-user-id="${row.kullanici_id}">
          <td><strong>${escapeHtml(row.ad_soyad)}</strong></td>
          <td>${escapeHtml(row.sehir)}</td>
          <td>${Number(row.toplam_kayit || 0)}</td>
          <td>${emisyon.toFixed(2)} kg</td>
          <td>${aylikRaporVar ? `${aylikEmisyon.toFixed(2)} kg` : '—'}</td>
          <td>${hedef.toFixed(2)} kg</td>
          <td>
            ${aylikRaporVar ? `<span class="status-tag ${hedefSinifi}">${hedefDurumu}</span>` : 'Rapor güncellenmeli'}
          </td>
          <td>🏅 ${Number(row.rozet_sayisi || 0)}</td>
        </tr>
      `;
    })
    .join('');
}

async function loadUserDetails(userId) {
  if (!userId) {
    el.activitiesTableBody.innerHTML = '<tr><td colspan="7" class="empty-cell">Kullanıcı seçiniz.</td></tr>';
    el.badgesList.innerHTML = '<p class="empty-cell">Kullanıcı seçiniz.</p>';
    return;
  }

  state.selectedUserId = Number(userId);
  el.detailUserSelect.value = String(userId);
  renderSummary();

  try {
    const [activities, badges] = await Promise.all([
      apiGet('aktiviteler', { kullanici_id: userId }),
      apiGet('rozetler', { kullanici_id: userId }),
    ]);

    if (activities.length === 0) {
      el.activitiesTableBody.innerHTML =
        '<tr><td colspan="7" class="empty-cell">Bu kullanıcı için aktivite kaydı yok.</td></tr>';
    } else {
      el.activitiesTableBody.innerHTML = activities
        .map(
          (a) => `
            <tr>
              <td>${escapeHtml(a.tarih)}</td>
              <td>${escapeHtml(a.kategori_adi)}</td>
              <td>${escapeHtml(a.tur_adi)}</td>
              <td>${Number(a.miktar).toFixed(2)} ${escapeHtml(a.birim)}</td>
              <td><strong>${Number(a.hesaplanan_emisyon_kg).toFixed(2)} kg</strong></td>
              <td>${escapeHtml(a.aciklama || '—')}</td>
              <td>
                <button type="button" class="btn btn-danger-sm" data-delete-id="${a.kayit_id}">Sil</button>
              </td>
            </tr>
          `
        )
        .join('');
    }

    if (badges.length === 0) {
      el.badgesList.innerHTML = '<p class="empty-cell">Henüz rozet kazanılmamış.</p>';
    } else {
      el.badgesList.innerHTML = badges
        .map(
          (b) => `
            <article class="badge-item">
              <div class="badge-emoji" aria-hidden="true">🏅</div>
              <div>
                <h3>${escapeHtml(b.rozet_adi)}</h3>
                <p>${escapeHtml(b.aciklama || '')}</p>
                <span class="badge-date">Kazanıldı: ${escapeHtml(b.kazanilma_tarihi)}</span>
              </div>
            </article>
          `
        )
        .join('');
    }
  } catch (err) {
    showToast(err.message, true);
  }
}

async function loadAll() {
  try {
    const [summary, users, types] = await Promise.all([
      apiGet('ozet'),
      apiGet('kullanicilar'),
      apiGet('turler'),
    ]);

    state.summary = summary;
    state.users = users;
    state.types = types;

    if (!state.selectedUserId && users.length > 0) {
      state.selectedUserId = Number(users[0].kullanici_id);
    }

    hideConnectionAlert();
    populateSelects();
    renderSummary();
    await loadUserDetails(state.selectedUserId);
  } catch (err) {
    showConnectionAlert(err.message);
  }
}

document.querySelectorAll('.tab').forEach((btn) => {
  btn.addEventListener('click', () => {
    const target = btn.dataset.tab;
    document.querySelectorAll('.tab').forEach((t) => t.classList.toggle('active', t === btn));
    document
      .querySelectorAll('.tab-panel')
      .forEach((p) => p.classList.toggle('active', p.dataset.panel === target));
  });
});

el.summaryTableBody.addEventListener('click', (e) => {
  const tr = e.target.closest('tr[data-user-id]');
  if (tr) {
    loadUserDetails(Number(tr.dataset.userId));
  }
});

el.activitiesTableBody.addEventListener('click', async (e) => {
  const btn = e.target.closest('button[data-delete-id]');
  if (!btn) return;
  const kayitId = Number(btn.dataset.deleteId);
  if (!confirm('Bu aktivite kaydını silmek istediğinize emin misiniz?')) return;

  try {
    const res = await apiPost('aktivite_sil', { kayit_id: kayitId });
    showToast(res.message);
    await loadAll();
  } catch (err) {
    showToast(err.message, true);
  }
});

el.formActivity.addEventListener('submit', async (e) => {
  e.preventDefault();
  const fd = new FormData(el.formActivity);
  try {
    const res = await apiPost('aktivite_ekle', {
      kullanici_id: Number(fd.get('kullanici_id')),
      aktivite_turu_id: Number(fd.get('aktivite_turu_id')),
      miktar: Number(fd.get('miktar')),
      tarih: fd.get('tarih'),
      aciklama: fd.get('aciklama'),
    });
    showToast(res.message);
    state.selectedUserId = Number(fd.get('kullanici_id'));
    el.formActivity.reset();
    el.actDate.value = new Date().toISOString().slice(0, 10);
    await loadAll();
  } catch (err) {
    showToast(err.message, true);
  }
});

el.formUser.addEventListener('submit', async (e) => {
  e.preventDefault();
  const fd = new FormData(el.formUser);
  try {
    const res = await apiPost('kullanici_ekle', {
      ad_soyad: fd.get('ad_soyad'),
      eposta: fd.get('eposta'),
      sehir: fd.get('sehir'),
      aylik_hedef_kg: Number(fd.get('aylik_hedef_kg')),
    });
    showToast(res.message);
    el.formUser.reset();
    await loadAll();
  } catch (err) {
    showToast(err.message, true);
  }
});

el.formGoal.addEventListener('submit', async (e) => {
  e.preventDefault();
  const fd = new FormData(el.formGoal);
  try {
    const res = await apiPost('hedef_guncelle', {
      kullanici_id: Number(fd.get('kullanici_id')),
      yeni_hedef_kg: Number(fd.get('yeni_hedef_kg')),
    });
    showToast(res.message);
    state.selectedUserId = Number(fd.get('kullanici_id'));
    await loadAll();
  } catch (err) {
    showToast(err.message, true);
  }
});

el.actTypeSelect.addEventListener('change', updateEmissionPreview);
el.actAmount.addEventListener('input', updateEmissionPreview);
el.goalUserSelect.addEventListener('change', syncGoalInput);
el.detailUserSelect.addEventListener('change', () => loadUserDetails(Number(el.detailUserSelect.value)));
el.btnRefresh.addEventListener('click', loadAll);

el.actDate.value = new Date().toISOString().slice(0, 10);
loadAll();
