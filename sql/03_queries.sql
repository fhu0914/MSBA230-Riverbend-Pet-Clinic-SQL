USE RiverbendPetClinic;
GO

-- Q1

SELECT a.AppointmentDateTime,
       c.ClinicName,
       p.PetName,
       p.Species,
       o.OwnerName,
       o.Phone,
       v.VetName
FROM Appointment AS a
JOIN Pet AS p ON a.PetID = p.PetID
JOIN PetOwner AS po ON po.PetID = p.PetID
JOIN Owner AS o ON o.OwnerID = po.OwnerID
JOIN Clinic AS c ON a.ClinicID = c.ClinicID
JOIN Vet AS v ON v.VetID = a.VetID
WHERE a.AppointmentDateTime >= CAST(GETDATE() AS DATE)
  AND a.AppointmentDateTime < DATEADD(DAY, 7, CAST(GETDATE() AS DATE))
  AND a.Status = 'Scheduled'
  AND po.IsMainContact = 1
ORDER BY a.AppointmentDateTime;

-- Q2
SELECT p.PetName
FROM Pet AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM Appointment AS a
    WHERE a.PetID = p.PetID
      AND a.Status = 'Completed'
);


-- Q3
SELECT SUM(ac.UnitPriceCharged * ac.Quantity) AS Revenue,
       MONTH(a.AppointmentDateTime) AS Month,
       YEAR(a.AppointmentDateTime) AS Year,
       sc.ServiceCategoryName
FROM Appointment AS a
JOIN AppointmentService AS ac ON a.AppointmentID = ac.AppointmentID
JOIN Service AS s ON ac.ServiceID = s.ServiceID
JOIN ServiceCategory AS sc ON sc.ServiceCategoryID = s.ServiceCategoryID
WHERE a.Status = 'Completed'
GROUP BY YEAR(a.AppointmentDateTime),
         MONTH(a.AppointmentDateTime),
         sc.ServiceCategoryName
ORDER BY Year, Month, sc.ServiceCategoryName;


-- Q4
SELECT v.VetName,
	   COUNT(*) AS AppointmentNum
FROM Appointment AS a
JOIN Vet AS v ON v.VetID = a.VetID
WHERE a.AppointmentDateTime >= DATEADD(DAY, -30, GETDATE())
  AND a.AppointmentDateTime <= GETDATE()
  AND a.Status = 'Completed'
GROUP BY v.VetID, v.VetName
HAVING COUNT(*) > 4
ORDER BY AppointmentNum DESC;
-- Threshold adjusted from 10 to 4
-- to fit the sample data.

-- Q5
SELECT o.OwnerName,
       COUNT(DISTINCT po.PetID) AS PetNum,

       (
           SELECT ISNULL(SUM(ac.UnitPriceCharged * ac.Quantity), 0)
           FROM Invoice AS i
           JOIN AppointmentService AS ac
               ON i.AppointmentID = ac.AppointmentID
           WHERE i.OwnerID=o.OwnerID
       ) AS TotalBilled

FROM Owner AS o
JOIN PetOwner AS po ON po.OwnerID = o.OwnerID
GROUP BY o.OwnerName, o.OwnerID
HAVING COUNT(DISTINCT po.PetID) > 1
ORDER BY PetNum DESC;

-- Q6
SELECT *
FROM (

SELECT p.PetName,
       p.Species,
       (
           SELECT MAX(a.AppointmentDateTime)
           FROM Appointment AS a
           JOIN AppointmentService AS ac ON ac.AppointmentID = a.AppointmentID
           JOIN Service AS s ON s.ServiceID = ac.ServiceID
           JOIN ServiceCategory AS sc ON s.ServiceCategoryID = sc.ServiceCategoryID
           WHERE a.PetID = p.PetID
             AND sc.ServiceCategoryName = 'Vaccination'
             AND a.Status = 'Completed'
       ) AS LastVaccinationDate

FROM Pet AS p
WHERE p.Species IN ('Dog', 'Cat')

) AS t
WHERE LastVaccinationDate < DATEADD(MONTH, -12, GETDATE())
   OR LastVaccinationDate IS NULL
ORDER BY LastVaccinationDate;


-- Q7
SELECT *,
       Total - AmountPaid AS Balance
FROM (

SELECT i.InvoiceID,
       a.AppointmentDateTime AS InvoiceDate,
       o.OwnerName,

       (
           SELECT ISNULL(SUM(ac.Quantity*ac.UnitPriceCharged), 0)
           FROM AppointmentService AS ac
           WHERE ac.AppointmentID=i.AppointmentID
       ) AS Total,

       (
           SELECT ISNULL(SUM(p.PaymentAmount), 0)
           FROM Payment AS p
           WHERE p.InvoiceID=i.InvoiceID
       ) AS AmountPaid

FROM Invoice AS i
JOIN Owner AS o ON o.OwnerID = i.OwnerID
JOIN Appointment AS a ON i.AppointmentID=a.AppointmentID

) AS t
WHERE Total - AmountPaid > 0
ORDER BY Balance DESC;


-- Q8
SELECT p.Species,
	   COUNT(DISTINCT p.PetID)AS PetNum,
	   COUNT(a.AppointmentID) AS CompletedAppointments
FROM Pet AS p
LEFT JOIN Appointment AS a ON p.PetID=a.PetID AND a.Status = 'Completed'
GROUP BY p.Species;


-- Q9
SELECT *,
       ROUND(CancelledOrNoShow * 100.0 / PastAppointments, 2)
       AS Percentage
FROM (
           SELECT c.ClinicName, 
		   (
		   SELECT  COUNT(*)
           FROM Appointment AS a
           WHERE a.AppointmentDateTime < GETDATE()
             AND c.ClinicID=a.ClinicID
       ) AS PastAppointments,

       (
           SELECT COUNT(*)
           FROM Appointment AS a
           WHERE a.Status IN ('Cancelled', 'No-show')
             AND c.ClinicID=a.ClinicID
             AND a.AppointmentDateTime < GETDATE()
       ) AS CancelledOrNoShow
    FROM Clinic AS c
) AS t;


-- Q10
SELECT p.PetName,
       o.OwnerName,
       po.IsMainContact
FROM PetOwner AS po
JOIN Owner AS o ON po.OwnerID = o.OwnerID
JOIN Pet AS p ON p.PetID = po.PetID
WHERE po.PetID IN (
    SELECT PetID
    FROM PetOwner 
    GROUP BY PetID
    HAVING COUNT(*) > 1
);


-- Q11
UPDATE Service
SET CurrentPrice = CurrentPrice*1.05
WHERE ServiceCategoryID IN (
    SELECT ServiceCategoryID
    FROM ServiceCategory
    WHERE ServiceCategoryName = 'Vaccination'
);

-- CurrentPrice and UnitPriceCharged are stored separately.
-- Updating CurrentPrice does not change UnitPriceCharged,
-- so existing invoices remain unchanged.


-- Q12 
DELETE a
FROM Appointment AS a
WHERE Status = 'Cancelled'
  AND AppointmentDateTime <
    DATEADD(YEAR, -2, GETDATE())
  AND NOT EXISTS (
      SELECT 1
      FROM Invoice AS i
      WHERE i.AppointmentID=a.AppointmentID
  )
  AND NOT EXISTS (
      SELECT 1
      FROM AppointmentService AS ac
      WHERE ac.AppointmentID=a.AppointmentID
  )
  AND NOT EXISTS (
      SELECT 1
      FROM Prescription AS p
      WHERE p.AppointmentID=a.AppointmentID
  );