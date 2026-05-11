DROP PROCEDURE IF EXISTS FindAvailableBed;

DELIMITER //

CREATE PROCEDURE FindAvailableBed(
    IN p_dept_id INT,
    OUT p_bed_id INT
)
BEGIN
    SELECT bed_id
    INTO p_bed_id
    FROM Beds
    WHERE dept_id = p_dept_id
      AND patient_id IS NULL
    LIMIT 1;
END //

DELIMITER ;

DROP PROCEDURE IF EXISTS AdmitPatient;

DELIMITER //

CREATE PROCEDURE AdmitPatient(
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_appointment_time DATETIME,
    IN p_dept_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_bed_id INT;
    DECLARE v_exists INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Loi he thong - da rollback';
    END;

    START TRANSACTION;

    -- Check patient dang noi tru
    SELECT COUNT(*)
    INTO v_exists
    FROM Beds
    WHERE patient_id = p_patient_id;

    IF v_exists > 0 THEN
        ROLLBACK;
        SET p_message = 'Tu choi: Benh nhan dang luu tru';

    ELSE

        -- Check khoa ton tai
        SELECT COUNT(*)
        INTO v_exists
        FROM Departments
        WHERE dept_id = p_dept_id;

        IF v_exists = 0 THEN
            ROLLBACK;
            SET p_message = 'Tu choi: Khoa khong ton tai';

        ELSE

            -- Goi procedure phu
            CALL FindAvailableBed(p_dept_id, v_bed_id);

            IF v_bed_id IS NULL THEN
                ROLLBACK;
                SET p_message = 'Tu choi: Khoa hien da het giuong';

            ELSE

                -- Tao lich kham
                INSERT INTO Appointments(
                    appointment_id,
                    patient_id,
                    doctor_id,
                    appointment_date,
                    status
                )
                VALUES(
                    (SELECT IFNULL(MAX(appointment_id),100)+1 FROM Appointments),
                    p_patient_id,
                    p_doctor_id,
                    p_appointment_time,
                    'Pending'
                );

                -- Gan giuong
                UPDATE Beds
                SET patient_id = p_patient_id
                WHERE bed_id = v_bed_id;

                COMMIT;

                SET p_message =
                CONCAT('Nhap vien thanh cong - Bed ID: ', v_bed_id);

            END IF;

        END IF;

    END IF;

END //

DELIMITER ;