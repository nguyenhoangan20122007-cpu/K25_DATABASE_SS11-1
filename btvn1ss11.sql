-- 1. Xóa thủ tục cũ đang bị lỗi logic
DROP PROCEDURE IF EXISTS CancelAppointment;

-- 2. Thiết lập Delimiter để viết khối lệnh Procedure
DELIMITER //

CREATE PROCEDURE CancelAppointment(IN p_appointment_id INT)
BEGIN
    IF NOT EXISTS (
        SELECT 1 
        FROM Appointments 
        WHERE appointment_id = p_appointment_id 
        AND status = 'Pending'
    ) THEN
        -- Nếu không tìm thấy hoặc trạng thái khác 'Pending', phát tín hiệu lỗi
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi nghiệp vụ: Chỉ được phép hủy những lịch khám đang ở trạng thái Pending.';
    
    ELSE
        -- Chỉ khi thỏa mãn điều kiện IF bên trên, câu lệnh UPDATE mới được chạy
        UPDATE Appointments
        SET status = 'Cancelled'
        WHERE appointment_id = p_appointment_id;
        
        -- Trả về thông báo xác nhận (Tùy chọn cho ứng dụng)
        SELECT 'Thành công: Lịch hẹn đã được chuyển sang trạng thái Đã hủy.' AS Result;
    END IF;
END //

DELIMITER ;
