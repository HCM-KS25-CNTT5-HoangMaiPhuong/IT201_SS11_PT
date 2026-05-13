DROP PROCEDURE IF EXISTS GetPatientDebt;
DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_due DECIMAL(18,2),
    OUT p_message VARCHAR(100)
)
BEGIN

    DECLARE v_count INT DEFAULT 0;

    -- Trường hợp NULL cả 2
    IF p_patient_id IS NULL AND p_phone IS NULL THEN

        SET p_total_due = 0;
        SET p_message = 'Lỗi: Phải nhập ID hoặc số điện thoại';

    ELSE

        -- Tìm theo ID
        IF p_patient_id IS NOT NULL THEN

            SELECT COUNT(*)
            INTO v_count
            FROM Patients
            WHERE patient_id = p_patient_id;

            IF v_count > 0 THEN

                SELECT pi.total_due
                INTO p_total_due
                FROM Patient_Invoices pi
                WHERE pi.patient_id = p_patient_id;

                SET p_message = 'Tra cứu thành công';

            ELSE

                SET p_total_due = 0;
                SET p_message = 'Không tìm thấy bệnh nhân';

            END IF;

        -- Tìm theo Phone
        ELSE

            SELECT COUNT(*)
            INTO v_count
            FROM Patients
            WHERE phone = p_phone;

            IF v_count > 0 THEN

                SELECT pi.total_due
                INTO p_total_due
                FROM Patient_Invoices pi
                JOIN Patients p
                    ON pi.patient_id = p.patient_id
                WHERE p.phone = p_phone;

                SET p_message = 'Tra cứu thành công';

            ELSE

                SET p_total_due = 0;
                SET p_message = 'Không tìm thấy bệnh nhân';

            END IF;

        END IF;

    END IF;

END //

DELIMITER ;
-- NGIỆM THU
-- (1) Chỉ truyền ID
CALL GetPatientDebt(
    1,
    NULL,
    @total_due,
    @message
);
SELECT @total_due, @message;

-- (2) Chỉ truyền Phone
CALL GetPatientDebt(
    NULL,
    '0912222333',
    @total_due,
    @message
);

SELECT @total_due, @message;

-- (3) Truyền NULL cả 2
CALL GetPatientDebt(
    NULL,
    NULL,
    @total_due,
    @message
);

SELECT @total_due, @message;



-- (4) Truyền dữ liệu không tồn tại
CALL GetPatientDebt(
    999,
    NULL,
    @total_due,
    @message
);

SELECT @total_due, @message;