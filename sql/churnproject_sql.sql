--------Part 1: Create Environment---------

-- 1.1: Ensure operating on the correct database
USE churn_project;

-- 1.2: Create table structure
-- For SQL, create table structure then load dataset
CREATE TABLE CustomerData (
	CustomerID NVARCHAR(50) PRIMARY KEY, 
	Age INT, 
	Gender NVARCHAR(10),
	Tenure INT,
	MonthlyCharges FLOAT,
	TotalCharges FLOAT,
	Contract NVARCHAR(20),
	PaymentMethod NVARCHAR(50),
	Churn NVARCHAR(5)
);

--------Part 2: Data Cleaning--------
-- 2.1: Handling NULLs--
-- 2.1.1: Identify how many NULLs for TotalCharges
SELECT CustomerID, Tenure, MonthlyCharges, TotalCharges 
FROM CustomerData 
WHERE TotalCharges IS NULL;

-- 2.1.2: Takes the number from MonthlyCharges to TotalCharges
UPDATE CustomerData
SET TotalCharges = MonthlyCharges
WHERE TotalCharges IS NULL;

-- 2.1.3: To check & ensure there is 0
SELECT COUNT(*) AS Remaining_Nulls 
FROM CustomerData 
WHERE TotalCharges IS NULL;

-- 2.2: Ensure categories are consistent 
SELECT DISTINCT Gender FROM CustomerData;
SELECT DISTINCT Contract FROM CustomerData;

--------Part 3: EDA (Exploratory Data Analysis)---------
-- 3.1: Categorical Breakdown
SELECT 
    Contract, 
    Churn, 
    COUNT(*) AS CustomerCount -- Count is function, CustomerCount is column name
FROM CustomerData
GROUP BY Contract, Churn -- Find unique combination
ORDER BY Contract, Churn; -- Sort alphabetically by default

-- 3.2: Total Monthly Revenue for each churn group
SELECT 
    Contract, 
    Churn, 
    SUM(MonthlyCharges) AS Total_Monthly_Revenue -- get the total of MonthlyCharges for each group then new column name is Total_Monthly_Revenue
FROM CustomerData
GROUP BY Contract, Churn
ORDER BY Total_Monthly_Revenue DESC; -- 'DESC' means Biggest to Smallest

-- 3.3: Demographic Analysis (Age & Tenure)
SELECT 
    Churn, 
    COUNT(*) AS TotalCustomers,
    AVG(Age) AS Average_Age,
    AVG(Tenure) AS Average_Tenure_Months
FROM CustomerData
GROUP BY Churn;

-- 3.4: Label Tenure with New, Standard, Loyal
SELECT 
    CASE -- First case is for Labelling (similar to IF Statement)
        WHEN Tenure <= 12 THEN 'New (0-1 Year)'
        WHEN Tenure <= 24 THEN 'Standard (1-2 Years)'
        ELSE 'Loyal (2+ Years)'
    END AS Tenure_Bucket,
    Churn,
    COUNT(*) AS Customer_Count
FROM CustomerData
GROUP BY 
    CASE -- Second case is for grouping
        WHEN Tenure <= 12 THEN 'New (0-1 Year)'
        WHEN Tenure <= 24 THEN 'Standard (1-2 Years)'
        ELSE 'Loyal (2+ Years)'
    END, 
    Churn
ORDER BY Tenure_Bucket;

-- 3.5: Checking Payment Method Churn
SELECT 
    PaymentMethod, 
    Churn, 
    COUNT(*) AS CustomerCount
FROM CustomerData
GROUP BY PaymentMethod, Churn
ORDER BY PaymentMethod;

--------Part 4: Create View---------
CREATE VIEW v_CleanCustomerData AS
SELECT 
    CustomerID,
    Age,
    Gender,
    Tenure,
    -- If TotalCharges is NULL, use MonthlyCharges (Imputation)
    ISNULL(TotalCharges, MonthlyCharges) AS TotalCharges, 
    MonthlyCharges,
    Contract,
    PaymentMethod,
    Churn,
    -- Labelling Tenre
    CASE 
        WHEN Tenure <= 12 THEN 'New'
        WHEN Tenure <= 24 THEN 'Standard'
        ELSE 'Loyal'
    END AS Loyalty_Type
FROM CustomerData;

SELECT TOP 10 * FROM v_CleanCustomerData;