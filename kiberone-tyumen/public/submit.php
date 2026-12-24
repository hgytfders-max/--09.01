<?php
/** submit.php — обработчик формы (День 2, п.1.c). PHP 8+ / MySQL (PDO). */
declare(strict_types=1);
const DB_DSN  = 'mysql:host=127.0.0.1;dbname=kiberone_tyumen;charset=utf8mb4';
const DB_USER = 'kiberone_app';
const DB_PASS = 'CHANGE_ME_STRONG_PASSWORD';

function respond(array $data, int $code = 200): void {
    if (stripos($_SERVER['HTTP_ACCEPT'] ?? '', 'application/json') !== false) {
        http_response_code($code);
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode($data, JSON_UNESCAPED_UNICODE);
    } else { header('Location: /' . ($code === 200 ? '?ok=1' : '?err=1') . '#zayavka'); }
    exit;
}
function fail(string $msg): void { respond(['ok' => false, 'error' => $msg], 422); }

if ($_SERVER['REQUEST_METHOD'] !== 'POST') fail('Метод не поддерживается');
if (trim($_POST['website'] ?? '') !== '') fail('Заявка отклонена'); // honeypot

$name = trim((string)($_POST['name'] ?? ''));
if (mb_strlen($name) < 2 || mb_strlen($name) > 100) fail('Укажите имя (2–100 символов)');
$phoneDigits = preg_replace('/\D+/', '', (string)($_POST['phone'] ?? ''));
if (strlen($phoneDigits) === 11 && $phoneDigits[0] === '8') $phoneDigits = '7' . substr($phoneDigits, 1);
if (strlen($phoneDigits) !== 11 || $phoneDigits[0] !== '7') fail('Телефон в формате +7 (XXX) XXX-XX-XX');
$phone = sprintf('+7 (%s) %s-%s-%s', substr($phoneDigits,1,3), substr($phoneDigits,4,3), substr($phoneDigits,7,2), substr($phoneDigits,9,2));
if (($_POST['consent'] ?? '') !== 'on') fail('Необходимо согласие на обработку персональных данных');
$childAge = ($_POST['child_age'] ?? '') === '' ? null : (int)$_POST['child_age'];
if ($childAge !== null && ($childAge < 6 || $childAge > 14)) fail('Возраст ребёнка: от 6 до 14 лет');
$comment = trim((string)($_POST['comment'] ?? ''));
if (mb_strlen($comment) > 500) fail('Комментарий не длиннее 500 символов');
$email = trim((string)($_POST['email'] ?? ''));
if ($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL)) fail('Некорректный e-mail');
$serviceId  = (int)($_POST['service_id'] ?? 0);
$locationId = ($_POST['location_id'] ?? '') === '' ? null : (int)$_POST['location_id'];

try {
    $pdo = new PDO(DB_DSN, DB_USER, DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_EMULATE_PREPARES => false,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
    $st = $pdo->prepare('SELECT id FROM services WHERE id = ? AND is_active = 1');
    $st->execute([$serviceId]);
    if (!$st->fetch()) fail('Выберите услугу из списка');
    if ($locationId !== null) {
        $st = $pdo->prepare('SELECT id FROM locations WHERE id = ?');
        $st->execute([$locationId]);
        if (!$st->fetch()) fail('Выберите локацию из списка');
    }
    $st = $pdo->prepare('INSERT INTO requests (name, phone, email, child_age, comment, service_id, location_id, status)
                         VALUES (?, ?, ?, ?, ?, ?, ?, "new")');
    $st->execute([$name, $phone, $email !== '' ? $email : null, $childAge,
                  $comment !== '' ? $comment : null, $serviceId, $locationId]);
    respond(['ok' => true, 'id' => (int)$pdo->lastInsertId()]);
} catch (PDOException $e) {
    error_log('DB error: ' . $e->getMessage());
    fail('Сервис временно недоступен. Позвоните +7 (3452) 53-00-69');
}
