/* =====================================================================
   Riverbend Pet Clinic  |  MSBA 230  |  Part 2: Build the database
   File 1 of 2: CREATE TABLE script (SQL Server / T-SQL)

   Run this file first, then 02_insert_sample_data.sql.
   It runs top to bottom on an empty database. It also drops the tables
   first if they already exist, so it can be re-run safely.

   Tables, columns and data types follow the Part 1 relational schema.
   Rule numbers (R#) and assumption numbers (A#) refer to Part 1.
   ===================================================================== */

-- Optional: create and use a dedicated database first.
-- CREATE DATABASE RiverbendPetClinic;
-- GO
-- USE RiverbendPetClinic;
-- GO

-- Filtered unique indexes need these settings (SSMS uses them by default,
-- sqlcmd does not).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
GO

/* ---------------------------------------------------------------------
   Drop existing tables (children before parents) so the script re-runs
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS dbo.Payment;
DROP TABLE IF EXISTS dbo.Invoice;
DROP TABLE IF EXISTS dbo.Prescription;
DROP TABLE IF EXISTS dbo.AppointmentService;
DROP TABLE IF EXISTS dbo.Appointment;
DROP TABLE IF EXISTS dbo.PetOwner;
DROP TABLE IF EXISTS dbo.VetSpecialty;
DROP TABLE IF EXISTS dbo.Medication;
DROP TABLE IF EXISTS dbo.Service;
DROP TABLE IF EXISTS dbo.ServiceCategory;
DROP TABLE IF EXISTS dbo.Pet;
DROP TABLE IF EXISTS dbo.Owner;
DROP TABLE IF EXISTS dbo.Specialty;
DROP TABLE IF EXISTS dbo.Vet;
DROP TABLE IF EXISTS dbo.Clinic;
GO

/* =====================================================================
   1. Parent (independent) tables
   ===================================================================== */

-- Clinic: one row per location. New locations can be added (R30).
CREATE TABLE dbo.Clinic (
    ClinicID     INT IDENTITY(1,1) NOT NULL,
    ClinicName   VARCHAR(100)      NOT NULL,
    CONSTRAINT PK_Clinic            PRIMARY KEY (ClinicID),
    CONSTRAINT UQ_Clinic_ClinicName UNIQUE (ClinicName)              -- A2
);
GO

-- Vet: name, license, email, phone, hire date are required (R21).
-- Vets are never deleted; IsActive = 0 marks a vet who has left (R15, A15).
CREATE TABLE dbo.Vet (
    VetID          INT IDENTITY(1,1) NOT NULL,
    VetName        VARCHAR(100)      NOT NULL,
    LicenseNumber  VARCHAR(50)       NOT NULL,
    Email          VARCHAR(100)      NOT NULL,
    Phone          VARCHAR(25)       NOT NULL,
    HireDate       DATE              NOT NULL,
    IsActive       BIT               NOT NULL
        CONSTRAINT DF_Vet_IsActive DEFAULT (1),                       -- new vets are bookable
    CONSTRAINT PK_Vet               PRIMARY KEY (VetID),
    CONSTRAINT UQ_Vet_LicenseNumber UNIQUE (LicenseNumber),           -- A18
    CONSTRAINT UQ_Vet_Email         UNIQUE (Email),
    CONSTRAINT CK_Vet_Email         CHECK (Email LIKE '%_@_%._%')
);
GO

-- Specialty: may exist without any vet (A25).
CREATE TABLE dbo.Specialty (
    SpecialtyID    INT IDENTITY(1,1) NOT NULL,
    SpecialtyName  VARCHAR(100)      NOT NULL,
    CONSTRAINT PK_Specialty               PRIMARY KEY (SpecialtyID),
    CONSTRAINT UQ_Specialty_SpecialtyName UNIQUE (SpecialtyName)
);
GO

-- Owner (client): an individual or a shelter (R16, A12).
-- Name and phone are required because any owner can be the main contact (A13).
CREATE TABLE dbo.Owner (
    OwnerID    INT IDENTITY(1,1) NOT NULL,
    OwnerName  VARCHAR(100)      NOT NULL,
    OwnerType  VARCHAR(20)       NOT NULL
        CONSTRAINT DF_Owner_OwnerType DEFAULT ('Individual'),
    Phone      VARCHAR(25)       NOT NULL,
    CONSTRAINT PK_Owner           PRIMARY KEY (OwnerID),
    CONSTRAINT CK_Owner_OwnerType CHECK (OwnerType IN ('Individual', 'Shelter'))
);
GO

-- Pet: species list (R24), sex values and 'Unknown' defaults (A22),
-- optional / estimated birth date (R23, A14), unique microchip if recorded (R14).
CREATE TABLE dbo.Pet (
    PetID                 INT IDENTITY(1,1) NOT NULL,
    PetName               VARCHAR(100)      NOT NULL,
    Species               VARCHAR(20)       NOT NULL,
    Breed                 VARCHAR(100)      NOT NULL
        CONSTRAINT DF_Pet_Breed DEFAULT ('Unknown'),
    Sex                   VARCHAR(10)       NOT NULL
        CONSTRAINT DF_Pet_Sex DEFAULT ('Unknown'),
    BirthDate             DATE              NULL,                     -- NULL = unknown
    IsBirthDateEstimated  BIT               NOT NULL
        CONSTRAINT DF_Pet_IsBirthDateEstimated DEFAULT (0),
    MicrochipNumber       VARCHAR(50)       NULL,                     -- NULL = not chipped
    CONSTRAINT PK_Pet         PRIMARY KEY (PetID),
    CONSTRAINT CK_Pet_Species CHECK (Species IN ('Dog', 'Cat', 'Bird', 'Rabbit', 'Reptile', 'Other')),
    CONSTRAINT CK_Pet_Sex     CHECK (Sex IN ('Male', 'Female', 'Unknown')),
    -- a birth date cannot be in the future
    CONSTRAINT CK_Pet_BirthDate CHECK (BirthDate IS NULL OR BirthDate <= CAST(GETDATE() AS DATE)),
    -- a birth date can only be flagged as estimated if there is one (A14)
    CONSTRAINT CK_Pet_Estimated CHECK (BirthDate IS NOT NULL OR IsBirthDateEstimated = 0)
);
GO

-- No two pets can share a microchip number, but many pets have none (R14).
-- A plain UNIQUE constraint in SQL Server allows only ONE NULL, so a
-- filtered unique index is used instead.
CREATE UNIQUE INDEX UX_Pet_MicrochipNumber
    ON dbo.Pet (MicrochipNumber)
    WHERE MicrochipNumber IS NOT NULL;
GO

-- ServiceCategory: may exist without services (A26).
CREATE TABLE dbo.ServiceCategory (
    ServiceCategoryID    INT IDENTITY(1,1) NOT NULL,
    ServiceCategoryName  VARCHAR(100)      NOT NULL,
    CONSTRAINT PK_ServiceCategory      PRIMARY KEY (ServiceCategoryID),
    CONSTRAINT UQ_ServiceCategory_Name UNIQUE (ServiceCategoryName)
);
GO

-- Medication: the clinic's shared medication list (R26, A23).
CREATE TABLE dbo.Medication (
    MedicationID    INT IDENTITY(1,1) NOT NULL,
    MedicationName  VARCHAR(200)      NOT NULL,
    CONSTRAINT PK_Medication      PRIMARY KEY (MedicationID),
    CONSTRAINT UQ_Medication_Name UNIQUE (MedicationName)
);
GO

/* =====================================================================
   2. Tables that depend on the parents above
   ===================================================================== */

-- Service: one category and a non-negative current price (R9, A4).
-- CurrentPrice is the price for NEW charges only; what a client actually
-- paid is stored in AppointmentService.UnitPriceCharged (R17).
CREATE TABLE dbo.Service (
    ServiceID          INT IDENTITY(1,1) NOT NULL,
    ServiceCategoryID  INT               NOT NULL,
    ServiceName        VARCHAR(200)      NOT NULL,
    CurrentPrice       DECIMAL(10,2)     NOT NULL,
    CONSTRAINT PK_Service              PRIMARY KEY (ServiceID),
    CONSTRAINT FK_Service_Category     FOREIGN KEY (ServiceCategoryID)
        REFERENCES dbo.ServiceCategory (ServiceCategoryID),
    CONSTRAINT UQ_Service_ServiceName  UNIQUE (ServiceName),
    CONSTRAINT CK_Service_CurrentPrice CHECK (CurrentPrice >= 0)
);
GO

-- VetSpecialty: bridge for Vet M:N Specialty (R2).
CREATE TABLE dbo.VetSpecialty (
    VetID        INT NOT NULL,
    SpecialtyID  INT NOT NULL,
    CONSTRAINT PK_VetSpecialty           PRIMARY KEY (VetID, SpecialtyID),
    CONSTRAINT FK_VetSpecialty_Vet       FOREIGN KEY (VetID)
        REFERENCES dbo.Vet (VetID),
    CONSTRAINT FK_VetSpecialty_Specialty FOREIGN KEY (SpecialtyID)
        REFERENCES dbo.Specialty (SpecialtyID)
);
GO

-- PetOwner: bridge for Pet M:N Owner (R3, R4) with the main-contact flag (R5).
CREATE TABLE dbo.PetOwner (
    PetID          INT NOT NULL,
    OwnerID        INT NOT NULL,
    IsMainContact  BIT NOT NULL
        CONSTRAINT DF_PetOwner_IsMainContact DEFAULT (0),
    CONSTRAINT PK_PetOwner       PRIMARY KEY (PetID, OwnerID),
    CONSTRAINT FK_PetOwner_Pet   FOREIGN KEY (PetID)
        REFERENCES dbo.Pet (PetID),
    CONSTRAINT FK_PetOwner_Owner FOREIGN KEY (OwnerID)
        REFERENCES dbo.Owner (OwnerID)
);
GO

-- At most ONE main contact per pet (R5). "At least one" cannot be enforced
-- with a constraint, so it is enforced when owners are added (Part 4).
CREATE UNIQUE INDEX UX_PetOwner_OneMainContact
    ON dbo.PetOwner (PetID)
    WHERE IsMainContact = 1;
GO

-- Appointment: one pet, one vet, one clinic, a date/time, optional reason (R7, R25, A19).
CREATE TABLE dbo.Appointment (
    AppointmentID        INT IDENTITY(1,1) NOT NULL,
    ClinicID             INT               NOT NULL,
    VetID                INT               NOT NULL,
    PetID                INT               NOT NULL,
    AppointmentDateTime  DATETIME2(0)      NOT NULL,
    Reason               VARCHAR(255)      NULL,
    Status               VARCHAR(20)       NOT NULL
        CONSTRAINT DF_Appointment_Status DEFAULT ('Scheduled'),          -- A28
    CONSTRAINT PK_Appointment        PRIMARY KEY (AppointmentID),
    CONSTRAINT FK_Appointment_Clinic FOREIGN KEY (ClinicID)
        REFERENCES dbo.Clinic (ClinicID),
    CONSTRAINT FK_Appointment_Vet    FOREIGN KEY (VetID)
        REFERENCES dbo.Vet (VetID),
    CONSTRAINT FK_Appointment_Pet    FOREIGN KEY (PetID)
        REFERENCES dbo.Pet (PetID),
    -- four allowed statuses (R28)
    CONSTRAINT CK_Appointment_Status CHECK (Status IN ('Scheduled', 'Completed', 'Cancelled', 'No-show')),
    -- starts exactly on the hour or half hour (R18)
    CONSTRAINT CK_Appointment_StartTime CHECK (
        DATEPART(MINUTE, AppointmentDateTime) IN (0, 30)
        AND DATEPART(SECOND, AppointmentDateTime) = 0)
);
GO

-- No double-booking (R20, R29, A9): a vet, and a pet, can have only one
-- non-cancelled appointment at a given start time. Cancelled appointments
-- are excluded so a cancelled slot can be re-booked.
CREATE UNIQUE INDEX UX_Appointment_VetSlot
    ON dbo.Appointment (VetID, AppointmentDateTime)
    WHERE Status IN ('Scheduled', 'Completed', 'No-show');
GO

CREATE UNIQUE INDEX UX_Appointment_PetSlot
    ON dbo.Appointment (PetID, AppointmentDateTime)
    WHERE Status IN ('Scheduled', 'Completed', 'No-show');
GO

/* =====================================================================
   3. Tables that depend on Appointment
   ===================================================================== */

-- AppointmentService: bridge for Appointment M:N Service (R6).
-- Quantity covers the same service done twice in one visit (R8).
-- UnitPriceCharged freezes the price paid at the time (R17, A4).
CREATE TABLE dbo.AppointmentService (
    AppointmentID     INT           NOT NULL,
    ServiceID         INT           NOT NULL,
    Quantity          INT           NOT NULL
        CONSTRAINT DF_AppointmentService_Quantity DEFAULT (1),
    UnitPriceCharged  DECIMAL(10,2) NOT NULL,
    CONSTRAINT PK_AppointmentService             PRIMARY KEY (AppointmentID, ServiceID),
    CONSTRAINT FK_AppointmentService_Appointment FOREIGN KEY (AppointmentID)
        REFERENCES dbo.Appointment (AppointmentID),
    CONSTRAINT FK_AppointmentService_Service     FOREIGN KEY (ServiceID)
        REFERENCES dbo.Service (ServiceID),
    CONSTRAINT CK_AppointmentService_Quantity    CHECK (Quantity > 0),
    CONSTRAINT CK_AppointmentService_UnitPrice   CHECK (UnitPriceCharged >= 0)
);
GO

-- Prescription: one medication per row, many per appointment (R10, A6).
-- Dosage, quantity and refills are required (R27); quantity > 0, refills >= 0 (A8).
-- No price column: prescriptions are not charged separately (R19).
CREATE TABLE dbo.Prescription (
    PrescriptionID      INT IDENTITY(1,1) NOT NULL,
    AppointmentID       INT               NOT NULL,
    MedicationID        INT               NOT NULL,
    DosageInstructions  VARCHAR(255)      NOT NULL,
    Quantity            INT               NOT NULL,
    Refills             INT               NOT NULL
        CONSTRAINT DF_Prescription_Refills DEFAULT (0),
    CONSTRAINT PK_Prescription             PRIMARY KEY (PrescriptionID),
    CONSTRAINT FK_Prescription_Appointment FOREIGN KEY (AppointmentID)
        REFERENCES dbo.Appointment (AppointmentID),
    CONSTRAINT FK_Prescription_Medication  FOREIGN KEY (MedicationID)
        REFERENCES dbo.Medication (MedicationID),
    CONSTRAINT CK_Prescription_Quantity    CHECK (Quantity > 0),
    CONSTRAINT CK_Prescription_Refills     CHECK (Refills >= 0)
);
GO

-- Invoice: exactly one per completed appointment, billed to one owner (R11).
-- UNIQUE(AppointmentID) makes the Appointment-Invoice relationship 1:0..1.
-- The invoice date is the appointment date (A20); total and balance are
-- calculated from AppointmentService and Payment (A21), so not stored here.
CREATE TABLE dbo.Invoice (
    InvoiceID      INT IDENTITY(1,1) NOT NULL,
    AppointmentID  INT               NOT NULL,
    OwnerID        INT               NOT NULL,
    CONSTRAINT PK_Invoice             PRIMARY KEY (InvoiceID),
    CONSTRAINT UQ_Invoice_Appointment UNIQUE (AppointmentID),
    CONSTRAINT FK_Invoice_Appointment FOREIGN KEY (AppointmentID)
        REFERENCES dbo.Appointment (AppointmentID),
    CONSTRAINT FK_Invoice_Owner       FOREIGN KEY (OwnerID)
        REFERENCES dbo.Owner (OwnerID)
);
GO

-- Payment: one invoice, positive amount, one method (R12, R13, A3).
CREATE TABLE dbo.Payment (
    PaymentID      INT IDENTITY(1,1) NOT NULL,
    InvoiceID      INT               NOT NULL,
    PaymentAmount  DECIMAL(10,2)     NOT NULL,
    PaymentDate    DATE              NOT NULL
        CONSTRAINT DF_Payment_PaymentDate DEFAULT (CAST(GETDATE() AS DATE)),
    PaymentMethod  VARCHAR(25)       NOT NULL,
    CONSTRAINT PK_Payment         PRIMARY KEY (PaymentID),
    CONSTRAINT FK_Payment_Invoice FOREIGN KEY (InvoiceID)
        REFERENCES dbo.Invoice (InvoiceID),
    CONSTRAINT CK_Payment_Amount  CHECK (PaymentAmount > 0),
    CONSTRAINT CK_Payment_Method  CHECK (PaymentMethod IN ('Cash', 'Card', 'Pet Insurance'))
);
GO

/* =====================================================================
   Rules that a single-table constraint CANNOT enforce.
   These need data from another table (or "now"), so they belong in the
   booking / billing stored procedures in Part 4:
     - R15  inactive vets cannot be booked          (needs Vet.IsActive)
     - R31  new bookings must be in the future      (a CHECK on GETDATE()
            would also reject past appointments already in the history)
     - R11, A16  invoices only for completed appointments (needs Appointment.Status)
     - A29  invoice billed to one of the pet's owners (needs PetOwner)
     - R5   each pet has at least one main contact  (index above covers "at most one")
     - A17  payments cannot exceed the invoice balance (needs a SUM)
   ===================================================================== */

PRINT 'Riverbend Pet Clinic tables created.';
GO
