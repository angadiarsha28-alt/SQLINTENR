IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'AICertificateVerificationPortal')
BEGIN
    CREATE DATABASE AICertificateVerificationPortal;
END
GO

USE AICertificateVerificationPortal;
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Users]') AND type in (N'U'))
BEGIN
CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    PhoneNumber VARCHAR(15),
    CreatedDate DATETIME DEFAULT GETDATE()
);
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Certificates]') AND type in (N'U'))
BEGIN
CREATE TABLE Certificates (
    CertificateID INT IDENTITY(1,1) PRIMARY KEY,
    CertificateNumber VARCHAR(50) UNIQUE NOT NULL,
    CandidateName VARCHAR(100) NOT NULL,
    CourseName VARCHAR(100) NOT NULL,
    IssueDate DATE,
    UploadedDate DATETIME DEFAULT GETDATE(),
    AIValidationStatus VARCHAR(20) DEFAULT 'Pending',
    UserID INT,
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[VerificationLogs]') AND type in (N'U'))
BEGIN
CREATE TABLE VerificationLogs (
    VerificationID INT IDENTITY(1,1) PRIMARY KEY,
    CertificateID INT,
    VerifiedBy VARCHAR(100),
    VerificationDate DATETIME DEFAULT GETDATE(),
    Status VARCHAR(20),
    FOREIGN KEY (CertificateID) REFERENCES Certificates(CertificateID)
);
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[Reports]') AND type in (N'U'))
BEGIN
CREATE TABLE Reports (
    ReportID INT IDENTITY(1,1) PRIMARY KEY,
    CertificateID INT,
    ReportType VARCHAR(50),
    GeneratedDate DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (CertificateID) REFERENCES Certificates(CertificateID)
);
END

IF NOT EXISTS (SELECT 1 FROM Users WHERE Email IN ('varsha@gmail.com', 'naveen@gmail.com'))
BEGIN
INSERT INTO Users
(FullName, Email, PhoneNumber)
VALUES
('Angadi Varsha', 'varsha@gmail.com', '9876543210'),
('Naveen Kumar', 'naveen@gmail.com', '9876543211');
END

IF NOT EXISTS (SELECT 1 FROM Certificates WHERE CertificateNumber IN ('CERT001', 'CERT002'))
BEGIN
INSERT INTO Certificates
(
CertificateNumber,
CandidateName,
CourseName,
IssueDate,
AIValidationStatus,
UserID
)
VALUES
(
'CERT001',
'Angadi Varsha',
'Java Full Stack',
'2026-05-20',
'Genuine',
1
),
(
'CERT002',
'Naveen Kumar',
'Python Development',
'2026-05-22',
'Pending',
2
);
END

IF NOT EXISTS (SELECT 1 FROM VerificationLogs WHERE CertificateID = 1 AND VerifiedBy = 'Admin')
BEGIN
INSERT INTO VerificationLogs
(
CertificateID,
VerifiedBy,
Status
)
VALUES
(
1,
'Admin',
'Verified'
);
END

IF NOT EXISTS (SELECT 1 FROM Reports WHERE CertificateID = 1 AND ReportType = 'Certificate Verification Report')
BEGIN
INSERT INTO Reports
(
CertificateID,
ReportType
)
VALUES
(
1,
'Certificate Verification Report'
);
END

SELECT * FROM Users;

SELECT * FROM Certificates;

SELECT * FROM VerificationLogs;

SELECT * FROM Reports;

SELECT
    U.FullName,
    U.Email,
    U.PhoneNumber,
    C.CertificateNumber,
    C.CourseName,
    C.IssueDate,
    C.UploadedDate,
    C.AIValidationStatus,
    V.VerifiedBy,
    V.Status,
    R.ReportType
FROM Users U
LEFT JOIN Certificates C
ON U.UserID = C.UserID
LEFT JOIN VerificationLogs V
ON C.CertificateID = V.CertificateID
LEFT JOIN Reports R
ON C.CertificateID = R.CertificateID;