CREATE TABLE clinics (
    cid VARCHAR(20) PRIMARY KEY,
    clinic_name VARCHAR(100),
    city VARCHAR(50),
    state VARCHAR(50),
    country VARCHAR(50)
);

CREATE TABLE customer (
    uid VARCHAR(20) PRIMARY KEY,
    name VARCHAR(100),
    mobile VARCHAR(15)
);

CREATE TABLE clinic_sales (
    oid VARCHAR(20) PRIMARY KEY,
    uid VARCHAR(20),
    cid VARCHAR(20),
    amount DECIMAL(10,2),
    datetime TIMESTAMP,
    sales_channel VARCHAR(20),
    FOREIGN KEY(uid) REFERENCES customer(uid),
    FOREIGN KEY(cid) REFERENCES clinics(cid)
);

CREATE TABLE expenses (
    eid VARCHAR(20) PRIMARY KEY,
    cid VARCHAR(20),
    description TEXT,
    amount DECIMAL(10,2),
    datetime TIMESTAMP,
    FOREIGN KEY(cid) REFERENCES clinics(cid)
);


-- Clinics
INSERT INTO clinics VALUES ('cnc-01', 'City Health', 'Mumbai', 'MH', 'India');
INSERT INTO clinics VALUES ('cnc-02', 'Metro Clinic', 'Mumbai', 'MH', 'India');
INSERT INTO clinics VALUES ('cnc-03', 'Delta Care', 'Pune', 'MH', 'India');

-- Customers
INSERT INTO customer VALUES ('u-01', 'Jon Doe', '9810010010');
INSERT INTO customer VALUES ('u-02', 'Jane Smith', '9820020020');

-- Sales (September 2021)
INSERT INTO clinic_sales VALUES ('ord-01', 'u-01', 'cnc-01', 5000, '2021-09-10 10:00:00', 'Direct');
INSERT INTO clinic_sales VALUES ('ord-02', 'u-02', 'cnc-01', 3000, '2021-09-15 11:00:00', 'Online');
INSERT INTO clinic_sales VALUES ('ord-03', 'u-01', 'cnc-02', 2000, '2021-09-20 12:00:00', 'Direct');

-- Expenses
INSERT INTO expenses VALUES ('exp-01', 'cnc-01', 'Supplies', 1000, '2021-09-12 09:00:00');
INSERT INTO expenses VALUES ('exp-02', 'cnc-02', 'Rent', 2500, '2021-09-01 09:00:00');



--1

SELECT 
    sales_channel, 
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE STRFTIME('%Y', datetime) = '2021'
GROUP BY sales_channel;

--2
SELECT 
    c.uid, 
    c.name, 
    SUM(s.amount) AS total_spent
FROM customer c
JOIN clinic_sales s ON c.uid = s.uid
WHERE STRFTIME('%Y', s.datetime) = '2021'
GROUP BY c.uid, c.name
ORDER BY total_spent DESC
LIMIT 10;

--3
WITH MonthlyRevenue AS (
    SELECT STRFTIME('%m', datetime) as month, SUM(amount) as rev 
    FROM clinic_sales WHERE STRFTIME('%Y', datetime) = '2021' GROUP BY 1
),
MonthlyExpense AS (
    SELECT STRFTIME('%m', datetime) as month, SUM(amount) as exp 
    FROM expenses WHERE STRFTIME('%Y', datetime) = '2021' GROUP BY 1
)
SELECT 
    r.month,
    COALESCE(r.rev, 0) AS revenue,
    COALESCE(e.exp, 0) AS expense,
    (COALESCE(r.rev, 0) - COALESCE(e.exp, 0)) AS profit,
    CASE WHEN (COALESCE(r.rev, 0) - COALESCE(e.exp, 0)) > 0 
         THEN 'Profitable' ELSE 'Not-Profitable' END AS status
FROM MonthlyRevenue r
LEFT JOIN MonthlyExpense e ON r.month = e.month;

--4
WITH ClinicProfits AS (
    SELECT 
        cl.city, cl.cid, cl.clinic_name,
        (SUM(COALESCE(s.amount, 0)) - (SELECT SUM(amount) FROM expenses e WHERE e.cid = cl.cid AND STRFTIME('%m', datetime) = '09')) as net_profit
    FROM clinics cl
    LEFT JOIN clinic_sales s ON cl.cid = s.cid
    WHERE STRFTIME('%m', s.datetime) = '09'
    GROUP BY cl.city, cl.cid
)
SELECT city, clinic_name, net_profit
FROM (
    SELECT *, RANK() OVER(PARTITION BY city ORDER BY net_profit DESC) as rnk
    FROM ClinicProfits
) t WHERE rnk = 1;

--5
WITH StateProfits AS (
    SELECT 
        cl.state, cl.clinic_name,
        SUM(COALESCE(s.amount, 0)) as profit -- Simplified logic for example
    FROM clinics cl
    LEFT JOIN clinic_sales s ON cl.cid = s.cid
    WHERE STRFTIME('%m', s.datetime) = '09'
    GROUP BY cl.state, cl.cid
)
SELECT state, clinic_name, profit
FROM (
    SELECT *, DENSE_RANK() OVER(PARTITION BY state ORDER BY profit ASC) as rnk
    FROM StateProfits
) t WHERE rnk = 2;