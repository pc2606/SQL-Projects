-- Project Title: IBM HR Employee Attrition Analysis
-- Dataset Source: Kaggle
-- Tool: MySQL Workbench

-- 1. Create Database for HR Analysis --
CREATE DATABASE hr_analytics;

show databases;

-- 2. Select the HR Analytics Database
USE hr_analytics;

-- 3. Display All Tables in the Database
SHOW TABLES;

-- 4. Rename Table for Better Readability --
RENAME TABLE `wa_fn-usec_-hr-employee-attrition`
TO employees;

-- 5. Display All Employee Records
SELECT * FROM employees;

-- 6. Check Table Structure and Data Types
DESC employees;

-- 7. Count Total Employee Records
SELECT COUNT(*) AS Total_Employees
FROM employees;

-- 8. Check for NULL Values in Important Columns
SELECT *
FROM employees
WHERE EmployeeNumber IS NULL
OR Department IS NULL
OR Gender IS NULL
OR MonthlyIncome IS NULL
OR JobRole IS NULL
OR Attrition IS NULL;

-- 9. Identify Duplicate Employee Numbers
SELECT EmployeeNumber, COUNT(*) AS Duplicate_Count
FROM employees
GROUP BY EmployeeNumber
HAVING COUNT(*) > 1;

-- 10. Check for Extra Spaces in Text Columns
SELECT EmployeeNumber, Department, JobRole, Gender
FROM employees
WHERE LENGTH(Department) <> LENGTH(TRIM(Department))
OR LENGTH(JobRole) <> LENGTH(TRIM(JobRole))
OR LENGTH(Gender) <> LENGTH(TRIM(Gender));

-- 11. Validate Attrition Categories
SELECT Attrition, COUNT(*) AS Total_Employees
FROM employees
GROUP BY Attrition;

-- 12. Check for Invalid Monthly Income
SELECT EmployeeNumber, MonthlyIncome
FROM employees
WHERE MonthlyIncome <= 0;

-- 13. Check Minimum and Maximum Monthly Income
SELECT MIN(MonthlyIncome) AS Minimum_Income,
       MAX(MonthlyIncome) AS Maximum_Income
FROM employees;

-- 14. Remove Unwanted Characters from Age Column --
ALTER TABLE employees
RENAME COLUMN `ï»¿Age` TO Age;

-- 15. Verify Updated Column Name
DESC employees;

-- 16. Check for Invalid Employee Age
SELECT EmployeeNumber, Age
FROM employees
WHERE Age < 18
OR Age > 60
OR Age IS NULL;

-- 17. Find Minimum, Maximum and Average Employee Age
SELECT MIN(Age) AS Minimum_Age,
       MAX(Age) AS Maximum_Age,
       ROUND(AVG(Age), 2) AS Average_Age
FROM employees;

-- 18. Add Primary Key on EmployeeNumber --
ALTER TABLE employees
ADD PRIMARY KEY (EmployeeNumber);

-- 19. Verify Primary Key Constraint
DESC employees;

-- 20. Identify Departments and Employee Count
SELECT Department, COUNT(*) AS Total_Employees
FROM employees
GROUP BY Department;

-- 21. Create Department Table with Constraints --
CREATE TABLE departments
(
    DepartmentID INT PRIMARY KEY,
    DepartmentName VARCHAR(50) NOT NULL UNIQUE
);

-- 22. Insert Records into Department Table --
INSERT INTO departments
(DepartmentID, DepartmentName)
VALUES
(101, 'Research & Development'),
(102, 'Sales'),
(103, 'Human Resources');

-- 23. Display All Department Details
SELECT * FROM departments;

-- 24. Add DepartmentID Column to Employees Table --
ALTER TABLE employees
ADD DepartmentID INT;

-- 25. Verify Newly Added DepartmentID Column
SELECT EmployeeNumber, Department, DepartmentID
FROM employees;

-- 26. Update Research and Development Department ID --
UPDATE employees
SET DepartmentID = 101
WHERE Department = 'Research & Development'
AND DepartmentID IS NULL
AND EmployeeNumber > 0;

-- 27. Update Sales Department ID --
UPDATE employees
SET DepartmentID = 102
WHERE Department = 'Sales'
AND DepartmentID IS NULL
AND EmployeeNumber > 0;

-- 28. Update Human Resources Department ID --
UPDATE employees
SET DepartmentID = 103
WHERE Department = 'Human Resources'
AND DepartmentID IS NULL
AND EmployeeNumber > 0;

-- 29. Verify Updated Department IDs
SELECT DepartmentID, Department,
       COUNT(*) AS Total_Employees
FROM employees
GROUP BY DepartmentID, Department
ORDER BY DepartmentID;

-- 30. Check for Missing Department IDs
SELECT COUNT(*) AS Missing_Department_ID
FROM employees
WHERE DepartmentID IS NULL;

-- 31. Add Foreign Key to Employees Table --
ALTER TABLE employees
ADD CONSTRAINT fk_department
FOREIGN KEY (DepartmentID)
REFERENCES departments(DepartmentID);

-- 32. Verify Employee and Department Relationship
SELECT e.EmployeeNumber,
       e.DepartmentID,
       d.DepartmentName,
       e.JobRole,
       e.MonthlyIncome
FROM employees e
INNER JOIN departments d
ON e.DepartmentID = d.DepartmentID;


-- HR BUSINESS ANALYSIS
-- PART A: OVERALL EMPLOYEE ATTRITION ANALYSIS

-- 33. Find Total Number of Employees
SELECT COUNT(*) AS Total_Employees
FROM employees;

-- 34. Find Total Employees Who Left the Company
SELECT COUNT(*) AS Employees_Left
FROM employees
WHERE Attrition = 'Yes';

-- 35. Find Total Active Employees
SELECT COUNT(*) AS Active_Employees
FROM employees
WHERE Attrition = 'No';

-- 36. Calculate Employee Attrition Rate
SELECT ROUND(
    (COUNT(*) * 100.0) /
    (SELECT COUNT(*) FROM employees), 2
    ) AS Attrition_Rate
FROM employees
WHERE Attrition = 'Yes';

-- 37. Calculate Employee Retention Percentage
SELECT ROUND(
    (COUNT(*) * 100.0) /
    (SELECT COUNT(*) FROM employees), 2
    ) AS Retention_Percentage
FROM employees
WHERE Attrition = 'No';

-- 38. Calculate Average Monthly Income
SELECT ROUND(AVG(MonthlyIncome), 2)
AS Average_Monthly_Income
FROM employees;


-- PART B: DEPARTMENT-WISE ATTRITION ANALYSIS

-- 39. Find Total Employees in Each Department
SELECT d.DepartmentName,
       COUNT(e.EmployeeNumber) AS Total_Employees
FROM employees e
INNER JOIN departments d
ON e.DepartmentID = d.DepartmentID
GROUP BY d.DepartmentName
ORDER BY Total_Employees DESC;

-- 40. Find Department-wise Employee Attrition Count
SELECT d.DepartmentName,
       COUNT(e.EmployeeNumber) AS Employees_Left
FROM employees e
INNER JOIN departments d
ON e.DepartmentID = d.DepartmentID
WHERE e.Attrition = 'Yes'
GROUP BY d.DepartmentName
ORDER BY Employees_Left DESC;

-- 41. Find Department-wise Active Employees
SELECT d.DepartmentName,
       COUNT(e.EmployeeNumber) AS Active_Employees
FROM employees e
INNER JOIN departments d
ON e.DepartmentID = d.DepartmentID
WHERE e.Attrition = 'No'
GROUP BY d.DepartmentName
ORDER BY Active_Employees DESC;

-- 42. Calculate Department-wise Attrition Rate
SELECT d.DepartmentName,
       COUNT(e.EmployeeNumber) AS Total_Employees,
       SUM(e.Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(e.Attrition = 'Yes') * 100.0 /
           COUNT(e.EmployeeNumber), 2
       ) AS Attrition_Rate
FROM employees e
INNER JOIN departments d
ON e.DepartmentID = d.DepartmentID
GROUP BY d.DepartmentName
ORDER BY Attrition_Rate DESC;

-- 43. Identify Departments with More Than 50 Employee Exits
SELECT d.DepartmentName,
       COUNT(e.EmployeeNumber) AS Employees_Left
FROM employees e
INNER JOIN departments d
ON e.DepartmentID = d.DepartmentID
WHERE e.Attrition = 'Yes'
GROUP BY d.DepartmentName
HAVING COUNT(e.EmployeeNumber) > 50
ORDER BY Employees_Left DESC;


-- PART C: GENDER-WISE ATTRITION ANALYSIS

-- 44. Find Total Employees by Gender
SELECT Gender,
       COUNT(*) AS Total_Employees
FROM employees
GROUP BY Gender
ORDER BY Total_Employees DESC;

-- 45. Find Gender-wise Employee Attrition Count
SELECT Gender,
       COUNT(*) AS Employees_Left
FROM employees
WHERE Attrition = 'Yes'
GROUP BY Gender
ORDER BY Employees_Left DESC;

-- 46. Find Gender-wise Active Employees
SELECT Gender,
       COUNT(*) AS Active_Employees
FROM employees
WHERE Attrition = 'No'
GROUP BY Gender
ORDER BY Active_Employees DESC;

-- 47. Calculate Gender-wise Attrition Rate
SELECT Gender,
       COUNT(*) AS Total_Employees,
       SUM(Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
GROUP BY Gender
ORDER BY Attrition_Rate DESC;

-- 48. Compare Average Monthly Income by Gender
SELECT Gender,
       ROUND(AVG(MonthlyIncome), 2) AS Avg_Monthly_Income
FROM employees
GROUP BY Gender
ORDER BY Avg_Monthly_Income DESC;

-- 49. Calculate Gender-wise Retention Percentage
SELECT Gender,
       COUNT(*) AS Total_Employees,
       SUM(Attrition = 'No') AS Active_Employees,
       ROUND(
           SUM(Attrition = 'No') * 100.0 /
           COUNT(*), 2
       ) AS Retention_Percentage
FROM employees
GROUP BY Gender
ORDER BY Retention_Percentage DESC;


-- PART D: AGE-WISE ATTRITION ANALYSIS

-- 50. Find Employee Count by Age
SELECT Age,
       COUNT(*) AS Total_Employees
FROM employees
GROUP BY Age
ORDER BY Age ASC;

-- 51. Find Employees Aged Between 18 and 25
SELECT COUNT(*) AS Total_Employees
FROM employees
WHERE Age BETWEEN 18 AND 25;

-- 52. Find Attrition Among Employees Aged 18 to 25
SELECT COUNT(*) AS Employees_Left
FROM employees
WHERE Age BETWEEN 18 AND 25
AND Attrition = 'Yes';

-- 53. Create Age Group Table with Constraints --
CREATE TABLE age_groups
(
    GroupID INT PRIMARY KEY,
    AgeGroup VARCHAR(20) NOT NULL UNIQUE,
    MinAge INT NOT NULL,
    MaxAge INT NOT NULL,
    CHECK (MinAge <= MaxAge)
);

-- 54. Insert Age Group Details --
INSERT INTO age_groups
(GroupID, AgeGroup, MinAge, MaxAge)
VALUES
(1, '18-25', 18, 25),
(2, '26-35', 26, 35),
(3, '36-45', 36, 45),
(4, '46-55', 46, 55),
(5, '56-60', 56, 60);

-- 55. Display Age Group Details
SELECT * FROM age_groups
ORDER BY GroupID;

-- 56. Find Total Employees in Each Age Group
SELECT a.AgeGroup,
       COUNT(e.EmployeeNumber) AS Total_Employees
FROM age_groups a
LEFT JOIN employees e
ON e.Age BETWEEN a.MinAge AND a.MaxAge
GROUP BY a.GroupID, a.AgeGroup
ORDER BY a.GroupID;

-- 57. Find Age Group-wise Employee Attrition Count
SELECT a.AgeGroup,
       COUNT(e.EmployeeNumber) AS Employees_Left
FROM age_groups a
LEFT JOIN employees e
ON e.Age BETWEEN a.MinAge AND a.MaxAge
AND e.Attrition = 'Yes'
GROUP BY a.GroupID, a.AgeGroup
ORDER BY Employees_Left DESC;

-- 58. Calculate Age Group-wise Attrition Rate
SELECT a.AgeGroup,
       COUNT(e.EmployeeNumber) AS Total_Employees,
       SUM(e.Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(e.Attrition = 'Yes') * 100.0 /
           COUNT(e.EmployeeNumber), 2
       ) AS Attrition_Rate
FROM age_groups a
LEFT JOIN employees e
ON e.Age BETWEEN a.MinAge AND a.MaxAge
GROUP BY a.GroupID, a.AgeGroup
ORDER BY Attrition_Rate DESC;


-- PART E: SALARY-WISE ATTRITION ANALYSIS

-- 59. Compare Average Monthly Income by Attrition Status
SELECT Attrition,
       COUNT(*) AS Total_Employees,
       ROUND(AVG(MonthlyIncome), 2) AS Avg_Monthly_Income
FROM employees
GROUP BY Attrition
ORDER BY Avg_Monthly_Income DESC;

-- 60. Find Employees Earning Below Average Salary
SELECT COUNT(*) AS Below_Average_Employees
FROM employees
WHERE MonthlyIncome <
      (SELECT AVG(MonthlyIncome)
       FROM employees);
       
-- 61. Find Employees Who Left with Below Average Salary
SELECT COUNT(*) AS Employees_Left
FROM employees
WHERE Attrition = 'Yes'
AND MonthlyIncome <
    (SELECT AVG(MonthlyIncome)
     FROM employees);
     
-- 62. Create Salary Group Table with Constraints --
CREATE TABLE salary_groups
(
    GroupID INT PRIMARY KEY,
    SalaryGroup VARCHAR(20) NOT NULL UNIQUE,
    MinSalary INT NOT NULL,
    MaxSalary INT NOT NULL,
    CHECK (MinSalary > 0),
    CHECK (MinSalary <= MaxSalary)
);

-- 63. Insert Salary Group Details --
INSERT INTO salary_groups
(GroupID, SalaryGroup, MinSalary, MaxSalary)
VALUES
(1, 'Low', 1, 5000),
(2, 'Medium', 5001, 10000),
(3, 'High', 10001, 15000),
(4, 'Very High', 15001, 20000);

-- 64. Display Salary Group Details
SELECT * FROM salary_groups
ORDER BY GroupID;

-- 65. Find Total Employees in Each Salary Group
SELECT s.SalaryGroup,
       COUNT(e.EmployeeNumber) AS Total_Employees
FROM salary_groups s
LEFT JOIN employees e
ON e.MonthlyIncome BETWEEN s.MinSalary AND s.MaxSalary
GROUP BY s.GroupID, s.SalaryGroup
ORDER BY s.GroupID;

-- 66. Calculate Salary-wise Attrition Rate
SELECT s.SalaryGroup,
       COUNT(e.EmployeeNumber) AS Total_Employees,
       SUM(e.Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(e.Attrition = 'Yes') * 100.0 /
           COUNT(e.EmployeeNumber), 2
       ) AS Attrition_Rate
FROM salary_groups s
LEFT JOIN employees e
ON e.MonthlyIncome BETWEEN s.MinSalary AND s.MaxSalary
GROUP BY s.GroupID, s.SalaryGroup
ORDER BY Attrition_Rate DESC;

-- 67. Compare Low and Very High Salary Groups
SELECT s.SalaryGroup,
       COUNT(e.EmployeeNumber) AS Total_Employees,
       SUM(e.Attrition = 'Yes') AS Employees_Left
FROM salary_groups s
INNER JOIN employees e
ON e.MonthlyIncome BETWEEN s.MinSalary AND s.MaxSalary
WHERE s.SalaryGroup IN ('Low', 'Very High')
GROUP BY s.SalaryGroup
ORDER BY Total_Employees DESC;


-- PART F: OVERTIME VS EMPLOYEE ATTRITION ANALYSIS

-- 68. Find Employee Count by Overtime Status
SELECT OverTime,
       COUNT(*) AS Total_Employees
FROM employees
GROUP BY OverTime
ORDER BY Total_Employees DESC;

-- 69. Find Employees Who Worked Overtime and Left the Company
SELECT COUNT(*) AS Overtime_Employees_Left
FROM employees
WHERE OverTime = 'Yes'
AND Attrition = 'Yes';

-- 70. Find Employee Exits Among Non-Overtime Employees
SELECT COUNT(*) AS Non_Overtime_Employees_Left
FROM employees
WHERE OverTime = 'No'
AND Attrition = 'Yes';

-- 71. Calculate Attrition Rate by Overtime Status
SELECT OverTime,
       COUNT(*) AS Total_Employees,
       SUM(Attrition = 'Yes') AS Employees_Left,
       SUM(Attrition = 'No') AS Active_Employees,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
GROUP BY OverTime
ORDER BY Attrition_Rate DESC;

-- 72. Find Department-wise Overtime Employee Count
SELECT d.DepartmentName,
       COUNT(e.EmployeeNumber) AS Overtime_Employees
FROM employees e
INNER JOIN departments d
ON e.DepartmentID = d.DepartmentID
WHERE e.OverTime = 'Yes'
GROUP BY d.DepartmentName
ORDER BY Overtime_Employees DESC;

-- 73. Calculate Department-wise Overtime Attrition Rate
SELECT d.DepartmentName,
       COUNT(e.EmployeeNumber) AS Overtime_Employees,
       SUM(e.Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(e.Attrition = 'Yes') * 100.0 /
           COUNT(e.EmployeeNumber), 2
       ) AS Attrition_Rate
FROM employees e
RIGHT JOIN departments d
ON e.DepartmentID = d.DepartmentID
AND e.OverTime = 'Yes'
GROUP BY d.DepartmentName
ORDER BY Attrition_Rate DESC;

-- 74. Compare Overtime and Non-Overtime Attrition by Department
SELECT d.DepartmentName,
       e.OverTime,
       COUNT(*) AS Total_Employees,
       SUM(e.Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(e.Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees e
INNER JOIN departments d
ON e.DepartmentID = d.DepartmentID
GROUP BY d.DepartmentName, e.OverTime
ORDER BY d.DepartmentName, Attrition_Rate DESC;


-- PART G: JOB SATISFACTION VS ATTRITION ANALYSIS

-- 75. Find Employee Count by Job Satisfaction Level
SELECT JobSatisfaction,
       COUNT(*) AS Total_Employees
FROM employees
GROUP BY JobSatisfaction
ORDER BY JobSatisfaction;

-- 76. Find Employees with Low or Medium Job Satisfaction
SELECT COUNT(*) AS Total_Employees
FROM employees
WHERE JobSatisfaction IN (1, 2);

-- 77. Find Employees Who Left with Low Job Satisfaction
SELECT COUNT(*) AS Employees_Left
FROM employees
WHERE JobSatisfaction = 1
AND Attrition = 'Yes';

-- 78. Find Attrition Count by Job Satisfaction Level
SELECT JobSatisfaction,
       COUNT(*) AS Employees_Left
FROM employees
WHERE Attrition = 'Yes'
GROUP BY JobSatisfaction
ORDER BY Employees_Left DESC;

-- 79. Calculate Attrition Rate by Job Satisfaction Level
SELECT JobSatisfaction,
       COUNT(*) AS Total_Employees,
       SUM(Attrition = 'Yes') AS Employees_Left,
       SUM(Attrition = 'No') AS Active_Employees,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
GROUP BY JobSatisfaction
ORDER BY JobSatisfaction;

-- 80. Compare Low and Very High Job Satisfaction
SELECT JobSatisfaction,
       COUNT(*) AS Total_Employees,
       SUM(Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
WHERE JobSatisfaction IN (1, 4)
GROUP BY JobSatisfaction
ORDER BY JobSatisfaction;

-- 81. Analyze Job Satisfaction and Overtime Attrition
SELECT JobSatisfaction,
       OverTime,
       COUNT(*) AS Total_Employees,
       SUM(Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
GROUP BY JobSatisfaction, OverTime
ORDER BY JobSatisfaction, Attrition_Rate DESC;


-- PART H: WORK-LIFE BALANCE VS ATTRITION ANALYSIS

-- 82. Find Employee Count by Work-Life Balance
SELECT WorkLifeBalance,
       COUNT(*) AS Total_Employees
FROM employees
GROUP BY WorkLifeBalance
ORDER BY WorkLifeBalance;

-- 83. Find Employees with Poor Work-Life Balance
SELECT COUNT(*) AS Poor_WorkLife_Balance
FROM employees
WHERE WorkLifeBalance = 1;

-- 84. Find Employees Who Left with Poor Work-Life Balance
SELECT COUNT(*) AS Employees_Left
FROM employees
WHERE WorkLifeBalance = 1
AND Attrition = 'Yes';

-- 85. Find Attrition Count by Work-Life Balance
SELECT WorkLifeBalance,
       COUNT(*) AS Employees_Left
FROM employees
WHERE Attrition = 'Yes'
GROUP BY WorkLifeBalance
ORDER BY Employees_Left DESC;

-- 86. Calculate Attrition Rate by Work-Life Balance
SELECT WorkLifeBalance,
       COUNT(*) AS Total_Employees,
       SUM(Attrition = 'Yes') AS Employees_Left,
       SUM(Attrition = 'No') AS Active_Employees,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
GROUP BY WorkLifeBalance
ORDER BY WorkLifeBalance;

-- 87. Identify Work-Life Balance Levels with
-- Higher than Overall Attrition Rate
SELECT WorkLifeBalance,
       COUNT(*) AS Total_Employees,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
GROUP BY WorkLifeBalance
HAVING SUM(Attrition = 'Yes') * 100.0 / COUNT(*) >
       (SELECT SUM(Attrition = 'Yes') * 100.0 / COUNT(*)
        FROM employees)
ORDER BY Attrition_Rate DESC;

-- 88. Analyze Work-Life Balance and Overtime Attrition
SELECT WorkLifeBalance,
       OverTime,
       COUNT(*) AS Total_Employees,
       SUM(Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
GROUP BY WorkLifeBalance, OverTime
ORDER BY WorkLifeBalance, Attrition_Rate DESC;


-- PART I: EXPERIENCE-WISE ATTRITION ANALYSIS

-- 89. Find Minimum, Maximum and Average Working Experience
SELECT MIN(TotalWorkingYears) AS Minimum_Experience,
       MAX(TotalWorkingYears) AS Maximum_Experience,
       ROUND(AVG(TotalWorkingYears), 2) AS Average_Experience
FROM employees;

-- 90. Find Employees with 0 to 2 Years of Experience
SELECT COUNT(*) AS Early_Career_Employees
FROM employees
WHERE TotalWorkingYears BETWEEN 0 AND 2;

-- 91. Find Early-Career Employees Who Left the Company
SELECT COUNT(*) AS Employees_Left
FROM employees
WHERE TotalWorkingYears BETWEEN 0 AND 2
AND Attrition = 'Yes';

-- 92. Create Experience Group Table with Constraints --
CREATE TABLE experience_groups
(
    GroupID INT PRIMARY KEY,
    ExperienceGroup VARCHAR(30) NOT NULL UNIQUE,
    MinYears INT NOT NULL DEFAULT 0,
    MaxYears INT NOT NULL,
    CHECK (MinYears >= 0),
    CHECK (MinYears <= MaxYears)
);

-- 93. Insert Experience Group Details --
INSERT INTO experience_groups
(GroupID, ExperienceGroup, MinYears, MaxYears)
VALUES
(1, '0-2 Years', DEFAULT, 2),
(2, '3-5 Years', 3, 5),
(3, '6-10 Years', 6, 10),
(4, '11-40 Years', 11, 40);

-- 94. Display Experience Group Details
SELECT * FROM experience_groups
ORDER BY GroupID;

-- 95. Calculate Attrition Rate by Total Working Experience
SELECT x.ExperienceGroup,
       COUNT(e.EmployeeNumber) AS Total_Employees,
       SUM(e.Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(e.Attrition = 'Yes') * 100.0 /
           COUNT(e.EmployeeNumber), 2
       ) AS Attrition_Rate
FROM experience_groups x
LEFT JOIN employees e
ON e.TotalWorkingYears BETWEEN x.MinYears AND x.MaxYears
GROUP BY x.GroupID, x.ExperienceGroup
ORDER BY x.GroupID;

-- 96. Calculate Attrition Rate by Years at Company
SELECT x.ExperienceGroup,
       COUNT(e.EmployeeNumber) AS Total_Employees,
       SUM(e.Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(e.Attrition = 'Yes') * 100.0 /
           COUNT(e.EmployeeNumber), 2
       ) AS Attrition_Rate
FROM experience_groups x
LEFT JOIN employees e
ON e.YearsAtCompany BETWEEN x.MinYears AND x.MaxYears
GROUP BY x.GroupID, x.ExperienceGroup
ORDER BY x.GroupID;

-- 97. Calculate Attrition Rate by Years in Current Role
SELECT x.ExperienceGroup,
       COUNT(e.EmployeeNumber) AS Total_Employees,
       SUM(e.Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(e.Attrition = 'Yes') * 100.0 /
           COUNT(e.EmployeeNumber), 2
       ) AS Attrition_Rate
FROM experience_groups x
LEFT JOIN employees e
ON e.YearsInCurrentRole BETWEEN x.MinYears AND x.MaxYears
GROUP BY x.GroupID, x.ExperienceGroup
ORDER BY x.GroupID;

-- 98. Calculate Attrition Rate by Years Since Last Promotion
SELECT x.ExperienceGroup,
       COUNT(e.EmployeeNumber) AS Total_Employees,
       SUM(e.Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(e.Attrition = 'Yes') * 100.0 /
           COUNT(e.EmployeeNumber), 2
       ) AS Attrition_Rate
FROM experience_groups x
LEFT JOIN employees e
ON e.YearsSinceLastPromotion
BETWEEN x.MinYears AND x.MaxYears
GROUP BY x.GroupID, x.ExperienceGroup
ORDER BY x.GroupID;


-- PART J: JOB ROLE-WISE ATTRITION ANALYSIS

-- 99. Find Total Employees in Each Job Role
SELECT JobRole,
       COUNT(*) AS Total_Employees
FROM employees
GROUP BY JobRole
ORDER BY Total_Employees DESC;

-- 100. Find Employee Attrition Count by Job Role
SELECT JobRole,
       COUNT(*) AS Employees_Left
FROM employees
WHERE Attrition = 'Yes'
GROUP BY JobRole
ORDER BY Employees_Left DESC;

-- 101. Find Active Employees by Job Role
SELECT JobRole,
       COUNT(*) AS Active_Employees
FROM employees
WHERE Attrition = 'No'
GROUP BY JobRole
ORDER BY Active_Employees DESC;

-- 102. Calculate Job Role-wise Attrition Rate
SELECT JobRole,
       COUNT(*) AS Total_Employees,
       SUM(Attrition = 'Yes') AS Employees_Left,
       SUM(Attrition = 'No') AS Active_Employees,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
GROUP BY JobRole
ORDER BY Attrition_Rate DESC;

-- 103. Identify Job Roles with Above-Average Attrition
SELECT JobRole,
       COUNT(*) AS Total_Employees,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
GROUP BY JobRole
HAVING SUM(Attrition = 'Yes') * 100.0 / COUNT(*) >
       (SELECT SUM(Attrition = 'Yes') * 100.0 / COUNT(*)
        FROM employees)
ORDER BY Attrition_Rate DESC;

-- 104. Find Employees in Sales-related Job Roles
SELECT JobRole,
       COUNT(*) AS Total_Employees
FROM employees
WHERE JobRole LIKE '%Sales%'
GROUP BY JobRole
ORDER BY Total_Employees DESC;

-- 105. Compare Attrition Between Sales Job Roles
SELECT JobRole,
       COUNT(*) AS Total_Employees,
       SUM(Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
WHERE JobRole LIKE '%Sales%'
GROUP BY JobRole
ORDER BY Attrition_Rate DESC;

-- 106. Analyze Overtime Attrition Among Sales Representatives
SELECT OverTime,
       COUNT(*) AS Total_Employees,
       SUM(Attrition = 'Yes') AS Employees_Left,
       ROUND(
           SUM(Attrition = 'Yes') * 100.0 /
           COUNT(*), 2
       ) AS Attrition_Rate
FROM employees
WHERE JobRole = 'Sales Representative'
GROUP BY OverTime
ORDER BY Attrition_Rate DESC;

-- STEP 10: STRING FUNCTIONS

-- 107. Find Length of Job Role Names
SELECT JobRole,
       LENGTH(JobRole) AS JobRole_Length
FROM employees
GROUP BY JobRole
ORDER BY JobRole_Length DESC;

-- 108. Remove Unwanted Spaces from Department Names
SELECT Department,
       TRIM(Department) AS Cleaned_Department
FROM employees
GROUP BY Department;

-- 109. Reverse Department Names
SELECT DepartmentName,
       REVERSE(DepartmentName) AS Reversed_Department
FROM departments;

-- 110. Replace Department Name with a Short Name
SELECT DepartmentName,
       REPLACE(DepartmentName,
               'Research & Development',
               'R&D') AS Short_Department
FROM departments;

-- 111. Replace Underscores with Spaces in Business Travel
SELECT BusinessTravel,
       REPLACE(BusinessTravel, '_', ' ')
       AS Formatted_Travel
FROM employees
GROUP BY BusinessTravel;

-- 112. Find Position of Sales in Job Role
SELECT JobRole,
       INSTR(JobRole, 'Sales') AS Sales_Position
FROM employees
GROUP BY JobRole;

-- 113. Find Research-related Job Roles Using INSTR
SELECT JobRole,
       COUNT(*) AS Total_Employees
FROM employees
WHERE INSTR(JobRole, 'Research') > 0
GROUP BY JobRole;

-- 114. Extract First Three Characters of Department Names
SELECT DepartmentName,
       SUBSTR(DepartmentName, 1, 3) AS Department_Code
FROM departments;

-- 115. Extract First Word from Multi-word Job Roles
SELECT JobRole,
       SUBSTR(JobRole, 1, INSTR(JobRole, ' ') - 1)
       AS First_Word
FROM employees
WHERE INSTR(JobRole, ' ') > 0
GROUP BY JobRole;

-- STEP 11: MATHEMATICAL FUNCTIONS

-- 116. Round Average Monthly Income
SELECT AVG(MonthlyIncome) AS Original_Income,
       ROUND(AVG(MonthlyIncome), 2) AS Rounded_Income
FROM employees;

-- 117. Calculate Rounded Average Salary by Department
SELECT Department,
       ROUND(AVG(MonthlyIncome), 2) AS Avg_Salary
FROM employees
GROUP BY Department
ORDER BY Avg_Salary DESC;

-- 118. Calculate Salary Difference from Average Salary
SELECT EmployeeNumber,
       MonthlyIncome,
       ROUND(
           ABS(MonthlyIncome -
           (SELECT AVG(MonthlyIncome) FROM employees)), 2
       ) AS Salary_Difference
FROM employees
ORDER BY EmployeeNumber;

-- 119. Calculate Salary Range in Each Department
SELECT Department,
       MAX(MonthlyIncome) AS Highest_Salary,
       MIN(MonthlyIncome) AS Lowest_Salary,
       ABS(MAX(MonthlyIncome) -
           MIN(MonthlyIncome)) AS Salary_Range
FROM employees
GROUP BY Department
ORDER BY Salary_Range DESC;

-- 120. Calculate Square Root of Monthly Income
SELECT EmployeeNumber,
       MonthlyIncome,
       ROUND(SQRT(MonthlyIncome), 2) AS Square_Root
FROM employees
ORDER BY EmployeeNumber;

-- 121. Find Employees with Even Employee Numbers
SELECT EmployeeNumber, JobRole, Department
FROM employees
WHERE MOD(EmployeeNumber, 2) = 0
ORDER BY EmployeeNumber;

-- 122. Find Employees with Odd Employee Numbers
SELECT EmployeeNumber, JobRole, Department
FROM employees
WHERE MOD(EmployeeNumber, 2) = 1
ORDER BY EmployeeNumber;

-- 123. Find Employees at Five-Year Service Milestones
SELECT EmployeeNumber,
       Department,
       JobRole,
       YearsAtCompany
FROM employees
WHERE MOD(YearsAtCompany, 5) = 0
AND YearsAtCompany > 0
AND Attrition = 'No'
ORDER BY YearsAtCompany DESC;

-- STEP 12: DML AND DCL COMMANDS

-- 124. Create Employee Practice Table --
CREATE TABLE employee_practice
(
    EmployeeID INT PRIMARY KEY,
    EmployeeName VARCHAR(50) NOT NULL,
    Department VARCHAR(50),
    Salary INT
);

-- 125. Insert Sample Employee Records --
INSERT INTO employee_practice
(EmployeeID, EmployeeName, Department, Salary)
VALUES
(1, 'Amit', 'Sales', 25000),
(2, 'Priya', 'Human Resources', 30000),
(3, 'Rahul', 'Sales', 35000),
(4, 'Sneha', 'Research', 40000),
(5, 'Rohan', 'Research', 28000);

-- 126. Display Employee Practice Records
SELECT * FROM employee_practice;

-- 127. Verify Employee Record Before Deletion
SELECT * FROM employee_practice
WHERE EmployeeID = 5;

-- 128. Delete a Specific Employee Record --
DELETE FROM employee_practice
WHERE EmployeeID = 5;

-- 129. Verify Records After Deletion
SELECT * FROM employee_practice;

-- 130. Verify Original Employee Data
SELECT COUNT(*) AS Total_Employees
FROM employees;

-- DATA CONTROL LANGUAGE (DCL)

-- 131. Grant SELECT Permission to HR Analyst --
-- GRANT SELECT
-- ON hr_analytics.employee_practice
-- TO 'hr_analyst'@'localhost';

-- 132. Revoke SELECT Permission from HR Analyst --
-- REVOKE SELECT
-- ON hr_analytics.employee_practice
-- FROM 'hr_analyst'@'localhost';


-- ============================================
-- STEP 13: FINAL BUSINESS INSIGHTS
-- AND RECOMMENDATIONS

-- PROJECT SUMMARY

-- Project Name: IBM HR Employee Attrition Analysis
-- Tool Used: MySQL Workbench
-- Dataset Source: Kaggle
-- Total Employee Records: 1470
-- Original Dataset Columns: 35

-- Project Objective:
-- To analyze employee attrition patterns and
-- identify factors associated with employee
-- turnover using SQL.

-- 133. Generate Overall HR KPI Summary
SELECT
    COUNT(*) AS Total_Employees,
    SUM(Attrition = 'Yes') AS Employees_Left,
    SUM(Attrition = 'No') AS Active_Employees,

    ROUND(SUM(Attrition = 'Yes') * 100.0 /
    COUNT(*), 2) AS Attrition_Rate,

    ROUND(SUM(Attrition = 'No') * 100.0 /
    COUNT(*), 2) AS Retention_Percentage,

    ROUND(AVG(Age), 2) AS Average_Age,

    ROUND(AVG(MonthlyIncome), 2) AS Average_Income,

    ROUND(AVG(TotalWorkingYears), 2)
    AS Average_Experience

FROM employees;

-- ============================================
-- KEY BUSINESS INSIGHTS

-- 1. Overall Employee Attrition
-- Out of 1470 employees, 237 employees left
-- the company, resulting in an overall
-- attrition rate of 16.12%.

-- 2. Department-wise Attrition
-- Sales recorded the highest attrition rate
-- of 20.63%, followed by Human Resources
-- at 19.05%.

-- 3. Gender-wise Attrition
-- Male employees had an attrition rate of
-- 17.01%, compared to 14.80% for female
-- employees.

-- 4. Age-wise Attrition
-- Employees aged between 18 and 25 recorded
-- the highest attrition rate of 35.77%.

-- 5. Salary-wise Attrition
-- The lowest salary group recorded an
-- attrition rate of 21.76%, compared to
-- 3.76% in the highest salary group.

-- 6. Overtime Analysis
-- Employees working overtime had an
-- attrition rate of 30.53%, compared to
-- 10.44% for non-overtime employees.

-- 7. Job Satisfaction Analysis
-- Employees with low job satisfaction had
-- an attrition rate of 22.84%, compared to
-- 11.33% for employees with very high
-- job satisfaction.

-- 8. Work-Life Balance Analysis
-- Employees with poor work-life balance
-- recorded an attrition rate of 31.25%.

-- 9. Experience-wise Attrition
-- Employees with 0-2 years of total working
-- experience recorded the highest attrition
-- rate of 43.90%.

-- 10. Job Role-wise Attrition
-- Sales Representatives recorded the highest
-- attrition rate of 39.76%, while Research
-- Directors recorded the lowest at 2.50%.

-- ============================================
-- BUSINESS RECOMMENDATIONS

-- 1. Employee Retention
-- Review retention strategies for departments
-- and job roles with high attrition rates.

-- 2. Overtime Management
-- Review employee workload, staffing levels
-- and overtime policies.

-- 3. Salary and Compensation
-- Review salary structures and incentive
-- policies for lower-income employees.

-- 4. Employee Satisfaction
-- Conduct regular employee feedback surveys
-- and improve recognition programs.

-- 5. Work-Life Balance
-- Evaluate flexible working arrangements
-- and employee well-being programs.

-- 6. Career Development
-- Provide training, mentorship and clear
-- career development opportunities.

-- 7. Early-Career Employee Support
-- Strengthen onboarding and mentoring
-- programs for early-career employees.

-- 8. Sales Department Improvement
-- Review sales targets, workload and
-- incentive structures.

-- 9. Exit Interviews
-- Conduct exit interviews to understand
-- the reasons behind employee turnover.

-- 10. HR Performance Monitoring
-- Regularly monitor attrition rates and
-- evaluate retention initiatives.

-- ============================================
-- PROJECT CONCLUSION

-- This project analyzed 1470 employee records
-- using MySQL to identify employee attrition
-- patterns across different employee groups.

-- Higher attrition rates were observed among
-- early-career employees, overtime employees,
-- lower-income groups and employees with
-- poor work-life balance.

-- The findings can help HR teams prioritize
-- further investigation and develop targeted
-- employee retention strategies.

-- The analysis identifies associations and
-- does not establish causal relationships.

-- ============================================
-- END OF PROJECT
-- ============================================