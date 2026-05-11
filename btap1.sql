-- phần A
CALL PayHospitalFee(1,500000);

SELECT * FROM Wallets;
SELECT * FROM Patient_Invoices;

/*
Giải thích ACID bị vi phạm
Sự cố này vi phạm tính Atomicity (Tính nguyên tử) trong nguyên lý ACID.
Một transaction phải đảm bảo:
	Hoặc tất cả thao tác cùng thành công.
	Hoặc nếu xảy ra lỗi thì toàn bộ phải quay lui (ROLLBACK).
Trong trường hợp này:
	Tiền đã bị trừ khỏi ví.
	Nhưng công nợ chưa được giảm.
=> Giao dịch bị thực hiện dang dở.
*/

-- phần B
DROP PROCEDURE IF EXISTS PayHospitalFee;

DELIMITER //

CREATE PROCEDURE PayHospitalFee(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;

    UPDATE Wallets
    SET balance = balance - p_amount
    WHERE patient_id = p_patient_id;

    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Loi he thong';

    UPDATE Patient_Invoices
    SET total_due = total_due - p_amount
    WHERE patient_id = p_patient_id;
    COMMIT;
END //
DELIMITER ;

CALL PayHospitalFee(1,500000);
SELECT * FROM Wallets;
SELECT * FROM Patient_Invoices;