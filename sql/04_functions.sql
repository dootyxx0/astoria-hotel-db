-- ============================================================
-- ФУНКЦИИ (PL/pgSQL)
-- ============================================================

-- Функция 1: суммарная выручка номера.
-- Возвращает сумму всех оплаченных платежей по указанному номеру.
-- Если платежей нет, возвращает 0.
CREATE OR REPLACE FUNCTION get_room_revenue(p_room_id INTEGER)
RETURNS NUMERIC AS $$
DECLARE
    v_revenue NUMERIC;
BEGIN
    SELECT SUM(p.amount)
    INTO v_revenue
    FROM payments p
    JOIN bookings b ON p.booking_id = b.booking_id
    WHERE b.room_id = p_room_id
      AND p.status = 'paid';

    IF v_revenue IS NULL THEN
        v_revenue := 0;
    END IF;

    RETURN v_revenue;
END;
$$ LANGUAGE plpgsql;


-- Функция 2: суммарное количество ночей.
-- Возвращает сумму ночей по всем завершённым пребываниям гостя.
-- Если бронирований нет, возвращает 0.
CREATE OR REPLACE FUNCTION get_guest_nights(p_guest_id INTEGER)
RETURNS NUMERIC AS $$
DECLARE
    v_nights NUMERIC;
BEGIN
    SELECT SUM(check_out - check_in)
    INTO v_nights
    FROM bookings
    WHERE guest_id = p_guest_id
      AND status = 'checked_out';

    IF v_nights IS NULL THEN
        v_nights := 0;
    END IF;

    RETURN v_nights;
END;
$$ LANGUAGE plpgsql;


-- Функция 3: процент занятости.
-- Возвращает процент занятых номеров гостиницы на текущую дату.
-- Учитывает бронирования со статусами confirmed и checked_in.
CREATE OR REPLACE FUNCTION get_occupancy_rate(p_hotel_id INTEGER)
RETURNS NUMERIC AS $$
DECLARE
    v_total INTEGER;
    v_occupied INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_total
    FROM rooms
    WHERE hotel_id = p_hotel_id;

    IF v_total = 0 THEN
        RETURN 0;
    END IF;

    SELECT COUNT(DISTINCT b.room_id)
    INTO v_occupied
    FROM bookings b
    JOIN rooms r ON b.room_id = r.room_id
    WHERE r.hotel_id = p_hotel_id
      AND b.status IN ('confirmed', 'checked_in')
      AND CURRENT_DATE BETWEEN b.check_in AND b.check_out;

    RETURN ROUND((v_occupied::NUMERIC / v_total) * 100, 2);
END;
$$ LANGUAGE plpgsql;


-- Функция 4: поиск по тегу JSONB.
-- Возвращает номера, у которых JSONB-массив amenities->'tags' содержит
-- указанный тег. Используется для поиска номеров с конкретными удобствами.
CREATE OR REPLACE FUNCTION search_rooms_by_tag(p_tag TEXT)
RETURNS TABLE (
    room_id INTEGER,
    hotel_name VARCHAR,
    room_number VARCHAR,
    room_type VARCHAR,
    price_per_night NUMERIC,
    amenities JSONB
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        r.room_id,
        h.name AS hotel_name,
        r.room_number,
        rt.name AS room_type,
        r.price_per_night,
        r.amenities
    FROM rooms r
    JOIN hotels h ON r.hotel_id = h.hotel_id
    JOIN room_types rt ON r.type_id = rt.type_id
    WHERE r.amenities -> 'tags' ? p_tag;
END;
$$ LANGUAGE plpgsql;
