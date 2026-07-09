
--               Football Ticket Booking System
-- ============================================================

DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS matches;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    user_id      SERIAL PRIMARY KEY,
    full_name    VARCHAR(100) NOT NULL,
    email        VARCHAR(150) NOT NULL UNIQUE,
    role         VARCHAR(20)  NOT NULL CHECK (role IN ('Ticket Manager', 'Football Fan')),
    phone_number VARCHAR(20)
);

CREATE TABLE matches (
    match_id            SERIAL PRIMARY KEY,
    fixture              VARCHAR(150) NOT NULL,
    tournament_category  VARCHAR(100) NOT NULL,
    base_ticket_price    NUMERIC(10,2) NOT NULL,
    match_status          VARCHAR(20) NOT NULL
                           CHECK (match_status IN ('Available', 'Selling Fast', 'Sold Out', 'Postponed'))
);

CREATE TABLE bookings (
    booking_id      SERIAL PRIMARY KEY,
    user_id         INT NOT NULL REFERENCES users(user_id),
    match_id        INT NOT NULL REFERENCES matches(match_id),
    seat_number     VARCHAR(20),
    payment_status  VARCHAR(20)
                    CHECK (payment_status IN ('Pending', 'Confirmed', 'Cancelled', 'Refunded')),
    total_cost      NUMERIC(10,2)
);


-- SAMPLE DATA


INSERT INTO users (user_id, full_name, email, role, phone_number) VALUES
(1, 'Tanvir Rahman', 'tanvir@mail.com', 'Football Fan',   '+8801711111111'),
(2, 'Asif Haque',    'asif@mail.com',   'Football Fan',   '+8801722222222'),
(3, 'Sajjad Rahman', 'sajjad@mail.com', 'Ticket Manager', '+8801733333333'),
(4, 'Jannat Ara',    'jannat@mail.com', 'Football Fan',   NULL);

INSERT INTO matches (match_id, fixture, tournament_category, base_ticket_price, match_status) VALUES
(101, 'Real Madrid vs Barcelona', 'Champions League', 150, 'Available'),
(102, 'Man City vs Liverpool',    'Premier League',   120, 'Selling Fast'),
(103, 'Bayern Munich vs PSG',     'Champions League', 130, 'Available'),
(104, 'AC Milan vs Inter Milan',  'Serie A',            90, 'Sold Out'),
(105, 'Juventus vs Roma',         'Serie A',            80, 'Available');

INSERT INTO bookings (booking_id, user_id, match_id, seat_number, payment_status, total_cost) VALUES
(501, 1, 101, 'A-12', 'Confirmed', 150),
(502, 1, 102, 'B-04', 'Confirmed', 120),
(503, 2, 101, 'A-13', 'Confirmed', 150),
(504, 2, 101, NULL,   NULL,        150),
(505, 3, 102, 'C-20', 'Pending',   120);

-- Reset sequences so future inserts continue after the seeded IDs
SELECT setval(pg_get_serial_sequence('users', 'user_id'), (SELECT MAX(user_id) FROM users));
SELECT setval(pg_get_serial_sequence('matches', 'match_id'), (SELECT MAX(match_id) FROM matches));
SELECT setval(pg_get_serial_sequence('bookings', 'booking_id'), (SELECT MAX(booking_id) FROM bookings));


-- QUERY 1
-- Retrieve all upcoming Champions League matches with status 'Available'

SELECT
    match_id,
    fixture,
    base_ticket_price
FROM matches
WHERE tournament_category = 'Champions League'
  AND match_status = 'Available'
ORDER BY match_id;


-- QUERY 2
-- Users whose full name starts with 'Tanvir' OR contains 'Haque' (case-insensitive)
-- Concepts: LIKE, ILIKE

SELECT
    user_id,
    full_name,
    email
FROM users
WHERE full_name ILIKE 'Tanvir%'
   OR full_name ILIKE '%Haque%'
ORDER BY user_id;

-- ============================================================
-- QUERY 3
-- Bookings with a NULL payment_status, replaced with 'Action Required'
-- Concepts: IS NULL, COALESCE
-- ============================================================
SELECT
    booking_id,
    user_id,
    match_id,
    COALESCE(payment_status, 'Action Required') AS systematic_status
FROM bookings
WHERE payment_status IS NULL;


-- QUERY 4
-- Booking details joined with user's full name and match fixture
-- Concepts: INNER JOIN

SELECT
    b.booking_id,
    u.full_name,
    m.fixture,
    b.total_cost
FROM bookings b
INNER JOIN users u   ON b.user_id = u.user_id
INNER JOIN matches m ON b.match_id = m.match_id
ORDER BY b.booking_id;


-- QUERY 5
-- All users and their booking IDs, including fans with no bookings
-- Concepts: LEFT JOIN

SELECT
    u.user_id,
    u.full_name,
    b.booking_id
FROM users u
LEFT JOIN bookings b ON u.user_id = b.user_id
ORDER BY u.user_id, b.booking_id;


-- QUERY 6
-- Bookings where total_cost is strictly greater than the average total_cost
-- Concepts: Subquery, Aggregation (AVG)

SELECT
    booking_id,
    match_id,
    total_cost
FROM bookings
WHERE total_cost > (SELECT AVG(total_cost) FROM bookings)
ORDER BY booking_id;


-- QUERY 7
-- Top 2 most expensive matches by base_ticket_price, skipping the highest
-- Concepts: ORDER BY, LIMIT, OFFSET (pagination)

SELECT
    match_id,
    fixture,
    base_ticket_price
FROM matches
ORDER BY base_ticket_price DESC
LIMIT 2 OFFSET 1;







