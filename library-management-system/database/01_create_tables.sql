-- ==========================================
-- LIBRARY MANAGEMENT SYSTEM (CASE 08)
-- 01. CREATE TABLES
-- PostgreSQL
-- ==========================================

-- 1. Branches (Филиалдар)
CREATE TABLE branches (
    branch_id       INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    branch_name     VARCHAR(150) NOT NULL,
    address         TEXT NOT NULL,
    city            VARCHAR(100) NOT NULL,
    phone           VARCHAR(30),
    email           VARCHAR(100),
    opening_hours   VARCHAR(100),
    is_active       BOOLEAN DEFAULT TRUE,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Employees (Қызметкерлер)
CREATE TABLE employees (
    employee_id     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    branch_id       INTEGER NOT NULL,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    position        VARCHAR(80) NOT NULL,          -- librarian, manager, assistant
    phone           VARCHAR(30),
    email           VARCHAR(100),
    hire_date       DATE NOT NULL,
    salary          NUMERIC(12,2),
    is_active       BOOLEAN DEFAULT TRUE
);

-- 3. Readers (Оқырмандар)
CREATE TABLE readers (
    reader_id       INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    card_number     VARCHAR(20) UNIQUE NOT NULL,   -- оқырман билетінің нөмірі
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    date_of_birth   DATE,
    gender          CHAR(1) CHECK (gender IN ('M','F','O')),
    phone           VARCHAR(30),
    email           VARCHAR(100),
    address         TEXT,
    registration_date DATE DEFAULT CURRENT_DATE,
    status          VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active','blocked','inactive')),
    branch_id       INTEGER,                       -- негізгі филиал
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 4. Publishers (Баспалар)
CREATE TABLE publishers (
    publisher_id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    publisher_name  VARCHAR(150) NOT NULL,
    country         VARCHAR(100),
    city            VARCHAR(100),
    founded_year    INTEGER,
    website         VARCHAR(150)
);

-- 5. Categories (Категориялар)
CREATE TABLE categories (
    category_id     INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_name   VARCHAR(100) NOT NULL UNIQUE,
    description     TEXT
);

-- 6. Authors (Авторлар)
CREATE TABLE authors (
    author_id       INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name      VARCHAR(80) NOT NULL,
    last_name       VARCHAR(80) NOT NULL,
    nationality     VARCHAR(80),
    birth_year      INTEGER,
    death_year      INTEGER,
    biography       TEXT
);

-- 7. Books (Кітаптар – атаулар)
CREATE TABLE books (
    book_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title           VARCHAR(255) NOT NULL,
    isbn            VARCHAR(20) UNIQUE,
    publisher_id    INTEGER,
    category_id     INTEGER,
    publication_year INTEGER,
    language        VARCHAR(50) DEFAULT 'Kazakh',
    pages           INTEGER,
    description     TEXT,
    is_active       BOOLEAN DEFAULT TRUE,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 8. Book_Authors (M:M байланыс)
CREATE TABLE book_authors (
    book_id         INTEGER NOT NULL,
    author_id       INTEGER NOT NULL,
    author_order    SMALLINT DEFAULT 1,            -- 1-ші автор, 2-ші автор...
    PRIMARY KEY (book_id, author_id)
);

-- 9. Book_Copies (Кітап даналары)
CREATE TABLE book_copies (
    copy_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    book_id         INTEGER NOT NULL,
    branch_id       INTEGER NOT NULL,
    inventory_number VARCHAR(30) UNIQUE NOT NULL,  -- инвентарлық нөмір
    status          VARCHAR(20) DEFAULT 'available'
                    CHECK (status IN ('available','borrowed','reserved','maintenance','lost','written_off')),
    condition       VARCHAR(20) DEFAULT 'good'
                    CHECK (condition IN ('new','good','fair','poor')),
    acquisition_date DATE DEFAULT CURRENT_DATE,
    price           NUMERIC(10,2),
    location_shelf  VARCHAR(50)                    -- сөредегі орны
);

-- 10. Borrowings (Қарызға беру)
CREATE TABLE borrowings (
    borrowing_id    INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    copy_id         INTEGER NOT NULL,
    reader_id       INTEGER NOT NULL,
    employee_id     INTEGER,                       -- кім берді
    borrow_date     DATE NOT NULL DEFAULT CURRENT_DATE,
    due_date        DATE NOT NULL,                 -- қайтару мерзімі
    return_date     DATE,                          -- нақты қайтарылған күн
    status          VARCHAR(20) DEFAULT 'active'
                    CHECK (status IN ('active','returned','overdue','lost')),
    notes           TEXT
);

-- 11. Reservations (Брондаулар)
CREATE TABLE reservations (
    reservation_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    book_id         INTEGER NOT NULL,              -- қай кітапты брондады
    reader_id       INTEGER NOT NULL,
    branch_id       INTEGER NOT NULL,
    reservation_date DATE DEFAULT CURRENT_DATE,
    expiry_date     DATE,                          -- бронның мерзімі
    status          VARCHAR(20) DEFAULT 'pending'
                    CHECK (status IN ('pending','fulfilled','cancelled','expired')),
    notified        BOOLEAN DEFAULT FALSE
);

-- 12. Returns (Қайтарулар)
CREATE TABLE returns (
    return_id       INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    borrowing_id    INTEGER NOT NULL UNIQUE,
    return_date     DATE NOT NULL DEFAULT CURRENT_DATE,
    employee_id     INTEGER,                       -- кім қабылдады
    condition_on_return VARCHAR(20) DEFAULT 'good',
    notes           TEXT
);

-- 13. Fines (Айыппұлдар)
CREATE TABLE fines (
    fine_id         INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    borrowing_id    INTEGER NOT NULL,
    reader_id       INTEGER NOT NULL,
    fine_amount     NUMERIC(10,2) NOT NULL,
    fine_reason     VARCHAR(100) NOT NULL,         -- overdue, damaged, lost
    fine_date       DATE DEFAULT CURRENT_DATE,
    status          VARCHAR(20) DEFAULT 'unpaid'
                    CHECK (status IN ('unpaid','paid','waived')),
    days_overdue    INTEGER
);

-- 14. Payments (Төлемдер)
CREATE TABLE payments (
    payment_id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reader_id       INTEGER NOT NULL,
    fine_id         INTEGER,                       -- егер айыппұл төленсе
    amount          NUMERIC(10,2) NOT NULL,
    payment_date    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    payment_method  VARCHAR(30) DEFAULT 'cash'
                    CHECK (payment_method IN ('cash','card','online','transfer')),
    employee_id     INTEGER,
    receipt_number  VARCHAR(30),
    notes           TEXT
);

-- ==========================================
-- COMMENT ON TABLES
-- ==========================================
COMMENT ON TABLE branches IS 'Кітапхана филиалдары';
COMMENT ON TABLE readers IS 'Оқырмандар (кітапхана картасы иелері)';
COMMENT ON TABLE books IS 'Кітаптардың негізгі каталогы';
COMMENT ON TABLE book_copies IS 'Кітаптың физикалық даналары';
COMMENT ON TABLE borrowings IS 'Кітапты қарызға беру жазбалары';
COMMENT ON TABLE fines IS 'Айыппұлдар';
