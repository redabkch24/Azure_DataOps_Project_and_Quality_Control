USE bank_DM
GO 

-- Dimesions
CREATE TABLE DimClients (
    customer_id BIGINT PRIMARY KEY,
    first_name NVARCHAR(60),
    last_name NVARCHAR(60),
    email NVARCHAR(60),
    phone NVARCHAR(60),
    city NVARCHAR(60),
    country NVARCHAR(60),
    date_of_birth DATE,
    customer_since DATE
);

CREATE TABLE DimComptes (
    account_id BIGINT PRIMARY KEY,
    customer_id BIGINT,
    account_type NVARCHAR(50),
    balance FLOAT,
    currency NVARCHAR(10),
    date_created DATE,
    CONSTRAINT fk_accounts_customer FOREIGN KEY (customer_id) REFERENCES DimClients(customer_id)
);

CREATE TABLE DimTime (
    date_key DATE PRIMARY KEY,
    year INT,
    quarter INT,
    month INT,
    month_name NVARCHAR(20),
    day INT,
    day_of_week INT,
    day_name NVARCHAR(20),
    is_weekend BIT
);

-- Fact Table
CREATE TABLE FactTransactions (
    transaction_id BIGINT PRIMARY KEY,
    account_id BIGINT,
    customer_id BIGINT,
    date_key DATE,
    transaction_type NVARCHAR(50),
    amount FLOAT,
    currency NVARCHAR(10),
    merchant_name NVARCHAR(50),
    status NVARCHAR(50),
    channel NVARCHAR(50),
    country NVARCHAR(50),
    CONSTRAINT fk_fact_account FOREIGN KEY (account_id) REFERENCES DimComptes(account_id),
    CONSTRAINT fk_fact_customer FOREIGN KEY (customer_id) REFERENCES DimClients(customer_id),
    CONSTRAINT fk_fact_date FOREIGN KEY (date_key) REFERENCES DimTime(date_key)
);

-- Remplissage de DimTime
DECLARE @start_date DATE = '2025-09-30';
DECLARE @end_date DATE = '2025-11-03';

WITH DateRange AS (
    SELECT @start_date AS date_key
    UNION ALL
    SELECT DATEADD(DAY, 1, date_key)
    FROM DateRange
    WHERE date_key < @end_date
)
INSERT INTO DimTime (date_key, year, quarter, month, month_name, day, day_of_week, day_name, is_weekend)
SELECT
    date_key,
    YEAR(date_key),
    DATEPART(QUARTER, date_key),
    MONTH(date_key),
    DATENAME(MONTH, date_key),
    DAY(date_key),
    DATEPART(WEEKDAY, date_key),
    DATENAME(WEEKDAY, date_key),
    CASE WHEN DATEPART(WEEKDAY, date_key) IN (1, 7) THEN 1 ELSE 0 END
FROM DateRange
OPTION (MAXRECURSION 0);