-- ============================================================
-- НАПОЛНЕНИЕ ДАННЫМИ
-- ============================================================

-- 1. Гостиницы сети
INSERT INTO hotels (name, address, stars, phone, email) VALUES
('Астория Москва', 'г. Москва, ул. Тверская, 12', 5, '+74951234567', 'moscow@astoria-hotels.ru'),
('Астория Санкт-Петербург', 'г. Санкт-Петербург, Невский пр., 45', 5, '+78121234567', 'spb@astoria-hotels.ru'),
('Астория Сочи', 'г. Сочи, ул. Курортный пр., 8', 4, '+78621234567', 'sochi@astoria-hotels.ru');

-- 2. Типы номеров
INSERT INTO room_types (name, description) VALUES
('Стандарт', 'Стандартный номер с одной или двумя кроватями'),
('Люкс', 'Просторный номер повышенной комфортности'),
('Апартаменты', 'Номер с отдельной гостиной и кухонной зоной');

-- 3. Номера
INSERT INTO rooms (hotel_id, type_id, room_number, floor, capacity, price_per_night, amenities) VALUES
(1, 1, '101', 1, 2, 8000.00, '{"wifi": true, "tv": true, "balcony": false, "tags": ["quiet"]}'),
(1, 2, '201', 2, 2, 15000.00, '{"wifi": true, "tv": true, "balcony": true, "tags": ["sea_view", "quiet"]}'),
(1, 3, '301', 3, 4, 25000.00, '{"wifi": true, "tv": true, "balcony": true, "kitchen": true, "tags": ["sea_view"]}'),
(2, 1, '105', 1, 2, 7000.00, '{"wifi": true, "tv": true, "balcony": false}'),
(2, 2, '205', 2, 2, 13000.00, '{"wifi": true, "tv": true, "balcony": true, "tags": ["sea_view"]}'),
(3, 1, '110', 1, 3, 6000.00, '{"wifi": true, "tv": false, "balcony": true, "tags": ["sea_view"]}');

-- 4. Гости
INSERT INTO guests (last_name, first_name, middle_name, passport, phone, email, birth_date) VALUES
('Никитин', 'Алексей', 'Павлович', '4501 111222', '+79101234567', 'nikitin@mail.ru', '1988-04-12'),
('Фёдорова', 'Мария', 'Сергеевна', '4502 222333', '+79102234567', 'fedorova@mail.ru', '1992-09-23'),
('Орлов', 'Виктор', 'Дмитриевич', '4503 333444', '+79103234567', NULL, '1979-12-05'),
('Белова', 'Анна', 'Игоревна', '4504 444555', '+79104234567', 'belova@mail.ru', '1995-06-18');

-- 5. Сотрудники
INSERT INTO employees (hotel_id, last_name, first_name, middle_name, position, phone, email, sex) VALUES
(1, 'Соколов', 'Дмитрий', 'Андреевич', 'Администратор', '+74950001111', 'sokolov@astoria-hotels.ru', 'male'),
(1, 'Романова', 'Елена', 'Викторовна', 'Старший администратор', '+74950002222', 'romanova@astoria-hotels.ru', 'female'),
(2, 'Кузьмин', 'Артём', 'Олегович', 'Администратор', '+78120001111', 'kuzmin@astoria-hotels.ru', 'male'),
(3, 'Воронова', 'Ольга', 'Николаевна', 'Администратор', '+78620001111', 'voronova@astoria-hotels.ru', 'female');

-- 6. Бронирования
INSERT INTO bookings (guest_id, room_id, employee_id, check_in, check_out, status) VALUES
(1, 2, 1, '2026-04-10', '2026-04-15', 'checked_out'),
(2, 3, 2, '2026-04-20', '2026-04-25', 'checked_out'),
(3, 5, 3, '2026-05-01', '2026-05-05', 'confirmed'),
(4, 6, 4, '2026-05-10', '2026-05-12', 'pending'),
(1, 1, 1, '2026-06-01', '2026-06-03', 'confirmed');

-- 7. Платежи
INSERT INTO payments (booking_id, amount, payment_date, payment_method, status) VALUES
(1, 75000.00, '2026-04-09 14:00:00', 'card', 'paid'),
(2, 100000.00, '2026-04-19 10:30:00', 'online', 'paid'),
(3, 52000.00, '2026-04-28 09:00:00', 'card', 'pending'),
(5, 16000.00, '2026-05-30 16:00:00', 'cash', 'pending');

-- 8. Каталог услуг
INSERT INTO services (name, description, price) VALUES
('Завтрак', 'Завтрак "шведский стол"', 1500.00),
('Трансфер из аэропорта', 'Индивидуальный трансфер на автомобиле', 3000.00),
('Экскурсия по городу', 'Групповая обзорная экскурсия', 2000.00),
('Раннее заселение', 'Заселение до стандартного времени check-in', 1000.00);

-- 9. Услуги, подключённые к бронированиям
INSERT INTO booking_services (booking_id, service_id, quantity) VALUES
(1, 1, 5),
(1, 2, 1),
(2, 1, 5),
(2, 3, 2),
(3, 1, 4);

-- 10. Отзывы
INSERT INTO reviews (guest_id, hotel_id, booking_id, rating, comment, review_date) VALUES
(1, 1, 1, 5, 'Отличный номер с видом на город, очень внимательный персонал.', '2026-04-16'),
(2, 1, 2, 4, 'Хороший номер, но завтрак мог быть разнообразнее.', '2026-04-26');
