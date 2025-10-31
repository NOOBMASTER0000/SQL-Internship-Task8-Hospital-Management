-- Task 8: Stored Procedures and Functions
-- Database: HospitalDB
-- Objective: Learn reusable SQL blocks using procedures and functions

USE HospitalDB;

-- Use custom delimiter to allow procedure/function definitions
DELIMITER //

-- ----------------------------------------------------------
-- 1. STORED PROCEDURE: GetDoctorDetailsByDepartment
-- Returns all doctors in a specific department
-- ----------------------------------------------------------

CREATE PROCEDURE GetDoctorDetailsByDepartment(IN dept_name VARCHAR(100))
BEGIN
    SELECT 
        d.DoctorID,
        d.DoctorName,
        d.Specialty,
        dept.DeptName,
        dept.Location
    FROM Doctors d
    INNER JOIN Departments dept
        ON d.DepartmentID = dept.DepartmentID
    WHERE dept.DeptName = dept_name;
END //

-- ----------------------------------------------------------
-- 2. STORED PROCEDURE: CalculateTotalBillForPatient
-- Calculates the total billing amount for a given patient
-- ----------------------------------------------------------

CREATE PROCEDURE CalculateTotalBillForPatient(IN patient_name VARCHAR(100))
BEGIN
    DECLARE total_amount DECIMAL(10,2);

    SELECT SUM(b.Amount)
    INTO total_amount
    FROM Bills b
    INNER JOIN Appointments a ON b.AppointmentID = a.AppointmentID
    INNER JOIN Patients p ON a.PatientID = p.PatientID
    WHERE p.PatientName = patient_name;

    IF total_amount IS NULL THEN
        SELECT CONCAT('No bills found for patient: ', patient_name) AS Message;
    ELSE
        SELECT patient_name AS Patient, total_amount AS TotalBill;
    END IF;
END //

-- ----------------------------------------------------------
-- 3. FUNCTION: GetDoctorCountByDepartment
-- Returns the number of doctors in a specific department
-- ----------------------------------------------------------

CREATE FUNCTION GetDoctorCountByDepartment(deptName VARCHAR(100))
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE docCount INT;

    SELECT COUNT(*) INTO docCount
    FROM Doctors d
    INNER JOIN Departments dept
        ON d.DepartmentID = dept.DepartmentID
    WHERE dept.DeptName = deptName;

    RETURN docCount;
END //

-- ----------------------------------------------------------
-- 4. FUNCTION: GetPatientAge
-- Returns the age of a patient from their DOB (fixed version)
-- ----------------------------------------------------------

CREATE FUNCTION GetPatientAge(patientID INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE age INT;

    SELECT TIMESTAMPDIFF(YEAR, DOB, CURDATE())
    INTO age
    FROM Patients
    WHERE PatientID = patientID
    LIMIT 1;   -- ensures only one result is returned

    RETURN age;
END //

-- Reset the delimiter
DELIMITER ;

-- ----------------------------------------------------------
-- 5. EXECUTION EXAMPLES
-- ----------------------------------------------------------

-- A) Execute procedure: list doctors in a department
CALL GetDoctorDetailsByDepartment('Cardiology');

-- B) Execute procedure: calculate total bill for a patient
CALL CalculateTotalBillForPatient('John Doe');

-- C) Execute function: get doctor count in department
SELECT GetDoctorCountByDepartment('Orthopedics') AS TotalDoctors;

-- D) Execute function: get patient’s age
SELECT GetPatientAge(3) AS PatientAge;

-- ----------------------------------------------------------
-- 6. CLEANUP COMMANDS 
-- Uncomment these if you want to delete definitions
-- ----------------------------------------------------------
DROP PROCEDURE IF EXISTS GetDoctorDetailsByDepartment;
DROP PROCEDURE IF EXISTS CalculateTotalBillForPatient;
DROP FUNCTION IF EXISTS GetDoctorCountByDepartment;
DROP FUNCTION IF EXISTS GetPatientAge;