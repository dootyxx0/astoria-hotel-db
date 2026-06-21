-- ============================================================
-- ПРЕДСТАВЛЕНИЯ (VIEW)
-- ============================================================

-- Представление 1: доступность номеров.
-- Отображает все номера с их текущим статусом занятости. Занятость
-- определяется наличием активного бронирования на текущую дату.
CREATE OR REPLACE VIEW v_room_availability AS
SELECT
    r.room_id,
    r.room_number,
    h.name AS hotel_name,
    rt.name AS room_type,
    r.floor,
    r.capacity,
    r.price_per_night,
    r.amenities,
    CASE
        WHEN EXISTS (
            SELECT 1 FROM bookings b
            WHERE b.room_id = r.room_id
              AND b.status IN ('confirmed', 'checked_in')
              AND CURRENT_DATE BETWEEN b.check_in AND b.check_out
        ) THEN 'Занят'
        ELSE 'Свободен'
    END AS availability
FROM rooms r
JOIN hotels h ON r.hotel_id = h.hotel_id
JOIN room_types rt ON r.type_id = rt.type_id;

-- Представление 2: детали бронирований.
-- Объединяет данные о бронировании, госте, номере, гостинице и платеже
-- в одном запросе. Удобно для истории броней и отчётности администратора.
CREATE OR REPLACE VIEW v_booking_details AS
SELECT
    b.booking_id,
    g.last_name || ' ' || g.first_name || ' ' ||
        CASE WHEN g.middle_name IS NOT NULL THEN g.middle_name ELSE '' END AS guest_name,
    g.phone AS guest_phone,
    h.name AS hotel_name,
    r.room_number,
    rt.name AS room_type,
    b.check_in,
    b.check_out,
    (b.check_out - b.check_in) AS nights,
    b.status AS booking_status,
    p.amount,
    p.payment_method,
    p.status AS payment_status
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
JOIN rooms r ON b.room_id = r.room_id
JOIN hotels h ON r.hotel_id = h.hotel_id
JOIN room_types rt ON r.type_id = rt.type_id
LEFT JOIN payments p ON b.booking_id = p.booking_id;

-- Представление 3: выручка по месяцам.
-- Агрегирует суммы успешных платежей по месяцам и гостиницам.
-- Используется для финансовой отчётности и анализа сезонности.
CREATE OR REPLACE VIEW v_revenue_by_month AS
SELECT
    TO_CHAR(DATE_TRUNC('month', p.payment_date), 'YYYY-MM') AS month,
    h.name AS hotel_name,
    COUNT(p.payment_id) AS payment_count,
    SUM(p.amount) AS total_revenue
FROM payments p
JOIN bookings b ON p.booking_id = b.booking_id
JOIN rooms r ON b.room_id = r.room_id
JOIN hotels h ON r.hotel_id = h.hotel_id
WHERE p.status = 'paid'
GROUP BY DATE_TRUNC('month', p.payment_date), h.name
ORDER BY month, hotel_name;

-- ============================================================
-- ПРИМЕР РАБОТЫ С JSONB
-- ============================================================

-- Поле amenities в таблице rooms хранит характеристики номера в формате
-- JSONB: наличие Wi-Fi, телевизора, балкона, а также массив тегов.
-- Пример значения: {"wifi": true, "tv": true, "balcony": true, "tags": ["sea_view", "quiet"]}

-- Запрос 1: фильтрация по значению поля
SELECT room_id, room_number, amenities->>'wifi' AS wifi
FROM rooms
WHERE amenities->>'wifi' = 'true';

-- Запрос 2: поиск по тегу в массиве
SELECT room_id, room_number, amenities
FROM rooms
WHERE amenities->'tags' ? 'sea_view';
