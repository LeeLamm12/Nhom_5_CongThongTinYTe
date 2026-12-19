/* =====================================================================
   script.sql - Cổng thông tin y tế & hỗ trợ chẩn đoán hình ảnh AI
   SQL Server 2016+  ·  Dùng cho BTL Lập trình Web ASPX (đặc tả v2.2)
   Cách chạy: mở trong SSMS -> Execute (F5). Chạy lại được nhiều lần:
   script sẽ XÓA và TẠO LẠI CSDL ClinicDB.
   Mật khẩu của TẤT CẢ tài khoản demo: 123456
   (SHA256 CÓ SALT: hash = SHA256(PasswordSalt + mật khẩu), chữ hoa; khớp Helper.Hash trong code C#)
   Dữ liệu mẫu (toàn bộ là dữ liệu giả): 38 tài khoản, 8 khoa, 24 dịch vụ, 12 bác sĩ,
   25 bệnh nhân, 88 lịch hẹn, 52 bệnh án, 16 lượt chẩn đoán, 8 tin tức.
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
CREATE TABLE Users (
    UserId           INT IDENTITY(1,1) PRIMARY KEY,
    Email            NVARCHAR(100) NOT NULL,
    PasswordHash     VARCHAR(64)   NOT NULL,
    PasswordSalt     VARCHAR(36)   NOT NULL CONSTRAINT DF_Users_Salt DEFAULT '',
    FullName         NVARCHAR(100) NOT NULL,
    Role             VARCHAR(10)   NOT NULL,
    IsLocked         BIT           NOT NULL CONSTRAINT DF_Users_IsLocked DEFAULT 0,
    FailedLoginCount INT           NOT NULL CONSTRAINT DF_Users_Failed DEFAULT 0,   -- BR-33
    LockoutUntil     DATETIME2(0)  NULL,                                            -- BR-33
    CONSTRAINT UQ_Users_Email UNIQUE (Email),
    CONSTRAINT CK_Users_Role CHECK (Role IN ('Patient','Doctor','Admin'))
);

CREATE TABLE Departments (
    DepartmentId INT IDENTITY(1,1) PRIMARY KEY,
    Name         NVARCHAR(100) NOT NULL,
    CONSTRAINT UQ_Departments_Name UNIQUE (Name)
);

CREATE TABLE Services (
    ServiceId   INT IDENTITY(1,1) PRIMARY KEY,
    Name        NVARCHAR(150)  NOT NULL,
    Description NVARCHAR(1000) NULL,
    Price       DECIMAL(12,0)  NOT NULL CONSTRAINT DF_Services_Price DEFAULT 0,
    IsActive    BIT            NOT NULL CONSTRAINT DF_Services_IsActive DEFAULT 1,
    Category    NVARCHAR(50)   NULL,
    CONSTRAINT UQ_Services_Name UNIQUE (Name),
    CONSTRAINT CK_Services_Price CHECK (Price >= 0)
);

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
-- BR-21: chống trùng lịch khi hai người đặt cùng lúc (chỉ ràng buộc lịch chưa hủy)
CREATE UNIQUE INDEX UX_Appt_Doctor_Slot  ON Appointments (DoctorId,  ScheduledAt) WHERE Status <> 'Cancelled';
CREATE UNIQUE INDEX UX_Appt_Patient_Slot ON Appointments (PatientId, ScheduledAt) WHERE Status <> 'Cancelled';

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
   Các bảng đều thêm theo thứ tự nên ID tự tăng liên tục từ 1.
   --------------------------------------------------------------------- */
DECLARE @pw VARCHAR(64) = 'tam';  -- giá trị tạm, được thay bằng hash có salt ngay sau khi thêm Users


-- 2.1 Users: Admin=1, bác sĩ=2-5 và 11-18, bệnh nhân=6-10 và 19-38
INSERT INTO Users (Email, PasswordHash, FullName, Role) VALUES
 ('admin@gmail.com', @pw, N'Quản trị viên', 'Admin'),
 ('nguyenvanan@gmail.com', @pw, N'BS. Nguyễn Văn An', 'Doctor'),
 ('tranthibinh@gmail.com', @pw, N'BS. Trần Thị Bình', 'Doctor'),
 ('leminhchau@gmail.com', @pw, N'BS. Lê Minh Châu', 'Doctor'),
 ('phamquocdung@gmail.com', @pw, N'BS. Phạm Quốc Dũng', 'Doctor'),
 ('vothilan@gmail.com', @pw, N'Võ Thị Lan', 'Patient'),
 ('dovanhung@gmail.com', @pw, N'Đỗ Văn Hùng', 'Patient'),
 ('huynhthimai@gmail.com', @pw, N'Huỳnh Thị Mai', 'Patient'),
 ('lamquockhanh@gmail.com', @pw, N'Lâm Quốc Khánh', 'Patient'),
 ('truongngocyen@gmail.com', @pw, N'Trương Ngọc Yến', 'Patient'),
 ('hoangthingoc@gmail.com', @pw, N'BS. Hoàng Thị Ngọc', 'Doctor'),
 ('dangminhtuan@gmail.com', @pw, N'BS. Đặng Minh Tuấn', 'Doctor'),
 ('buithanhha@gmail.com', @pw, N'BS. Bùi Thanh Hà', 'Doctor'),
 ('vuquanghuy@gmail.com', @pw, N'BS. Vũ Quang Huy', 'Doctor'),
 ('ngothithu@gmail.com', @pw, N'BS. Ngô Thị Thu', 'Doctor'),
 ('lyhoangnam@gmail.com', @pw, N'BS. Lý Hoàng Nam', 'Doctor'),
 ('phanthihong@gmail.com', @pw, N'BS. Phan Thị Hồng', 'Doctor'),
 ('dinhvanphuc@gmail.com', @pw, N'BS. Đinh Văn Phúc', 'Doctor'),
 ('nguyenthihoa@gmail.com', @pw, N'Nguyễn Thị Hoa', 'Patient'),
 ('tranvanlong@gmail.com', @pw, N'Trần Văn Long', 'Patient'),
 ('lethithao@gmail.com', @pw, N'Lê Thị Thảo', 'Patient'),
 ('phamminhtam@gmail.com', @pw, N'Phạm Minh Tâm', 'Patient'),
 ('hothikimngan@gmail.com', @pw, N'Hồ Thị Kim Ngân', 'Patient'),
 ('duongvanthinh@gmail.com', @pw, N'Dương Văn Thịnh', 'Patient'),
 ('caothibich@gmail.com', @pw, N'Cao Thị Bích', 'Patient'),
 ('maiquocviet@gmail.com', @pw, N'Mai Quốc Việt', 'Patient'),
 ('tathiphuong@gmail.com', @pw, N'Tạ Thị Phương', 'Patient'),
 ('luongvanduc@gmail.com', @pw, N'Lương Văn Đức', 'Patient'),
 ('chauthidiem@gmail.com', @pw, N'Châu Thị Diễm', 'Patient'),
 ('nguyenhuuphuoc@gmail.com', @pw, N'Nguyễn Hữu Phước', 'Patient'),
 ('vothicamtu@gmail.com', @pw, N'Võ Thị Cẩm Tú', 'Patient'),
 ('doanminhkhoa@gmail.com', @pw, N'Đoàn Minh Khoa', 'Patient'),
 ('trinhthianh@gmail.com', @pw, N'Trịnh Thị Ánh', 'Patient'),
 ('lamvansang@gmail.com', @pw, N'Lâm Văn Sang', 'Patient'),
 ('quachthinhan@gmail.com', @pw, N'Quách Thị Nhàn', 'Patient'),
 ('thaibaolong@gmail.com', @pw, N'Thái Bảo Long', 'Patient'),
 ('kimthixuan@gmail.com', @pw, N'Kim Thị Xuân', 'Patient'),
 ('havanthanh@gmail.com', @pw, N'Hà Văn Thành', 'Patient');

-- Salt riêng cho từng tài khoản, rồi băm: SHA256(salt + '123456'), chữ hoa (BR-02)
UPDATE Users SET PasswordSalt = CONVERT(VARCHAR(36), NEWID());
UPDATE Users SET PasswordHash = CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', PasswordSalt + '123456'), 2);

-- 2.2 Departments
INSERT INTO Departments (Name) VALUES
 (N'Nội tổng quát'),
 (N'Tim mạch'),
 (N'Chẩn đoán hình ảnh'),
 (N'Nhi khoa'),
 (N'Tai mũi họng'),
 (N'Da liễu'),
 (N'Mắt'),
 (N'Xét nghiệm');

-- 2.3 Services
INSERT INTO Services (Name, Description, Price, IsActive, Category) VALUES
 (N'Khám tổng quát', N'Khám sức khỏe tổng quát, tư vấn ban đầu.', 150000, 1, N'Khám bệnh'),
 (N'Khám tim mạch', N'Khám, đo huyết áp, tầm soát bệnh lý tim mạch.', 250000, 1, N'Khám bệnh'),
 (N'Chụp X-quang ngực', N'Chụp X-quang ngực thẳng, có AI hỗ trợ sàng lọc.', 200000, 1, N'Chẩn đoán hình ảnh'),
 (N'Tư vấn dinh dưỡng', N'Tư vấn chế độ ăn phù hợp tình trạng sức khỏe.', 100000, 1, N'Tư vấn'),
 (N'Khám da liễu (tạm ẩn)', N'Dịch vụ đang tạm ngưng, dùng để kiểm thử BR-29.', 180000, 0, N'Khám bệnh'),
 (N'Khám nhi', N'Khám sức khỏe, theo dõi tăng trưởng cho trẻ em.', 180000, 1, N'Khám bệnh'),
 (N'Khám tai mũi họng', N'Khám và nội soi tai mũi họng cơ bản.', 200000, 1, N'Khám bệnh'),
 (N'Khám da liễu', N'Khám các bệnh lý về da, tóc và móng.', 180000, 1, N'Khám bệnh'),
 (N'Khám mắt', N'Đo thị lực, khám mắt tổng quát, tầm soát tật khúc xạ.', 170000, 1, N'Khám bệnh'),
 (N'Chụp X-quang xương khớp', N'Chụp X-quang cột sống, khớp gối, khớp vai.', 220000, 1, N'Chẩn đoán hình ảnh'),
 (N'Siêu âm bụng tổng quát', N'Siêu âm gan, mật, tụy, lách, thận.', 180000, 1, N'Chẩn đoán hình ảnh'),
 (N'Siêu âm tim', N'Đánh giá cấu trúc và chức năng tim.', 320000, 1, N'Chẩn đoán hình ảnh'),
 (N'Siêu âm tuyến giáp', N'Siêu âm tuyến giáp và vùng cổ.', 170000, 1, N'Chẩn đoán hình ảnh'),
 (N'Xét nghiệm máu tổng quát', N'Công thức máu, chức năng gan thận cơ bản.', 250000, 1, N'Xét nghiệm'),
 (N'Xét nghiệm đường huyết', N'Đo đường huyết lúc đói, tầm soát tiểu đường.', 80000, 1, N'Xét nghiệm'),
 (N'Xét nghiệm mỡ máu', N'Cholesterol, triglyceride, HDL, LDL.', 150000, 1, N'Xét nghiệm'),
 (N'Xét nghiệm nước tiểu', N'Tổng phân tích nước tiểu 10 thông số.', 90000, 1, N'Xét nghiệm'),
 (N'Tư vấn tim mạch', N'Tư vấn kiểm soát huyết áp và yếu tố nguy cơ tim mạch.', 150000, 1, N'Tư vấn'),
 (N'Tư vấn tâm lý', N'Tư vấn giảm căng thẳng, rối loạn giấc ngủ.', 200000, 1, N'Tư vấn'),
 (N'Tiêm phòng cúm mùa', N'Tiêm vắc-xin cúm mùa cho người lớn và trẻ em.', 300000, 1, N'Tiêm chủng'),
 (N'Tiêm phòng viêm gan B', N'Tiêm vắc-xin viêm gan B theo phác đồ.', 250000, 1, N'Tiêm chủng'),
 (N'Gói sức khỏe cơ bản', N'Khám tổng quát, xét nghiệm máu, nước tiểu, X-quang ngực.', 650000, 1, N'Gói khám'),
 (N'Gói tầm soát tim mạch', N'Khám tim mạch, điện tâm đồ, siêu âm tim, mỡ máu.', 900000, 1, N'Gói khám'),
 (N'Gói khám người cao tuổi', N'Khám tổng quát, đường huyết, mỡ máu, huyết áp, xương khớp.', 800000, 1, N'Gói khám');

-- 2.4 Doctors (DoctorId 1..12)
INSERT INTO Doctors (UserId, DepartmentId, Specialty, LicenseNumber) VALUES
 (2, 1, N'Nội tổng quát', 'CCHN-0001'),
 (3, 2, N'Tim mạch', 'CCHN-0002'),
 (4, 3, N'Chẩn đoán hình ảnh', 'CCHN-0003'),
 (5, 3, N'X-quang lồng ngực', 'CCHN-0004'),
 (11, 4, N'Nhi tổng quát', 'CCHN-0005'),
 (12, 4, N'Hô hấp nhi', 'CCHN-0006'),
 (13, 5, N'Tai mũi họng', 'CCHN-0007'),
 (14, 6, N'Da liễu thẩm mỹ', 'CCHN-0008'),
 (15, 7, N'Nhãn khoa', 'CCHN-0009'),
 (16, 8, N'Xét nghiệm huyết học', 'CCHN-0010'),
 (17, 2, N'Tăng huyết áp', 'CCHN-0011'),
 (18, 1, N'Nội tiết - Đái tháo đường', 'CCHN-0012');

-- 2.5 Patients (PatientId 1..25)
INSERT INTO Patients (UserId, DateOfBirth, Phone, Address, BloodType) VALUES
 (6, '1995-03-12', '0901000001', N'Cao Lãnh, Đồng Tháp', 'O+'),
 (7, '1988-07-25', '0901000002', N'Sa Đéc, Đồng Tháp', 'A+'),
 (8, '2001-11-02', '0901000003', N'Cao Lãnh, Đồng Tháp', 'B+'),
 (9, '1979-01-30', '0901000004', N'Lấp Vò, Đồng Tháp', NULL),
 (10, '1993-09-18', '0901000005', N'Châu Thành, Đồng Tháp', 'AB+'),
 (19, '1990-02-14', '0901000006', N'Cao Lãnh, Đồng Tháp', 'A+'),
 (20, '1985-06-03', '0901000007', N'Sa Đéc, Đồng Tháp', 'O+'),
 (21, '1998-12-21', '0901000008', N'Cao Lãnh, Đồng Tháp', 'B+'),
 (22, '1972-04-09', '0901000009', N'Lai Vung, Đồng Tháp', 'O-'),
 (23, '2003-08-30', '0901000010', N'Tháp Mười, Đồng Tháp', 'A+'),
 (24, '1965-11-11', '0901000011', N'Hồng Ngự, Đồng Tháp', 'B-'),
 (25, '1992-05-27', '0901000012', N'Cao Lãnh, Đồng Tháp', 'AB+'),
 (26, '1980-09-15', '0901000013', N'Châu Thành, Đồng Tháp', 'O+'),
 (27, '1996-01-08', '0901000014', N'Sa Đéc, Đồng Tháp', NULL),
 (28, '1958-03-19', '0901000015', N'Lấp Vò, Đồng Tháp', 'A-'),
 (29, '2008-10-05', '0901000016', N'Cao Lãnh, Đồng Tháp', 'O+'),
 (30, '1987-07-22', '0901000017', N'Thanh Bình, Đồng Tháp', 'B+'),
 (31, '1994-12-02', '0901000018', N'Cao Lãnh, Đồng Tháp', 'A+'),
 (32, '2000-04-16', '0901000019', N'Tam Nông, Đồng Tháp', NULL),
 (33, '1975-08-08', '0901000020', N'Sa Đéc, Đồng Tháp', 'AB-'),
 (34, '1983-02-25', '0901000021', N'Cao Lãnh, Đồng Tháp', 'O+'),
 (35, '1969-06-14', '0901000022', N'Châu Thành, Đồng Tháp', 'B+'),
 (36, '2010-09-09', '0901000023', N'Cao Lãnh, Đồng Tháp', 'A+'),
 (37, '1991-11-30', '0901000024', N'Lai Vung, Đồng Tháp', 'O+'),
 (38, '1978-01-17', '0901000025', N'Cao Lãnh, Đồng Tháp', 'A+');

-- 2.6 Appointments (AppointmentId 1..88)
INSERT INTO Appointments (PatientId, DoctorId, ServiceId, ScheduledAt, Status, Notes, CancelReason, CancelledBy) VALUES
 (1, 1, 1, '2026-12-12 09:00', 'Completed', N'Đau đầu kéo dài', NULL, NULL),
 (2, 3, 3, '2026-12-13 10:00', 'Completed', N'Ho kéo dài 2 tuần', NULL, NULL),
 (3, 1, 1, '2026-12-14 14:00', 'Confirmed', N'Mệt mỏi, khó thở nhẹ', NULL, NULL),
 (4, 2, 2, '2026-12-16 09:00', 'Completed', N'Hồi hộp, đau ngực', NULL, NULL),
 (5, 2, 2, '2026-12-16 09:30', 'Confirmed', N'Kiểm tra huyết áp', NULL, NULL),
 (1, 1, 1, '2026-12-17 08:30', 'Cancelled', N'Tái khám', N'Tài khoản bị khóa bởi quản trị viên.', 'System'),
 (2, 1, 1, '2026-12-10 13:30', 'Cancelled', NULL, N'Bận việc đột xuất', 'Patient'),
 (3, 4, 3, '2026-12-18 15:00', 'Confirmed', N'Chụp ngực định kỳ', NULL, NULL),
 (4, 3, 3, '2026-12-14 08:00', 'Cancelled', NULL, N'Bác sĩ bận hội chẩn', 'Doctor'),
 (5, 1, 4, '2026-12-16 10:00', 'Completed', N'Muốn tư vấn ăn uống', NULL, NULL),
 (8, 6, 2, '2026-12-09 08:30', 'Completed', N'Ho kéo dài', NULL, NULL),
 (15, 11, 6, '2026-12-03 09:00', 'Completed', N'Khám sức khỏe định kỳ', NULL, NULL),
 (22, 4, 12, '2026-11-27 09:30', 'Completed', N'Đau bụng âm ỉ', NULL, NULL),
 (4, 9, 8, '2026-11-21 10:00', 'Completed', N'Mệt mỏi, mất ngủ', NULL, NULL),
 (11, 2, 9, '2026-11-16 13:30', 'Completed', N'Kiểm tra huyết áp', NULL, NULL),
 (18, 7, 1, '2026-11-09 14:00', 'Completed', N'Tái khám theo hẹn', NULL, NULL),
 (25, 12, 2, '2026-11-03 15:00', 'Completed', N'Đau lưng, mỏi vai gáy', NULL, NULL),
 (7, 5, 6, '2026-10-28 08:00', 'Completed', N'Nổi mẩn ngứa', NULL, NULL),
 (14, 10, 15, '2026-10-22 08:30', 'Cancelled', NULL, N'Bận việc đột xuất', 'Patient'),
 (21, 3, 3, '2026-10-16 09:00', 'Completed', N'Tầm soát tiểu đường', NULL, NULL),
 (3, 8, 9, '2026-10-10 09:30', 'Completed', N'Khó thở khi gắng sức', NULL, NULL),
 (10, 1, 1, '2026-10-05 10:00', 'Completed', N'Đau đầu, chóng mặt', NULL, NULL),
 (17, 6, 2, '2026-09-28 13:30', 'Cancelled', NULL, N'Bác sĩ nghỉ phép', 'Doctor'),
 (24, 11, 6, '2026-09-22 14:00', 'Completed', N'Khám sức khỏe định kỳ', NULL, NULL),
 (6, 4, 3, '2026-09-16 15:00', 'Completed', N'Đau bụng âm ỉ', NULL, NULL),
 (13, 9, 8, '2026-09-10 08:00', 'Completed', N'Mệt mỏi, mất ngủ', NULL, NULL),
 (20, 2, 9, '2026-09-04 08:30', 'Completed', N'Kiểm tra huyết áp', NULL, NULL),
 (2, 7, 1, '2026-08-29 09:00', 'Cancelled', NULL, N'Bận việc đột xuất', 'Patient'),
 (9, 12, 2, '2026-08-24 09:30', 'Completed', N'Đau lưng, mỏi vai gáy', NULL, NULL),
 (16, 5, 6, '2026-08-17 10:00', 'Completed', N'Nổi mẩn ngứa', NULL, NULL),
 (23, 10, 15, '2026-08-11 13:30', 'Completed', N'Sốt nhẹ, đau họng', NULL, NULL),
 (5, 3, 11, '2026-08-05 14:00', 'Completed', N'Tầm soát tiểu đường', NULL, NULL),
 (12, 8, 9, '2026-07-30 15:00', 'Completed', N'Khó thở khi gắng sức', NULL, NULL),
 (19, 1, 1, '2026-07-24 08:00', 'Completed', N'Đau đầu, chóng mặt', NULL, NULL),
 (1, 6, 2, '2026-07-18 08:30', 'Completed', N'Ho kéo dài', NULL, NULL),
 (8, 11, 6, '2026-07-13 09:00', 'Cancelled', NULL, N'Bác sĩ có ca cấp cứu đột xuất', 'Doctor'),
 (15, 4, 11, '2026-07-06 09:30', 'Cancelled', NULL, N'Bận việc đột xuất', 'Patient'),
 (22, 9, 8, '2026-06-30 10:00', 'Completed', N'Mệt mỏi, mất ngủ', NULL, NULL),
 (4, 2, 9, '2026-06-24 13:30', 'Completed', N'Kiểm tra huyết áp', NULL, NULL),
 (11, 7, 1, '2026-06-18 14:00', 'Completed', N'Tái khám theo hẹn', NULL, NULL),
 (18, 12, 2, '2026-06-12 15:00', 'Completed', N'Đau lưng, mỏi vai gáy', NULL, NULL),
 (25, 5, 6, '2026-06-06 08:00', 'Completed', N'Nổi mẩn ngứa', NULL, NULL),
 (7, 10, 15, '2026-06-01 08:30', 'Completed', N'Sốt nhẹ, đau họng', NULL, NULL),
 (14, 3, 13, '2026-05-25 09:00', 'Completed', N'Tầm soát tiểu đường', NULL, NULL),
 (21, 8, 9, '2026-05-19 09:30', 'Completed', N'Khó thở khi gắng sức', NULL, NULL),
 (3, 1, 1, '2026-05-13 10:00', 'Cancelled', NULL, N'Bận việc đột xuất', 'Patient'),
 (10, 6, 2, '2026-05-07 13:30', 'Completed', N'Ho kéo dài', NULL, NULL),
 (17, 11, 6, '2026-05-01 14:00', 'Completed', N'Khám sức khỏe định kỳ', NULL, NULL),
 (24, 4, 13, '2026-04-25 15:00', 'Cancelled', NULL, N'Bác sĩ nghỉ phép', 'Doctor'),
 (6, 9, 8, '2026-04-20 08:00', 'Completed', N'Mệt mỏi, mất ngủ', NULL, NULL),
 (13, 2, 9, '2026-04-13 08:30', 'Completed', N'Kiểm tra huyết áp', NULL, NULL),
 (20, 7, 1, '2026-04-07 09:00', 'Completed', N'Tái khám theo hẹn', NULL, NULL),
 (2, 12, 2, '2026-04-01 09:30', 'Completed', N'Đau lưng, mỏi vai gáy', NULL, NULL),
 (9, 5, 6, '2026-03-26 10:00', 'Completed', N'Nổi mẩn ngứa', NULL, NULL),
 (16, 10, 15, '2026-03-20 13:30', 'Cancelled', NULL, N'Bận việc đột xuất', 'Patient'),
 (23, 3, 10, '2026-03-14 14:00', 'Completed', N'Tầm soát tiểu đường', NULL, NULL),
 (5, 8, 9, '2026-03-09 15:00', 'Completed', N'Khó thở khi gắng sức', NULL, NULL),
 (12, 1, 1, '2026-03-02 08:00', 'Completed', N'Đau đầu, chóng mặt', NULL, NULL),
 (19, 6, 2, '2026-02-24 08:30', 'Completed', N'Ho kéo dài', NULL, NULL),
 (1, 11, 6, '2026-02-18 09:00', 'Completed', N'Khám sức khỏe định kỳ', NULL, NULL),
 (8, 4, 10, '2026-02-12 09:30', 'Completed', N'Đau bụng âm ỉ', NULL, NULL),
 (15, 9, 8, '2026-02-06 10:00', 'Cancelled', NULL, N'Bác sĩ có ca cấp cứu đột xuất', 'Doctor'),
 (22, 2, 9, '2026-01-31 13:30', 'Completed', N'Kiểm tra huyết áp', NULL, NULL),
 (4, 7, 1, '2026-01-26 14:00', 'Cancelled', NULL, N'Bận việc đột xuất', 'Patient'),
 (11, 12, 2, '2026-12-21 15:00', 'Pending', N'Đau lưng, mỏi vai gáy', NULL, NULL),
 (18, 5, 6, '2026-12-21 08:00', 'Confirmed', N'Nổi mẩn ngứa', NULL, NULL),
 (25, 10, 15, '2026-12-22 08:30', 'Pending', N'Sốt nhẹ, đau họng', NULL, NULL),
 (7, 3, 12, '2026-12-23 09:00', 'Confirmed', N'Tầm soát tiểu đường', NULL, NULL),
 (14, 8, 9, '2026-12-24 09:30', 'Pending', N'Khó thở khi gắng sức', NULL, NULL),
 (21, 1, 1, '2026-12-25 10:00', 'Cancelled', NULL, N'Đổi sang ngày khác', 'Patient'),
 (3, 6, 2, '2026-12-26 13:30', 'Pending', N'Ho kéo dài', NULL, NULL),
 (10, 11, 6, '2026-12-28 14:00', 'Confirmed', N'Khám sức khỏe định kỳ', NULL, NULL),
 (17, 4, 12, '2026-12-28 15:00', 'Pending', N'Đau bụng âm ỉ', NULL, NULL),
 (24, 9, 8, '2026-12-29 08:00', 'Confirmed', N'Mệt mỏi, mất ngủ', NULL, NULL),
 (6, 2, 9, '2026-12-30 08:30', 'Confirmed', N'Kiểm tra huyết áp', NULL, NULL),
 (13, 7, 1, '2026-12-31 09:00', 'Confirmed', N'Tái khám theo hẹn', NULL, NULL),
 (20, 12, 2, '2027-01-01 09:30', 'Pending', N'Đau lưng, mỏi vai gáy', NULL, NULL),
 (2, 5, 6, '2027-01-02 10:00', 'Confirmed', N'Nổi mẩn ngứa', NULL, NULL),
 (9, 10, 15, '2027-01-04 13:30', 'Pending', N'Sốt nhẹ, đau họng', NULL, NULL),
 (16, 3, 3, '2027-01-04 14:00', 'Confirmed', N'Tầm soát tiểu đường', NULL, NULL),
 (23, 8, 9, '2027-01-05 15:00', 'Cancelled', NULL, N'Đổi sang ngày khác', 'Patient'),
 (5, 1, 1, '2027-01-06 08:00', 'Confirmed', N'Đau đầu, chóng mặt', NULL, NULL),
 (6, 7, 10, '2026-12-16 16:00', 'Pending', NULL, NULL, NULL),
 (6, 7, 3, '2026-12-16 08:00', 'Pending', NULL, NULL, NULL),
 (1, 7, 3, '2026-12-17 08:00', 'Cancelled', NULL, N'Tài khoản bị khóa bởi quản trị viên.', 'System'),
 (1, 2, 8, '2026-12-16 08:00', 'Cancelled', N'Bệnh nhân muốn khám da liễu, mong được sắp xếp vào khung giờ sớm nhất có thể. Xin bác sĩ lưu ý tiền sử dị ứng thuốc và các vấn đề da liễu trước đây.', N'Tài khoản bị khóa bởi quản trị viên.', 'System'),
 (1, 2, 3, '2026-12-16 08:00', 'Confirmed', NULL, NULL, NULL),
 (1, 2, 3, '2026-12-16 10:00', 'Pending', NULL, NULL, NULL);

-- 2.7 MedicalRecords (RecordId 1..52)
INSERT INTO MedicalRecords (AppointmentId, DiagnosisNotes, Prescription, CreatedAt, UpdatedAt, IsLocked) VALUES
 (1, N'Đau đầu do căng thẳng, huyết áp bình thường.', N'Paracetamol 500mg, nghỉ ngơi.', '2026-12-15 22:38:43', NULL, 1),
 (2, N'Ho kéo dài, nghi viêm phổi. Đã chụp X-quang ngực.', N'Thuốc long đờm, tái khám sau 7 ngày.', '2026-12-15 22:38:43', NULL, 1),
 (3, N'Mệt mỏi, khó thở nhẹ khi gắng sức. Cần chụp X-quang.', NULL, '2026-12-15 22:38:43', NULL, 0),
 (11, N'Viêm dạ dày nhẹ.', N'Thuốc bao niêm mạc dạ dày, ăn uống đúng giờ.', '2026-12-09 08:30:00', NULL, 1),
 (12, N'Rối loạn giấc ngủ do áp lực công việc.', N'Điều chỉnh sinh hoạt, hạn chế cà phê buổi chiều.', '2026-12-03 09:00:00', NULL, 1),
 (13, N'Tăng huyết áp độ 1, cần theo dõi tại nhà.', N'Giảm muối, đo huyết áp mỗi sáng, tái khám sau 2 tuần.', '2026-11-27 09:30:00', NULL, 1),
 (14, N'Đường huyết lúc đói ở ngưỡng cao.', N'Điều chỉnh khẩu phần tinh bột, xét nghiệm lại sau 1 tháng.', '2026-11-21 10:00:00', NULL, 1),
 (15, N'Thoái hóa cột sống thắt lưng mức độ nhẹ.', N'Vật lý trị liệu, hạn chế mang vác nặng.', '2026-11-16 13:30:00', NULL, 1),
 (16, N'Đau đầu do căng thẳng, huyết áp bình thường.', N'Paracetamol 500mg khi đau, nghỉ ngơi, ngủ đủ giấc.', '2026-11-09 14:00:00', NULL, 1),
 (17, N'Viêm họng cấp, chưa có dấu hiệu bội nhiễm.', N'Súc họng nước muối, thuốc giảm ho, uống nhiều nước.', '2026-11-03 15:00:00', NULL, 1),
 (18, N'Sức khỏe tổng quát ổn định, các chỉ số trong giới hạn.', N'Duy trì chế độ ăn và vận động, tái khám sau 6 tháng.', '2026-10-28 08:00:00', NULL, 1),
 (20, N'Rối loạn giấc ngủ do áp lực công việc.', N'Điều chỉnh sinh hoạt, hạn chế cà phê buổi chiều.', '2026-10-16 09:00:00', NULL, 1),
 (21, N'Tăng huyết áp độ 1, cần theo dõi tại nhà.', N'Giảm muối, đo huyết áp mỗi sáng, tái khám sau 2 tuần.', '2026-10-10 09:30:00', NULL, 1),
 (22, N'Đường huyết lúc đói ở ngưỡng cao.', N'Điều chỉnh khẩu phần tinh bột, xét nghiệm lại sau 1 tháng.', '2026-10-05 10:00:00', NULL, 1),
 (24, N'Đau đầu do căng thẳng, huyết áp bình thường.', N'Paracetamol 500mg khi đau, nghỉ ngơi, ngủ đủ giấc.', '2026-09-22 14:00:00', NULL, 1),
 (25, N'Viêm họng cấp, chưa có dấu hiệu bội nhiễm.', N'Súc họng nước muối, thuốc giảm ho, uống nhiều nước.', '2026-09-16 15:00:00', NULL, 1),
 (26, N'Sức khỏe tổng quát ổn định, các chỉ số trong giới hạn.', N'Duy trì chế độ ăn và vận động, tái khám sau 6 tháng.', '2026-09-10 08:00:00', NULL, 1),
 (27, N'Viêm dạ dày nhẹ.', N'Thuốc bao niêm mạc dạ dày, ăn uống đúng giờ.', '2026-09-04 08:30:00', NULL, 1),
 (29, N'Tăng huyết áp độ 1, cần theo dõi tại nhà.', N'Giảm muối, đo huyết áp mỗi sáng, tái khám sau 2 tuần.', '2026-08-24 09:30:00', NULL, 1),
 (30, N'Đường huyết lúc đói ở ngưỡng cao.', N'Điều chỉnh khẩu phần tinh bột, xét nghiệm lại sau 1 tháng.', '2026-08-17 10:00:00', NULL, 1),
 (31, N'Thoái hóa cột sống thắt lưng mức độ nhẹ.', N'Vật lý trị liệu, hạn chế mang vác nặng.', '2026-08-11 13:30:00', NULL, 1),
 (32, N'Đau đầu do căng thẳng, huyết áp bình thường.', N'Paracetamol 500mg khi đau, nghỉ ngơi, ngủ đủ giấc.', '2026-08-05 14:00:00', NULL, 1),
 (33, N'Viêm họng cấp, chưa có dấu hiệu bội nhiễm.', N'Súc họng nước muối, thuốc giảm ho, uống nhiều nước.', '2026-07-30 15:00:00', NULL, 1),
 (34, N'Sức khỏe tổng quát ổn định, các chỉ số trong giới hạn.', N'Duy trì chế độ ăn và vận động, tái khám sau 6 tháng.', '2026-07-24 08:00:00', NULL, 1),
 (35, N'Viêm dạ dày nhẹ.', N'Thuốc bao niêm mạc dạ dày, ăn uống đúng giờ.', '2026-07-18 08:30:00', NULL, 1),
 (38, N'Đường huyết lúc đói ở ngưỡng cao.', N'Điều chỉnh khẩu phần tinh bột, xét nghiệm lại sau 1 tháng.', '2026-06-30 10:00:00', NULL, 1),
 (39, N'Thoái hóa cột sống thắt lưng mức độ nhẹ.', N'Vật lý trị liệu, hạn chế mang vác nặng.', '2026-06-24 13:30:00', NULL, 1),
 (40, N'Đau đầu do căng thẳng, huyết áp bình thường.', N'Paracetamol 500mg khi đau, nghỉ ngơi, ngủ đủ giấc.', '2026-06-18 14:00:00', NULL, 1),
 (41, N'Viêm họng cấp, chưa có dấu hiệu bội nhiễm.', N'Súc họng nước muối, thuốc giảm ho, uống nhiều nước.', '2026-06-12 15:00:00', NULL, 1),
 (42, N'Sức khỏe tổng quát ổn định, các chỉ số trong giới hạn.', N'Duy trì chế độ ăn và vận động, tái khám sau 6 tháng.', '2026-06-06 08:00:00', NULL, 1),
 (43, N'Viêm dạ dày nhẹ.', N'Thuốc bao niêm mạc dạ dày, ăn uống đúng giờ.', '2026-06-01 08:30:00', NULL, 1),
 (44, N'Rối loạn giấc ngủ do áp lực công việc.', N'Điều chỉnh sinh hoạt, hạn chế cà phê buổi chiều.', '2026-05-25 09:00:00', NULL, 1),
 (45, N'Tăng huyết áp độ 1, cần theo dõi tại nhà.', N'Giảm muối, đo huyết áp mỗi sáng, tái khám sau 2 tuần.', '2026-05-19 09:30:00', NULL, 1),
 (47, N'Thoái hóa cột sống thắt lưng mức độ nhẹ.', N'Vật lý trị liệu, hạn chế mang vác nặng.', '2026-05-07 13:30:00', NULL, 1),
 (48, N'Đau đầu do căng thẳng, huyết áp bình thường.', N'Paracetamol 500mg khi đau, nghỉ ngơi, ngủ đủ giấc.', '2026-05-01 14:00:00', NULL, 1),
 (50, N'Sức khỏe tổng quát ổn định, các chỉ số trong giới hạn.', N'Duy trì chế độ ăn và vận động, tái khám sau 6 tháng.', '2026-04-20 08:00:00', NULL, 1),
 (51, N'Viêm dạ dày nhẹ.', N'Thuốc bao niêm mạc dạ dày, ăn uống đúng giờ.', '2026-04-13 08:30:00', NULL, 1),
 (52, N'Rối loạn giấc ngủ do áp lực công việc.', N'Điều chỉnh sinh hoạt, hạn chế cà phê buổi chiều.', '2026-04-07 09:00:00', NULL, 1),
 (53, N'Tăng huyết áp độ 1, cần theo dõi tại nhà.', N'Giảm muối, đo huyết áp mỗi sáng, tái khám sau 2 tuần.', '2026-04-01 09:30:00', NULL, 1),
 (54, N'Đường huyết lúc đói ở ngưỡng cao.', N'Điều chỉnh khẩu phần tinh bột, xét nghiệm lại sau 1 tháng.', '2026-03-26 10:00:00', NULL, 1),
 (56, N'Đau đầu do căng thẳng, huyết áp bình thường.', N'Paracetamol 500mg khi đau, nghỉ ngơi, ngủ đủ giấc.', '2026-03-14 14:00:00', NULL, 1),
 (57, N'Viêm họng cấp, chưa có dấu hiệu bội nhiễm.', N'Súc họng nước muối, thuốc giảm ho, uống nhiều nước.', '2026-03-09 15:00:00', NULL, 1),
 (58, N'Sức khỏe tổng quát ổn định, các chỉ số trong giới hạn.', N'Duy trì chế độ ăn và vận động, tái khám sau 6 tháng.', '2026-03-02 08:00:00', NULL, 1),
 (59, N'Viêm dạ dày nhẹ.', N'Thuốc bao niêm mạc dạ dày, ăn uống đúng giờ.', '2026-02-24 08:30:00', NULL, 1),
 (60, N'Rối loạn giấc ngủ do áp lực công việc.', N'Điều chỉnh sinh hoạt, hạn chế cà phê buổi chiều.', '2026-02-18 09:00:00', NULL, 1),
 (61, N'Tăng huyết áp độ 1, cần theo dõi tại nhà.', N'Giảm muối, đo huyết áp mỗi sáng, tái khám sau 2 tuần.', '2026-02-12 09:30:00', NULL, 1),
 (63, N'Thoái hóa cột sống thắt lưng mức độ nhẹ.', N'Vật lý trị liệu, hạn chế mang vác nặng.', '2026-01-31 13:30:00', NULL, 1),
 (4, N'Bệnh nhân có biểu hiện đau lưng kéo dài, cơn đau tăng khi vận động mạnh hoặc ngồi lâu. Không có dấu hiệu yếu liệt chi dưới. Khuyến cáo tiếp tục vật lý trị liệu, duy trì tư thế đúng khi làm việc và theo dõi các triệu chứng bất thường.', N'Đơn thuốc: Thuốc giảm đau chống viêm (như Ibuprofen 400mg, ngày 2 lần sau bữa ăn) trong 7 ngày.  
Hướng dẫn: Tiếp tục vật lý trị liệu, tránh mang vác nặng, duy trì tư thế đúng khi ngồi và đứng, tập các bài tập kéo giãn cột sống tại nhà theo hướng dẫn của bác sĩ vật lý trị liệu. Tái khám sau 4 tuần hoặc sớm hơn nếu đau tăng.', '2026-12-15 23:09:00', '2026-12-15 23:26:39', 1),
 (10, N'Bệnh nhân có chế độ ăn uống chưa cân đối, thiếu rau xanh và trái cây, đồng thời tiêu thụ nhiều thực phẩm giàu đường và chất béo. Khuyến cáo cải thiện thói quen ăn uống bằng cách tăng lượng rau củ, trái cây, ngũ cốc nguyên hạt và giảm đồ chiên xào, thực phẩm chế biến sẵn. Cân nhắc bổ sung vitamin và khoáng chất nếu cần thiết.', N'Bệnh nhân được chẩn đoán theo kết quả khám lâm sàng và hình ảnh. Hướng dẫn điều trị: nghỉ ngơi hợp lý, duy trì chế độ ăn uống cân đối, uống nhiều nước. Đơn thuốc: Paracetamol 500mg, 1 viên mỗi 8 giờ khi đau; nếu cần, bổ sung Vitamin C 500mg, 1 viên mỗi ngày. Theo dõi triệu chứng, tái khám sau 7 ngày hoặc sớm hơn nếu có biểu hiện bất thường.', '2026-12-16 00:56:08', '2026-12-16 00:57:54', 1),
 (5, N'Bệnh nhân không có triệu chứng đau ngực hay khó thở. Huyết áp và nhịp tim ổn định. Khám tim mạch: âm tim đều, không nghe thấy tiếng thổi bất thường. Không thấy dấu hiệu phù hoặc tĩnh mạch cổ nổi. Đề nghị theo dõi định kỳ và duy trì lối sống lành mạnh, kiểm tra tim mạch định kỳ 6–12 tháng.', N'Bệnh nhân hiện tại không có triệu chứng cấp tính nghiêm trọng. Đề nghị theo dõi sức khỏe, duy trì chế độ ăn uống cân đối, nghỉ ngơi đầy đủ và tái khám sau 1 tháng hoặc sớm hơn nếu xuất hiện bất thường.', '2026-12-16 01:21:27', NULL, 0),
 (75, N'Bệnh nhân được chẩn đoán tăng huyết áp giai đoạn 1, cần theo dõi huyết áp định kỳ, duy trì chế độ ăn giảm muối, tăng cường vận động và tái khám sau 1 tháng để đánh giá hiệu quả điều trị.', N'Bệnh nhân được chẩn đoán viêm họng cấp. Đề nghị sử dụng kháng sinh Amoxicillin 500mg, mỗi 8 giờ/lần trong 7 ngày. Có thể dùng thêm thuốc giảm đau hạ sốt Paracetamol 500mg nếu sốt hoặc đau họng nhiều. Uống nhiều nước, nghỉ ngơi hợp lý, tránh tiếp xúc với môi trường ô nhiễm. Hẹn tái khám sau 7 ngày hoặc sớm hơn nếu triệu chứng nặng thêm.', '2026-12-16 01:54:05', NULL, 0),
 (87, N'Kết quả X-quang ngực cho thấy phổi rõ, không có dấu hiệu bất thường về nhu mô hay màng phổi. Tim và trung thất bình thường. Không thấy hình ảnh tổn thương thùy phổi hay tràn dịch màng phổi.', N'Bệnh nhân được chẩn đoán viêm họng cấp. Hướng dẫn: nghỉ ngơi đầy đủ, uống nhiều nước, tránh khói thuốc và thực phẩm cay nóng. Đơn thuốc: Paracetamol 500mg, 1 viên mỗi 6 giờ nếu sốt; Amoxicillin 500mg, 1 viên mỗi 8 giờ trong 7 ngày; Siro ho nếu cần. Tái khám sau 7 ngày hoặc sớm hơn nếu triệu chứng nặng thêm.', '2026-12-16 02:17:08', NULL, 0);

-- 2.8 DiagnosticScans (ScanId 1..16)
INSERT INTO DiagnosticScans (RecordId, ImagePath, AiLabel, Confidence, Status, DoctorConclusion, RejectReason, ScannedAt, ReviewedAt) VALUES
 (2, N'~/Uploads/X-Ray1.png', N'Nghi viêm phổi', 0.91, 'Approved', N'Có đám mờ nhẹ đáy phổi phải, phù hợp viêm phổi giai đoạn sớm.', NULL, '2026-12-15 22:38:43', '2026-12-15 22:38:43'),
 (2, N'~/Uploads/X-Ray2.png', N'Nghi tràn dịch màng phổi', 0.64, 'Rejected', NULL, N'Ảnh mờ, kết quả AI không đáng tin.', '2026-12-15 22:38:43', '2026-12-15 22:38:43'),
 (3, N'~/Uploads/X-Ray3.png', N'Bình thường', 0.78, 'PendingReview', NULL, NULL, '2026-12-15 22:38:43', NULL),
 (3, N'~/Uploads/X-Ray4.png', N'Nghi tràn dịch màng phổi', 0.69, 'PendingReview', NULL, NULL, '2026-12-15 22:38:43', NULL),
 (3, N'~/Uploads/X-Ray5.png', N'Nghi viêm phổi', 0.83, 'PendingReview', NULL, NULL, '2026-12-15 22:38:43', NULL),
 (6, N'~/Uploads/X-Ray2.png', N'Nghi tràn dịch màng phổi', 0.66, 'Approved', N'Đã đối chiếu hình ảnh, kết quả phù hợp với gợi ý của AI.', NULL, '2026-11-27 09:30:00', '2026-11-27 09:30:00'),
 (12, N'~/Uploads/X-Ray3.png', N'Bình thường', 0.72, 'Approved', N'Đã đối chiếu hình ảnh, kết quả phù hợp với gợi ý của AI.', NULL, '2026-10-16 09:00:00', '2026-10-16 09:00:00'),
 (16, N'~/Uploads/X-Ray2.png', N'Bình thường', 0.76, 'Approved', N'Đã đối chiếu hình ảnh, kết quả phù hợp với gợi ý của AI.', NULL, '2026-09-16 15:00:00', '2026-09-16 15:00:00'),
 (22, N'~/Uploads/X-Ray3.png', N'Nghi tràn dịch màng phổi', 0.82, 'Approved', N'Đã đối chiếu hình ảnh, kết quả phù hợp với gợi ý của AI.', NULL, '2026-08-05 14:00:00', '2026-08-05 14:00:00'),
 (32, N'~/Uploads/X-Ray3.png', N'Bình thường', 0.92, 'Approved', N'Đã đối chiếu hình ảnh, kết quả phù hợp với gợi ý của AI.', NULL, '2026-05-25 09:00:00', '2026-05-25 09:00:00'),
 (41, N'~/Uploads/X-Ray2.png', N'Nghi viêm phổi', 0.66, 'Approved', N'Đã đối chiếu hình ảnh, kết quả phù hợp với gợi ý của AI.', NULL, '2026-03-14 14:00:00', '2026-03-14 14:00:00'),
 (46, N'~/Uploads/X-Ray2.png', N'Nghi tràn dịch màng phổi', 0.71, 'Approved', N'Đã đối chiếu hình ảnh, kết quả phù hợp với gợi ý của AI.', NULL, '2026-02-12 09:30:00', '2026-02-12 09:30:00'),
 (48, N'~/Uploads/xray/29729992e6724c93800d0e6219edf994.png', N'Bình thường', 0.71, 'Approved', N'Bình thường', NULL, '2026-12-15 23:23:06', '2026-12-15 23:26:09'),
 (49, N'~/Uploads/xray/815ee10c1ac845419cc1b972839ab7b3.png', N'Nghi tràn dịch màng phổi', 0.66, 'Approved', N'Bình thường', NULL, '2026-12-16 00:56:47', '2026-12-16 00:57:33'),
 (51, N'~/Uploads/xray/392661da0074439aac10a50a88aff182.png', N'Nghi tràn dịch màng phổi', 0.88, 'Approved', N'Bình thường', NULL, '2026-12-16 01:55:00', '2026-12-16 01:55:26'),
 (52, N'~/Uploads/xray/bdab5a956e8d45faa6b9c3222d916213.png', N'Bình thường', 0.66, 'Approved', N'Bình thường', NULL, '2026-12-16 02:17:39', '2026-12-16 02:17:49');

-- 2.9 News (NewsId 1..8, tác giả = Admin)
INSERT INTO News (Title, Summary, Content, PostedAt, AuthorUserId) VALUES
 (N'Khai trương hệ thống đặt lịch khám trực tuyến', N'Bệnh nhân có thể đặt lịch khám ngay tại nhà.', N'Từ hôm nay, phòng khám triển khai hệ thống đặt lịch trực tuyến. Bệnh nhân chọn dịch vụ, bác sĩ và khung giờ phù hợp mà không cần đến quầy.', '2026-12-15 22:38:43', 1),
 (N'AI hỗ trợ sàng lọc ảnh X-quang ngực', N'Bác sĩ vẫn là người quyết định cuối cùng.', N'Hệ thống cung cấp gợi ý dự đoán từ AI cho ảnh X-quang. Kết quả chỉ mang tính tham khảo và phải được bác sĩ phụ trách duyệt trước khi hiển thị cho bệnh nhân.', '2026-12-15 22:38:43', 1),
 (N'5 thói quen tốt cho sức khỏe tim mạch', N'Ăn uống, vận động và ngủ đủ giấc.', N'Duy trì chế độ ăn ít muối, vận động ít nhất 30 phút mỗi ngày, ngủ đủ giấc và kiểm tra huyết áp định kỳ.', '2026-12-15 22:38:43', 1),
 (N'Lịch tiêm phòng cúm mùa đã mở đăng ký', N'Đăng ký tiêm cúm mùa trực tuyến cho cả gia đình.', N'Phòng khám nhận đăng ký tiêm phòng cúm mùa cho người lớn và trẻ em. Bệnh nhân đặt lịch qua mục Dịch vụ và chọn bác sĩ phù hợp.', '2026-11-25 22:38:43', 1),
 (N'Ra mắt gói khám sức khỏe người cao tuổi', N'Khám tổng quát kèm tầm soát các bệnh thường gặp.', N'Gói khám gồm khám tổng quát, đường huyết, mỡ máu, huyết áp và xương khớp, phù hợp người trên 55 tuổi.', '2026-10-31 22:38:43', 1),
 (N'Cách đọc kết quả xét nghiệm máu cơ bản', N'Hiểu các chỉ số thường gặp trong công thức máu.', N'Công thức máu cho biết số lượng hồng cầu, bạch cầu và tiểu cầu. Bác sĩ sẽ giải thích chi tiết khi trả kết quả.', '2026-10-01 22:38:43', 1),
 (N'Bảo vệ mắt khi làm việc nhiều với máy tính', N'Quy tắc 20-20-20 giúp giảm mỏi mắt.', N'Cứ mỗi 20 phút, nhìn xa 20 feet trong 20 giây. Điều chỉnh độ sáng màn hình và khám mắt định kỳ.', '2026-08-27 22:38:43', 1),
 (N'Chăm sóc trẻ em khi giao mùa', N'Giữ ấm, dinh dưỡng đủ và tiêm phòng đúng lịch.', N'Thời điểm giao mùa trẻ dễ mắc bệnh hô hấp. Phụ huynh nên theo dõi thân nhiệt và đưa trẻ đi khám khi sốt kéo dài.', '2026-07-18 22:38:43', 1);
GO

/* ---------------------------------------------------------------------
   3. KIỂM TRA NHANH (số dòng mong đợi: 38, 8, 24, 12, 25, 88, 52, 16, 8)
   --------------------------------------------------------------------- */
SELECT (SELECT COUNT(*) FROM Users)           AS Users,
       (SELECT COUNT(*) FROM Departments)     AS Departments,
       (SELECT COUNT(*) FROM Services)        AS Services,
       (SELECT COUNT(*) FROM Doctors)         AS Doctors,
       (SELECT COUNT(*) FROM Patients)        AS Patients,
       (SELECT COUNT(*) FROM Appointments)    AS Appointments,
       (SELECT COUNT(*) FROM MedicalRecords)  AS MedicalRecords,
       (SELECT COUNT(*) FROM DiagnosticScans) AS DiagnosticScans,
       (SELECT COUNT(*) FROM News)            AS News;
GO
