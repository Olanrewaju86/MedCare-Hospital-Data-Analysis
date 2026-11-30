
create DATABASE
 MedCare;

USE MedCare;


-- DATA CLEANING AND INITIAL CHECKS


EXEC sp_help 'Patient';
EXEC sp_help 'Hospital';

SELECT * FROM Patient;
SELECT * FROM Hospital;


-- Check duplicate patient IDs
SELECT
    Patient_ID,
    COUNT(*) AS Patient_Count
FROM Patient
GROUP BY Patient_ID
HAVING COUNT(*) > 1
;


-- Check duplicate visit IDs
SELECT
    Visit_ID,
    COUNT(*) AS Visit_Count
FROM Hospital
GROUP BY Visit_ID
HAVING COUNT(*) > 1
;


-- Check missing values in Patient
SELECT
    SUM(CASE WHEN Patient_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Patient_ID,
    SUM(CASE WHEN First_Name IS NULL THEN 1 ELSE 0 END) AS Missing_First_Name,
    SUM(CASE WHEN Last_Name IS NULL THEN 1 ELSE 0 END) AS Missing_Last_Name,
    SUM(CASE WHEN Gender IS NULL THEN 1 ELSE 0 END) AS Missing_Gender,
    SUM(CASE WHEN Date_of_Birth IS NULL THEN 1 ELSE 0 END) AS Missing_Date_of_Birth,
    SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END) AS Missing_City,
    SUM(CASE WHEN Blood_Group IS NULL THEN 1 ELSE 0 END) AS Missing_Blood_Group,
    SUM(CASE WHEN Insurance_Type IS NULL THEN 1 ELSE 0 END) AS Missing_Insurance_Type
FROM Patient;


-- Check missing values in Hospital
SELECT
    SUM(CASE WHEN Visit_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Visit_ID,
    SUM(CASE WHEN Patient_ID IS NULL THEN 1 ELSE 0 END) AS Missing_Patient_ID,
    SUM(CASE WHEN Visit_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Visit_Date,
    SUM(CASE WHEN Department IS NULL THEN 1 ELSE 0 END) AS Missing_Department,
    SUM(CASE WHEN Diagnosis IS NULL THEN 1 ELSE 0 END) AS Missing_Diagnosis,
    SUM(CASE WHEN Visit_Type IS NULL THEN 1 ELSE 0 END) AS Missing_Visit_Type,
    SUM(CASE WHEN Treatment_Cost_NGN IS NULL THEN 1 ELSE 0 END) AS Missing_Treatment_Cost,
    SUM(CASE WHEN Visit_Status IS NULL THEN 1 ELSE 0 END) AS Missing_Visit_Status
FROM Hospital;


-- Check negative treatment costs
SELECT *
FROM Hospital
WHERE Treatment_Cost_NGN < 0;



-- SECTION A: HOSPITAL OPERATIONS

-- A1. Total registered patients
SELECT  
   COUNT(DISTINCT Patient_ID) AS 
   Total_Registered_Patients
FROM Patient
;


-- A2. Total hospital visits
SELECT 
  COUNT(Visit_ID) AS
  Total_Hospital_Visits
FROM Hospital
; 

-- A3. Number of visits by department
SELECT
    Department,
    COUNT(Visit_ID) AS Visit_Count
FROM Hospital
GROUP BY Department
ORDER BY Visit_Count DESC
;

-- A4. Total treatment cost
SELECT
    SUM(Treatment_Cost_NGN) AS 
    Total_Treatment_Cost
FROM Hospital;

-- A5. Month with the highest number of visits
SELECT TOP 1
    YEAR(Visit_Date) AS Visit_Year,
    MONTH(Visit_Date) AS Visit_Month,
    COUNT(Visit_ID) AS Visit_Count
FROM Hospital
GROUP BY YEAR(Visit_Date), MONTH(Visit_Date)
ORDER BY Visit_Count DESC;

-- A6. Cities with the most registered patients
SELECT
    City,
    COUNT(DISTINCT Patient_ID) AS 
    Patient_Count
FROM Patient
GROUP BY City
ORDER BY Patient_Count DESC;

-- A7. Patients with more than one hospital visit
SELECT
    Patient_ID,
    COUNT(Visit_ID) AS Visit_Count
FROM Hospital
GROUP BY Patient_ID
HAVING COUNT(Visit_ID) > 1
ORDER BY Visit_Count DESC;


-- A8. Distribution of visit types
SELECT
    Visit_Type,
    COUNT(Visit_ID) AS Visit_Count
FROM Hospital
GROUP BY Visit_Type
ORDER BY Visit_Count DESC;

-- SECTION B: TREATMENT COST ANALYSIS

-- B1. Total treatment cost
SELECT
    SUM(Treatment_Cost_NGN) AS 
    Total_Treatment_Cost
FROM Hospital
;

-- B2. Average treatment cost
SELECT
    AVG(CAST(Treatment_Cost_NGN AS DECIMAL(18,2)))
        AS Average_Treatment_Cost
FROM Hospital
;

-- B3. Department with the highest total treatment cost
SELECT 
    Department,
    SUM(Treatment_Cost_NGN)
    AS Total_Treatment_Cost
FROM Hospital
GROUP BY Department
ORDER BY Total_Treatment_Cost DESC
;

-- B4. Department with the highest average treatment cost
SELECT 
    Department,
    AVG(CAST(Treatment_Cost_NGN AS DECIMAL(18,2)))
        AS Average_Treatment_Cost
FROM Hospital
GROUP BY Department
ORDER BY Average_Treatment_Cost DESC
;


-- B5. Top five diagnoses by average treatment cost
SELECT TOP 5
    Diagnosis,
    AVG(CAST(Treatment_Cost_NGN AS DECIMAL(18,2)))
        AS Average_Treatment_Cost
FROM Hospital
GROUP BY Diagnosis
ORDER BY Average_Treatment_Cost DESC;


-- B6. Top ten patients by total treatment cost
SELECT TOP 10
    P.Patient_ID,
    P.First_Name,
    P.Last_Name,
    SUM(H.Treatment_Cost_NGN) AS Total_Treatment_Cost
FROM Patient P
JOIN Hospital H
    ON P.Patient_ID = H.Patient_ID
GROUP BY
    P.Patient_ID,
    P.First_Name,
    P.Last_Name
ORDER BY Total_Treatment_Cost DESC
;


-- B7. Treatment cost by visit type
SELECT
    Visit_Type,
    SUM(Treatment_Cost_NGN) AS Total_Treatment_Cost
FROM Hospital
GROUP BY Visit_Type
ORDER BY Total_Treatment_Cost DESC
;


-- B8. Month with the highest total treatment cost
SELECT top 1
    YEAR(Visit_Date) AS Visit_Year,
    MONTH(Visit_Date) AS Visit_Month,
    SUM(Treatment_Cost_NGN) AS Total_Treatment_Cost
FROM Hospital
GROUP BY YEAR(Visit_Date), MONTH(Visit_Date)
ORDER BY Total_Treatment_Cost DESC;


-- SECTION C: PATIENT DEMOGRAPHICS

-- Create or update the Patient_Age view

create view 
Patient_Age as
select *,
    DATEDIFF(YEAR, Date_of_Birth, GETDATE())
      - CASE
          WHEN DATEADD(
              YEAR,
              DATEDIFF(YEAR, Date_of_Birth, GETDATE()),
              Date_of_Birth
          ) > GETDATE()
          THEN 1
          ELSE 0
        END AS Age,
    CASE
        WHEN Date_of_Birth IS NULL THEN 'Unknown'
        WHEN DATEDIFF(YEAR, Date_of_Birth, GETDATE())
          - CASE
              WHEN DATEADD(
                  YEAR,
                  DATEDIFF(YEAR, Date_of_Birth, GETDATE()),
                  Date_of_Birth
              ) > GETDATE()
              THEN 1
              ELSE 0
            END < 30 THEN 'Under 30'
        WHEN DATEDIFF(YEAR, Date_of_Birth, GETDATE())
          - CASE
              WHEN DATEADD(
                  YEAR,
                  DATEDIFF(YEAR, Date_of_Birth, GETDATE()),
                  Date_of_Birth
              ) > GETDATE()
              THEN 1
              ELSE 0
            END BETWEEN 30 AND 39 THEN '30-39'
        WHEN DATEDIFF(YEAR, Date_of_Birth, GETDATE())
          - CASE
              WHEN DATEADD(
                  YEAR,
                  DATEDIFF(YEAR, Date_of_Birth, GETDATE()),
                  Date_of_Birth
              ) > GETDATE()
              THEN 1
              ELSE 0
            END BETWEEN 40 AND 49 THEN '40-49'
        WHEN DATEDIFF(YEAR, Date_of_Birth, GETDATE())
          - CASE
              WHEN DATEADD(
                  YEAR,
                  DATEDIFF(YEAR, Date_of_Birth, GETDATE()),
                  Date_of_Birth
              ) > GETDATE()
              THEN 1
              ELSE 0
            END BETWEEN 50 AND 59 THEN '50-59'
        ELSE '60+'
    END AS Age_Group
FROM Patient
;



-- C1. Gender distribution
SELECT
    Gender,
    COUNT(DISTINCT Patient_ID) AS Patient_Count
FROM Patient
GROUP BY Gender
ORDER BY Patient_Count DESC
;

-- C2. Average patient age
SELECT
    AVG(CAST(Age AS DECIMAL(10,2))) AS Average_Age
FROM Patient_Age
;


-- C3. Number of patients by age group
SELECT
    Age_Group,
    COUNT(DISTINCT Patient_ID) AS Patient_Count
FROM Patient_Age
GROUP BY Age_Group
ORDER BY Age_Group
;

-- C4. Top five blood groups
SELECT TOP 5
    Blood_Group,
    COUNT(DISTINCT Patient_ID) AS Patient_Count
FROM Patient
GROUP BY Blood_Group
ORDER BY Patient_Count DESC
;


-- C5. Cities with the most patients
SELECT
    City,
    COUNT(DISTINCT Patient_ID) AS Patient_Count
FROM Patient
GROUP BY City
ORDER BY Patient_Count DESC
;


-- C6. Visit count and average visits per patient by gender



-- C7. Total treatment cost by age group
SELECT
    PA.Age_Group,
    SUM(H.Treatment_Cost_NGN) AS Total_Treatment_Cost
FROM Patient_Age PA
JOIN Hospital H
    ON PA.Patient_ID = H.Patient_ID
GROUP BY PA.Age_Group
ORDER BY Total_Treatment_Cost DESC
;

-- SECTION D: DIAGNOSIS ANALYSIS

-- D1. Top ten most frequent diagnoses
SELECT TOP 10
    Diagnosis,
    COUNT(*) AS Diagnosis_Count
FROM Hospital
GROUP BY Diagnosis
ORDER BY Diagnosis_Count DESC
;


-- D2. Total treatment cost per diagnosis
SELECT
    Diagnosis,
    SUM(Treatment_Cost_NGN) AS Total_Treatment_Cost
FROM Hospital
GROUP BY Diagnosis
ORDER BY Total_Treatment_Cost DESC
;


-- D3. Department with the most unique diagnoses
SELECT 
    Department,
    COUNT(DISTINCT Diagnosis) AS 
    Unique_Diagnoses
FROM Hospital
GROUP BY Department
ORDER BY Unique_Diagnoses DESC
;


-- D4. Top diagnoses among male patients
SELECT TOP 10
    H.Diagnosis,
    COUNT(*) AS Diagnosis_Count
FROM Hospital H
JOIN Patient P
    ON H.Patient_ID = P.Patient_ID
WHERE P.Gender = 'Male'
GROUP BY H.Diagnosis
ORDER BY Diagnosis_Count DESC
;

-- D5. Top diagnoses among female patients
SELECT TOP 10
    H.Diagnosis,
    COUNT(*) AS Diagnosis_Count
FROM Hospital H
JOIN Patient P
    ON H.Patient_ID = P.Patient_ID
WHERE P.Gender = 'Female'
GROUP BY H.Diagnosis
ORDER BY Diagnosis_Count DESC
;


-- D6. Diagnoses with the highest average treatment cost
SELECT TOP 10
    Diagnosis,
    AVG(CAST(Treatment_Cost_NGN AS DECIMAL(18,2)))
        AS Average_Treatment_Cost
FROM Hospital
GROUP BY Diagnosis
ORDER BY Average_Treatment_Cost DESC;


-- D7. Diagnosis frequency by age group
SELECT
    PA.Age_Group,
    H.Diagnosis,
    COUNT(*) AS Diagnosis_Count
FROM Hospital H
JOIN Patient_Age PA
    ON H.Patient_ID = PA.Patient_ID
GROUP BY PA.Age_Group, H.Diagnosis
ORDER BY PA.Age_Group, Diagnosis_Count DESC
;

-- SECTION E: INSURANCE ANALYSIS

-- E1. Number of patients by insurance type
SELECT
    Insurance_Type,
    COUNT(DISTINCT Patient_ID) AS Patient_Count
FROM Patient
GROUP BY Insurance_Type
ORDER BY Patient_Count DESC
;


-- E2. Insurance category with the most patients
SELECT TOP 1
    Insurance_Type,
    COUNT(DISTINCT Patient_ID) AS Patient_Count
FROM Patient
GROUP BY Insurance_Type
ORDER BY Patient_Count DESC
;


-- E3. Total treatment cost by insurance category
SELECT
    P.Insurance_Type,
    SUM(H.Treatment_Cost_NGN) AS Total_Treatment_Cost
FROM Patient P
JOIN Hospital H
    ON P.Patient_ID = H.Patient_ID
GROUP BY P.Insurance_Type
ORDER BY Total_Treatment_Cost DESC;


-- E4. Average treatment cost per visit by insurance category
SELECT
    P.Insurance_Type,
    AVG(CAST(H.Treatment_Cost_NGN AS DECIMAL(18,2)))
        AS Average_Treatment_Cost
FROM Patient P
JOIN Hospital H
    ON P.Patient_ID = H.Patient_ID
GROUP BY P.Insurance_Type
ORDER BY Average_Treatment_Cost DESC;


-- E5. Number of hospital visits by insurance category
SELECT
    P.Insurance_Type,
    COUNT(H.Visit_ID) AS Visit_Count
FROM Patient P
JOIN Hospital H
    ON P.Patient_ID = H.Patient_ID
GROUP BY P.Insurance_Type
ORDER BY Visit_Count DESC;


-- E6. Department treatment costs for insured patients
SELECT
    H.Department,
    SUM(H.Treatment_Cost_NGN) AS Total_Treatment_Cost,
    AVG(CAST(H.Treatment_Cost_NGN AS DECIMAL(18,2)))
        AS Average_Treatment_Cost
FROM Patient P
JOIN Hospital H
    ON P.Patient_ID = H.Patient_ID
GROUP BY H.Department
ORDER BY Total_Treatment_Cost DESC
;

-- SECTION F: HOSPITAL PERFORMANCE

-- F1. Visit status counts and percentages



-- F2. Departments with the most admitted patients
SELECT
    Department,
    COUNT(DISTINCT Patient_ID) AS Admitted_Patients
FROM Hospital
WHERE Visit_Status = 'Admitted'
GROUP BY Department
ORDER BY Admitted_Patients DESC;


-- F3. Departments with the most discharged patients
SELECT
    Department,
    COUNT(DISTINCT Patient_ID) AS Discharged_Patients
FROM Hospital
WHERE Visit_Status = 'Discharged'
GROUP BY Department
ORDER BY Discharged_Patients DESC;


-- F4. Visit status by department
SELECT
    Department,
    Visit_Status,
    COUNT(*) AS Visit_Count
FROM Hospital
GROUP BY Department, Visit_Status
ORDER BY Department, Visit_Count DESC;


-- F5. Monthly hospital visit trends
SELECT
    YEAR(Visit_Date) AS Visit_Year,
    MONTH(Visit_Date) AS Visit_Month,
    COUNT(*) AS Visit_Count
FROM Hospital
GROUP BY YEAR(Visit_Date), MONTH(Visit_Date)
ORDER BY Visit_Year, Visit_Month;


-- F6. Average treatment cost by visit type
SELECT
    Visit_Type,
    AVG(CAST(Treatment_Cost_NGN AS DECIMAL(18,2)))
        AS Average_Treatment_Cost
FROM Hospital
GROUP BY Visit_Type
ORDER BY Average_Treatment_Cost DESC;