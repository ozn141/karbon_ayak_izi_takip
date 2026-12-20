<?php
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');

require_once __DIR__ . '/config.php';

function sendJson(array $payload, int $statusCode = 200): void
{
    http_response_code($statusCode);
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
    exit;
}

function getJsonBody(): array
{
    $raw = file_get_contents('php://input');
    if ($raw === false || trim($raw) === '') {
        return $_POST;
    }
    $decoded = json_decode($raw, true);
    return is_array($decoded) ? $decoded : [];
}

function callProcedureFetchAll(PDO $pdo, string $callSql, array $params = []): array
{
    $stmt = $pdo->prepare($callSql);
    $stmt->execute($params);
    $rows = $stmt->fetchAll();
    $stmt->closeCursor();
    return $rows;
}

function callProcedureExecute(PDO $pdo, string $callSql, array $params = []): void
{
    $stmt = $pdo->prepare($callSql);
    $stmt->execute($params);
    $stmt->closeCursor();
}

$action = $_GET['action'] ?? '';
$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

try {
    $pdo = getDbConnection();

    switch ($action) {
        case 'ozet':
            $rows = callProcedureFetchAll($pdo, 'CALL sp_kullanici_ozet_rapor()');
            sendJson(['ok' => true, 'data' => $rows]);
            break;

        case 'kullanicilar':
            $rows = callProcedureFetchAll($pdo, 'CALL sp_kullanicilari_listele()');
            sendJson(['ok' => true, 'data' => $rows]);
            break;

        case 'turler':
            $rows = callProcedureFetchAll($pdo, 'CALL sp_aktivite_turleri_listele()');
            sendJson(['ok' => true, 'data' => $rows]);
            break;

        case 'aktiviteler':
            $kullaniciId = isset($_GET['kullanici_id']) ? (int)$_GET['kullanici_id'] : 0;
            if ($kullaniciId <= 0) {
                sendJson(['ok' => false, 'error' => 'Geçerli bir kullanıcı seçiniz.'], 400);
            }
            $rows = callProcedureFetchAll($pdo, 'CALL sp_aktiviteleri_listele(?)', [$kullaniciId]);
            sendJson(['ok' => true, 'data' => $rows]);
            break;

        case 'rozetler':
            $kullaniciId = isset($_GET['kullanici_id']) ? (int)$_GET['kullanici_id'] : 0;
            if ($kullaniciId <= 0) {
                sendJson(['ok' => false, 'error' => 'Geçerli bir kullanıcı seçiniz.'], 400);
            }
            $rows = callProcedureFetchAll($pdo, 'CALL sp_kullanici_rozetleri(?)', [$kullaniciId]);
            sendJson(['ok' => true, 'data' => $rows]);
            break;

        case 'kullanici_ekle':
            if ($method !== 'POST') {
                sendJson(['ok' => false, 'error' => 'POST isteği bekleniyor.'], 405);
            }
            $body = getJsonBody();
            $adSoyad = trim((string)($body['ad_soyad'] ?? ''));
            $eposta  = trim((string)($body['eposta'] ?? ''));
            $sehir   = trim((string)($body['sehir'] ?? ''));
            $hedef   = (float)($body['aylik_hedef_kg'] ?? 0);

            if ($adSoyad === '' || $eposta === '' || $sehir === '' || $hedef <= 0) {
                sendJson(['ok' => false, 'error' => 'Tüm kullanıcı alanlarını geçerli şekilde doldurunuz.'], 400);
            }

            callProcedureExecute($pdo, 'CALL sp_kullanici_ekle(?, ?, ?, ?)', [
                $adSoyad,
                $eposta,
                $sehir,
                $hedef,
            ]);
            sendJson(['ok' => true, 'message' => 'Kullanıcı başarıyla eklendi.']);
            break;

        case 'hedef_guncelle':
            if ($method !== 'POST') {
                sendJson(['ok' => false, 'error' => 'POST isteği bekleniyor.'], 405);
            }
            $body = getJsonBody();
            $kullaniciId = (int)($body['kullanici_id'] ?? 0);
            $yeniHedef   = (float)($body['yeni_hedef_kg'] ?? 0);

            if ($kullaniciId <= 0 || $yeniHedef <= 0) {
                sendJson(['ok' => false, 'error' => 'Geçerli kullanıcı ve hedef değeri giriniz.'], 400);
            }

            callProcedureExecute($pdo, 'CALL sp_kullanici_hedef_guncelle(?, ?)', [
                $kullaniciId,
                $yeniHedef,
            ]);
            sendJson(['ok' => true, 'message' => 'Aylık emisyon hedefi güncellendi.']);
            break;

        case 'aktivite_ekle':
            if ($method !== 'POST') {
                sendJson(['ok' => false, 'error' => 'POST isteği bekleniyor.'], 405);
            }
            $body = getJsonBody();
            $kullaniciId    = (int)($body['kullanici_id'] ?? 0);
            $aktiviteTuruId = (int)($body['aktivite_turu_id'] ?? 0);
            $miktar         = (float)($body['miktar'] ?? 0);
            $tarih          = trim((string)($body['tarih'] ?? date('Y-m-d')));
            $aciklama       = trim((string)($body['aciklama'] ?? ''));

            if ($kullaniciId <= 0 || $aktiviteTuruId <= 0 || $miktar <= 0 || $tarih === '') {
                sendJson(['ok' => false, 'error' => 'Kullanıcı, aktivite türü, tarih ve pozitif miktar giriniz.'], 400);
            }

            callProcedureExecute($pdo, 'CALL sp_aktivite_ekle(?, ?, ?, ?, ?)', [
                $kullaniciId,
                $aktiviteTuruId,
                $miktar,
                $tarih,
                $aciklama,
            ]);
            sendJson(['ok' => true, 'message' => 'Aktivite kaydı eklendi.']);
            break;

        case 'aktivite_sil':
            if ($method !== 'POST') {
                sendJson(['ok' => false, 'error' => 'POST isteği bekleniyor.'], 405);
            }
            $body = getJsonBody();
            $kayitId = (int)($body['kayit_id'] ?? 0);

            if ($kayitId <= 0) {
                sendJson(['ok' => false, 'error' => 'Geçerli kayıt ID belirtiniz.'], 400);
            }

            callProcedureExecute($pdo, 'CALL sp_aktivite_sil(?)', [$kayitId]);
            sendJson(['ok' => true, 'message' => 'Aktivite kaydı silindi.']);
            break;

        default:
            sendJson(['ok' => false, 'error' => 'Bilinmeyen işlem: ' . $action], 404);
    }
} catch (PDOException $e) {
    $sqlState = $e->getCode();
    $status = ($sqlState === '45000' || $sqlState === '23000') ? 400 : 500;
    $message = $status === 400
        ? ($e->errorInfo[2] ?? $e->getMessage())
        : 'Veri tabanı işlemi tamamlanamadı. Bağlantı ayarlarını kontrol edin.';

    sendJson([
        'ok'       => false,
        'error'    => $message,
        'sqlstate' => $sqlState,
    ], $status);
} catch (RuntimeException $e) {
    sendJson(['ok' => false, 'error' => $e->getMessage()], 500);
}
