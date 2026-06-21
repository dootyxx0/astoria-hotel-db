-- Триггер 1: запрет пересечения дат.
-- Срабатывает BEFORE INSERT OR UPDATE на таблице bookings. Проверяет,
-- нет ли у того же номера активного бронирования, даты которого
-- пересекаются с новым. Если пересечение есть выбрасывает исключение.
CREATE OR REPLACE FUNCTION fn_check_double_booking()
RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM bookings
        WHERE room_id = NEW.room_id
          AND booking_id <> NEW.booking_id
          AND status NOT IN ('cancelled')
          AND NEW.check_in < check_out
          AND NEW.check_out > check_in
    ) THEN
        RAISE EXCEPTION
            'Номер % уже забронирован на период % – %',
            NEW.room_id, NEW.check_in, NEW.check_out;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Создание триггера
CREATE TRIGGER trg_check_double_booking
BEFORE INSERT OR UPDATE ON bookings
FOR EACH ROW EXECUTE FUNCTION fn_check_double_booking();


-- Триггер 2: автооплата при выезде.
-- Срабатывает AFTER UPDATE на таблице bookings. При изменении статуса
-- бронирования на 'checked_out' автоматически переводит все ожидающие
-- платежи данного бронирования в статус 'paid'.
CREATE OR REPLACE FUNCTION fn_payment_on_checkout()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'checked_out' AND OLD.status <> 'checked_out' THEN
        UPDATE payments
        SET status = 'paid'
        WHERE booking_id = NEW.booking_id
          AND status = 'pending';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Создание триггера
CREATE TRIGGER trg_payment_on_checkout
AFTER UPDATE ON bookings
FOR EACH ROW EXECUTE FUNCTION fn_payment_on_checkout();


-- Триггер 3: отзыв после выезда.
-- Срабатывает BEFORE INSERT на таблице reviews. Проверяет, что для
-- данного booking_id и guest_id существует бронирование со статусом
-- 'checked_out'. Если нет блокирует добавление отзыва.
CREATE OR REPLACE FUNCTION fn_review_only_after_stay()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM bookings
        WHERE booking_id = NEW.booking_id
          AND guest_id = NEW.guest_id
          AND status = 'checked_out'
    ) THEN
        RAISE EXCEPTION
            'Отзыв можно оставить только после выезда (статус checked_out)';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Создание триггера
CREATE TRIGGER trg_review_only_after_stay
BEFORE INSERT ON reviews
FOR EACH ROW EXECUTE FUNCTION fn_review_only_after_stay();
