-- Monthly Report Script
DECLARE @ClinicName NVARCHAR(100);
DECLARE @Year INT;
DECLARE @Month INT;

SET @ClinicName = N'Riverbend Pet Clinic - Stockton';
SET @Year = 2026;
SET @Month = 10;

IF NOT EXISTS (
    SELECT 1
    FROM Clinic AS c
    WHERE c.ClinicName = @ClinicName
)
BEGIN
    PRINT 'Clinic does not exist.';
    RETURN;
END;

IF NOT EXISTS (
    SELECT 1
    FROM Appointment AS a
    JOIN Clinic AS c ON c.ClinicID = a.ClinicID
    WHERE c.ClinicName = @ClinicName
      AND YEAR(a.AppointmentDateTime) = @Year
      AND MONTH(a.AppointmentDateTime) = @Month
      AND a.Status = 'Completed'
)
BEGIN
    PRINT 'No completed appointments.';
    RETURN;
END;

SELECT v.VetName,
       COUNT(DISTINCT a.AppointmentID) AS CompletedAppointments,
     ISNULL(SUM(ac.Quantity * ac.UnitPriceCharged), 0) AS Revenue
FROM Appointment AS a
JOIN Clinic AS c ON a.ClinicID = c.ClinicID
JOIN Vet AS v ON a.VetID = v.VetID
LEFT JOIN AppointmentService AS ac ON a.AppointmentID = ac.AppointmentID
WHERE c.ClinicName = @ClinicName
  AND YEAR(a.AppointmentDateTime) = @Year
  AND MONTH(a.AppointmentDateTime) = @Month
  AND a.Status = 'Completed'
GROUP BY v.VetID, v.VetName;

DECLARE @TotalAppointments INT;
DECLARE @TotalRevenue DECIMAL(10,2);

SELECT @TotalAppointments = COUNT(DISTINCT a.AppointmentID),
       @TotalRevenue = ISNULL(SUM(ac.Quantity*ac.UnitPriceCharged), 0)
FROM Appointment AS a
JOIN Clinic AS c ON a.ClinicID = c.ClinicID
LEFT JOIN AppointmentService AS ac ON a.AppointmentID = ac.AppointmentID
WHERE c.ClinicName = @ClinicName
  AND YEAR(a.AppointmentDateTime) = @Year
  AND MONTH(a.AppointmentDateTime) = @Month
  AND a.Status = 'Completed';

PRINT CONCAT(
    'Total completed appointments: ',
    @TotalAppointments,
    ', Total revenue: $',
    @TotalRevenue
);
GO

-- Test cases:
-- 1. Stockton, October 2026:
--    2 completed appointments, total revenue $540.00.
-- 2. Nonexistent clinic (ABC Clinic):
--    Clinic does not exist.
-- 3. Stockton, October 2000:
--    No completed appointments.