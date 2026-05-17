-- Xóa database cũ nếu đã tồn tại
DROP DATABASE IF EXISTS RikkeiClinicDB;

-- Tạo database mới
CREATE DATABASE RikkeiClinicDB;

USE RikkeiClinicDB;

-- Tạo bảng Appointments
CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    appointment_date DATETIME
);

-- Thêm dữ liệu mẫu
INSERT INTO Appointments
VALUES
(101, 'Nguyen Van A', '2026-06-20 09:00:00'),
(102, 'Tran Thi B', '2026-06-21 10:00:00'),
(103, 'Le Van C', '2026-06-22 14:00:00'),
(104, 'Pham Thi D', '2026-06-23 15:00:00');

-- =========================
-- Trigger cũ bị lỗi logic
-- =========================
DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    IF OLD.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không thể đặt lịch khám trong quá khứ!';
    END IF;

END //

DELIMITER ;

-- Tái hiện lỗi
-- Hệ thống vẫn cho phép cập nhật về quá khứ
UPDATE Appointments
SET appointment_date = '2024-01-10 08:00:00'
WHERE appointment_id = 104;

-- Kiểm tra dữ liệu sau lỗi
SELECT * FROM Appointments;

-- =========================
-- Xóa trigger sai
-- =========================
DROP TRIGGER IF EXISTS PreventPastAppointments;

-- =========================
-- Trigger mới đúng logic
-- =========================
DELIMITER //

CREATE TRIGGER PreventPastAppointments
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    IF NEW.appointment_date < NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không thể đặt lịch khám trong quá khứ!';
    END IF;

END //

DELIMITER ;

-- Test trigger mới
-- Lệnh này sẽ bị chặn
UPDATE Appointments
SET appointment_date = '2024-01-10 08:00:00'
WHERE appointment_id = 104;

-- Test cập nhật hợp lệ
UPDATE Appointments
SET appointment_date = '2027-07-10 08:00:00'
WHERE appointment_id = 104;

-- Xem dữ liệu cuối cùng
SELECT * FROM Appointments;