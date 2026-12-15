/* =====================================================================
   script.sql - Cổng thông tin y tế & hỗ trợ chẩn đoán hình ảnh AI
   SQL Server 2016+  ·  Dùng cho BTL Lập trình Web ASPX (đặc tả v2.1)
   Cách chạy: mở trong SSMS -> Execute (F5). Chạy lại được nhiều lần:
   script sẽ XÓA và TẠO LẠI CSDL ClinicDB.
   Mật khẩu của TẤT CẢ tài khoản demo: 123456
   (SHA256 CÓ SALT: hash = SHA256(PasswordSalt + mật khẩu), chữ hoa; C# phải băm cùng kiểu: xem Helper.Hash bên dưới)
   Ảnh X-quang mẫu: ~/Uploads/X-Ray1.png ... X-Ray5.png (đặt 5 file này vào thư mục Uploads)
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
    Category    NVARCHAR(50)   NULL,   -- loại dịch vụ (Khám bệnh, Chẩn đoán hình ảnh, ...)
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
 ('admin@gmail.com', @pw, N'Quản trị viên',        'Admin'),    -- 1
 ('nguyenvanan@gmail.com',   @pw, N'BS. Nguyễn Văn An',    'Doctor'),   -- 2
 ('tranthibinh@gmail.com',   @pw, N'BS. Trần Thị Bình',    'Doctor'),   -- 3
 ('leminhchau@gmail.com',   @pw, N'BS. Lê Minh Châu',     'Doctor'),   -- 4
 ('phamquocdung@gmail.com',   @pw, N'BS. Phạm Quốc Dũng',   'Doctor'),   -- 5
 ('vothilan@gmail.com',   @pw, N'Võ Thị Lan',           'Patient'),  -- 6
 ('dovanhung@gmail.com',   @pw, N'Đỗ Văn Hùng',          'Patient'),  -- 7
 ('huynhthimai@gmail.com',   @pw, N'Huỳnh Thị Mai',        'Patient'),  -- 8
 ('lamquockhanh@gmail.com',   @pw, N'Lâm Quốc Khánh',       'Patient'),  -- 9
 ('truongngocyen@gmail.com',   @pw, N'Trương Ngọc Yến',      'Patient');  -- 10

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

-- Lượt chẩn đoán (ảnh X-Ray1..X-Ray5):
--   record 2: Approved (X-Ray1) + Rejected (X-Ray2) -> kiểm thử BR-17
--   record 3: 3 lượt PendingReview (X-Ray3, X-Ray4, X-Ray5) -> demo bác sĩ duyệt / từ chối
INSERT INTO DiagnosticScans (RecordId, ImagePath, AiLabel, Confidence, Status, DoctorConclusion, RejectReason, ReviewedAt) VALUES
 (2, '~/Uploads/X-Ray1.png', N'Nghi viêm phổi', 0.91, 'Approved', N'Có đám mờ nhẹ đáy phổi phải, phù hợp viêm phổi giai đoạn sớm.', NULL, GETDATE()),
 (2, '~/Uploads/X-Ray2.png', N'Nghi tràn dịch màng phổi', 0.64, 'Rejected', NULL, N'Ảnh mờ, kết quả AI không đáng tin.', GETDATE()),
 (3, '~/Uploads/X-Ray3.png', N'Bình thường', 0.78, 'PendingReview', NULL, NULL, NULL),
 (3, '~/Uploads/X-Ray4.png', N'Nghi tràn dịch màng phổi', 0.69, 'PendingReview', NULL, NULL, NULL),
 (3, '~/Uploads/X-Ray5.png', N'Nghi viêm phổi', 0.83, 'PendingReview', NULL, NULL, NULL);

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
   2b. DỮ LIỆU MẪU BỔ SUNG (nhiều khoa, bác sĩ, bệnh nhân, dịch vụ, lịch hẹn ~1 năm)
   Mật khẩu mọi tài khoản mới: 123456. Chạy trong MỘT batch riêng.
   --------------------------------------------------------------------- */
DECLARE @t DATE = CAST(GETDATE() AS DATE);

/* ---------- 1. Khoa ---------- */
INSERT INTO Departments (Name) VALUES
 (N'Nhi khoa'), (N'Tai mũi họng'), (N'Da liễu'), (N'Mắt'), (N'Xét nghiệm');

/* ---------- 2. Dịch vụ: gán loại cho 5 dịch vụ cũ + thêm dịch vụ mới ---------- */
UPDATE Services SET Category = N'Khám bệnh'          WHERE Name IN (N'Khám tổng quát', N'Khám tim mạch', N'Khám da liễu (tạm ẩn)');
UPDATE Services SET Category = N'Chẩn đoán hình ảnh' WHERE Name = N'Chụp X-quang ngực';
UPDATE Services SET Category = N'Tư vấn'             WHERE Name = N'Tư vấn dinh dưỡng';

INSERT INTO Services (Name, Description, Price, IsActive, Category) VALUES
 (N'Khám nhi',                  N'Khám sức khỏe, theo dõi tăng trưởng cho trẻ em.',                   180000, 1, N'Khám bệnh'),
 (N'Khám tai mũi họng',         N'Khám và nội soi tai mũi họng cơ bản.',                              200000, 1, N'Khám bệnh'),
 (N'Khám da liễu',              N'Khám các bệnh lý về da, tóc và móng.',                              180000, 1, N'Khám bệnh'),
 (N'Khám mắt',                  N'Đo thị lực, khám mắt tổng quát, tầm soát tật khúc xạ.',             170000, 1, N'Khám bệnh'),
 (N'Chụp X-quang xương khớp',   N'Chụp X-quang cột sống, khớp gối, khớp vai.',                        220000, 1, N'Chẩn đoán hình ảnh'),
 (N'Siêu âm bụng tổng quát',    N'Siêu âm gan, mật, tụy, lách, thận.',                                180000, 1, N'Chẩn đoán hình ảnh'),
 (N'Siêu âm tim',               N'Đánh giá cấu trúc và chức năng tim.',                               320000, 1, N'Chẩn đoán hình ảnh'),
 (N'Siêu âm tuyến giáp',        N'Siêu âm tuyến giáp và vùng cổ.',                                    170000, 1, N'Chẩn đoán hình ảnh'),
 (N'Xét nghiệm máu tổng quát',  N'Công thức máu, chức năng gan thận cơ bản.',                         250000, 1, N'Xét nghiệm'),
 (N'Xét nghiệm đường huyết',    N'Đo đường huyết lúc đói, tầm soát tiểu đường.',                       80000, 1, N'Xét nghiệm'),
 (N'Xét nghiệm mỡ máu',         N'Cholesterol, triglyceride, HDL, LDL.',                              150000, 1, N'Xét nghiệm'),
 (N'Xét nghiệm nước tiểu',      N'Tổng phân tích nước tiểu 10 thông số.',                              90000, 1, N'Xét nghiệm'),
 (N'Tư vấn tim mạch',           N'Tư vấn kiểm soát huyết áp và yếu tố nguy cơ tim mạch.',             150000, 1, N'Tư vấn'),
 (N'Tư vấn tâm lý',             N'Tư vấn giảm căng thẳng, rối loạn giấc ngủ.',                        200000, 1, N'Tư vấn'),
 (N'Tiêm phòng cúm mùa',        N'Tiêm vắc-xin cúm mùa cho người lớn và trẻ em.',                     300000, 1, N'Tiêm chủng'),
 (N'Tiêm phòng viêm gan B',     N'Tiêm vắc-xin viêm gan B theo phác đồ.',                             250000, 1, N'Tiêm chủng'),
 (N'Gói sức khỏe cơ bản',       N'Khám tổng quát, xét nghiệm máu, nước tiểu, X-quang ngực.',          650000, 1, N'Gói khám'),
 (N'Gói tầm soát tim mạch',     N'Khám tim mạch, điện tâm đồ, siêu âm tim, mỡ máu.',                  900000, 1, N'Gói khám'),
 (N'Gói khám người cao tuổi',   N'Khám tổng quát, đường huyết, mỡ máu, huyết áp, xương khớp.',        800000, 1, N'Gói khám');

/* ---------- 3. Tài khoản: bác sĩ (bs5..bs12) và bệnh nhân (bn6..bn25) ---------- */
INSERT INTO Users (Email, PasswordHash, FullName, Role) VALUES
 ('hoangthingoc@gmail.com',  'tam', N'BS. Hoàng Thị Ngọc',     'Doctor'),
 ('dangminhtuan@gmail.com',  'tam', N'BS. Đặng Minh Tuấn',     'Doctor'),
 ('buithanhha@gmail.com',  'tam', N'BS. Bùi Thanh Hà',       'Doctor'),
 ('vuquanghuy@gmail.com',  'tam', N'BS. Vũ Quang Huy',       'Doctor'),
 ('ngothithu@gmail.com',  'tam', N'BS. Ngô Thị Thu',        'Doctor'),
 ('lyhoangnam@gmail.com', 'tam', N'BS. Lý Hoàng Nam',       'Doctor'),
 ('phanthihong@gmail.com', 'tam', N'BS. Phan Thị Hồng',      'Doctor'),
 ('dinhvanphuc@gmail.com', 'tam', N'BS. Đinh Văn Phúc',      'Doctor');

INSERT INTO Users (Email, PasswordHash, FullName, Role) VALUES
 ('nguyenthihoa@gmail.com',  'tam', N'Nguyễn Thị Hoa',     'Patient'),
 ('tranvanlong@gmail.com',  'tam', N'Trần Văn Long',      'Patient'),
 ('lethithao@gmail.com',  'tam', N'Lê Thị Thảo',        'Patient'),
 ('phamminhtam@gmail.com',  'tam', N'Phạm Minh Tâm',      'Patient'),
 ('hothikimngan@gmail.com', 'tam', N'Hồ Thị Kim Ngân',    'Patient'),
 ('duongvanthinh@gmail.com', 'tam', N'Dương Văn Thịnh',    'Patient'),
 ('caothibich@gmail.com', 'tam', N'Cao Thị Bích',       'Patient'),
 ('maiquocviet@gmail.com', 'tam', N'Mai Quốc Việt',      'Patient'),
 ('tathiphuong@gmail.com', 'tam', N'Tạ Thị Phương',      'Patient'),
 ('luongvanduc@gmail.com', 'tam', N'Lương Văn Đức',      'Patient'),
 ('chauthidiem@gmail.com', 'tam', N'Châu Thị Diễm',      'Patient'),
 ('nguyenhuuphuoc@gmail.com', 'tam', N'Nguyễn Hữu Phước',   'Patient'),
 ('vothicamtu@gmail.com', 'tam', N'Võ Thị Cẩm Tú',      'Patient'),
 ('doanminhkhoa@gmail.com', 'tam', N'Đoàn Minh Khoa',     'Patient'),
 ('trinhthianh@gmail.com', 'tam', N'Trịnh Thị Ánh',      'Patient'),
 ('lamvansang@gmail.com', 'tam', N'Lâm Văn Sang',       'Patient'),
 ('quachthinhan@gmail.com', 'tam', N'Quách Thị Nhàn',     'Patient'),
 ('thaibaolong@gmail.com', 'tam', N'Thái Bảo Long',      'Patient'),
 ('kimthixuan@gmail.com', 'tam', N'Kim Thị Xuân',       'Patient'),
 ('havanthanh@gmail.com', 'tam', N'Hà Văn Thành',       'Patient');

-- Salt riêng + băm cho tài khoản mới (tài khoản cũ đã có salt)
UPDATE Users SET PasswordSalt = CONVERT(VARCHAR(36), NEWID()) WHERE PasswordSalt = '';
UPDATE Users SET PasswordHash = CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', PasswordSalt + '123456'), 2) WHERE PasswordHash = 'tam';

/* ---------- 4. Hồ sơ bác sĩ và bệnh nhân ---------- */
INSERT INTO Doctors (UserId, DepartmentId, Specialty, LicenseNumber)
SELECT u.UserId, d.DepartmentId, v.Specialty, v.License
FROM (VALUES
 ('hoangthingoc@gmail.com',  N'Nhi khoa',      N'Nhi tổng quát',          'CCHN-0005'),
 ('dangminhtuan@gmail.com',  N'Nhi khoa',      N'Hô hấp nhi',             'CCHN-0006'),
 ('buithanhha@gmail.com',  N'Tai mũi họng',  N'Tai mũi họng',           'CCHN-0007'),
 ('vuquanghuy@gmail.com',  N'Da liễu',       N'Da liễu thẩm mỹ',        'CCHN-0008'),
 ('ngothithu@gmail.com',  N'Mắt',           N'Nhãn khoa',              'CCHN-0009'),
 ('lyhoangnam@gmail.com', N'Xét nghiệm',    N'Xét nghiệm huyết học',   'CCHN-0010'),
 ('phanthihong@gmail.com', N'Tim mạch',      N'Tăng huyết áp',          'CCHN-0011'),
 ('dinhvanphuc@gmail.com', N'Nội tổng quát', N'Nội tiết - Đái tháo đường', 'CCHN-0012')
) AS v(Email, Dept, Specialty, License)
JOIN Users u ON u.Email = v.Email
JOIN Departments d ON d.Name = v.Dept;

INSERT INTO Patients (UserId, DateOfBirth, Phone, Address, BloodType)
SELECT u.UserId, v.Dob, v.Phone, v.Addr, v.Blood
FROM (VALUES
 ('nguyenthihoa@gmail.com',  CAST('1990-02-14' AS DATE), '0901000006', N'Cao Lãnh, Đồng Tháp',   'A+'),
 ('tranvanlong@gmail.com',  CAST('1985-06-03' AS DATE), '0901000007', N'Sa Đéc, Đồng Tháp',     'O+'),
 ('lethithao@gmail.com',  CAST('1998-12-21' AS DATE), '0901000008', N'Cao Lãnh, Đồng Tháp',   'B+'),
 ('phamminhtam@gmail.com',  CAST('1972-04-09' AS DATE), '0901000009', N'Lai Vung, Đồng Tháp',   'O-'),
 ('hothikimngan@gmail.com', CAST('2003-08-30' AS DATE), '0901000010', N'Tháp Mười, Đồng Tháp',  'A+'),
 ('duongvanthinh@gmail.com', CAST('1965-11-11' AS DATE), '0901000011', N'Hồng Ngự, Đồng Tháp',   'B-'),
 ('caothibich@gmail.com', CAST('1992-05-27' AS DATE), '0901000012', N'Cao Lãnh, Đồng Tháp',   'AB+'),
 ('maiquocviet@gmail.com', CAST('1980-09-15' AS DATE), '0901000013', N'Châu Thành, Đồng Tháp', 'O+'),
 ('tathiphuong@gmail.com', CAST('1996-01-08' AS DATE), '0901000014', N'Sa Đéc, Đồng Tháp',     NULL),
 ('luongvanduc@gmail.com', CAST('1958-03-19' AS DATE), '0901000015', N'Lấp Vò, Đồng Tháp',    'A-'),
 ('chauthidiem@gmail.com', CAST('2008-10-05' AS DATE), '0901000016', N'Cao Lãnh, Đồng Tháp',   'O+'),
 ('nguyenhuuphuoc@gmail.com', CAST('1987-07-22' AS DATE), '0901000017', N'Thanh Bình, Đồng Tháp', 'B+'),
 ('vothicamtu@gmail.com', CAST('1994-12-02' AS DATE), '0901000018', N'Cao Lãnh, Đồng Tháp',   'A+'),
 ('doanminhkhoa@gmail.com', CAST('2000-04-16' AS DATE), '0901000019', N'Tam Nông, Đồng Tháp',   NULL),
 ('trinhthianh@gmail.com', CAST('1975-08-08' AS DATE), '0901000020', N'Sa Đéc, Đồng Tháp',     'AB-'),
 ('lamvansang@gmail.com', CAST('1983-02-25' AS DATE), '0901000021', N'Cao Lãnh, Đồng Tháp',   'O+'),
 ('quachthinhan@gmail.com', CAST('1969-06-14' AS DATE), '0901000022', N'Châu Thành, Đồng Tháp', 'B+'),
 ('thaibaolong@gmail.com', CAST('2010-09-09' AS DATE), '0901000023', N'Cao Lãnh, Đồng Tháp',   'A+'),
 ('kimthixuan@gmail.com', CAST('1991-11-30' AS DATE), '0901000024', N'Lai Vung, Đồng Tháp',   'O+'),
 ('havanthanh@gmail.com', CAST('1978-01-17' AS DATE), '0901000025', N'Cao Lãnh, Đồng Tháp',   'A+')
) AS v(Email, Dob, Phone, Addr, Blood)
JOIN Users u ON u.Email = v.Email;

/* ---------- 5. Lịch hẹn ~72 dòng: 54 lịch quá khứ (đến ~1 năm trước) + 18 lịch sắp tới ----------
   Mỗi dòng một ngày khác nhau, bỏ Chủ nhật, nên không vi phạm chỉ mục chống trùng (BR-21). */
CREATE TABLE #pat (rn INT IDENTITY(1,1), PatientId INT);
INSERT INTO #pat (PatientId) SELECT PatientId FROM Patients ORDER BY PatientId;
CREATE TABLE #doc (rn INT IDENTITY(1,1), DoctorId INT, Grp NVARCHAR(50));
INSERT INTO #doc (DoctorId, Grp)
SELECT d.DoctorId,
       CASE dp.Name WHEN N'Chẩn đoán hình ảnh' THEN N'Chẩn đoán hình ảnh'
                    WHEN N'Xét nghiệm' THEN N'Xét nghiệm'
                    ELSE N'Khám bệnh' END
FROM Doctors d JOIN Departments dp ON dp.DepartmentId = d.DepartmentId ORDER BY d.DoctorId;
CREATE TABLE #svc (Grp NVARCHAR(50), rn INT, ServiceId INT);
INSERT INTO #svc (Grp, rn, ServiceId)
SELECT Category, ROW_NUMBER() OVER (PARTITION BY Category ORDER BY ServiceId), ServiceId
FROM Services WHERE IsActive = 1 AND Category IN (N'Khám bệnh', N'Chẩn đoán hình ảnh', N'Xét nghiệm');

DECLARE @notes TABLE (n INT, txt NVARCHAR(200));
INSERT INTO @notes VALUES
 (0, N'Đau đầu, chóng mặt'), (1, N'Ho kéo dài'), (2, N'Khám sức khỏe định kỳ'), (3, N'Đau bụng âm ỉ'),
 (4, N'Mệt mỏi, mất ngủ'), (5, N'Kiểm tra huyết áp'), (6, N'Tái khám theo hẹn'), (7, N'Đau lưng, mỏi vai gáy'),
 (8, N'Nổi mẩn ngứa'), (9, N'Sốt nhẹ, đau họng'), (10, N'Tầm soát tiểu đường'), (11, N'Khó thở khi gắng sức');
DECLARE @cancel TABLE (n INT, txt NVARCHAR(200));
INSERT INTO @cancel VALUES
 (0, N'Bận việc đột xuất'), (1, N'Đã khỏi, không cần khám nữa'), (2, N'Đổi sang ngày khác'),
 (3, N'Bác sĩ có ca cấp cứu đột xuất'), (4, N'Bác sĩ nghỉ phép');

DECLARE @i INT = 1, @np INT = (SELECT COUNT(*) FROM #pat), @nd INT = (SELECT COUNT(*) FROM #doc);
WHILE @i <= 72
BEGIN
    DECLARE @day DATE = CASE WHEN @i <= 54 THEN DATEADD(DAY, -6 * @i, @t) ELSE DATEADD(DAY, @i - 50, @t) END;
    IF DATEDIFF(DAY, '19000101', @day) % 7 = 6 SET @day = DATEADD(DAY, 1, @day);   -- Chủ nhật -> Thứ Hai
    DECLARE @mins INT = CHOOSE((@i % 8) + 1, 480, 510, 540, 570, 600, 810, 840, 900);
    DECLARE @pid INT = (SELECT PatientId FROM #pat WHERE rn = ((@i * 7) % @np) + 1);
    DECLARE @did INT, @grp NVARCHAR(50);
    SELECT @did = DoctorId, @grp = Grp FROM #doc WHERE rn = ((@i * 5) % @nd) + 1;
    DECLARE @cnt INT = (SELECT COUNT(*) FROM #svc WHERE Grp = @grp);
    DECLARE @sid INT = (SELECT ServiceId FROM #svc WHERE Grp = @grp AND rn = (@i % @cnt) + 1);
    DECLARE @status VARCHAR(20), @by VARCHAR(10) = NULL, @reason NVARCHAR(300) = NULL, @note NVARCHAR(500) = NULL;
    SET @note = (SELECT txt FROM @notes WHERE n = @i % 12);
    IF @i <= 54
    BEGIN
        IF @i % 9 = 0 BEGIN SET @status = 'Cancelled'; SET @by = 'Patient'; SET @reason = (SELECT txt FROM @cancel WHERE n = @i % 3); END
        ELSE IF @i % 13 = 0 BEGIN SET @status = 'Cancelled'; SET @by = 'Doctor'; SET @reason = (SELECT txt FROM @cancel WHERE n = 3 + @i % 2); END
        ELSE SET @status = 'Completed';
    END
    ELSE
    BEGIN
        IF @i = 60 OR @i = 71 BEGIN SET @status = 'Cancelled'; SET @by = 'Patient'; SET @reason = (SELECT txt FROM @cancel WHERE n = 2); END
        ELSE SET @status = CASE WHEN @i % 2 = 0 THEN 'Confirmed' ELSE 'Pending' END;
    END
    IF @status = 'Cancelled' SET @note = NULL;

    INSERT INTO Appointments (PatientId, DoctorId, ServiceId, ScheduledAt, Status, Notes, CancelReason, CancelledBy)
    VALUES (@pid, @did, @sid, DATEADD(MINUTE, @mins, CAST(@day AS DATETIME2(0))), @status, @note, @reason, @by);
    SET @i += 1;
END

/* ---------- 6. Bệnh án cho lịch đã hoàn thành (chỉ các lịch mới, AppointmentId > 10) ---------- */
DECLARE @dx TABLE (n INT, d NVARCHAR(500), p NVARCHAR(500));
INSERT INTO @dx VALUES
 (0, N'Đau đầu do căng thẳng, huyết áp bình thường.',            N'Paracetamol 500mg khi đau, nghỉ ngơi, ngủ đủ giấc.'),
 (1, N'Viêm họng cấp, chưa có dấu hiệu bội nhiễm.',              N'Súc họng nước muối, thuốc giảm ho, uống nhiều nước.'),
 (2, N'Sức khỏe tổng quát ổn định, các chỉ số trong giới hạn.',   N'Duy trì chế độ ăn và vận động, tái khám sau 6 tháng.'),
 (3, N'Viêm dạ dày nhẹ.',                                         N'Thuốc bao niêm mạc dạ dày, ăn uống đúng giờ.'),
 (4, N'Rối loạn giấc ngủ do áp lực công việc.',                   N'Điều chỉnh sinh hoạt, hạn chế cà phê buổi chiều.'),
 (5, N'Tăng huyết áp độ 1, cần theo dõi tại nhà.',                N'Giảm muối, đo huyết áp mỗi sáng, tái khám sau 2 tuần.'),
 (6, N'Đường huyết lúc đói ở ngưỡng cao.',                        N'Điều chỉnh khẩu phần tinh bột, xét nghiệm lại sau 1 tháng.'),
 (7, N'Thoái hóa cột sống thắt lưng mức độ nhẹ.',                 N'Vật lý trị liệu, hạn chế mang vác nặng.');
INSERT INTO MedicalRecords (AppointmentId, DiagnosisNotes, Prescription, CreatedAt, IsLocked)
SELECT a.AppointmentId, x.d, x.p, a.ScheduledAt, 1
FROM Appointments a
JOIN @dx x ON x.n = a.AppointmentId % 8
WHERE a.Status = 'Completed' AND a.AppointmentId > 10;

/* ---------- 7. Ảnh chẩn đoán: bệnh án của dịch vụ chẩn đoán hình ảnh (xoay vòng X-Ray1..X-Ray5) ---------- */
INSERT INTO DiagnosticScans (RecordId, ImagePath, AiLabel, Confidence, Status, DoctorConclusion, RejectReason, ScannedAt, ReviewedAt)
SELECT TOP (8) r.RecordId,
       '~/Uploads/X-Ray' + CAST((r.RecordId % 5) + 1 AS VARCHAR(2)) + '.png',
       CHOOSE((r.RecordId % 4) + 1, N'Bình thường', N'Nghi viêm phổi', N'Nghi tràn dịch màng phổi', N'Bình thường'),
       0.60 + (r.RecordId % 35) / 100.0,
       CASE WHEN r.RecordId % 5 = 0 THEN 'Rejected' ELSE 'Approved' END,
       CASE WHEN r.RecordId % 5 = 0 THEN NULL ELSE N'Đã đối chiếu hình ảnh, kết quả phù hợp với gợi ý của AI.' END,
       CASE WHEN r.RecordId % 5 = 0 THEN N'Ảnh chụp lệch, cần chụp lại.' ELSE NULL END,
       r.CreatedAt, r.CreatedAt
FROM MedicalRecords r
JOIN Appointments a ON a.AppointmentId = r.AppointmentId
JOIN Services s ON s.ServiceId = a.ServiceId
WHERE r.RecordId > 3 AND s.Category = N'Chẩn đoán hình ảnh'
ORDER BY r.RecordId;

/* ---------- 8. Tin tức ---------- */
INSERT INTO News (Title, Summary, Content, PostedAt, AuthorUserId) VALUES
 (N'Lịch tiêm phòng cúm mùa đã mở đăng ký', N'Đăng ký tiêm cúm mùa trực tuyến cho cả gia đình.', N'Phòng khám nhận đăng ký tiêm phòng cúm mùa cho người lớn và trẻ em. Bệnh nhân đặt lịch qua mục Dịch vụ và chọn bác sĩ phù hợp.', DATEADD(DAY, -20, GETDATE()), 1),
 (N'Ra mắt gói khám sức khỏe người cao tuổi', N'Khám tổng quát kèm tầm soát các bệnh thường gặp.', N'Gói khám gồm khám tổng quát, đường huyết, mỡ máu, huyết áp và xương khớp, phù hợp người trên 55 tuổi.', DATEADD(DAY, -45, GETDATE()), 1),
 (N'Cách đọc kết quả xét nghiệm máu cơ bản', N'Hiểu các chỉ số thường gặp trong công thức máu.', N'Công thức máu cho biết số lượng hồng cầu, bạch cầu và tiểu cầu. Bác sĩ sẽ giải thích chi tiết khi trả kết quả.', DATEADD(DAY, -75, GETDATE()), 1),
 (N'Bảo vệ mắt khi làm việc nhiều với máy tính', N'Quy tắc 20-20-20 giúp giảm mỏi mắt.', N'Cứ mỗi 20 phút, nhìn xa 20 feet trong 20 giây. Điều chỉnh độ sáng màn hình và khám mắt định kỳ.', DATEADD(DAY, -110, GETDATE()), 1),
 (N'Chăm sóc trẻ em khi giao mùa', N'Giữ ấm, dinh dưỡng đủ và tiêm phòng đúng lịch.', N'Thời điểm giao mùa trẻ dễ mắc bệnh hô hấp. Phụ huynh nên theo dõi thân nhiệt và đưa trẻ đi khám khi sốt kéo dài.', DATEADD(DAY, -150, GETDATE()), 1);

DROP TABLE #pat; DROP TABLE #doc; DROP TABLE #svc;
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
SELECT 'News', COUNT(*) FROM News;   -- kỳ vọng: 38, 8, 24, 12, 25, 82, ~50, ~13, 8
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
