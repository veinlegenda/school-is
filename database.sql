-- База данных информационной системы МБОУ СОШ
-- Таблицы соответствуют диаграмме IS_MBOU_SOSH.drawio (22 таблицы).
-- Подходит для PostgreSQL, MySQL и SQLite: идентификаторы задаются вручную.

-- ===== 1. Таблицы =====

CREATE TABLE school (
    school_id   INTEGER PRIMARY KEY,
    name        VARCHAR(200) NOT NULL,
    address     VARCHAR(255),
    director    VARCHAR(150),
    phone       VARCHAR(30)
);

CREATE TABLE subject (
    subject_id      INTEGER PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    hours_per_week  INTEGER CHECK (hours_per_week > 0)
);

CREATE TABLE staff (
    staff_id    INTEGER PRIMARY KEY,
    school_id   INTEGER NOT NULL REFERENCES school(school_id),
    full_name   VARCHAR(150) NOT NULL,
    position    VARCHAR(100)
);

CREATE TABLE teacher (
    teacher_id        INTEGER PRIMARY KEY,
    staff_id          INTEGER NOT NULL REFERENCES staff(staff_id),
    subject_id        INTEGER NOT NULL REFERENCES subject(subject_id),
    category          VARCHAR(50),
    experience_years  INTEGER
);

CREATE TABLE class (
    class_id          INTEGER PRIMARY KEY,
    school_id         INTEGER NOT NULL REFERENCES school(school_id),
    name              VARCHAR(10) NOT NULL,          -- например, 9А
    homeroom_teacher  INTEGER REFERENCES teacher(teacher_id)
);

CREATE TABLE student (
    student_id      INTEGER PRIMARY KEY,
    class_id        INTEGER NOT NULL REFERENCES class(class_id),
    full_name       VARCHAR(150) NOT NULL,
    birth_date      DATE,
    birth_place     VARCHAR(150),
    gender          CHAR(1) CHECK (gender IN ('М', 'Ж')),
    citizenship     VARCHAR(60),
    reg_address     VARCHAR(255),                    -- адрес регистрации
    actual_address  VARCHAR(255),                    -- адрес фактического проживания
    snils           VARCHAR(14),
    esia_id         VARCHAR(30),                     -- учётная запись на Госуслугах
    phone           VARCHAR(30),
    photo_path      VARCHAR(255)                     -- фото для пропуска и личного дела
);

CREATE TABLE grade (
    grade_id    INTEGER PRIMARY KEY,
    student_id  INTEGER NOT NULL REFERENCES student(student_id),
    subject_id  INTEGER NOT NULL REFERENCES subject(subject_id),
    value       INTEGER NOT NULL CHECK (value BETWEEN 2 AND 5),
    grade_date  DATE NOT NULL
);

CREATE TABLE room (
    room_id     INTEGER PRIMARY KEY,
    school_id   INTEGER NOT NULL REFERENCES school(school_id),
    number      VARCHAR(10) NOT NULL,
    type        VARCHAR(50),                         -- обычный, информатики
    seats       INTEGER
);

CREATE TABLE schedule (
    lesson_id      INTEGER PRIMARY KEY,
    class_id       INTEGER NOT NULL REFERENCES class(class_id),
    teacher_id     INTEGER NOT NULL REFERENCES teacher(teacher_id),
    room_id        INTEGER NOT NULL REFERENCES room(room_id),
    subject_id     INTEGER NOT NULL REFERENCES subject(subject_id),
    weekday        INTEGER NOT NULL CHECK (weekday BETWEEN 1 AND 5),
    lesson_number  INTEGER NOT NULL CHECK (lesson_number BETWEEN 1 AND 8)
);

CREATE TABLE computer (
    computer_id  INTEGER PRIMARY KEY,
    room_id      INTEGER NOT NULL REFERENCES room(room_id),
    inv_number   VARCHAR(30) NOT NULL,
    model        VARCHAR(100),
    os           VARCHAR(50)
);

CREATE TABLE laptop (
    laptop_id   INTEGER PRIMARY KEY,
    room_id     INTEGER NOT NULL REFERENCES room(room_id),
    inv_number  VARCHAR(30) NOT NULL,
    os          VARCHAR(50) DEFAULT 'Linux'
);

CREATE TABLE software (
    software_id   INTEGER PRIMARY KEY,
    name          VARCHAR(100) NOT NULL,
    version       VARCHAR(30),
    license_type  VARCHAR(50),
    computer_id   INTEGER REFERENCES computer(computer_id),
    laptop_id     INTEGER REFERENCES laptop(laptop_id)
);

CREATE TABLE laptop_loan (
    loan_id      INTEGER PRIMARY KEY,
    laptop_id    INTEGER NOT NULL REFERENCES laptop(laptop_id),
    student_id   INTEGER NOT NULL REFERENCES student(student_id),
    loan_date    DATE NOT NULL,
    return_date  DATE
);

-- ----- Документы, родители, медицина, посещаемость, результаты -----

CREATE TABLE student_document (
    document_id  INTEGER PRIMARY KEY,
    student_id   INTEGER NOT NULL REFERENCES student(student_id),
    doc_type     VARCHAR(40) NOT NULL,               -- свидетельство о рождении, паспорт
    series       VARCHAR(10),
    number       VARCHAR(20) NOT NULL,
    issued_by    VARCHAR(200),
    issue_date   DATE
);

CREATE TABLE parent (
    parent_id   INTEGER PRIMARY KEY,
    full_name   VARCHAR(150) NOT NULL,
    phone       VARCHAR(30),
    email       VARCHAR(100),
    address     VARCHAR(255),
    workplace   VARCHAR(150)
);

CREATE TABLE student_parent (
    student_id  INTEGER NOT NULL REFERENCES student(student_id),
    parent_id   INTEGER NOT NULL REFERENCES parent(parent_id),
    relation    VARCHAR(30) NOT NULL,                -- мать, отец, опекун
    PRIMARY KEY (student_id, parent_id)
);

CREATE TABLE attendance (
    attendance_id  INTEGER PRIMARY KEY,
    student_id     INTEGER NOT NULL REFERENCES student(student_id),
    lesson_id      INTEGER NOT NULL REFERENCES schedule(lesson_id),
    att_date       DATE NOT NULL,
    status         VARCHAR(20) NOT NULL CHECK (status IN ('присутствовал', 'пропуск', 'болел'))
);

CREATE TABLE exam_result (
    exam_id     INTEGER PRIMARY KEY,
    student_id  INTEGER NOT NULL REFERENCES student(student_id),
    subject_id  INTEGER NOT NULL REFERENCES subject(subject_id),
    exam_type   VARCHAR(40) NOT NULL,                -- контрольная работа, ОГЭ, ЕГЭ
    score       INTEGER,
    exam_date   DATE
);

CREATE TABLE olympiad (
    olympiad_id  INTEGER PRIMARY KEY,
    student_id   INTEGER NOT NULL REFERENCES student(student_id),
    title        VARCHAR(200) NOT NULL,
    level        VARCHAR(40),                        -- школьный, городской, всероссийский
    result       VARCHAR(60),                        -- участник, призёр, победитель
    event_date   DATE
);

CREATE TABLE student_health (
    student_id     INTEGER PRIMARY KEY REFERENCES student(student_id),
    health_group   INTEGER CHECK (health_group BETWEEN 1 AND 5),
    last_checkup   DATE                              -- последний медосмотр
);

CREATE TABLE vaccination (
    vaccination_id  INTEGER PRIMARY KEY,
    student_id      INTEGER NOT NULL REFERENCES student(student_id),
    vaccine_name    VARCHAR(100) NOT NULL,
    vaccine_date    DATE
);

CREATE TABLE benefit (
    benefit_id    INTEGER PRIMARY KEY,
    student_id    INTEGER NOT NULL REFERENCES student(student_id),
    benefit_type  VARCHAR(100) NOT NULL,             -- например, бесплатное питание
    start_date    DATE,
    end_date      DATE
);

-- ===== 2. Тестовые данные =====

INSERT INTO school VALUES (1, 'МБОУ СОШ', '[адрес школы]', '[ФИО директора]', '[телефон]');

INSERT INTO subject VALUES (1, 'Алгебра', 4), (2, 'Русский язык', 3), (3, 'Информатика', 2), (4, 'Физика', 2);

INSERT INTO staff VALUES
(1, 1, 'Смирнова Ольга Петровна', 'Учитель математики'),
(2, 1, 'Кузнецов Алексей Игоревич', 'Учитель информатики'),
(3, 1, 'Орлова Мария Сергеевна', 'Учитель русского языка');

INSERT INTO teacher VALUES
(1, 1, 1, 'Высшая', 18),
(2, 2, 3, 'Первая', 9),
(3, 3, 2, 'Высшая', 14);

INSERT INTO class VALUES (1, 1, '9А', 1), (2, 1, '9Б', 3);

-- Тестовые данные вымышленные: паспорта, СНИЛС и телефоны не настоящие
INSERT INTO student VALUES
(1, 1, 'Иванов Иван', '2011-03-14', 'г. Москва', 'М', 'Россия', 'г. Москва, ул. Ленина, 10, кв. 5', 'г. Москва, ул. Ленина, 10, кв. 5', '000-000-001 01', 'esia-0001', '+7 900 000-00-01', 'photos/ivanov.jpg'),
(2, 1, 'Петрова Анна', '2011-07-02', 'г. Москва', 'Ж', 'Россия', 'г. Москва, ул. Мира, 3, кв. 12', 'г. Москва, ул. Мира, 3, кв. 12', '000-000-002 02', 'esia-0002', '+7 900 000-00-02', 'photos/petrova.jpg'),
(3, 2, 'Сидоров Максим', '2011-11-21', 'г. Москва', 'М', 'Россия', 'г. Москва, ул. Кирова, 7, кв. 40', 'г. Москва, ул. Кирова, 7, кв. 40', '000-000-003 03', 'esia-0003', '+7 900 000-00-03', 'photos/sidorov.jpg'),
(4, 2, 'Кравцова Дарья', '2011-05-09', 'г. Москва', 'Ж', 'Россия', 'г. Москва, ул. Лесная, 15, кв. 8', 'г. Москва, ул. Лесная, 15, кв. 8', '000-000-004 04', 'esia-0004', '+7 900 000-00-04', 'photos/kravtsova.jpg');

INSERT INTO grade VALUES
(1, 1, 1, 5, '2026-12-01'),
(2, 1, 3, 4, '2026-12-02'),
(3, 2, 2, 5, '2026-12-01'),
(4, 3, 4, 3, '2026-12-03'),
(5, 4, 3, 5, '2026-12-04');

INSERT INTO room VALUES
(1, 1, '214', 'Обычный', 30),
(2, 1, '305', 'Информатики', 20),
(3, 1, '306', 'Информатики', 20);

INSERT INTO schedule VALUES
(1, 1, 1, 1, 1, 1, 1),
(2, 1, 2, 2, 3, 1, 3),
(3, 2, 3, 1, 2, 2, 2);

INSERT INTO computer VALUES
(1, 2, 'PC-0001', 'Dell OptiPlex', 'Linux'),
(2, 2, 'PC-0002', 'Dell OptiPlex', 'Linux'),
(3, 3, 'PC-0021', 'Dell OptiPlex', 'Linux');

INSERT INTO laptop VALUES (1, 2, 'NB-0001', 'Linux'), (2, 3, 'NB-0016', 'Linux');

INSERT INTO software VALUES
(1, 'LibreOffice', '7.6', 'Свободная', 1, NULL),
(2, 'Python', '3.12', 'Свободная', NULL, 1);

INSERT INTO laptop_loan VALUES (1, 1, 1, '2026-12-02', NULL);

INSERT INTO student_document VALUES
(1, 1, 'Свидетельство о рождении', 'I-МЮ', '000001', 'ЗАГС г. Москвы', '2011-03-20'),
(2, 2, 'Свидетельство о рождении', 'I-МЮ', '000002', 'ЗАГС г. Москвы', '2011-07-08'),
(3, 3, 'Свидетельство о рождении', 'I-МЮ', '000003', 'ЗАГС г. Москвы', '2011-11-27'),
(4, 4, 'Свидетельство о рождении', 'I-МЮ', '000004', 'ЗАГС г. Москвы', '2011-05-15');

INSERT INTO parent VALUES
(1, 'Иванова Елена Викторовна', '+7 900 111-00-01', 'ivanova@example.com', 'г. Москва, ул. Ленина, 10, кв. 5', 'ООО «Пример»'),
(2, 'Иванов Сергей Николаевич', '+7 900 111-00-02', 'ivanov@example.com', 'г. Москва, ул. Ленина, 10, кв. 5', 'АО «Образец»'),
(3, 'Петрова Ирина Андреевна', '+7 900 111-00-03', 'petrova@example.com', 'г. Москва, ул. Мира, 3, кв. 12', 'Поликлиника № 7');

INSERT INTO student_parent VALUES
(1, 1, 'мать'), (1, 2, 'отец'), (2, 3, 'мать');

INSERT INTO attendance VALUES
(1, 1, 1, '2026-12-07', 'присутствовал'),
(2, 2, 2, '2026-12-07', 'болел'),
(3, 3, 3, '2026-12-08', 'пропуск');

INSERT INTO exam_result VALUES
(1, 1, 1, 'Контрольная работа', 4, '2026-11-20'),
(2, 2, 2, 'Контрольная работа', 5, '2026-11-22'),
(3, 3, 4, 'ОГЭ (пробный)', 3, '2026-11-28');

INSERT INTO olympiad VALUES
(1, 1, 'Школьная олимпиада по информатике', 'Школьный', 'Победитель', '2026-10-15'),
(2, 2, 'Олимпиада по русскому языку', 'Городской', 'Участник', '2026-11-05');

INSERT INTO student_health VALUES (1, 1, '2026-09-10'), (2, 2, '2026-09-10'), (3, 1, '2026-09-11'), (4, 1, '2026-09-11');

INSERT INTO vaccination VALUES
(1, 1, 'Против гриппа', '2026-10-01'),
(2, 2, 'Против гриппа', '2026-10-01');

INSERT INTO benefit VALUES
(1, 3, 'Бесплатное питание', '2026-09-01', '2027-05-31');

-- ===== 3. Примеры запросов =====

-- Список учеников класса 9А
SELECT s.full_name
FROM student s JOIN class c ON c.class_id = s.class_id
WHERE c.name = '9А';

-- Средний балл каждого ученика
SELECT s.full_name, ROUND(AVG(g.value), 2) AS average
FROM student s JOIN grade g ON g.student_id = s.student_id
GROUP BY s.full_name;

-- Расписание с названиями предметов и кабинетов
SELECT c.name AS class, sub.name AS subject, r.number AS room, sc.weekday, sc.lesson_number
FROM schedule sc
JOIN class c ON c.class_id = sc.class_id
JOIN subject sub ON sub.subject_id = sc.subject_id
JOIN room r ON r.room_id = sc.room_id
ORDER BY sc.weekday, sc.lesson_number;

-- Сколько компьютеров в каждом кабинете
SELECT r.number, COUNT(*) AS computers
FROM room r JOIN computer pc ON pc.room_id = r.room_id
GROUP BY r.number;

-- Ноутбуки, которые сейчас на руках у учеников
SELECT l.inv_number, s.full_name, ll.loan_date
FROM laptop_loan ll
JOIN laptop l ON l.laptop_id = ll.laptop_id
JOIN student s ON s.student_id = ll.student_id
WHERE ll.return_date IS NULL;

-- Родители каждого ученика
SELECT s.full_name AS student, p.full_name AS parent, sp.relation, p.phone
FROM student_parent sp
JOIN student s ON s.student_id = sp.student_id
JOIN parent p ON p.parent_id = sp.parent_id;

-- Пропуски и болезни учеников
SELECT s.full_name, a.att_date, a.status
FROM attendance a JOIN student s ON s.student_id = a.student_id
WHERE a.status <> 'присутствовал';

-- Ученики с льготой на питание
SELECT s.full_name, b.benefit_type
FROM benefit b JOIN student s ON s.student_id = b.student_id;
