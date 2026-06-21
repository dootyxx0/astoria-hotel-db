-- Оконные функции

-- Пример 1: рейтинг номеров по выручке внутри типа.
-- Нумерует строки внутри каждого типа номера в порядке убывания
-- выручки. Номера с одинаковой выручкой получают одинаковый ранг,
-- а следующий ранг пропускается.
SELECT
    r.room_id,
    r.room_number,
    rt.name AS room_type,
    SUM(p.amount) AS revenue,
    RANK() OVER (
        PARTITION BY r.type_id
        ORDER BY SUM(p.amount) DESC
    ) AS revenue_rank
FROM rooms r
JOIN room_types rt ON r.type_id = rt.type_id
LEFT JOIN bookings b ON r.room_id = b.room_id
LEFT JOIN payments p ON b.booking_id = p.booking_id
    AND p.status = 'paid'
GROUP BY r.room_id, r.room_number, rt.name, r.type_id;

-- Пример 2: накопительная выручка.
-- Накопительная сумма начисляется с помощью SUM() OVER с указанием
-- рамки ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW. Позволяет
-- отследить нарастающий итог выручки по дням.
SELECT
    p.payment_id,
    p.payment_date::DATE AS pay_date,
    p.amount,
    SUM(p.amount) OVER (
        ORDER BY p.payment_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue
FROM payments p
WHERE p.status = 'paid'
ORDER BY p.payment_date;

-- Пример 3: хронология пребываний гостя.
-- Нумерует строки внутри каждого гостя в порядке убывания даты
-- заезда, позволяя определить порядковый номер каждого пребывания
-- в истории гостя.
SELECT
    b.booking_id,
    g.last_name || ' ' || g.first_name AS guest_name,
    b.check_in,
    b.check_out,
    b.status,
    ROW_NUMBER() OVER (
        PARTITION BY b.guest_id
        ORDER BY b.check_in DESC
    ) AS stay_number
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id;
