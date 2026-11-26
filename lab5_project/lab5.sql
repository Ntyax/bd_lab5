USE it_inventory_lab3;

DROP TABLE IF EXISTS maintenance_records;
DROP TABLE IF EXISTS employees_delete_log;
DROP TABLE IF EXISTS hardware_items_update_log;
DROP TRIGGER   IF EXISTS trg_maint_bi;
DROP TRIGGER   IF EXISTS trg_maint_bu;
DROP TRIGGER   IF EXISTS trg_items_bd;
DROP TRIGGER   IF EXISTS trg_items_bu;
DROP TRIGGER   IF EXISTS trg_items_au;
DROP TRIGGER   IF EXISTS trg_workplaces_bi;
DROP TRIGGER   IF EXISTS trg_workplaces_bu;
DROP TRIGGER   IF EXISTS trg_employees_ad;
DROP PROCEDURE IF EXISTS sp_insert_employee;
DROP PROCEDURE IF EXISTS sp_assign_equipment;
DROP PROCEDURE IF EXISTS sp_insert_nonames;
DROP FUNCTION  IF EXISTS fn_ram_stat;
DROP PROCEDURE IF EXISTS sp_ram_stat;
DROP PROCEDURE IF EXISTS sp_split_offices_random;

CREATE TABLE maintenance_records (
    record_id   INT AUTO_INCREMENT PRIMARY KEY,
    item_id     INT           NOT NULL,   
    description VARCHAR(255)  NOT NULL,
    cost        DECIMAL(10,2) NULL,
    record_date DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    KEY idx_maint_item (item_id)          
) ENGINE=InnoDB;

CREATE TABLE employees_delete_log (
    log_id      INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT,
    first_name  VARCHAR(50),
    last_name   VARCHAR(50),
    email       VARCHAR(100),
    deleted_at  DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB;

CREATE TABLE hardware_items_update_log (
    log_id     INT AUTO_INCREMENT PRIMARY KEY,
    item_id    INT,
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    changed_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB;

DELIMITER $$

CREATE TRIGGER trg_maint_bi BEFORE INSERT ON maintenance_records
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM hardware_items WHERE item_id = NEW.item_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'maintenance_records.item_id: such hardware item does not exist';
    END IF;
END$$

CREATE TRIGGER trg_maint_bu BEFORE UPDATE ON maintenance_records
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM hardware_items WHERE item_id = NEW.item_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'maintenance_records.item_id: such hardware item does not exist';
    END IF;
END$$

CREATE TRIGGER trg_items_bd BEFORE DELETE ON hardware_items
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM maintenance_records WHERE item_id = OLD.item_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot delete hardware item: it still has maintenance records';
    END IF;
END$$

CREATE TRIGGER trg_items_bu BEFORE UPDATE ON hardware_items
FOR EACH ROW
BEGIN
    IF NEW.item_id <> OLD.item_id
       AND EXISTS (SELECT 1 FROM maintenance_records WHERE item_id = OLD.item_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot change item_id: it still has maintenance records';
    END IF;
END$$

CREATE TRIGGER trg_workplaces_bi BEFORE INSERT ON workplaces
FOR EACH ROW
BEGIN
    IF NEW.room_number LIKE '%00' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'workplaces.room_number must not end with 00';
    END IF;
END$$

CREATE TRIGGER trg_workplaces_bu BEFORE UPDATE ON workplaces
FOR EACH ROW
BEGIN
    IF NEW.room_number LIKE '%00' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'workplaces.room_number must not end with 00';
    END IF;
END$$

CREATE TRIGGER trg_employees_ad AFTER DELETE ON employees
FOR EACH ROW
BEGIN
    INSERT INTO employees_delete_log (employee_id, first_name, last_name, email)
    VALUES (OLD.employee_id, OLD.first_name, OLD.last_name, OLD.email);
END$$

CREATE TRIGGER trg_items_au AFTER UPDATE ON hardware_items
FOR EACH ROW
BEGIN
    INSERT INTO hardware_items_update_log (item_id, old_status, new_status)
    VALUES (OLD.item_id, OLD.status, NEW.status);
END$$

CREATE PROCEDURE sp_insert_employee(
    IN p_first_name    VARCHAR(50),
    IN p_last_name     VARCHAR(50),
    IN p_email         VARCHAR(100),
    IN p_job_title     VARCHAR(100),
    IN p_department_id INT
)
BEGIN
    INSERT INTO employees (first_name, last_name, email, job_title, department_id)
    VALUES (p_first_name, p_last_name, p_email, p_job_title, p_department_id);

    SELECT LAST_INSERT_ID() AS employee_id;
END$$

CREATE PROCEDURE sp_assign_equipment(
    IN p_last_name        VARCHAR(50),
    IN p_first_name       VARCHAR(50),
    IN p_inventory_number VARCHAR(100),
    IN p_assigned_date    DATE          
)
BEGIN
    DECLARE v_employee_id INT DEFAULT NULL;
    DECLARE v_item_id     INT DEFAULT NULL;

    SELECT employee_id INTO v_employee_id FROM employees
     WHERE last_name = p_last_name AND first_name = p_first_name LIMIT 1;
    SELECT item_id INTO v_item_id FROM hardware_items
     WHERE inventory_number = p_inventory_number LIMIT 1;

    IF v_employee_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Employee with such last name and first name not found';
    END IF;
    IF v_item_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hardware item with such inventory number not found';
    END IF;

    INSERT INTO equipment_assignments (item_id, employee_id, assigned_date)
    VALUES (v_item_id, v_employee_id, COALESCE(p_assigned_date, CURDATE()));

    SELECT LAST_INSERT_ID() AS assignment_id, v_employee_id AS employee_id, v_item_id AS item_id;
END$$

CREATE PROCEDURE sp_insert_nonames()
BEGIN
    DECLARE v_start INT;
    DECLARE i INT DEFAULT 0;

    SELECT COALESCE(MAX(CAST(SUBSTRING(manufacturer_name, 7) AS UNSIGNED)), 0) + 1
      INTO v_start
      FROM manufacturers
     WHERE manufacturer_name REGEXP '^Noname[0-9]+$';

    WHILE i < 10 DO
        INSERT INTO manufacturers (manufacturer_name) VALUES (CONCAT('Noname', v_start + i));
        SET i = i + 1;
    END WHILE;

    SELECT CONCAT('Noname', v_start)     AS first_inserted,
           CONCAT('Noname', v_start + 9) AS last_inserted;
END$$

CREATE FUNCTION fn_ram_stat(p_func VARCHAR(3))
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_result DECIMAL(12,2) DEFAULT NULL;

    CASE UPPER(p_func)
        WHEN 'MAX' THEN SELECT MAX(ram_gb) INTO v_result FROM computer_configurations;
        WHEN 'MIN' THEN SELECT MIN(ram_gb) INTO v_result FROM computer_configurations;
        WHEN 'SUM' THEN SELECT SUM(ram_gb) INTO v_result FROM computer_configurations;
        WHEN 'AVG' THEN SELECT AVG(ram_gb) INTO v_result FROM computer_configurations;
        ELSE SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'func must be MAX, MIN, SUM or AVG';
    END CASE;

    RETURN v_result;
END$$

CREATE PROCEDURE sp_ram_stat(IN p_func VARCHAR(3))
BEGIN
    SELECT UPPER(p_func) AS func, fn_ram_stat(p_func) AS result;
END$$

CREATE PROCEDURE sp_split_offices_random()
BEGIN
    DECLARE v_done   INT DEFAULT 0;
    DECLARE v_id     INT;
    DECLARE v_ts     VARCHAR(30);
    DECLARE v_t1     VARCHAR(64);
    DECLARE v_t2     VARCHAR(64);
    DECLARE v_target VARCHAR(64);

    DECLARE cur CURSOR FOR SELECT office_id FROM offices;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    SET v_ts = DATE_FORMAT(NOW(6), '%Y%m%d_%H%i%s_%f');
    SET v_t1 = CONCAT('offices_', v_ts, '_a');
    SET v_t2 = CONCAT('offices_', v_ts, '_b');

    SET @sql = CONCAT('CREATE TABLE `', v_t1, '` LIKE offices');
    PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
    SET @sql = CONCAT('CREATE TABLE `', v_t2, '` LIKE offices');
    PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_id;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        IF RAND() < 0.5 THEN
            SET v_target = v_t1;
        ELSE
            SET v_target = v_t2;
        END IF;

        SET @sql = CONCAT('INSERT INTO `', v_target, '` SELECT * FROM offices WHERE office_id = ', v_id);
        PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
    END LOOP;
    CLOSE cur;

    SET @sql = CONCAT('SELECT COUNT(*) INTO @cnt1 FROM `', v_t1, '`');
    PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
    SET @sql = CONCAT('SELECT COUNT(*) INTO @cnt2 FROM `', v_t2, '`');
    PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

    SELECT v_t1 AS table_1, @cnt1 AS rows_in_table_1,
           v_t2 AS table_2, @cnt2 AS rows_in_table_2;
END$$

DELIMITER ;

INSERT INTO maintenance_records (item_id, description, cost) VALUES
    (15, 'Заміна фотобарабана',        1200.00),
    (15, 'Чистка тракту подачі паперу',  300.00),
    (2,  'Заміна батареї',              1800.00),
    (7,  'Оновлення BIOS',                 0.00);
