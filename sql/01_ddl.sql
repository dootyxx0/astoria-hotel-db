-- Типы данных ENUM, используемые в логической модели
CREATE TYPE sex_type AS ENUM ('male', 'female');
CREATE TYPE booking_status AS ENUM ('pending', 'confirmed', 'cancelled', 'checked_in', 'checked_out');
CREATE TYPE payment_status AS ENUM ('pending', 'paid', 'refunded');

-- Таблица гостиниц сети
CREATE TABLE hotels (
    hotel_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    address VARCHAR(200) NOT NULL,
    stars INTEGER CHECK (stars BETWEEN 1 AND 5),
    phone VARCHAR(20),
    email VARCHAR(100)
);

-- Таблица типов номеров
CREATE TABLE room_types (
    type_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    description TEXT
);

-- Таблица номерного фонда
CREATE TABLE rooms (
    room_id SERIAL PRIMARY KEY,
    hotel_id INTEGER NOT NULL REFERENCES hotels(hotel_id),
    type_id INTEGER NOT NULL REFERENCES room_types(type_id),
    room_number VARCHAR(10) NOT NULL,
    floor INTEGER NOT NULL,
    capacity INTEGER CHECK (capacity > 0),
    price_per_night NUMERIC(10,2) CHECK (price_per_night > 0),
    amenities JSONB DEFAULT '{}'
);

-- Таблица гостей
CREATE TABLE guests (
    guest_id SERIAL PRIMARY KEY,
    last_name VARCHAR(50) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    passport VARCHAR(11),
    phone VARCHAR(20),
    email VARCHAR(100),
    birth_date DATE
);

-- Таблица сотрудников гостиниц сети
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    hotel_id INTEGER NOT NULL REFERENCES hotels(hotel_id),
    last_name VARCHAR(50) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    position VARCHAR(50) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    sex sex_type
);

-- Таблица бронирований
CREATE TABLE bookings (
    booking_id SERIAL PRIMARY KEY,
    guest_id INTEGER NOT NULL REFERENCES guests(guest_id),
    room_id INTEGER NOT NULL REFERENCES rooms(room_id),
    employee_id INTEGER REFERENCES employees(employee_id),
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    status booking_status NOT NULL DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT NOW(),
    CONSTRAINT chk_booking_dates CHECK (check_out > check_in)
);

-- Таблица платежей по бронированиям
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    booking_id INTEGER NOT NULL REFERENCES bookings(booking_id),
    amount NUMERIC(10,2) CHECK (amount > 0),
    payment_date TIMESTAMP DEFAULT NOW(),
    payment_method VARCHAR(30),
    status payment_status NOT NULL DEFAULT 'pending'
);

-- Таблица каталога дополнительных услуг
CREATE TABLE services (
    service_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price NUMERIC(10,2) CHECK (price >= 0)
);

-- Таблица связи бронирований с услугами (M:N)
CREATE TABLE booking_services (
    booking_id INTEGER REFERENCES bookings(booking_id),
    service_id INTEGER REFERENCES services(service_id),
    quantity INTEGER DEFAULT 1 CHECK (quantity > 0),
    PRIMARY KEY (booking_id, service_id)
);

-- Таблица отзывов гостей о проживании
CREATE TABLE reviews (
    review_id SERIAL PRIMARY KEY,
    guest_id INTEGER NOT NULL REFERENCES guests(guest_id),
    hotel_id INTEGER NOT NULL REFERENCES hotels(hotel_id),
    booking_id INTEGER NOT NULL REFERENCES bookings(booking_id),
    rating INTEGER CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    review_date DATE DEFAULT CURRENT_DATE
);
