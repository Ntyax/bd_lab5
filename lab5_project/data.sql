CREATE DATABASE IF NOT EXISTS it_inventory_lab3
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE it_inventory_lab3;


DROP TABLE IF EXISTS equipment_assignments;   
DROP TABLE IF EXISTS computer_configurations; 
DROP TABLE IF EXISTS hardware_items;          
DROP TABLE IF EXISTS equipment_models;        
DROP TABLE IF EXISTS workplaces;              
DROP TABLE IF EXISTS employees;               
DROP TABLE IF EXISTS departments;             
DROP TABLE IF EXISTS processors;
DROP TABLE IF EXISTS manufacturers;
DROP TABLE IF EXISTS equipment_types;
DROP TABLE IF EXISTS offices;


CREATE TABLE offices (
    office_id INT AUTO_INCREMENT PRIMARY KEY,
    city      VARCHAR(100) NOT NULL,
    address   VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE equipment_types (
    type_id   INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(100) UNIQUE NOT NULL
) ENGINE=InnoDB;

CREATE TABLE manufacturers (
    manufacturer_id   INT AUTO_INCREMENT PRIMARY KEY,
    manufacturer_name VARCHAR(100) UNIQUE NOT NULL
) ENGINE=InnoDB;

CREATE TABLE processors (
    cpu_id    INT AUTO_INCREMENT PRIMARY KEY,
    cpu_name  VARCHAR(100) UNIQUE NOT NULL,
    cpu_ghz   DECIMAL(3,1) NOT NULL,
    cpu_cores TINYINT NOT NULL
) ENGINE=InnoDB;

CREATE TABLE departments (
    department_id   INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    office_id       INT NOT NULL,
    CONSTRAINT fk_departments_office
        FOREIGN KEY (office_id) REFERENCES offices (office_id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE employees (
    employee_id   INT AUTO_INCREMENT PRIMARY KEY,
    first_name    VARCHAR(50)  NOT NULL,
    last_name     VARCHAR(50)  NOT NULL,
    email         VARCHAR(100) UNIQUE NOT NULL,
    job_title     VARCHAR(100) NOT NULL,
    department_id INT NOT NULL,
    CONSTRAINT fk_employees_department
        FOREIGN KEY (department_id) REFERENCES departments (department_id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE workplaces (
    workplace_id    INT AUTO_INCREMENT PRIMARY KEY,
    office_id       INT NOT NULL,
    room_number     VARCHAR(50) NOT NULL,
    desk_identifier VARCHAR(50) NOT NULL,
    CONSTRAINT fk_workplaces_office
        FOREIGN KEY (office_id) REFERENCES offices (office_id)
        ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE equipment_models (
    model_id        INT AUTO_INCREMENT PRIMARY KEY,
    model_name      VARCHAR(100) NOT NULL,
    type_id         INT NOT NULL,
    manufacturer_id INT NOT NULL,
    CONSTRAINT fk_models_type
        FOREIGN KEY (type_id) REFERENCES equipment_types (type_id),
    CONSTRAINT fk_models_manufacturer
        FOREIGN KEY (manufacturer_id) REFERENCES manufacturers (manufacturer_id)
) ENGINE=InnoDB;

CREATE TABLE hardware_items (
    item_id          INT AUTO_INCREMENT PRIMARY KEY,
    serial_number    VARCHAR(100) UNIQUE NOT NULL,
    inventory_number VARCHAR(100) UNIQUE NOT NULL,
    model_id         INT NOT NULL,
    status           ENUM('Available', 'In Use', 'Repair', 'Decommissioned')
                     NOT NULL DEFAULT 'Available',
    purchase_date    DATE NOT NULL,
    CONSTRAINT fk_items_model
        FOREIGN KEY (model_id) REFERENCES equipment_models (model_id)
) ENGINE=InnoDB;

CREATE TABLE computer_configurations (
    config_id  INT AUTO_INCREMENT PRIMARY KEY,
    item_id    INT UNIQUE NOT NULL,
    cpu_id     INT NOT NULL,
    ram_gb     INT NOT NULL,
    storage_gb INT NOT NULL,
    os         VARCHAR(50) NOT NULL,
    CONSTRAINT fk_config_item
        FOREIGN KEY (item_id) REFERENCES hardware_items (item_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_config_cpu
        FOREIGN KEY (cpu_id) REFERENCES processors (cpu_id)
) ENGINE=InnoDB;

CREATE TABLE equipment_assignments (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    item_id       INT NOT NULL,
    employee_id   INT NOT NULL,
    workplace_id  INT DEFAULT NULL,
    assigned_date DATE NOT NULL,
    return_date   DATE DEFAULT NULL,
    CONSTRAINT fk_assign_item
        FOREIGN KEY (item_id) REFERENCES hardware_items (item_id),
    CONSTRAINT fk_assign_employee
        FOREIGN KEY (employee_id) REFERENCES employees (employee_id),
    CONSTRAINT fk_assign_workplace
        FOREIGN KEY (workplace_id) REFERENCES workplaces (workplace_id)
) ENGINE=InnoDB;


CREATE INDEX idx_employee_last_name          ON employees (last_name);
CREATE INDEX idx_hardware_status             ON hardware_items (status);
CREATE INDEX idx_assignments_dates           ON equipment_assignments (assigned_date, return_date);
CREATE INDEX idx_assignments_employee_return ON equipment_assignments (employee_id, return_date);
CREATE INDEX idx_config_ram                  ON computer_configurations (ram_gb);


INSERT INTO offices (city, address) VALUES
('Київ',            'вул. Хрещатик, 15'),
('Львів',           'вул. Наукова, 35'),
('Харків',          'пл. Свободи, 5'),
('Одеса',           'вул. Дерибасівська, 10'),
('Дніпро',          'просп. Дмитра Яворницького, 40'),
('Вінниця',         'вул. Соборна, 25'),
('Запоріжжя',       'просп. Соборний, 120'),
('Івано-Франківськ','вул. Незалежності, 8'),
('Чернівці',        'вул. Ольги Кобилянської, 17'),
('Ужгород',         'пл. Народна, 3');

INSERT INTO equipment_types (type_name) VALUES
('Ноутбук'),
('Монітор'),
('Принтер'),
('Роутер'),
('IP-телефон'),
('Настільний ПК'),
('Точка доступу'),
('Мережевий комутатор'),
('Сканер'),
('Док-станція');

INSERT INTO manufacturers (manufacturer_name) VALUES
('Apple'), ('Dell'), ('HP'), ('Cisco'), ('Yealink'),
('Lenovo'), ('Ubiquiti'), ('Asus'), ('LG'), ('Canon');

INSERT INTO processors (cpu_name, cpu_ghz, cpu_cores) VALUES
('Apple M1 Max',         3.2, 10),
('Intel Core i7-1185G7', 3.0,  4),
('Intel Core i5-1235U',  3.3, 10),
('Intel Core i7-1260P',  3.4, 12),
('Apple M2',             3.5,  8),
('Intel Core i3-1115G4', 3.0,  2),
('Intel Core i7-12700',  3.6, 12),
('AMD Ryzen 5 5600H',    3.3,  6),
('Intel Core i5-12400',  2.5,  6),
('Intel Core i9-13900H', 4.1, 14);

INSERT INTO departments (department_name, office_id) VALUES
('Розробка ПЗ',   1),
('QA Automation', 1),
('DevOps Team',   2),
('UI/UX Design',  3),
('Management',    2),
('HR',            1),
('Бухгалтерія',   2),
('IT-підтримка',  3),
('Маркетинг',     4),
('Data Science',  5);

INSERT INTO employees (first_name, last_name, email, job_title, department_id) VALUES
('Олександр', 'Петренко',  'o.petrenko@company.com',   'Senior Developer',     1),
('Марія',     'Коваленко', 'm.kovalenko@company.com',  'Junior Developer',     1),
('Іван',      'Шевченко',  'i.shevchenko@company.com', 'QA Engineer',          2),
('Софія',     'Мельник',   's.melnyk@company.com',     'DevOps Engineer',      3),
('Андрій',    'Бойко',     'a.boyko@company.com',      'UI/UX Designer',       4),
('Юлія',      'Ткаченко',  'y.tkachenko@company.com',  'Project Manager',      5),
('Павло',     'Гриценко',  'p.hrytsenko@company.com',  'Team Lead',            1),
('Наталія',   'Лисенко',   'n.lysenko@company.com',    'Senior Developer',     1),
('Віктор',    'Кравченко', 'v.kravchenko@company.com', 'QA Engineer',          2),
('Тетяна',    'Мороз',     't.moroz@company.com',      'System Administrator', 3),
('Богдан',    'Олійник',   'b.oliinyk@company.com',    'IT Support Specialist',8),
('Оксана',    'Савчук',    'o.savchuk@company.com',    'HR Manager',           6),
('Дмитро',    'Гончар',    'd.honchar@company.com',    'Data Scientist',      10);

INSERT INTO workplaces (office_id, room_number, desk_identifier) VALUES
(1, 'Кімната 402', 'Стіл №12'),   
(1, 'Кімната 402', 'Стіл №13'),   
(2, 'Кімната 201', 'Стіл №05'),   
(2, 'Кімната 203', 'Стіл №01'),   
(3, 'Кімната 101', 'Стіл №03'),   
(3, 'Кімната 105', 'Стіл №07'),   
(1, 'Кімната 405', 'Стіл №02'),   
(1, 'Кімната 410', 'Стіл №04'),   
(2, 'Кімната 210', 'Стіл №09'),   
(2, 'Кімната 212', 'Стіл №02');   

INSERT INTO equipment_models (model_name, type_id, manufacturer_id) VALUES
('MacBook Pro 16',     1, 1),   
('Latitude 5520',      1, 2),   
('UltraSharp U2722D',  2, 2),   
('LaserJet Pro M404n', 3, 3),   
('SIP-T54W',           5, 5),   
('ThinkPad T14',       1, 6),   
('EliteBook 840 G9',   1, 3),   
('MacBook Air M2',     1, 1),   
('OptiPlex 7010',      6, 2),   
('ExpertBook B5',      1, 8),   
('Catalyst 9200',      4, 4),   
('UniFi U6-Pro',       7, 7);   

INSERT INTO hardware_items (serial_number, inventory_number, model_id, status, purchase_date) VALUES
('C02G901NMD6R', 'INV-0001', 1,  'In Use',    '2024-01-15'),   
('DL-5520-441',  'INV-0002', 2,  'In Use',    '2023-05-10'),   
('DL-5520-498',  'INV-0003', 2,  'Available', '2023-05-10'),   
('LN-T14-001',   'INV-0004', 6,  'In Use',    '2023-09-12'),   
('HP-840-002',   'INV-0005', 7,  'In Use',    '2023-11-03'),   
('AP-MBA-003',   'INV-0006', 8,  'In Use',    '2024-04-18'),   
('LN-T14-004',   'INV-0007', 6,  'In Use',    '2022-12-05'),   
('DL-OPT-005',   'INV-0008', 9,  'In Use',    '2023-03-21'),   
('AS-EB5-006',   'INV-0009', 10, 'In Use',    '2024-02-14'),   
('DL-OPT-007',   'INV-0010', 9,  'In Use',    '2023-03-21'),   
('US-2722-101',  'INV-0011', 3,  'In Use',    '2023-08-20'),   
('YL-T54W-333',  'INV-0012', 5,  'In Use',    '2024-03-10'),   
('US-2722-102',  'INV-0013', 3,  'In Use',    '2023-08-20'),   
('YL-T54W-334',  'INV-0014', 5,  'In Use',    '2023-12-12'),   
('HP-M404-099',  'INV-0015', 4,  'Repair',    '2022-11-12');   

INSERT INTO computer_configurations (item_id, cpu_id, ram_gb, storage_gb, os) VALUES
(1,  1, 32, 1024, 'macOS Sonoma'),
(2,  2, 16,  512, 'Windows 11 Pro'),
(3,  2, 16,  512, 'Windows 11 Pro'),
(4,  3, 16,  512, 'Windows 11 Pro'),
(5,  4, 32, 1024, 'Windows 11 Pro'),
(6,  5,  8,  256, 'macOS Sonoma'),
(7,  6,  8,  256, 'Windows 11 Pro'),
(8,  7, 32, 1024, 'Windows 11 Pro'),
(9,  8, 16,  512, 'Windows 11 Pro'),
(10, 9, 16,  512, 'Windows 11 Pro');

INSERT INTO equipment_assignments (item_id, employee_id, workplace_id, assigned_date, return_date) VALUES
(1,  1,  1,  '2024-02-01', NULL),           
(11, 1,  1,  '2024-02-01', NULL),           
(12, 1,  5,  '2024-05-10', NULL),           
(2,  2,  2,  '2023-06-01', NULL),           
(7,  3,  3,  '2024-01-20', NULL),           
(6,  4,  9,  '2024-04-25', NULL),           
(8,  4,  9,  '2023-04-01', NULL),           
(4,  7,  7,  '2023-09-20', NULL),           
(13, 7,  7,  '2023-09-20', NULL),           
(14, 7,  4,  '2024-01-10', NULL),           
(5,  8,  8,  '2023-11-10', NULL),           
(9,  5,  6,  '2024-02-20', NULL),           
(10, 10, 10, '2023-04-15', NULL),           
(7,  9,  2,  '2023-01-10', '2023-12-20');   


SELECT 'offices' AS table_name, COUNT(*) AS rows_cnt FROM offices
UNION ALL SELECT 'equipment_types',        COUNT(*) FROM equipment_types
UNION ALL SELECT 'manufacturers',          COUNT(*) FROM manufacturers
UNION ALL SELECT 'processors',             COUNT(*) FROM processors
UNION ALL SELECT 'departments',            COUNT(*) FROM departments
UNION ALL SELECT 'employees',              COUNT(*) FROM employees
UNION ALL SELECT 'workplaces',             COUNT(*) FROM workplaces
UNION ALL SELECT 'equipment_models',       COUNT(*) FROM equipment_models
UNION ALL SELECT 'hardware_items',         COUNT(*) FROM hardware_items
UNION ALL SELECT 'computer_configurations',COUNT(*) FROM computer_configurations
UNION ALL SELECT 'equipment_assignments',  COUNT(*) FROM equipment_assignments;

SELECT table_name,
       index_name,
       GROUP_CONCAT(column_name ORDER BY seq_in_index) AS columns_in_index
FROM information_schema.statistics
WHERE table_schema = 'it_inventory_lab3'
  AND index_name LIKE 'idx\_%'
GROUP BY table_name, index_name
ORDER BY table_name, index_name;