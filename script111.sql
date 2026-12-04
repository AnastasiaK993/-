-- 1. Создаем саму базу данных (если её нет)
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'CinemaDB')
BEGIN
    CREATE DATABASE CinemaDB;
END
GO

USE CinemaDB;
GO

-- ==========================================
-- СОЗДАНИЕ ТАБЛИЦ
-- ==========================================

-- 2. Таблица Роли
CREATE TABLE Roles (
    id_role INT PRIMARY KEY IDENTITY(1,1),
    role_name VARCHAR(50) NOT NULL
);

-- 3. Таблица Клиенты (Пользователи)
CREATE TABLE Customers (
    id_customer INT PRIMARY KEY IDENTITY(1,1),
    full_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    password_hash VARCHAR(255), -- В реальности тут хэш, для учебы можно писать пароль
    id_role INT DEFAULT 1,
    FOREIGN KEY (id_role) REFERENCES Roles(id_role)
);

-- 4. Таблица Фильмы
CREATE TABLE Movies (
    id_movie INT PRIMARY KEY IDENTITY(1,1),
    title VARCHAR(255) NOT NULL,
    genre VARCHAR(100),
    duration_min INT,
    age_rating VARCHAR(10),
    description TEXT,
    poster_url VARCHAR(500) -- Ссылка на картинку (для WPF)
);

-- 5. Таблица Залы
CREATE TABLE Halls (
    id_hall INT PRIMARY KEY IDENTITY(1,1),
    name VARCHAR(50) NOT NULL,
    hall_type VARCHAR(50) -- 2D, 3D, IMAX
);

-- 6. Таблица Места (зависит от Залов)
CREATE TABLE Seats (
    id_seat INT PRIMARY KEY IDENTITY(1,1),
    id_hall INT,
    row_number INT NOT NULL,
    seat_number INT NOT NULL,
    seat_type VARCHAR(50) DEFAULT 'Стандарт', -- Стандарт, VIP, Диван
    FOREIGN KEY (id_hall) REFERENCES Halls(id_hall)
);

-- 7. Таблица Сеансы (зависит от Фильмов и Залов)
CREATE TABLE Sessions (
    id_session INT PRIMARY KEY IDENTITY(1,1),
    id_movie INT,
    id_hall INT,
    start_time DATETIME NOT NULL,
    price DECIMAL(10, 2),
    FOREIGN KEY (id_movie) REFERENCES Movies(id_movie),
    FOREIGN KEY (id_hall) REFERENCES Halls(id_hall)
);

-- 8. Таблица Билеты (зависит от Сеансов, Клиентов и Мест)
CREATE TABLE Tickets (
    id_ticket INT PRIMARY KEY IDENTITY(1,1),
    id_session INT,
    id_customer INT,
    id_seat INT,
    purchase_date DATETIME DEFAULT GETDATE(),
    status VARCHAR(50) DEFAULT 'Оплачен', -- Оплачен, Забронирован, Отменен
    FOREIGN KEY (id_session) REFERENCES Sessions(id_session),
    FOREIGN KEY (id_customer) REFERENCES Customers(id_customer),
    FOREIGN KEY (id_seat) REFERENCES Seats(id_seat)
);
GO

-- ==========================================
-- ЗАПОЛНЕНИЕ БАЗЫ ТЕСТОВЫМИ ДАННЫМИ
-- ==========================================

-- Добавляем роли
INSERT INTO Roles (role_name) VALUES 
('Клиент'), 
('Кассир'), 
('Администратор');

-- Добавляем пользователей (Логин: email, Пароль: password)
INSERT INTO Customers (full_name, phone, email, password_hash, id_role) VALUES 
('Иван Клиентов', '+79991112233', 'client@mail.ru', '123', 1), -- Клиент
('Петр Кассиров', '+79994445566', 'cashier@mail.ru', '123', 2), -- Кассир
('Сидор Админов', '+79997778899', 'admin@mail.ru', '123', 3); -- Админ

-- Добавляем фильмы
INSERT INTO Movies (title, genre, duration_min, age_rating, description) VALUES 
('Аватар: Путь воды', 'Фантастика', 192, '12+', 'Продолжение легендарной истории на планете Пандора.'),
('Оппенгеймер', 'Драма', 180, '18+', 'История создателя атомной бомбы.'),
('Барби', 'Комедия', 114, '12+', 'Приключения Барби в реальном мире.'),
('Дюна: Часть вторая', 'Фантастика', 166, '12+', 'Пол Атрейдес объединяется с фременами.');

-- Добавляем залы
INSERT INTO Halls (name, hall_type) VALUES 
('Красный зал', '2D'),
('Синий зал', '3D'),
('VIP-зал', 'IMAX');

-- Генерируем места для залов (циклом через встроенный скрипт)
-- Для Красного зала (10 рядов по 10 мест)
DECLARE @row INT = 1, @seat INT = 1;
WHILE @row <= 10
BEGIN
    SET @seat = 1;
    WHILE @seat <= 10
    BEGIN
        INSERT INTO Seats (id_hall, row_number, seat_number) VALUES (1, @row, @seat);
        SET @seat = @seat + 1;
    END
    SET @row = @row + 1;
END

-- Для Синего зала (10 рядов по 12 мест)
SET @row = 1;
WHILE @row <= 10
BEGIN
    SET @seat = 1;
    WHILE @seat <= 12
    BEGIN
        INSERT INTO Seats (id_hall, row_number, seat_number) VALUES (2, @row, @seat);
        SET @seat = @seat + 1;
    END
    SET @row = @row + 1;
END

-- Для VIP-зала (5 рядов по 6 мест, тип VIP)
SET @row = 1;
WHILE @row <= 5
BEGIN
    SET @seat = 1;
    WHILE @seat <= 6
    BEGIN
        INSERT INTO Seats (id_hall, row_number, seat_number, seat_type) VALUES (3, @row, @seat, 'VIP');
        SET @seat = @seat + 1;
    END
    SET @row = @row + 1;
END

-- Добавляем сеансы (создаем расписание на завтра и послезавтра)
INSERT INTO Sessions (id_movie, id_hall, start_time, price) VALUES 
(1, 1, DATEADD(day, 1, '2023-11-20 10:00:00'), 350.00), -- Аватар в Красном зале
(1, 2, DATEADD(day, 1, '2023-11-20 14:00:00'), 450.00), -- Аватар в Синем зале
(2, 1, DATEADD(day, 1, '2023-11-20 18:00:00'), 400.00), -- Оппенгеймер
(3, 1, DATEADD(day, 1, '2023-11-20 21:00:00'), 350.00), -- Барби
(4, 3, DATEADD(day, 1, '2023-11-20 20:00:00'), 800.00), -- Дюна в VIP
(4, 1, DATEADD(day, 2, '2023-11-21 12:00:00'), 350.00); -- Дюна завтра

-- Добавляем пару тестовых билетов, чтобы визуально видеть занятые места
-- Допустим, Иван (id_customer=1) купил билет на Сеанс 1 (Аватар, 10:00), на место 1 (Ряд 1, Место 1)
INSERT INTO Tickets (id_session, id_customer, id_seat) VALUES 
(1, 1, 1), -- Место 1 занято
(1, 1, 2), -- Место 2 занято
(2, 3, 55); -- Админ купил место в Синем зале (ID 55 - это примерно 5 ряд)

GO
