<?php
// 1. Подключение (пароль root по умолчанию в XAMPP — пустой)
$pdo = new PDO('mysql:host=localhost;dbname=volna72;charset=utf8mb4', 'root', '',
    [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);

// 2. Сбор данных
$name    = trim($_POST['name'] ?? '');
$phone   = trim($_POST['phone'] ?? '');
$service = (int)($_POST['service_id'] ?? 0);
$date    = $_POST['visit_date'] ?? '';
$guests  = (int)($_POST['guests'] ?? 0);

// 3. Валидация
$errors = [];
if (mb_strlen($name) < 2 || mb_strlen($name) > 100) $errors[] = 'Укажите имя (2–100 символов)';
if (!preg_match('/^\+?[\d\s()-]{10,18}$/', $phone)) $errors[] = 'Некорректный телефон';
if ($service <= 0)                                   $errors[] = 'Выберите услугу';
$d = DateTime::createFromFormat('Y-m-d', $date);
if (!$d || $d < new DateTime('today'))               $errors[] = 'Дата не может быть в прошлом';
if ($guests < 1 || $guests > 20)                     $errors[] = 'Гостей от 1 до 20';

if ($errors) { http_response_code(422); exit(implode('<br>', $errors)); }

// 4. Проверка существования услуги (тоже через подготовленный запрос)
$check = $pdo->prepare('SELECT id FROM services WHERE id = ? AND is_active = 1');
$check->execute([$service]);
if (!$check->fetch()) exit('Услуга недоступна');

// 5. INSERT только подготовленным запросом — инъекция невозможна
$stmt = $pdo->prepare(
    'INSERT INTO requests (user_id, phone, service_id, visit_date, guests_count, status)
     VALUES (NULL, ?, ?, ?, ?, "new")'
);
$stmt->execute([$phone, $service, $date, $guests]);

echo 'Заявка принята! Менеджер перезвонит вам.';