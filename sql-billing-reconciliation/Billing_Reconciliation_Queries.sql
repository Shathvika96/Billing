
-- ==========================================
-- UTILITY BILLING & PAYMENT RECONCILIATION
-- SQL QUERY COLLECTION
-- ==========================================


-- 1. Inspect Billing_Data table structure
PRAGMA table_info(Billing_Data);


-- 2. Inspect Payment_Records table structure
PRAGMA table_info(Payment_Records);


-- 3. Retrieve all billing records
SELECT *
FROM Billing_Data;


-- 4. Count total billing records
SELECT COUNT(*) AS Total_Billing_Records
FROM Billing_Data;


-- 5. Retrieve all payment records
SELECT *
FROM Payment_Records;


-- 6. LEFT JOIN: Retrieve all billing records
-- including accounts without matching payments
SELECT
    b.Account_Number,
    b.Invoice_Number,
    b.Billed_Amount,
    COALESCE(p.Payment_Amount, 0) AS Payment_Received
FROM Billing_Data b
LEFT JOIN Payment_Records p
    ON b.Account_Number = p.Account_Number;


-- 7. INNER JOIN: Retrieve only matching billing
-- and payment records
SELECT
    b.Account_Number,
    b.Invoice_Number,
    b.Billed_Amount,
    p.Payment_Amount
FROM Billing_Data b
INNER JOIN Payment_Records p
    ON b.Account_Number = p.Account_Number;


-- 8. Calculate outstanding balances
SELECT
    Account_Number,
    Invoice_Number,
    Billed_Amount,
    Payment_Received,
    Billed_Amount - Payment_Received AS Calculated_Outstanding
FROM Billing_Data;


-- 9. Classify payment records using CASE WHEN
SELECT
    Account_Number,
    Billed_Amount,
    Payment_Received,
    CASE
        WHEN Payment_Received > Billed_Amount
            THEN 'Overpaid'
        WHEN Payment_Received = Billed_Amount
            THEN 'Fully Paid'
        WHEN Payment_Received > 0
            THEN 'Partially Paid'
        ELSE 'Unpaid'
    END AS Payment_Category
FROM Billing_Data;


-- 10. Summarize invoices by payment status
SELECT
    Payment_Status,
    COUNT(*) AS Invoice_Count,
    SUM(Billed_Amount) AS Total_Billed,
    SUM(Outstanding_Balance) AS Total_Outstanding
FROM Billing_Data
GROUP BY Payment_Status;


-- 11. Identify accounts requiring review
SELECT
    Account_Number,
    Invoice_Number,
    Payment_Status,
    Outstanding_Balance,
    Recommended_Action
FROM Billing_Data
WHERE Exception_Review = 'Review Required';


-- 12. Identify unpaid invoices
SELECT
    Account_Number,
    Invoice_Number,
    Billed_Amount,
    Outstanding_Balance
FROM Billing_Data
WHERE Payment_Status = 'Unpaid';


-- 13. Identify duplicate billing records
SELECT
    Account_Number,
    Invoice_Number,
    COUNT(*) AS Record_Count
FROM Billing_Data
GROUP BY Account_Number, Invoice_Number
HAVING COUNT(*) > 1;


-- 14. Identify duplicate payment records
SELECT
    Account_Number,
    COUNT(*) AS Payment_Count
FROM Payment_Records
GROUP BY Account_Number
HAVING COUNT(*) > 1;


-- 15. Calculate overall reconciliation totals
SELECT
    SUM(Billed_Amount) AS Total_Billed,
    SUM(Payment_Received) AS Total_Payments,
    SUM(Outstanding_Balance) AS Total_Outstanding
FROM Billing_Data;


-- 16. Count payment records
SELECT COUNT(*) AS Total_Payment_Records
FROM Payment_Records;
