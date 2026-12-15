-- =====================================================
-- CUSTOMER CHURN ANALYSIS
-- Dataset: IBM Telco Customer Churn
-- Database: SQLite
-- =====================================================


-- =====================================================
-- 0. DATABASE AND TABLE VERIFICATION
-- =====================================================

-- Display all tables in the database
SELECT name
FROM sqlite_master
WHERE type = 'table';

-- Display first 10 customer records
SELECT *
FROM customers
LIMIT 10;

-- Count total records
SELECT COUNT(*)
FROM customers;


-- =====================================================
-- 1. SELECT, WHERE AND ORDER BY
-- =====================================================

-- 1.1 Display selected customer details
SELECT customerID, gender, Contract, Churn
FROM customers
WHERE Churn = 'Yes'
ORDER BY Contract;

-- 1.2 Find customers with tenure less than 12 months
SELECT customerID, tenure, Contract, Churn
FROM customers
WHERE tenure < 12;

-- 1.3 Find customers paying more than 80 per month
SELECT customerID, MonthlyCharges, Contract, Churn
FROM customers
WHERE MonthlyCharges > 80;

-- 1.4 Find top 10 customers with highest TotalCharges
SELECT customerID, tenure, TotalCharges
FROM customers
ORDER BY TotalCharges DESC
LIMIT 10;


-- =====================================================
-- 2. AGGREGATE FUNCTIONS
-- COUNT, SUM, AVG, MIN, MAX
-- =====================================================

-- 2.1 Total number of customers
SELECT COUNT(*) AS total_customers
FROM customers;

-- 2.2 Total number of churned customers
SELECT COUNT(*) AS churned_customers
FROM customers
WHERE Churn = 'Yes';

-- 2.3 Sum of MonthlyCharges
SELECT SUM(MonthlyCharges) AS total_monthly_charges
FROM customers;

-- 2.4 Average MonthlyCharges
SELECT AVG(MonthlyCharges) AS avg_monthly_charges
FROM customers;

-- 2.5 Minimum and maximum tenure
SELECT
    MIN(tenure) AS minimum_tenure,
    MAX(tenure) AS maximum_tenure
FROM customers;

-- 2.6 Average TotalCharges
SELECT AVG(TotalCharges) AS average_total_charges
FROM customers;


-- =====================================================
-- 3. GROUP BY AND HAVING
-- =====================================================

-- 3.1 Count customers by gender
SELECT gender, COUNT(*) AS total_customers
FROM customers
GROUP BY gender;

-- 3.2 Count customers by contract type
SELECT Contract, COUNT(*) AS total_customers
FROM customers
GROUP BY Contract;

-- 3.3 Average MonthlyCharges by InternetService
SELECT
    InternetService,
    AVG(MonthlyCharges) AS avg_charges
FROM customers
GROUP BY InternetService;

-- 3.4 Count churned and retained customers by contract
SELECT
    Contract,
    Churn,
    COUNT(*) AS customer_count
FROM customers
GROUP BY Contract, Churn;

-- 3.5 Contract types having more than 1000 customers
SELECT
    Contract,
    COUNT(*) AS total_customers
FROM customers
GROUP BY Contract
HAVING COUNT(*) > 1000;

-- 3.6 Payment methods with average MonthlyCharges above 60
SELECT
    PaymentMethod,
    AVG(MonthlyCharges) AS avg_charges
FROM customers
GROUP BY PaymentMethod
HAVING AVG(MonthlyCharges) > 60;


-- =====================================================
-- 4. CHURN PERCENTAGE ANALYSIS
-- =====================================================

-- 4.1 Overall churn percentage
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
        AS churned_customers,
    ROUND(
        100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS churn_percent
FROM customers;

-- 4.2 Churn percentage by contract type
SELECT
    Contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
        AS churned_customers,
    ROUND(
        100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS churn_percent
FROM customers
GROUP BY Contract;

-- 4.3 Churn percentage by InternetService
SELECT
    InternetService,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
        AS churned_customers,
    ROUND(
        100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
        / COUNT(*), 2
    ) AS churn_percent
FROM customers
GROUP BY InternetService;


-- =====================================================
-- 5. PAYMENT METHOD ANALYSIS
-- =====================================================

-- 5.1 Average MonthlyCharges by payment method
SELECT
    PaymentMethod,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charges
FROM customers
GROUP BY PaymentMethod
ORDER BY avg_monthly_charges DESC;

-- 5.2 Average TotalCharges by payment method
SELECT
    PaymentMethod,
    ROUND(AVG(TotalCharges), 2) AS average_total_charges
FROM customers
GROUP BY PaymentMethod
ORDER BY average_total_charges DESC;

-- 5.3 Churned customers by payment method
SELECT
    PaymentMethod,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
        AS churned_customers
FROM customers
GROUP BY PaymentMethod;


-- =====================================================
-- 6. CASE WHEN
-- =====================================================

-- 6.1 Categorise customers based on tenure
SELECT
    customerID,
    tenure,
    CASE
        WHEN tenure <= 12 THEN 'New Customer'
        WHEN tenure <= 48 THEN 'Medium-Term Customer'
        ELSE 'Long-Term Customer'
    END AS customer_category
FROM customers;

-- 6.2 Categorise customers based on MonthlyCharges
SELECT
    customerID,
    MonthlyCharges,
    CASE
        WHEN MonthlyCharges < 35 THEN 'Low Charges'
        WHEN MonthlyCharges < 70 THEN 'Medium Charges'
        ELSE 'High Charges'
    END AS charge_category
FROM customers;

-- 6.3 Count customers in each tenure category
SELECT
    CASE
        WHEN tenure <= 12 THEN 'New Customers'
        WHEN tenure <= 48 THEN 'Medium-Term Customers'
        ELSE 'Long-Term Customers'
    END AS customer_category,
    COUNT(*) AS total_customers
FROM customers
GROUP BY customer_category;

-- 6.4 Categorise customers as lost or retained
SELECT
    customerID,
    CASE
        WHEN Churn = 'Yes' THEN 'Lost Customer'
        ELSE 'Retained Customer'
    END AS customer_status
FROM customers;


-- =====================================================
-- 7. SUBQUERIES
-- =====================================================

-- 7.1 Customers paying above overall average MonthlyCharges
SELECT customerID, MonthlyCharges
FROM customers
WHERE MonthlyCharges > (
    SELECT AVG(MonthlyCharges)
    FROM customers
);

-- 7.2 Customers whose tenure is above average tenure
SELECT customerID, tenure
FROM customers
WHERE tenure > (
    SELECT AVG(tenure)
    FROM customers
);

-- 7.3 Customers belonging to the most common contract type
SELECT customerID, Contract
FROM customers
WHERE Contract = (
    SELECT Contract
    FROM customers
    GROUP BY Contract
    ORDER BY COUNT(*) DESC
    LIMIT 1
);

-- 7.4 Customers paying above their payment method's average
SELECT
    c.customerID,
    c.PaymentMethod,
    c.MonthlyCharges
FROM customers c
WHERE c.MonthlyCharges > (
    SELECT AVG(c1.MonthlyCharges)
    FROM customers c1
    WHERE c1.PaymentMethod = c.PaymentMethod
);


-- =====================================================
-- 8. JOIN OPERATIONS
-- =====================================================

-- 8.1 Create customer_support table
CREATE TABLE customer_support (
    CustomerID TEXT,
    SupportTickets INTEGER,
    IssueCategory TEXT
);

-- 8.2 Insert sample support records
INSERT INTO customer_support
(CustomerID, SupportTickets, IssueCategory)
VALUES
('7590-VHVEG', 3, 'Internet Issue'),
('5575-GNVDE', 1, 'Billing Issue'),
('3668-QPYBK', 4, 'Network Issue'),
('7795-CFOCW', 2, 'Technical Issue'),
('9237-HQITU', 5, 'Internet Issue');

-- 8.3 Display customer_support table
SELECT *
FROM customer_support;

-- 8.4 INNER JOIN
SELECT
    c.customerID,
    c.Contract,
    c.Churn,
    s.SupportTickets,
    s.IssueCategory
FROM customers c
INNER JOIN customer_support s
ON c.customerID = s.customerID;

-- 8.5 LEFT JOIN
SELECT
    c.customerID,
    c.Churn,
    s.SupportTickets,
    s.IssueCategory
FROM customers c
LEFT JOIN customer_support s
ON c.customerID = s.customerID;

-- 8.6 Find customers without support records
SELECT
    c.customerID,
    c.Churn
FROM customers c
LEFT JOIN customer_support s
ON c.customerID = s.customerID
WHERE s.customerID IS NULL;


-- =====================================================
-- END OF SQL PRACTICE
-- =====================================================