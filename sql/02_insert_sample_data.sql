/* =====================================================================
   Riverbend Pet Clinic  |  MSBA 230  |  Part 2: Build the database
   File 2 of 2: sample data (SQL Server / T-SQL)

   Run 01_create_tables.sql first, then this file.

   HOW DATES WORK
   Appointment dates are written as "days from today" (DayOffset) and are
   turned into real dates when the script runs, using @Today below.
   That way the data always has appointments "this week", "in the last
   30 days", "more than 2 years ago" etc., whenever the queries are run
   (for the Q1-Q12 queries in Part 3, and when the project is graded).
   To freeze the data on a fixed date instead, change @Today, e.g.
       DECLARE @Today DATE = '2026-11-27';

   PRICE HISTORY
   Service.CurrentPrice holds this year's price list. Prices change every
   January (R17), so each service line stores the price that applied in the
   year of the visit (UnitPriceCharged): this year's price, last year's
   price, or the price from two years ago.

   The whole file is ONE batch inside ONE transaction: if any row breaks a
   constraint, nothing is inserted.
   ===================================================================== */

-- Filtered unique indexes need these settings (SSMS uses them by default,
-- sqlcmd does not).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @Today DATE = CAST(GETDATE() AS DATE);

/* ---------------------------------------------------------------------
   Clinic (2 rows: the email names two locations; a third can be added later)
   --------------------------------------------------------------------- */
SET IDENTITY_INSERT dbo.Clinic ON;
INSERT INTO dbo.Clinic (ClinicID, ClinicName) VALUES
 (1, 'Riverbend Pet Clinic - Stockton'),
 (2, 'Riverbend Pet Clinic - Lodi');
SET IDENTITY_INSERT dbo.Clinic OFF;

/* ---------------------------------------------------------------------
   Vet (10 rows: the eight current vets + two former vets, kept as inactive)
   --------------------------------------------------------------------- */
SET IDENTITY_INSERT dbo.Vet ON;
INSERT INTO dbo.Vet (VetID, VetName, LicenseNumber, Email, Phone, HireDate, IsActive) VALUES
 ( 1, 'Elena Marsh',     'CA-VET-10231', 'emarsh@riverbendpet.com',     '(209) 555-0101', '2012-03-01', 1),
 ( 2, 'Marcus Bell',     'CA-VET-11874', 'mbell@riverbendpet.com',      '(209) 555-0102', '2015-06-15', 1),
 ( 3, 'Priya Nair',      'CA-VET-12406', 'pnair@riverbendpet.com',      '(209) 555-0103', '2017-09-05', 1),
 ( 4, 'Daniel Ortega',   'CA-VET-13059', 'dortega@riverbendpet.com',    '(209) 555-0104', '2018-01-22', 1),
 ( 5, 'Hannah Cho',      'CA-VET-13722', 'hcho@riverbendpet.com',       '(209) 555-0105', '2019-04-08', 1),
 ( 6, 'Samuel Reyes',    'CA-VET-14310', 'sreyes@riverbendpet.com',     '(209) 555-0106', '2020-08-17', 1),
 ( 7, 'Olivia Grant',    'CA-VET-14988', 'ogrant@riverbendpet.com',     '(209) 555-0107', '2022-02-28', 1),
 ( 8, 'Kevin Tran',      'CA-VET-15502', 'ktran@riverbendpet.com',      '(209) 555-0108', '2024-06-03', 1),
 ( 9, 'Laura Whitfield', 'CA-VET-09877', 'lwhitfield@riverbendpet.com', '(209) 555-0109', '2014-05-12', 0),  -- left the practice
 (10, 'Thomas Avery',    'CA-VET-10642', 'tavery@riverbendpet.com',     '(209) 555-0110', '2016-10-03', 0);  -- left the practice
SET IDENTITY_INSERT dbo.Vet OFF;

/* ---------------------------------------------------------------------
   Specialty (10 rows; Oncology and Behavior have no vet yet, A25)
   --------------------------------------------------------------------- */
SET IDENTITY_INSERT dbo.Specialty ON;
INSERT INTO dbo.Specialty (SpecialtyID, SpecialtyName) VALUES
 ( 1, 'Surgery'),
 ( 2, 'Dentistry'),
 ( 3, 'Exotic Animals'),
 ( 4, 'Dermatology'),
 ( 5, 'Internal Medicine'),
 ( 6, 'Cardiology'),
 ( 7, 'Ophthalmology'),
 ( 8, 'Emergency and Critical Care'),
 ( 9, 'Oncology'),
 (10, 'Behavior');
SET IDENTITY_INSERT dbo.Specialty OFF;

/* ---------------------------------------------------------------------
   VetSpecialty (vets 5 and 8 have no specialty; vets 1, 2, 3, 4 have several)
   --------------------------------------------------------------------- */
INSERT INTO dbo.VetSpecialty (VetID, SpecialtyID) VALUES
 (1, 1), (1, 5),
 (2, 2), (2, 4),
 (3, 3), (3, 7),
 (4, 1), (4, 8),
 (6, 6),
 (7, 4),
 (9, 2),
 (10, 1);

/* ---------------------------------------------------------------------
   Owner (16 rows: 14 individuals + 2 shelters; owner 13 has no pets yet, A24)
   --------------------------------------------------------------------- */
SET IDENTITY_INSERT dbo.Owner ON;
INSERT INTO dbo.Owner (OwnerID, OwnerName, OwnerType, Phone) VALUES
 ( 1, 'James Carter',                'Individual', '(209) 555-0201'),
 ( 2, 'Maria Lopez',                 'Individual', '(209) 555-0202'),
 ( 3, 'David Kim',                   'Individual', '(209) 555-0203'),
 ( 4, 'Sarah Kim',                   'Individual', '(209) 555-0204'),
 ( 5, 'Emily Johnson',               'Individual', '(209) 555-0205'),
 ( 6, 'Ryan Patel',                  'Individual', '(209) 555-0206'),
 ( 7, 'Aisha Mohammed',              'Individual', '(209) 555-0207'),
 ( 8, 'Chris Nguyen',                'Individual', '(209) 555-0208'),
 ( 9, 'Jordan Miller',               'Individual', '(209) 555-0209'),
 (10, 'Linda Thompson',              'Individual', '(209) 555-0210'),
 (11, 'Robert Garcia',               'Individual', '(209) 555-0211'),
 (12, 'Megan O''Brien',              'Individual', '(209) 555-0212'),
 (13, 'Tyler Brooks',                'Individual', '(209) 555-0213'),
 (14, 'Nicole Adams',                'Individual', '(209) 555-0214'),
 (15, 'Delta Paws Rescue',           'Shelter',    '(209) 555-0300'),
 (16, 'Mokelumne Valley Animal Shelter', 'Shelter', '(209) 555-0400');
SET IDENTITY_INSERT dbo.Owner OFF;

/* ---------------------------------------------------------------------
   Pet (20 rows: every species; shelter rescues with estimated birth dates;
   pet 14 has no known birth date; some pets have no microchip)
   --------------------------------------------------------------------- */
SET IDENTITY_INSERT dbo.Pet ON;
INSERT INTO dbo.Pet (PetID, PetName, Species, Breed, Sex, BirthDate, IsBirthDateEstimated, MicrochipNumber) VALUES
 ( 1, 'Max',     'Dog',     'Labrador Retriever', 'Male',    '2019-04-12', 0, '985112003456781'),
 ( 2, 'Bella',   'Dog',     'Golden Retriever',   'Female',  '2020-08-03', 0, '985112003456782'),
 ( 3, 'Luna',    'Cat',     'Siamese',            'Female',  '2021-02-14', 0, '985112003456783'),
 ( 4, 'Charlie', 'Dog',     'Beagle',             'Male',    '2018-11-20', 0, '985112003456784'),
 ( 5, 'Milo',    'Cat',     'Domestic Shorthair', 'Male',    '2022-05-09', 0, NULL),
 ( 6, 'Kiwi',    'Bird',    'Cockatiel',          'Female',  '2023-03-30', 0, NULL),
 ( 7, 'Thumper', 'Rabbit',  'Holland Lop',        'Male',    '2023-01-15', 0, NULL),
 ( 8, 'Spike',   'Reptile', 'Bearded Dragon',     'Male',    '2021-07-04', 0, NULL),
 ( 9, 'Rocky',   'Dog',     'German Shepherd',    'Male',    '2020-01-25', 0, '985112003456789'),
 (10, 'Cleo',    'Cat',     'Maine Coon',         'Female',  '2017-10-02', 0, NULL),
 (11, 'Daisy',   'Dog',     'Mixed Breed',        'Female',  '2022-06-01', 1, '985112003456791'),  -- rescue, age estimated
 (12, 'Shadow',  'Cat',     'Unknown',            'Male',    '2021-01-01', 1, '985112003456792'),  -- rescue, age estimated
 (13, 'Buddy',   'Dog',     'Pit Bull Mix',       'Male',    '2020-01-01', 1, '985112003456793'),  -- rescue, age estimated
 (14, 'Oreo',    'Rabbit',  'Unknown',            'Unknown', NULL,         0, NULL),               -- rescue, age unknown
 (15, 'Coco',    'Dog',     'Poodle',             'Female',  '2019-12-11', 0, '985112003456795'),
 (16, 'Simba',   'Cat',     'Persian',            'Male',    '2019-06-18', 0, '985112003456796'),
 (17, 'Pepper',  'Other',   'Ferret',             'Female',  '2022-09-09', 0, NULL),
 (18, 'Rex',     'Reptile', 'Leopard Gecko',      'Male',    '2020-04-01', 0, NULL),
 (19, 'Nala',    'Cat',     'Bengal',             'Female',  '2022-03-03', 0, '985112003456799'),
 (20, 'Ziggy',   'Dog',     'Corgi',              'Male',    '2025-09-14', 0, NULL);
SET IDENTITY_INSERT dbo.Pet OFF;

/* ---------------------------------------------------------------------
   PetOwner (24 rows). Pets 2, 3, 9 and 19 have two owners each; exactly
   one owner per pet is the main contact. Shelters own pets 11-14.
   --------------------------------------------------------------------- */
INSERT INTO dbo.PetOwner (PetID, OwnerID, IsMainContact) VALUES
 ( 1,  1, 1),
 ( 2,  3, 1), ( 2,  4, 0),   -- Bella: David & Sarah Kim (couple)
 ( 3,  4, 1), ( 3,  3, 0),   -- Luna:  Sarah & David Kim (couple)
 ( 4,  2, 1),
 ( 5,  2, 1),
 ( 6,  5, 1),
 ( 7,  6, 1),
 ( 8,  7, 1),
 ( 9,  8, 1), ( 9,  9, 0),   -- Rocky: Chris Nguyen & Jordan Miller (roommates)
 (10, 10, 1),
 (11, 15, 1),
 (12, 15, 1),
 (13, 16, 1),
 (14, 16, 1),
 (15, 11, 1),
 (16, 12, 1),
 (17, 14, 1),
 (18,  1, 1),
 (19, 14, 1), (19, 12, 0),   -- Nala:  Nicole Adams & Megan O'Brien (roommates)
 (20,  6, 1);

/* ---------------------------------------------------------------------
   ServiceCategory (7 rows; vaccinations have their own category, A5)
   --------------------------------------------------------------------- */
SET IDENTITY_INSERT dbo.ServiceCategory ON;
INSERT INTO dbo.ServiceCategory (ServiceCategoryID, ServiceCategoryName) VALUES
 (1, 'Examination'),
 (2, 'Vaccination'),
 (3, 'Dental'),
 (4, 'Imaging'),
 (5, 'Surgery'),
 (6, 'Laboratory'),
 (7, 'Preventive Care');
SET IDENTITY_INSERT dbo.ServiceCategory OFF;

/* ---------------------------------------------------------------------
   Service (16 rows). CurrentPrice = this year's price.
   @PriceHistory holds the two previous January price lists. It is only
   used below to fill AppointmentService.UnitPriceCharged; it is not a table
   in the design (the design keeps history in UnitPriceCharged).
   --------------------------------------------------------------------- */
SET IDENTITY_INSERT dbo.Service ON;
INSERT INTO dbo.Service (ServiceID, ServiceCategoryID, ServiceName, CurrentPrice) VALUES
 ( 1, 1, 'Wellness Exam',          65.00),
 ( 2, 1, 'Sick Visit Exam',        85.00),
 ( 3, 1, 'Exotic Animal Exam',     90.00),
 ( 4, 2, 'Rabies Vaccine',         35.00),
 ( 5, 2, 'DHPP Vaccine',           40.00),
 ( 6, 2, 'FVRCP Vaccine',          38.00),
 ( 7, 2, 'Bordetella Vaccine',     32.00),
 ( 8, 3, 'Dental Cleaning',       350.00),
 ( 9, 3, 'Tooth Extraction',      120.00),
 (10, 4, 'X-Ray (per view)',      150.00),
 (11, 5, 'Spay/Neuter Surgery',   400.00),
 (12, 5, 'Mass Removal Surgery',  650.00),
 (13, 6, 'Complete Blood Count',   95.00),
 (14, 6, 'Fecal Test',             45.00),
 (15, 7, 'Microchip Implant',      55.00),
 (16, 7, 'Nail Trim',              20.00);
SET IDENTITY_INSERT dbo.Service OFF;

DECLARE @PriceHistory TABLE (ServiceID INT PRIMARY KEY, LastYearPrice DECIMAL(10,2), TwoYearsAgoPrice DECIMAL(10,2));
INSERT INTO @PriceHistory (ServiceID, LastYearPrice, TwoYearsAgoPrice) VALUES
 ( 1,  60.00,  55.00), ( 2,  80.00,  75.00), ( 3,  85.00,  80.00), ( 4,  32.00,  30.00),
 ( 5,  38.00,  35.00), ( 6,  35.00,  33.00), ( 7,  30.00,  28.00), ( 8, 325.00, 300.00),
 ( 9, 110.00, 100.00), (10, 140.00, 130.00), (11, 375.00, 350.00), (12, 600.00, 575.00),
 (13,  90.00,  85.00), (14,  42.00,  40.00), (15,  50.00,  45.00), (16,  18.00,  15.00);

/* ---------------------------------------------------------------------
   Medication (12 rows; a few are on the list but not prescribed yet)
   --------------------------------------------------------------------- */
SET IDENTITY_INSERT dbo.Medication ON;
INSERT INTO dbo.Medication (MedicationID, MedicationName) VALUES
 ( 1, 'Carprofen 75 mg tablet'),
 ( 2, 'Amoxicillin 250 mg capsule'),
 ( 3, 'Metronidazole 250 mg tablet'),
 ( 4, 'Gabapentin 100 mg capsule'),
 ( 5, 'Apoquel 16 mg tablet'),
 ( 6, 'Prednisone 5 mg tablet'),
 ( 7, 'Cephalexin 500 mg capsule'),
 ( 8, 'Meloxicam 1.5 mg/mL oral suspension'),
 ( 9, 'Fenbendazole 100 mg/mL oral suspension'),
 (10, 'Clavamox 250 mg tablet'),
 (11, 'Cerenia 24 mg tablet'),
 (12, 'Trazodone 50 mg tablet');
SET IDENTITY_INSERT dbo.Medication OFF;

/* ---------------------------------------------------------------------
   Appointment (78 rows)
   DayOffset = days from @Today (negative = past, 0 = today, positive = upcoming).
   Spread: about 2.5 years of history, dense over the last 7 months,
   and 6 weeks of upcoming bookings. All four statuses are used:
     Completed 49 | Scheduled 15 | Cancelled 10 | No-show 4
   Vets 9 and 10 (inactive) only have appointments from before they left.
   Rows 1, 2, 5 = cancelled, > 2 years old, nothing attached (Q12 deletes these).
   Row 3        = cancelled, > 2 years old, but has a prescription (Q12 keeps it).
   --------------------------------------------------------------------- */
DECLARE @Appt TABLE (
    AppointmentID INT PRIMARY KEY, DayOffset INT, StartTime TIME(0),
    ClinicID INT, VetID INT, PetID INT, Reason VARCHAR(255), Status VARCHAR(20));

INSERT INTO @Appt (AppointmentID, DayOffset, StartTime, ClinicID, VetID, PetID, Reason, Status) VALUES
 -- older history (more than 7 months ago)
 ( 1, -900, '09:00', 1,  9,  1, 'Annual wellness exam',           'Cancelled'),
 ( 2, -820, '10:30', 2, 10,  4, 'Ear infection',                  'Cancelled'),
 ( 3, -780, '14:00', 1,  9,  9, 'Limping on front leg',           'Cancelled'),
 ( 4, -760, '11:00', 1,  1,  1, 'Annual vaccines',                'Completed'),
 ( 5, -745, '15:30', 2, 10, 16, 'Vomiting',                       'Cancelled'),
 ( 6, -500, '09:30', 2,  2,  5, 'Sneezing',                       'Cancelled'),
 ( 7, -450, '10:00', 1,  9, 16, 'Annual vaccines',                'Completed'),
 ( 8, -400, '13:00', 2, 10,  5, 'Annual vaccines',                'Completed'),
 ( 9, -390, '09:00', 1,  3, 13, 'Shelter intake exam and vaccines','Completed'),
 (10, -370, '16:00', 1,  1,  2, 'Annual vaccines',                'Completed'),
 (11, -330, '11:30', 2,  9, 10, 'Dental check',                   'Completed'),
 (12, -300, '14:30', 1, 10,  4, 'Skin rash',                      'Completed'),
 (13, -280, '10:00', 2,  9,  8, 'Bearded dragon checkup',         'Completed'),
 (14, -260, '08:30', 1, 10, 15, 'Spay surgery',                   'Completed'),
 -- last 7 months
 (15, -210, '09:00', 1,  1,  1, 'Limping',                        'Completed'),
 (16, -200, '10:30', 2,  2,  3, 'Annual vaccines',                'Completed'),
 (17, -190, '13:30', 1,  3, 11, 'Shelter intake exam',            'Completed'),
 (18, -180, '09:30', 2,  4,  9, 'Annual vaccines',                'Completed'),
 (19, -175, '15:00', 1,  3,  6, 'Feather plucking',               'Completed'),
 (20, -170, '11:00', 1,  2,  7, 'Rabbit wellness check',          'No-show'),
 (21, -160, '10:00', 2,  1, 10, 'Annual vaccines',                'Completed'),
 (22, -150, '14:00', 1,  6, 15, 'Annual vaccines',                'Completed'),
 (23, -145, '09:00', 2,  7, 17, 'Ferret checkup',                 'Cancelled'),
 (24, -140, '16:30', 1,  4,  2, 'Ear infection',                  'Completed'),
 (25, -130, '08:30', 2,  5, 12, 'Shelter intake exam',            'Completed'),
 (26, -120, '13:00', 1,  3,  8, 'Not eating',                     'Completed'),
 (27, -110, '10:30', 2,  6,  4, 'Annual vaccines',                'Completed'),
 (28, -100, '11:30', 1,  1, 13, 'Dental cleaning',                'Completed'),
 (29,  -95, '09:00', 2,  7, 19, 'New pet exam',                   'Completed'),
 (30,  -90, '15:30', 1,  8,  5, 'Itchy skin',                     'No-show'),
 (31,  -85, '10:00', 1,  2, 16, 'Dental cleaning',                'Completed'),
 (32,  -80, '14:30', 2,  4, 11, 'Spay surgery',                   'Completed'),
 (33,  -75, '09:30', 1,  5,  1, 'Follow-up on limping',           'Cancelled'),
 (34,  -70, '11:00', 2,  3,  6, 'Nail and beak trim',             'Completed'),
 (35,  -65, '13:30', 1,  6,  9, 'Hot spot on back',               'Completed'),
 (36,  -60, '08:30', 2,  1, 12, 'Annual vaccines',                'Completed'),
 (37,  -55, '16:00', 1,  7, 17, 'Ferret wellness exam',           'No-show'),
 (38,  -50, '10:30', 1,  8,  3, 'Vomiting',                       'Completed'),
 (39,  -45, '12:00', 2,  2, 15, 'Lump on side',                   'Completed'),
 (40,  -40, '09:00', 1,  4,  7, 'Overgrown teeth',                'Completed'),
 (41,  -35, '14:00', 2,  5, 10, 'Weight loss',                    'Completed'),
 -- last 30 days (Dr. Marsh completes 7, Dr. Bell 5; useful for Q4)
 (42,  -29, '09:00', 1,  1,  2, 'Skin allergy',                   'Completed'),
 (43,  -28, '10:00', 1,  1,  4, 'Coughing',                       'Completed'),
 (44,  -27, '11:30', 2,  2, 11, 'Vaccine boosters',               'Completed'),
 (45,  -26, '13:00', 1,  3,  8, 'Shedding problems',              'Completed'),
 (46,  -25, '09:30', 2,  1, 15, 'Mass removal',                   'Completed'),
 (47,  -24, '15:00', 1,  2,  9, 'Annual exam',                    'Completed'),
 (48,  -22, '10:30', 2,  4, 13, 'Limping',                        'Cancelled'),
 (49,  -21, '08:30', 1,  1, 12, 'Eye discharge',                  'Completed'),
 (50,  -20, '14:30', 1,  2,  1, 'Rabies and DHPP boosters',       'Completed'),
 (51,  -18, '11:00', 2,  5, 16, 'Urinary issues',                 'Completed'),
 (52,  -17, '09:00', 1,  1, 10, 'Dental cleaning',                'Completed'),
 (53,  -15, '16:00', 2,  6,  5, 'Diarrhea',                       'No-show'),
 (54,  -14, '10:00', 1,  2,  3, 'Free recheck',                   'Completed'),   -- no charge: invoice total is $0 (A21)
 (55,  -12, '13:30', 2,  7,  6, 'Annual exam',                    'Completed'),
 (56,  -10, '09:30', 1,  1,  9, 'Recheck hot spot',               'Completed'),
 (57,   -8, '11:30', 2,  8,  4, 'Annual vaccines',                'Completed'),
 (58,   -7, '15:30', 1,  2, 13, 'Recheck limp',                   'Completed'),
 (59,   -5, '10:00', 1,  3,  7, 'Rabbit wellness exam',           'Completed'),
 (60,   -4, '14:00', 2,  4, 19, 'Sneezing',                       'Cancelled'),
 (61,   -3, '09:00', 1,  1, 11, 'Skin irritation',                'Completed'),
 (62,   -2, '12:30', 2,  6,  2, 'Vomiting',                       'Completed'),
 (63,   -1, '16:30', 1,  5, 17, 'Ferret checkup',                 'Cancelled'),
 -- upcoming (today through +45 days). Offsets 0-6 fall in "the next 7 days" for Q1;
 -- row 78 (offset 7) is just outside that window.
 (64,    0, '15:00', 1,  1,  1, 'Follow-up exam',                 'Scheduled'),
 (65,    0, '16:00', 2,  2, 20, 'Puppy vaccines',                 'Scheduled'),
 (66,    1, '09:00', 1,  3,  8, 'Annual exotic checkup',          'Scheduled'),
 (67,    2, '10:30', 2,  4,  5, 'Annual vaccines',                'Scheduled'),
 (68,    3, '11:00', 1,  1, 16, 'Annual vaccines',                'Scheduled'),
 (69,    3, '11:00', 2,  5,  3, 'Recheck',                        'Scheduled'),
 (70,    5, '14:00', 1,  6, 19, 'Annual vaccines',                'Scheduled'),
 (71,    6, '09:30', 2,  7, 12, 'Recheck eyes',                   'Scheduled'),
 (72,    8, '13:00', 1,  8, 10, 'Weight check',                   'Scheduled'),
 (73,   10, '10:00', 1,  1, 13, 'Annual vaccines',                'Scheduled'),
 (74,   14, '15:30', 2,  2,  9, 'Annual vaccines',                'Scheduled'),
 (75,   20, '08:30', 1,  3,  6, 'Beak trim',                      'Scheduled'),
 (76,   30, '11:30', 2,  4, 15, 'Dental cleaning',                'Scheduled'),
 (77,   45, '14:00', 1,  5, 20, 'Puppy booster',                  NULL),          -- NULL -> uses DEFAULT 'Scheduled'
 (78,    7, '10:00', 1,  2,  4, 'Cough recheck',                  'Scheduled');

SET IDENTITY_INSERT dbo.Appointment ON;
INSERT INTO dbo.Appointment (AppointmentID, ClinicID, VetID, PetID, AppointmentDateTime, Reason, Status)
SELECT AppointmentID, ClinicID, VetID, PetID,
       DATEADD(MINUTE, DATEDIFF(MINUTE, CAST('00:00' AS TIME(0)), StartTime),
               CAST(DATEADD(DAY, DayOffset, @Today) AS DATETIME2(0))),
       Reason,
       COALESCE(Status, 'Scheduled')
FROM @Appt
ORDER BY AppointmentID;
SET IDENTITY_INSERT dbo.Appointment OFF;

/* ---------------------------------------------------------------------
   AppointmentService (services performed at completed visits)
   UnitPriceCharged = the price in effect in the year of the visit.
   Appointment 54 (free recheck) has no services, so its invoice is $0.
   --------------------------------------------------------------------- */
DECLARE @Svc TABLE (AppointmentID INT, ServiceID INT, Quantity INT);
INSERT INTO @Svc (AppointmentID, ServiceID, Quantity) VALUES
 ( 4, 1, 1), ( 4, 4, 1), ( 4, 5, 1),
 ( 7, 1, 1), ( 7, 4, 1), ( 7, 6, 1),
 ( 8, 1, 1), ( 8, 6, 1), ( 8, 4, 1),
 ( 9, 1, 1), ( 9, 5, 1), ( 9, 4, 1), ( 9, 14, 1),
 (10, 1, 1), (10, 5, 1), (10, 7, 1),
 (11, 1, 1), (11, 8, 1),
 (12, 2, 1), (12, 13, 1),
 (13, 3, 1),
 (14, 11, 1), (14, 13, 1),
 (15, 2, 1), (15, 10, 2),                 -- two X-ray views
 (16, 1, 1), (16, 6, 1), (16, 4, 1),
 (17, 1, 1), (17, 14, 1), (17, 15, 1),
 (18, 1, 1), (18, 4, 1), (18, 5, 1), (18, 7, 1),
 (19, 3, 1),
 (21, 1, 1), (21, 6, 1),
 (22, 1, 1), (22, 5, 1), (22, 7, 1),
 (24, 2, 1),
 (25, 1, 1), (25, 14, 1), (25, 15, 1),
 (26, 3, 1), (26, 13, 1),
 (27, 1, 1), (27, 4, 1), (27, 5, 1),
 (28, 8, 1), (28, 9, 2),                  -- two extractions
 (29, 1, 1), (29, 14, 1),
 (31, 8, 1),
 (32, 11, 1),
 (34, 3, 1), (34, 16, 1),
 (35, 2, 1),
 (36, 1, 1), (36, 6, 1), (36, 4, 1),
 (38, 2, 1), (38, 13, 1), (38, 10, 1),
 (39, 2, 1), (39, 13, 1),
 (40, 3, 1), (40, 9, 1),
 (41, 2, 1), (41, 13, 1), (41, 14, 1),
 (42, 2, 1), (42, 7, 1),
 (43, 2, 1), (43, 10, 1),
 (44, 5, 1), (44, 7, 1),                  -- two vaccines, no exam
 (45, 3, 1),
 (46, 12, 1), (46, 13, 1),
 (47, 1, 1),
 (49, 2, 1),
 (50, 4, 1), (50, 5, 1),
 (51, 2, 1), (51, 13, 1),
 (52, 8, 1), (52, 9, 1),
 (55, 3, 1),
 (56, 2, 1),
 (57, 1, 1), (57, 4, 1), (57, 5, 1), (57, 7, 1),
 (58, 2, 1), (58, 10, 2),
 (59, 1, 1),
 (61, 2, 1),
 (62, 2, 1), (62, 13, 1);

INSERT INTO dbo.AppointmentService (AppointmentID, ServiceID, Quantity, UnitPriceCharged)
SELECT v.AppointmentID, v.ServiceID, v.Quantity,
       CASE YEAR(@Today) - YEAR(a.AppointmentDateTime)
            WHEN 0 THEN s.CurrentPrice
            WHEN 1 THEN h.LastYearPrice
            ELSE        h.TwoYearsAgoPrice
       END
FROM @Svc v
JOIN dbo.Appointment a  ON a.AppointmentID = v.AppointmentID
JOIN dbo.Service s      ON s.ServiceID     = v.ServiceID
JOIN @PriceHistory h    ON h.ServiceID     = v.ServiceID;

/* ---------------------------------------------------------------------
   Prescription (20 rows; several visits have more than one prescription)
   Appointment 3 was cancelled, but the vet phoned in a pain medication,
   so it has something attached and Q12 must NOT delete it.
   --------------------------------------------------------------------- */
INSERT INTO dbo.Prescription (AppointmentID, MedicationID, DosageInstructions, Quantity, Refills) VALUES
 ( 3,  1, 'Give 1 tablet by mouth twice daily with food until seen',      10, 0),
 (12,  5, 'Give 1 tablet by mouth once daily',                            30, 2),
 (15,  1, 'Give 1 tablet by mouth twice daily with food',                 14, 1),
 (24,  7, 'Give 1 capsule by mouth twice daily for 14 days',              28, 0),
 (26,  9, 'Give 0.2 mL by mouth once daily for 5 days',                    1, 0),
 (28, 10, 'Give 1 tablet by mouth twice daily for 7 days',                14, 0),
 (28,  1, 'Give 1 tablet by mouth once daily for pain',                   10, 0),
 (32,  8, 'Give 0.5 mL by mouth once daily with food',                     1, 0),
 (32,  4, 'Give 1 capsule by mouth every 12 hours as needed for pain',    10, 0),
 (35,  6, 'Give 1 tablet by mouth once daily for 10 days',                10, 0),
 (35,  7, 'Give 1 capsule by mouth twice daily for 10 days',              20, 0),
 (38, 11, 'Give 1 tablet by mouth once daily for 4 days',                  4, 0),
 (38,  3, 'Give 1/2 tablet by mouth twice daily for 7 days',              14, 0),
 (42,  5, 'Give 1 tablet by mouth twice daily for 14 days, then once daily', 30, 3),
 (43,  2, 'Give 1 capsule by mouth twice daily for 10 days',              20, 0),
 (46,  1, 'Give 1 tablet by mouth twice daily with food',                 14, 0),
 (46, 12, 'Give 1 tablet by mouth 1 hour before stressful events',        10, 1),
 (51,  2, 'Give 1 capsule by mouth twice daily for 7 days',               14, 1),
 (58,  1, 'Give 1 tablet by mouth twice daily with food',                 14, 1),
 (62, 11, 'Give 1 tablet by mouth once daily for 4 days',                  4, 0);

/* ---------------------------------------------------------------------
   Invoice (49 rows: one per completed appointment, R11)
   Usually billed to the pet's main contact; for shared pets the other owner
   sometimes pays (appointments 24, 29, 35, 54, 56), A29.
   --------------------------------------------------------------------- */
SET IDENTITY_INSERT dbo.Invoice ON;
INSERT INTO dbo.Invoice (InvoiceID, AppointmentID, OwnerID) VALUES
 ( 1,  4,  1), ( 2,  7, 12), ( 3,  8,  2), ( 4,  9, 16), ( 5, 10,  3),
 ( 6, 11, 10), ( 7, 12,  2), ( 8, 13,  7), ( 9, 14, 11), (10, 15,  1),
 (11, 16,  4), (12, 17, 15), (13, 18,  8), (14, 19,  5), (15, 21, 10),
 (16, 22, 11), (17, 24,  4), (18, 25, 15), (19, 26,  7), (20, 27,  2),
 (21, 28, 16), (22, 29, 12), (23, 31, 12), (24, 32, 15), (25, 34,  5),
 (26, 35,  9), (27, 36, 15), (28, 38,  4), (29, 39, 11), (30, 40,  6),
 (31, 41, 10), (32, 42,  3), (33, 43,  2), (34, 44, 15), (35, 45,  7),
 (36, 46, 11), (37, 47,  8), (38, 49, 15), (39, 50,  1), (40, 51, 12),
 (41, 52, 10), (42, 54,  3), (43, 55,  5), (44, 56,  9), (45, 57,  2),
 (46, 58, 16), (47, 59,  6), (48, 61, 15), (49, 62,  3);
SET IDENTITY_INSERT dbo.Invoice OFF;

/* ---------------------------------------------------------------------
   Payment
   Each payment is a share (Pct) of the invoice total, paid DaysAfter days
   after the visit (never later than today). Shares per invoice never add
   up to more than 100%, so no invoice is overpaid (A17).
   Invoices 9, 24 and 23 are paid off over several months.
   Invoices with a balance due: 21, 23, 33, 36, 40, 41, 48, 49 (Q7).
   Invoice 42 is $0, so it needs no payment.
   --------------------------------------------------------------------- */
DECLARE @Pay TABLE (InvoiceID INT, Pct DECIMAL(5,2), DaysAfter INT, PaymentMethod VARCHAR(25));
INSERT INTO @Pay (InvoiceID, Pct, DaysAfter, PaymentMethod) VALUES
 ( 1, 1.00,  0, 'Card'),
 ( 2, 1.00,  0, 'Cash'),
 ( 3, 1.00,  0, 'Card'),
 ( 4, 1.00, 10, 'Card'),
 ( 5, 1.00,  0, 'Pet Insurance'),
 ( 6, 1.00,  0, 'Card'),
 ( 7, 0.50,  0, 'Card'), ( 7, 0.50, 30, 'Card'),
 ( 8, 1.00,  0, 'Cash'),
 ( 9, 0.25,  0, 'Card'), ( 9, 0.25, 30, 'Card'), ( 9, 0.25, 60, 'Pet Insurance'), ( 9, 0.25, 90, 'Pet Insurance'),
 (10, 0.60,  0, 'Card'), (10, 0.40, 21, 'Pet Insurance'),
 (11, 1.00,  0, 'Card'),
 (12, 1.00, 14, 'Card'),
 (13, 1.00,  0, 'Cash'),
 (14, 1.00,  0, 'Card'),
 (15, 1.00,  0, 'Card'),
 (16, 1.00,  0, 'Cash'),
 (17, 1.00,  0, 'Card'),
 (18, 1.00,  7, 'Card'),
 (19, 1.00,  0, 'Card'),
 (20, 1.00,  0, 'Card'),
 (21, 0.50,  0, 'Card'),                                                     -- 50% still due
 (22, 1.00,  0, 'Cash'),
 (23, 0.25,  0, 'Card'), (23, 0.25, 30, 'Card'), (23, 0.25, 60, 'Card'),     -- 25% still due
 (24, 0.50,  0, 'Card'), (24, 0.50, 45, 'Card'),
 (25, 1.00,  0, 'Cash'),
 (26, 1.00,  0, 'Card'),
 (27, 1.00,  5, 'Card'),
 (28, 0.50,  0, 'Card'), (28, 0.50, 20, 'Pet Insurance'),
 (29, 1.00,  0, 'Card'),
 (30, 1.00,  0, 'Cash'),
 (31, 0.50,  0, 'Card'), (31, 0.50, 25, 'Card'),
 (32, 1.00,  0, 'Card'),
 (33, 0.50,  0, 'Cash'),                                                     -- 50% still due
 (34, 1.00,  3, 'Card'),
 (35, 1.00,  0, 'Card'),
 (36, 0.40,  0, 'Card'), (36, 0.30, 14, 'Pet Insurance'),                    -- 30% still due
 (37, 1.00,  0, 'Cash'),
 (38, 1.00,  0, 'Card'),
 (39, 1.00,  0, 'Card'),
 (40, 0.70,  0, 'Card'),                                                     -- 30% still due
 -- invoice 41: no payment yet (full balance due)
 -- invoice 42: $0 invoice, nothing to pay
 (43, 1.00,  0, 'Cash'),
 (44, 1.00,  0, 'Card'),
 (45, 1.00,  0, 'Card'),
 (46, 1.00,  0, 'Cash'),
 (47, 1.00,  0, 'Card');
 -- invoices 48 and 49: no payment yet (full balance due)

INSERT INTO dbo.Payment (InvoiceID, PaymentAmount, PaymentDate, PaymentMethod)
SELECT p.InvoiceID,
       CAST(ROUND(t.InvoiceTotal * p.Pct, 2) AS DECIMAL(10,2)),
       CASE WHEN DATEADD(DAY, p.DaysAfter, t.InvoiceDate) > @Today THEN @Today
            ELSE DATEADD(DAY, p.DaysAfter, t.InvoiceDate) END,
       p.PaymentMethod
FROM @Pay p
JOIN (SELECT i.InvoiceID,
             CAST(a.AppointmentDateTime AS DATE)                    AS InvoiceDate,   -- A20
             SUM(aps.Quantity * aps.UnitPriceCharged)               AS InvoiceTotal   -- A21
      FROM dbo.Invoice i
      JOIN dbo.Appointment a          ON a.AppointmentID   = i.AppointmentID
      JOIN dbo.AppointmentService aps ON aps.AppointmentID = i.AppointmentID
      GROUP BY i.InvoiceID, CAST(a.AppointmentDateTime AS DATE)) t
  ON t.InvoiceID = p.InvoiceID
ORDER BY t.InvoiceDate, p.InvoiceID, p.DaysAfter;

COMMIT TRANSACTION;

/* ---------------------------------------------------------------------
   Row counts (for the write-up)
   --------------------------------------------------------------------- */
SELECT 'Clinic' AS TableName, COUNT(*) AS RowCnt FROM dbo.Clinic
UNION ALL SELECT 'Vet',                COUNT(*) FROM dbo.Vet
UNION ALL SELECT 'Specialty',          COUNT(*) FROM dbo.Specialty
UNION ALL SELECT 'VetSpecialty',       COUNT(*) FROM dbo.VetSpecialty
UNION ALL SELECT 'Owner',              COUNT(*) FROM dbo.Owner
UNION ALL SELECT 'Pet',                COUNT(*) FROM dbo.Pet
UNION ALL SELECT 'PetOwner',           COUNT(*) FROM dbo.PetOwner
UNION ALL SELECT 'ServiceCategory',    COUNT(*) FROM dbo.ServiceCategory
UNION ALL SELECT 'Service',            COUNT(*) FROM dbo.Service
UNION ALL SELECT 'Medication',         COUNT(*) FROM dbo.Medication
UNION ALL SELECT 'Appointment',        COUNT(*) FROM dbo.Appointment
UNION ALL SELECT 'AppointmentService', COUNT(*) FROM dbo.AppointmentService
UNION ALL SELECT 'Prescription',       COUNT(*) FROM dbo.Prescription
UNION ALL SELECT 'Invoice',            COUNT(*) FROM dbo.Invoice
UNION ALL SELECT 'Payment',            COUNT(*) FROM dbo.Payment;

SELECT Status, COUNT(*) AS Appointments,
       MIN(CAST(AppointmentDateTime AS DATE)) AS Earliest,
       MAX(CAST(AppointmentDateTime AS DATE)) AS Latest
FROM dbo.Appointment
GROUP BY Status;
