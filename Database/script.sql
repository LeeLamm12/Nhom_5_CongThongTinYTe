/* =====================================================================
   script.sql - Cổng thông tin y tế & hỗ trợ chẩn đoán hình ảnh AI
   SQL Server 2016+  ·  Dùng cho BTL Lập trình Web ASPX (đặc tả v2.1)
   Cách chạy: mở trong SSMS -> Execute (F5). Chạy lại được nhiều lần:
   script sẽ XÓA và TẠO LẠI CSDL ClinicDB.
   Mật khẩu của TẤT CẢ tài khoản demo: 123456
   (SHA256 CÓ SALT: hash = SHA256(PasswordSalt + mật khẩu), chữ hoa; C# phải băm cùng kiểu: xem Helper.Hash bên dưới)
   ===================================================================== */

USE master;
GO
IF DB_ID('ClinicDB') IS NOT NULL
BEGIN
    ALTER DATABASE ClinicDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ClinicDB;
END
GO
CREATE DATABASE ClinicDB;
GO
USE ClinicDB;
GO
SET QUOTED_IDENTIFIER ON;
GO

/* ---------------------------------------------------------------------
   1. TẠO BẢNG
   --------------------------------------------------------------------- */

-- Users: tài khoản đăng nhập (BR-01, BR-02, BR-33)
CREATE TABLE Users (
    UserId       INT IDENTITY(1,1) PRIMARY KEY,
    Email        NVARCHAR(100) NOT NULL,
    PasswordHash VARCHAR(64)   NOT NULL,
    PasswordSalt VARCHAR(36)   NOT NULL CONSTRAINT DF_Users_Salt DEFAULT '',
    FullName     NVARCHAR(100) NOT NULL,
    Role         VARCHAR(10)   NOT NULL,
    IsLocked     BIT           NOT NULL CONSTRAINT DF_Users_IsLocked DEFAULT 0,
    FailedLoginCount INT       NOT NULL CONSTRAINT DF_Users_Failed DEFAULT 0,   -- BR-33
    LockoutUntil DATETIME2(0)  NULL,                                            -- BR-33
    CONSTRAINT UQ_Users_Email UNIQUE (Email),
    CONSTRAINT CK_Users_Role CHECK (Role IN ('Patient','Doctor','Admin'))
);

-- Departments: danh mục khoa (BR-27)
CREATE TABLE Departments (
    DepartmentId INT IDENTITY(1,1) PRIMARY KEY,
    Name         NVARCHAR(100) NOT NULL,
    CONSTRAINT UQ_Departments_Name UNIQUE (Name)
);

-- Services: dịch vụ khám (BR-29)
CREATE TABLE Services (
    ServiceId   INT IDENTITY(1,1) PRIMARY KEY,
    Name        NVARCHAR(150)  NOT NULL,
    Description NVARCHAR(1000) NULL,
    Price       DECIMAL(12,0)  NOT NULL CONSTRAINT DF_Services_Price DEFAULT 0,
    IsActive    BIT            NOT NULL CONSTRAINT DF_Services_IsActive DEFAULT 1,
    CONSTRAINT UQ_Services_Name UNIQUE (Name),
    CONSTRAINT CK_Services_Price CHECK (Price >= 0)
);

-- Doctors: hồ sơ bác sĩ (BR-03, BR-31)
CREATE TABLE Doctors (
    DoctorId      INT IDENTITY(1,1) PRIMARY KEY,
    UserId        INT           NOT NULL,
    DepartmentId  INT           NOT NULL,
    Specialty     NVARCHAR(100) NOT NULL,
    LicenseNumber VARCHAR(30)   NOT NULL,
    AvatarPath    NVARCHAR(200) NULL,
    CONSTRAINT UQ_Doctors_UserId  UNIQUE (UserId),
    CONSTRAINT UQ_Doctors_License UNIQUE (LicenseNumber),
    CONSTRAINT FK_Doctors_Users       FOREIGN KEY (UserId)       REFERENCES Users(UserId),
    CONSTRAINT FK_Doctors_Departments FOREIGN KEY (DepartmentId) REFERENCES Departments(DepartmentId)
);

-- Patients: hồ sơ bệnh nhân
CREATE TABLE Patients (
    PatientId   INT IDENTITY(1,1) PRIMARY KEY,
    UserId      INT           NOT NULL,
    DateOfBirth DATE          NULL,
    Phone       VARCHAR(15)   NULL,
    Address     NVARCHAR(200) NULL,
    BloodType   VARCHAR(3)    NULL,
    CONSTRAINT UQ_Patients_UserId UNIQUE (UserId),
    CONSTRAINT FK_Patients_Users  FOREIGN KEY (UserId) REFERENCES Users(UserId),
    CONSTRAINT CK_Patients_BloodType CHECK (BloodType IS NULL OR BloodType IN ('A+','A-','B+','B-','AB+','AB-','O+','O-'))
);

-- Appointments: lịch hẹn (BR-05..BR-10, BR-21, BR-26)
CREATE TABLE Appointments (
    AppointmentId INT IDENTITY(1,1) PRIMARY KEY,
    PatientId     INT           NOT NULL,
    DoctorId      INT           NOT NULL,
    ServiceId     INT           NOT NULL,
    ScheduledAt   DATETIME2(0)  NOT NULL,
    Status        VARCHAR(20)   NOT NULL CONSTRAINT DF_Appt_Status DEFAULT 'Pending',
    Notes         NVARCHAR(500) NULL,
    CancelReason  NVARCHAR(300) NULL,
    CancelledBy   VARCHAR(10)   NULL,
    CONSTRAINT FK_Appt_Patients FOREIGN KEY (PatientId) REFERENCES Patients(PatientId),
    CONSTRAINT FK_Appt_Doctors  FOREIGN KEY (DoctorId)  REFERENCES Doctors(DoctorId),
    CONSTRAINT FK_Appt_Services FOREIGN KEY (ServiceId) REFERENCES Services(ServiceId),
    CONSTRAINT CK_Appt_Status      CHECK (Status IN ('Pending','Confirmed','Completed','Cancelled')),
    CONSTRAINT CK_Appt_CancelledBy CHECK (CancelledBy IS NULL OR CancelledBy IN ('Patient','Doctor','System')),
    CONSTRAINT CK_Appt_Cancel CHECK (
        (Status = 'Cancelled' AND CancelledBy IS NOT NULL)
        OR (Status <> 'Cancelled' AND CancelledBy IS NULL))
);

-- BR-21: chống đặt trùng khi nhiều người đặt cùng lúc (chỉ mục duy nhất có điều kiện)
CREATE UNIQUE INDEX UX_Appt_Doctor_Slot  ON Appointments (DoctorId,  ScheduledAt) WHERE Status <> 'Cancelled';
CREATE UNIQUE INDEX UX_Appt_Patient_Slot ON Appointments (PatientId, ScheduledAt) WHERE Status <> 'Cancelled';

-- MedicalRecords: bệnh án, tối đa 1 bệnh án / lịch hẹn (BR-11, BR-12)
CREATE TABLE MedicalRecords (
    RecordId       INT IDENTITY(1,1) PRIMARY KEY,
    AppointmentId  INT            NOT NULL,
    DiagnosisNotes NVARCHAR(2000) NULL,
    Prescription   NVARCHAR(2000) NULL,
    CreatedAt      DATETIME2(0)   NOT NULL CONSTRAINT DF_MR_CreatedAt DEFAULT GETDATE(),
    UpdatedAt      DATETIME2(0)   NULL,
    IsLocked       BIT            NOT NULL CONSTRAINT DF_MR_IsLocked DEFAULT 0,
    CONSTRAINT UQ_MR_Appointment UNIQUE (AppointmentId),
    CONSTRAINT FK_MR_Appointments FOREIGN KEY (AppointmentId) REFERENCES Appointments(AppointmentId)
);

-- DiagnosticScans: lượt chẩn đoán ảnh + kết quả AI (BR-14..BR-17)
CREATE TABLE DiagnosticScans (
    ScanId           INT IDENTITY(1,1) PRIMARY KEY,
    RecordId         INT            NOT NULL,
    ImagePath        NVARCHAR(200)  NOT NULL,
    AiLabel          NVARCHAR(100)  NOT NULL,
    Confidence       FLOAT          NOT NULL,
    Status           VARCHAR(20)    NOT NULL CONSTRAINT DF_Scan_Status DEFAULT 'PendingReview',
    DoctorConclusion NVARCHAR(1000) NULL,
    RejectReason     NVARCHAR(500)  NULL,
    ScannedAt        DATETIME2(0)   NOT NULL CONSTRAINT DF_Scan_ScannedAt DEFAULT GETDATE(),
    ReviewedAt       DATETIME2(0)   NULL,
    CONSTRAINT FK_Scan_MR FOREIGN KEY (RecordId) REFERENCES MedicalRecords(RecordId),
    CONSTRAINT CK_Scan_Confidence CHECK (Confidence BETWEEN 0 AND 1),
    CONSTRAINT CK_Scan_Label      CHECK (LEN(LTRIM(AiLabel)) > 0),
    CONSTRAINT CK_Scan_Status     CHECK (Status IN ('PendingReview','Approved','Rejected')),
    CONSTRAINT CK_Scan_Review CHECK (
        (Status = 'Approved' AND DoctorConclusion IS NOT NULL)
        OR (Status = 'Rejected' AND RejectReason IS NOT NULL)
        OR Status = 'PendingReview')
);

-- News: tin tức (BR-30)
CREATE TABLE News (
    NewsId       INT IDENTITY(1,1) PRIMARY KEY,
    Title        NVARCHAR(200) NOT NULL,
    Summary      NVARCHAR(500) NULL,
    Content      NVARCHAR(MAX) NOT NULL,
    PostedAt     DATETIME2(0)  NOT NULL CONSTRAINT DF_News_PostedAt DEFAULT GETDATE(),
    AuthorUserId INT           NOT NULL,
    CONSTRAINT FK_News_Users FOREIGN KEY (AuthorUserId) REFERENCES Users(UserId)
);
GO

/* ---------------------------------------------------------------------
   2. DỮ LIỆU MẪU (toàn bộ là dữ liệu giả)
   Lưu ý: chạy trong MỘT batch (không có GO ở giữa) vì dùng biến.
   Thứ tự thêm quyết định ID: Users 1=Admin, 2-5=bác sĩ, 6-10=bệnh nhân.
   --------------------------------------------------------------------- */
DECLARE @pw VARCHAR(64) = 'tam';  -- giá trị tạm, được thay bằng hash có salt ngay sau khi thêm Users
DECLARE @t  DATE        = CAST(GETDATE() AS DATE);

INSERT INTO Users (Email, PasswordHash, FullName, Role) VALUES
 ('admin@clinic.vn', @pw, N'Quản trị viên',        'Admin'),    -- 1
 ('bs1@clinic.vn',   @pw, N'BS. Nguyễn Văn An',    'Doctor'),   -- 2
 ('bs2@clinic.vn',   @pw, N'BS. Trần Thị Bình',    'Doctor'),   -- 3
 ('bs3@clinic.vn',   @pw, N'BS. Lê Minh Châu',     'Doctor'),   -- 4
 ('bs4@clinic.vn',   @pw, N'BS. Phạm Quốc Dũng',   'Doctor'),   -- 5
 ('bn1@clinic.vn',   @pw, N'Võ Thị Lan',           'Patient'),  -- 6
 ('bn2@clinic.vn',   @pw, N'Đỗ Văn Hùng',          'Patient'),  -- 7
 ('bn3@clinic.vn',   @pw, N'Huỳnh Thị Mai',        'Patient'),  -- 8
 ('bn4@clinic.vn',   @pw, N'Lâm Quốc Khánh',       'Patient'),  -- 9
 ('bn5@clinic.vn',   @pw, N'Trương Ngọc Yến',      'Patient');  -- 10

-- Salt riêng cho từng tài khoản, rồi băm: SHA256(salt + '123456'), chữ hoa (BR-02)
UPDATE Users SET PasswordSalt = CONVERT(VARCHAR(36), NEWID());
UPDATE Users SET PasswordHash = CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', PasswordSalt + '123456'), 2);

INSERT INTO Departments (Name) VALUES
 (N'Nội tổng quát'),          -- 1
 (N'Tim mạch'),               -- 2
 (N'Chẩn đoán hình ảnh');     -- 3

INSERT INTO Services (Name, Description, Price, IsActive) VALUES
 (N'Khám tổng quát',        N'Khám sức khỏe tổng quát, tư vấn ban đầu.',                    150000, 1), -- 1
 (N'Khám tim mạch',         N'Khám, đo huyết áp, tầm soát bệnh lý tim mạch.',               250000, 1), -- 2
 (N'Chụp X-quang ngực',     N'Chụp X-quang ngực thẳng, có AI hỗ trợ sàng lọc.',             200000, 1), -- 3
 (N'Tư vấn dinh dưỡng',     N'Tư vấn chế độ ăn phù hợp tình trạng sức khỏe.',               100000, 1), -- 4
 (N'Khám da liễu (tạm ẩn)', N'Dịch vụ đang tạm ngưng, dùng để kiểm thử BR-29.',             180000, 0); -- 5

INSERT INTO Doctors (UserId, DepartmentId, Specialty, LicenseNumber) VALUES
 (2, 1, N'Nội tổng quát',        'CCHN-0001'),  -- DoctorId 1
 (3, 2, N'Tim mạch',             'CCHN-0002'),  -- 2
 (4, 3, N'Chẩn đoán hình ảnh',   'CCHN-0003'),  -- 3
 (5, 3, N'X-quang lồng ngực',    'CCHN-0004');  -- 4

INSERT INTO Patients (UserId, DateOfBirth, Phone, Address, BloodType) VALUES
 (6,  '1995-03-12', '0901000001', N'Cao Lãnh, Đồng Tháp',  'O+'),  -- PatientId 1
 (7,  '1988-07-25', '0901000002', N'Sa Đéc, Đồng Tháp',    'A+'),  -- 2
 (8,  '2001-11-02', '0901000003', N'Cao Lãnh, Đồng Tháp',  'B+'),  -- 3
 (9,  '1979-01-30', '0901000004', N'Lấp Vò, Đồng Tháp',    NULL),  -- 4
 (10, '1993-09-18', '0901000005', N'Châu Thành, Đồng Tháp','AB+'); -- 5

-- Lịch hẹn: giờ tính theo ngày hiện tại để luôn có lịch "tương lai"
-- (phút: 480=08:00, 510=08:30, 540=09:00, 570=09:30, 600=10:00, 810=13:30, 840=14:00, 900=15:00)
INSERT INTO Appointments (PatientId, DoctorId, ServiceId, ScheduledAt, Status, Notes, CancelReason, CancelledBy) VALUES
 (1, 1, 1, DATEADD(MINUTE, 540, CAST(DATEADD(DAY,-3,@t) AS DATETIME2(0))), 'Completed', N'Đau đầu kéo dài', NULL, NULL),                                   -- 1
 (2, 3, 3, DATEADD(MINUTE, 600, CAST(DATEADD(DAY,-2,@t) AS DATETIME2(0))), 'Completed', N'Ho kéo dài 2 tuần', NULL, NULL),                                -- 2
 (3, 1, 1, DATEADD(MINUTE, 840, CAST(DATEADD(DAY,-1,@t) AS DATETIME2(0))), 'Confirmed', N'Mệt mỏi, khó thở nhẹ', NULL, NULL),                             -- 3
 (4, 2, 2, DATEADD(MINUTE, 540, CAST(DATEADD(DAY, 1,@t) AS DATETIME2(0))), 'Pending',   N'Hồi hộp, đau ngực', NULL, NULL),                                -- 4
 (5, 2, 2, DATEADD(MINUTE, 570, CAST(DATEADD(DAY, 1,@t) AS DATETIME2(0))), 'Confirmed', N'Kiểm tra huyết áp', NULL, NULL),                                -- 5
 (1, 1, 1, DATEADD(MINUTE, 510, CAST(DATEADD(DAY, 2,@t) AS DATETIME2(0))), 'Pending',   N'Tái khám', NULL, NULL),                                         -- 6
 (2, 1, 1, DATEADD(MINUTE, 810, CAST(DATEADD(DAY,-5,@t) AS DATETIME2(0))), 'Cancelled', NULL, N'Bận việc đột xuất', 'Patient'),                           -- 7
 (3, 4, 3, DATEADD(MINUTE, 900, CAST(DATEADD(DAY, 3,@t) AS DATETIME2(0))), 'Confirmed', N'Chụp ngực định kỳ', NULL, NULL),                                -- 8
 (4, 3, 3, DATEADD(MINUTE, 480, CAST(DATEADD(DAY,-1,@t) AS DATETIME2(0))), 'Cancelled', NULL, N'Bác sĩ bận hội chẩn', 'Doctor'),                       -- 9
 (5, 1, 4, DATEADD(MINUTE, 600, CAST(DATEADD(DAY, 1,@t) AS DATETIME2(0))), 'Pending',   N'Muốn tư vấn ăn uống', NULL, NULL);                              -- 10

-- Bệnh án: 1,2 đã khóa (lịch Completed); 3 chưa khóa (lịch Confirmed)
INSERT INTO MedicalRecords (AppointmentId, DiagnosisNotes, Prescription, IsLocked) VALUES
 (1, N'Đau đầu do căng thẳng, huyết áp bình thường.',        N'Paracetamol 500mg, nghỉ ngơi.', 1),  -- RecordId 1
 (2, N'Ho kéo dài, nghi viêm phổi. Đã chụp X-quang ngực.', N'Thuốc long đờm, tái khám sau 7 ngày.', 1), -- 2
 (3, N'Mệt mỏi, khó thở nhẹ khi gắng sức. Cần chụp X-quang.', NULL, 0);                               -- 3

-- Lượt chẩn đoán: Approved + Rejected (record 2, để kiểm thử BR-17) và PendingReview (record 3, để demo duyệt)
INSERT INTO DiagnosticScans (RecordId, ImagePath, AiLabel, Confidence, Status, DoctorConclusion, RejectReason, ReviewedAt) VALUES
 (2, '~/Uploads/mau_xquang_1.png', N'Nghi viêm phổi', 0.91, 'Approved', N'Có đám mờ nhẹ đáy phổi phải, phù hợp viêm phổi giai đoạn sớm.', NULL, GETDATE()),
 (2, '~/Uploads/mau_xquang_2.png', N'Nghi tràn dịch màng phổi', 0.64, 'Rejected', NULL, N'Ảnh mờ, kết quả AI không đáng tin.', GETDATE()),
 (3, '~/Uploads/mau_xquang_3.png', N'Bình thường', 0.78, 'PendingReview', NULL, NULL, NULL);

INSERT INTO News (Title, Summary, Content, AuthorUserId) VALUES
 (N'Khai trương hệ thống đặt lịch khám trực tuyến',
  N'Bệnh nhân có thể đặt lịch khám ngay tại nhà.',
  N'Từ hôm nay, phòng khám triển khai hệ thống đặt lịch trực tuyến. Bệnh nhân chọn dịch vụ, bác sĩ và khung giờ phù hợp mà không cần đến quầy.', 1),
 (N'AI hỗ trợ sàng lọc ảnh X-quang ngực',
  N'Bác sĩ vẫn là người quyết định cuối cùng.',
  N'Hệ thống cung cấp gợi ý dự đoán từ AI cho ảnh X-quang. Kết quả chỉ mang tính tham khảo và phải được bác sĩ phụ trách duyệt trước khi hiển thị cho bệnh nhân.', 1),
 (N'5 thói quen tốt cho sức khỏe tim mạch',
  N'Ăn uống, vận động và ngủ đủ giấc.',
  N'Duy trì chế độ ăn ít muối, vận động ít nhất 30 phút mỗi ngày, ngủ đủ giấc và kiểm tra huyết áp định kỳ.', 1);
GO

/* ---------------------------------------------------------------------
   3. KIỂM TRA NHANH (chạy sau khi tạo xong)
   --------------------------------------------------------------------- */
SELECT 'Users' AS Bang, COUNT(*) AS SoDong FROM Users UNION ALL
SELECT 'Departments', COUNT(*) FROM Departments UNION ALL
SELECT 'Services', COUNT(*) FROM Services UNION ALL
SELECT 'Doctors', COUNT(*) FROM Doctors UNION ALL
SELECT 'Patients', COUNT(*) FROM Patients UNION ALL
SELECT 'Appointments', COUNT(*) FROM Appointments UNION ALL
SELECT 'MedicalRecords', COUNT(*) FROM MedicalRecords UNION ALL
SELECT 'DiagnosticScans', COUNT(*) FROM DiagnosticScans UNION ALL
SELECT 'News', COUNT(*) FROM News;   -- kỳ vọng: 10, 3, 5, 4, 5, 10, 3, 3, 3
GO

/* ---------------------------------------------------------------------
   4. GHI CHÚ CHO C# (App_Code/Helper.cs) - băm khớp với script
   ---------------------------------------------------------------------
   using System.Security.Cryptography; using System.Text;
   public static string Hash(string salt, string password)
   {
       using (var sha = SHA256.Create())
       {
           byte[] b = sha.ComputeHash(Encoding.UTF8.GetBytes(salt + password));
           var sb = new StringBuilder();
           foreach (byte x in b) sb.Append(x.ToString("X2")); // chữ hoa, 64 ký tự
           return sb.ToString();
       }
   }
   Đăng ký:    salt = Guid.NewGuid().ToString();  hash = Helper.Hash(salt, matKhau);  lưu cả hai.
   Đăng nhập:  so sánh Helper.Hash(user.PasswordSalt, matKhauNhap) với user.PasswordHash.
   Salt trong script là Guid (36 ký tự ASCII) nên SQL Server và C# cho cùng kết quả.
   ===================================================================== */
