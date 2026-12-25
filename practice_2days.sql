DROP DATABASE IF EXISTS volna72;
CREATE DATABASE volna72 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE volna72;

-- ---------- 1. Пользователи ----------
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100),
    role ENUM('admin','manager','client') NOT NULL DEFAULT 'client',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO users (name, phone, email, role) VALUES
('Умаров Денис Русланович', '+73452530731', 'admin@volna72.ru', 'admin'),      -- гендиректор ООО «БО Волна»
('Петрова Анна Сергеевна',   '+79123450001', 'a.petrova@volna72.ru', 'manager'),
('Сидоров Иван',              '+79123456789', 'ivan92@yandex.ru', 'client'),
('Козлова Мария',             '+79082223344', 'm.kozlova@gmail.com', 'client'),
('Новиков Сергей',            '+79199998877', 'novikov.s@mail.ru', 'client');

-- ---------- 2. Услуги (цены — с volna72.ru, 2026) ----------
CREATE TABLE services (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    category ENUM('source','banya','hotel','restaurant') NOT NULL,
    price_weekday DECIMAL(10,2) NOT NULL,
    price_weekend DECIMAL(10,2) NOT NULL,
    price_holiday DECIMAL(10,2) NOT NULL,
    description TEXT,
    is_active TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

INSERT INTO services
(title, category, price_weekday, price_weekend, price_holiday, description) VALUES
('Единый билет «Источник»: бассейн +38…+43°C, шезлонги, бани (взрослый)',
 'source', 1700.00, 1900.00, 2900.00,
 'Действует 4 часа. Хлоридно-натриевая минеральная вода, 12 элементов в составе'),
('Единый билет «Источник» (дети до 12 лет)',
 'source', 900.00, 1100.00, 2100.00, 'Детский тариф. До 5 лет — бесплатно'),
('Хаммам (турецкая баня), 2 часа',
 'banya', 1500.00, 2000.00, 2500.00, 'Мраморный лежакик, пар до 40°C'),
('Финская сауна, 2 часа',
 'banya', 1200.00, 1600.00, 2200.00, 'Сухой пар до 100°C, до 6 человек'),
('Номер «Стандарт», гостиница 3*',
 'hotel', 3500.00, 4500.00, 5500.00, 'Двухместный, 4-этажная гостиница, 31 номер'),
('Номер «Люкс», гостиница 3*',
 'hotel', 6000.00, 7500.00, 9000.00, 'Улучшенной планировки, вид на бассейн');

-- ---------- 3. Заявки с сайта ----------
CREATE TABLE requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,                       -- NULL: заявка от гостя без авторизации
    phone VARCHAR(20) NOT NULL,             -- телефон из формы submit.php
    service_id INT NOT NULL,
    visit_date DATE NOT NULL,
    visit_time TIME,
    guests_count INT NOT NULL DEFAULT 1,
    status ENUM('new','confirmed','completed','cancelled') NOT NULL DEFAULT 'new',
    comment TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_req_user    FOREIGN KEY (user_id)    REFERENCES users(id)    ON DELETE SET NULL,
    CONSTRAINT fk_req_service FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

INSERT INTO requests (user_id, phone, service_id, visit_date, visit_time, guests_count, status, comment) VALUES
(3, '+79123456789', 1, '2026-12-27', '11:00:00', 2, 'confirmed', 'Позвонить за час до визита'),
(4, '+79082223344', 5, '2026-12-28', '14:00:00', 2, 'new',       'Нужно парковочное место'),
(5, '+79199998877', 3, '2026-12-30', '18:00:00', 4, 'confirmed', 'Хаммам на компанию'),
(NULL, '+79044567890', 2, '2027-01-03', '12:00:00', 3, 'new',     'Заявка с сайта, форма бронирования'),
(3, '+79123456789', 6, '2027-01-05', '12:00:00', 2, 'new',       NULL);

-- ---------- 4. Акции (реальные с volna72.ru) ----------
CREATE TABLE promotions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    discount_percent TINYINT NOT NULL DEFAULT 0,
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL,
    is_active TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

INSERT INTO promotions (title, description, discount_percent, valid_from, valid_to) VALUES
('Детям до 5 лет — бесплатно', 'Вход на источник и бани без оплаты', 100, '2026-01-01', '2026-12-31'),
('Пенсионерам — 1200 ₽', 'При входе до 13:00, 1–10 января', 30, '2027-01-01', '2027-01-10'),
('Единый билет на 4 часа', 'Стандартная длительность посещения источника', 0, '2026-01-01', '2026-12-31');

-- ---------- 5. Отзывы ----------
CREATE TABLE reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    service_id INT,
    rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    text TEXT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_rev_user    FOREIGN KEY (user_id)    REFERENCES users(id),
    CONSTRAINT fk_rev_service FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE SET NULL
) ENGINE=InnoDB;

INSERT INTO reviews (user_id, service_id, rating, text) VALUES
(3, 1, 5, 'Вода реально горячая, +40. Дети в восторге, 10 минут от центра — идеально.'),
(4, 5, 4, 'Номер чистый, но слышно бассейн. Для 3* нормально.'),
(5, 3, 5, 'Хаммам — лучший в Тюмени, персонал вежливый.'),
(3, 4, 4, 'Сауна просторная, взяли веники на месте.');

-- ---------- Проверочные запросы (для скриншотов) ----------
-- 1) Заявки с именами клиентов и названиями услуг:
SELECT r.id, COALESCE(u.name, 'Гость с сайта') AS client, r.phone,
       s.title, r.visit_date, r.status
FROM requests r
LEFT JOIN users u    ON u.id = r.user_id
JOIN services s      ON s.id = r.service_id
ORDER BY r.visit_date;

-- 2) Средние цены по категориям:
SELECT category, COUNT(*) AS cnt, ROUND(AVG(price_weekday)) AS avg_weekday
FROM services WHERE is_active = 1 GROUP BY category;

-- 3) Активные акции:
SELECT title, discount_percent FROM promotions
WHERE is_active = 1 AND '2026-12-21' BETWEEN valid_from AND valid_to;