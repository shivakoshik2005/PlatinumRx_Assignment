CREATE TABLE users (
    user_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    phone_number VARCHAR(15),
    mail_id VARCHAR(100),
    billing_address TEXT
);

CREATE TABLE items (
    item_id VARCHAR(50) PRIMARY KEY,
    item_name VARCHAR(100),
    item_rate DECIMAL(10, 2)
);

CREATE TABLE bookings (
    booking_id VARCHAR(50) PRIMARY KEY,
    booking_date TIMESTAMP,
    room_no VARCHAR(20),
    user_id VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE booking_commercials (
    id VARCHAR(50) PRIMARY KEY,
    booking_id VARCHAR(50),
    bill_id VARCHAR(50),
    bill_date TIMESTAMP,
    item_id VARCHAR(50),
    item_quantity DECIMAL(10, 2),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);

-- Populating Users
INSERT INTO users VALUES 
('u-001', 'John Doe', '9711111111', 'john@example.com', '123 Maple St'),
('u-002', 'Jane Smith', '9722222222', 'jane@example.com', '456 Oak Ave'),
('u-003', 'Bob Wilson', '9733333333', 'bob@example.com', '789 Pine Rd');

-- Populate Items
INSERT INTO items VALUES 
('itm-01', 'Tawa Paratha', 20.00),
('itm-02', 'Mix Veg', 150.00),
('itm-03', 'Paneer Butter Masala', 250.00),
('itm-04', 'Mineral Water', 30.00);

-- Populate Bookings
INSERT INTO bookings VALUES 
('bk-101', '2021-09-15 10:00:00', 'RM-101', 'u-001'),
('bk-102', '2021-10-10 14:00:00', 'RM-202', 'u-001'),
('bk-103', '2021-11-05 09:00:00', 'RM-303', 'u-002'),
('bk-104', '2021-11-20 18:00:00', 'RM-101', 'u-003');

-- Populate Commercials (Transactions)
INSERT INTO booking_commercials VALUES 
('tx-01', 'bk-102', 'bl-oct-01', '2021-10-12 12:00:00', 'itm-03', 5),
('tx-02', 'bk-102', 'bl-oct-01', '2021-10-12 12:00:00', 'itm-04', 2),
('tx-03', 'bk-103', 'bl-nov-01', '2021-11-06 13:00:00', 'itm-01', 10),
('tx-04', 'bk-103', 'bl-nov-01', '2021-11-06 13:00:00', 'itm-02', 2),
('tx-05', 'bk-104', 'bl-nov-02', '2021-11-21 19:30:00', 'itm-03', 1);

--1
SELECT user_id, room_no
FROM (
    SELECT 
        user_id, 
        room_no,
        ROW_NUMBER() OVER(PARTITION BY user_id ORDER BY booking_date DESC) as rn
    FROM bookings
) t
WHERE rn = 1;

--2
SELECT 
    bc.booking_id, 
    SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date >= '2021-11-01' AND bc.bill_date < '2021-12-01'
GROUP BY bc.booking_id;

--3
SELECT 
    bc.bill_id, 
    SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE bc.bill_date >= '2021-10-01' AND bc.bill_date < '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;

--4
WITH MonthlyStats AS (
    SELECT 
        -- Using strftime for SQLite; if using MySQL use: MONTH(bill_date)
        strftime('%m', bill_date) AS month_val,
        item_id,
        SUM(item_quantity) AS total_qty
    FROM booking_commercials
    WHERE strftime('%Y', bill_date) = '2021'
    GROUP BY month_val, item_id
),
RankedItems AS (
    SELECT 
        month_val,
        item_id,
        total_qty,
        RANK() OVER(PARTITION BY month_val ORDER BY total_qty DESC) as rank_desc,
        RANK() OVER(PARTITION BY month_val ORDER BY total_qty ASC) as rank_asc
    FROM MonthlyStats
)
SELECT 
    month_val, 
    item_id, 
    total_qty,
    CASE 
        WHEN rank_desc = 1 THEN 'Most Ordered' 
        WHEN rank_asc = 1 THEN 'Least Ordered' 
    END as status
FROM RankedItems
WHERE rank_desc = 1 OR rank_asc = 1;

--5
WITH MonthlyUserSpend AS (
    SELECT 
        strftime('%m', bc.bill_date) AS month_val,
        b.user_id,
        SUM(bc.item_quantity * i.item_rate) AS total_bill
    FROM booking_commercials bc
    JOIN bookings b ON bc.booking_id = b.booking_id
    JOIN items i ON bc.item_id = i.item_id
    WHERE strftime('%Y', bc.bill_date) = '2021'
    GROUP BY month_val, b.user_id
),
RankedSpend AS (
    SELECT 
        month_val,
        user_id,
        total_bill,
        DENSE_RANK() OVER(PARTITION BY month_val ORDER BY total_bill DESC) as rnk
    FROM MonthlyUserSpend
)
SELECT month_val, user_id, total_bill
FROM RankedSpend
WHERE rnk = 2;