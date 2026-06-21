# Информационная система гостиничной сети «Астория»

Учебный проект по курсу «Базы данных» (ИТМО, факультет ФТМИ).
Спроектирована и реализована модель данных для автоматизации учёта бронирований гостиничной сети.

## О компании

«Астория» — сеть гостиниц бизнес- и премиум-класса, работающая в пяти городах России: Москве, Санкт-Петербурге, Сочи, Казани и Екатеринбурге. Компания специализируется на обслуживании деловых путешественников и туристов.

Система автоматизирует ключевые бизнес-процессы: от приёма брони до выставления счёта и сбора отзывов — от регистрации гостя и выбора номера до оформления платежа.

Полный отчёт с анализом предметной области, концептуальной и логической моделью — [docs/Отчёт_по_проектной_работе.pdf](docs/Отчёт_по_проектной_работе.pdf).

## Функционал

- **Управление номерным фондом** — классификация номеров по типу и вместимости, гибкое хранение удобств номера через JSONB
- **Управление бронированиями** — создание брони, контроль статусов (pending / confirmed / cancelled / checked_in / checked_out)
- **Управление гостями** — централизованная база с историей проживания
- **Учёт платежей** — фиксация оплат с поддержкой разных способов оплаты
- **Дополнительные услуги** — завтраки, трансфер, экскурсии, подключаемые к бронированию
- **Отзывы гостей** — сбор оценок и комментариев по завершённым проживаниям

## ER-диаграмма

```mermaid
erDiagram
    HOTELS ||--o{ ROOMS : contains
    ROOM_TYPES ||--o{ ROOMS : defines
    HOTELS ||--o{ EMPLOYEES : employs
    GUESTS ||--o{ BOOKINGS : creates
    ROOMS ||--o{ BOOKINGS : booked_in
    EMPLOYEES ||--o{ BOOKINGS : processes
    BOOKINGS ||--o{ PAYMENTS : has
    BOOKINGS ||--o{ BOOKING_SERVICES : includes
    SERVICES ||--o{ BOOKING_SERVICES : offered_in
    GUESTS ||--o{ REVIEWS : leaves
    HOTELS ||--o{ REVIEWS : receives
    BOOKINGS ||--o{ REVIEWS : evaluated_in

    HOTELS {
        serial hotel_id PK
        varchar name
        varchar address
        int stars
    }
    ROOM_TYPES {
        serial type_id PK
        varchar name
    }
    ROOMS {
        serial room_id PK
        int hotel_id FK
        int type_id FK
        varchar room_number
        numeric price_per_night
        jsonb amenities
    }
    GUESTS {
        serial guest_id PK
        varchar last_name
        varchar first_name
        varchar passport
    }
    EMPLOYEES {
        serial employee_id PK
        int hotel_id FK
        varchar position
    }
    BOOKINGS {
        serial booking_id PK
        int guest_id FK
        int room_id FK
        int employee_id FK
        date check_in
        date check_out
        booking_status status
    }
    PAYMENTS {
        serial payment_id PK
        int booking_id FK
        numeric amount
        payment_status status
    }
    SERVICES {
        serial service_id PK
        varchar name
        numeric price
    }
    BOOKING_SERVICES {
        int booking_id FK
        int service_id FK
        int quantity
    }
    REVIEWS {
        serial review_id PK
        int guest_id FK
        int hotel_id FK
        int booking_id FK
        int rating
        text comment
    }
```

## Технические решения

### JSONB

Поле `amenities` в таблице `rooms` хранит характеристики номера (Wi-Fi, телевизор, балкон) и массив тегов в формате JSONB — гибкая схема без необходимости добавлять новый столбец под каждое новое удобство. Реализован поиск как по значению поля, так и по вхождению тега в массив.

### Представления (VIEW)

- `v_room_availability` — доступность номеров с учётом активных бронирований на текущую дату
- `v_booking_details` — полная детализация бронирования: гость, номер, гостиница, платёж в одном запросе
- `v_revenue_by_month` — выручка по месяцам и гостиницам для финансовой отчётности

### Функции (PL/pgSQL)

- `get_room_revenue()` — суммарная выручка конкретного номера
- `get_guest_nights()` — суммарное количество ночей по завершённым пребываниям гостя
- `get_occupancy_rate()` — процент занятости номеров гостиницы на текущую дату
- `search_rooms_by_tag()` — поиск номеров по тегу в JSONB-массиве удобств

### Триггеры

- **запрет пересечения дат** — блокирует создание брони, если номер уже занят на пересекающийся период
- **автооплата при выезде** — при смене статуса бронирования на `checked_out` все ожидающие платежи автоматически переводятся в `paid`
- **отзыв только после выезда** — запрещает оставить отзыв, если у гостя нет завершённого пребывания по этому бронированию

### Оконные функции

- `RANK()` — рейтинг номеров по выручке внутри каждого типа
- `SUM() OVER (... ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)` — накопительная выручка по дням
- `ROW_NUMBER()` — хронология пребываний каждого гостя

## Структура репозитория

```
astoria-hotel-db/
├── docs/
│   └── Отчёт_по_проектной_работе.pdf   — полный отчёт с анализом предметной области
└── sql/
    ├── 01_ddl.sql               — создание таблиц, типы ENUM
    ├── 02_data.sql              — тестовые данные
    ├── 03_views.sql             — представления и примеры работы с JSONB
    ├── 04_functions.sql         — функции PL/pgSQL
    ├── 05_triggers.sql          — триггеры
    └── 06_window_functions.sql  — оконные функции
```

## Запуск проекта

```bash
createdb astoria_db

psql -d astoria_db -f sql/01_ddl.sql
psql -d astoria_db -f sql/05_triggers.sql
psql -d astoria_db -f sql/02_data.sql
psql -d astoria_db -f sql/03_views.sql
psql -d astoria_db -f sql/04_functions.sql
psql -d astoria_db -f sql/06_window_functions.sql
```

> Триггеры создаются до загрузки данных, так как часть бизнес-логики (запрет пересечения дат) срабатывает уже на этапе вставки тестовых бронирований.

Все скрипты протестированы на PostgreSQL 16.

## Стек

PostgreSQL · PL/pgSQL · DBeaver

## Автор

Семён Казанцев, ИТМО, ФТМИ, факультет «Бизнес-информатика»
