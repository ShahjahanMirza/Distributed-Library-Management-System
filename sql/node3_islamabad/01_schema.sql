-- ============================================================================
-- NODE 3: Islamabad - SCHEMA CREATION
-- Distributed Library Management System
-- ============================================================================
-- This script creates the database schema for the Islamabad node
-- Execute this in library_islamabad database
-- ============================================================================

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS transactions CASCADE;
DROP TABLE IF EXISTS staff CASCADE;
DROP TABLE IF EXISTS books CASCADE;
DROP TABLE IF EXISTS members CASCADE;
DROP TABLE IF EXISTS catalog CASCADE;
DROP TABLE IF EXISTS branches CASCADE;

-- ============================================================================
-- TABLE 1: BRANCHES (Replicated on all nodes)
-- ============================================================================
CREATE TABLE branches (
    branch_id SERIAL PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    address TEXT NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE branches IS 'Library branches - Replicated on all nodes';
COMMENT ON COLUMN branches.branch_id IS 'Unique identifier for each branch';
COMMENT ON COLUMN branches.city IS 'City where branch is located';

-- ============================================================================
-- TABLE 2: CATALOG (Replicated on all nodes)
-- ============================================================================
CREATE TABLE catalog (
    catalog_id SERIAL PRIMARY KEY,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    author VARCHAR(100) NOT NULL,
    publisher VARCHAR(100),
    publication_year INT,
    category VARCHAR(50),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE catalog IS 'Master catalog of all books - Replicated on all nodes';
COMMENT ON COLUMN catalog.isbn IS 'International Standard Book Number';

-- Create index for faster searches
CREATE INDEX idx_catalog_title ON catalog(title);
CREATE INDEX idx_catalog_author ON catalog(author);
CREATE INDEX idx_catalog_isbn ON catalog(isbn);

-- ============================================================================
-- TABLE 3: BOOKS (Horizontally Fragmented by branch_id)
-- ============================================================================
-- This node stores only books where branch_id = 3 (ISLAMABAD)
CREATE TABLE books (
    book_id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL,
    isbn VARCHAR(20) NOT NULL,
    title VARCHAR(200) NOT NULL,
    author VARCHAR(100) NOT NULL,
    publisher VARCHAR(100),
    publication_year INT,
    category VARCHAR(50),
    total_copies INT DEFAULT 1,
    available_copies INT DEFAULT 1,
    status VARCHAR(20) DEFAULT 'Available',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    CONSTRAINT chk_branch_islamabad CHECK (branch_id = 3),
    CONSTRAINT chk_copies CHECK (available_copies >= 0 AND available_copies <= total_copies),
    CONSTRAINT chk_status CHECK (status IN ('Available', 'Damaged', 'Lost', 'Maintenance'))
);

COMMENT ON TABLE books IS 'Books inventory - Fragment 3: Islamabad branch only (branch_id = 3)';
COMMENT ON CONSTRAINT chk_branch_islamabad ON books IS 'Ensures only Islamabad books (branch_id=3) are stored';

-- Create indexes
CREATE INDEX idx_books_branch ON books(branch_id);
CREATE INDEX idx_books_isbn ON books(isbn);
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_author ON books(author);
CREATE INDEX idx_books_status ON books(status);

-- ============================================================================
-- TABLE 4: MEMBERS (Horizontally Fragmented by city)
-- ============================================================================
-- This node stores only members where city = 'Islamabad'
CREATE TABLE members (
    member_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    city VARCHAR(50) NOT NULL,
    address TEXT,
    registration_date DATE DEFAULT CURRENT_DATE,
    membership_type VARCHAR(20) DEFAULT 'Regular',
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_city_islamabad CHECK (city = 'Islamabad'),
    CONSTRAINT chk_membership CHECK (membership_type IN ('Regular', 'Premium', 'Student')),
    CONSTRAINT chk_member_status CHECK (status IN ('Active', 'Suspended', 'Expired'))
);

COMMENT ON TABLE members IS 'Library members - Fragment 3: Islamabad members only (city = Islamabad)';
COMMENT ON CONSTRAINT chk_city_islamabad ON members IS 'Ensures only Islamabad members are stored';

-- Create indexes
CREATE INDEX idx_members_city ON members(city);
CREATE INDEX idx_members_email ON members(email);
CREATE INDEX idx_members_status ON members(status);

-- ============================================================================
-- TABLE 5: STAFF (Horizontally Fragmented by branch_id)
-- ============================================================================
-- This node stores only staff where branch_id = 3 (ISLAMABAD)
CREATE TABLE staff (
    staff_id SERIAL PRIMARY KEY,
    branch_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    position VARCHAR(50) NOT NULL,
    hire_date DATE DEFAULT CURRENT_DATE,
    salary DECIMAL(10, 2),
    status VARCHAR(20) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    CONSTRAINT chk_staff_branch_islamabad CHECK (branch_id = 3),
    CONSTRAINT chk_position CHECK (position IN ('Librarian', 'Assistant', 'Manager', 'Clerk')),
    CONSTRAINT chk_staff_status CHECK (status IN ('Active', 'On Leave', 'Resigned'))
);

COMMENT ON TABLE staff IS 'Library staff - Fragment 3: Islamabad staff only (branch_id = 3)';

-- Create indexes
CREATE INDEX idx_staff_branch ON staff(branch_id);
CREATE INDEX idx_staff_position ON staff(position);

-- ============================================================================
-- TABLE 6: TRANSACTIONS (Horizontally Fragmented by branch_id)
-- ============================================================================
-- This node stores only transactions where branch_id = 3 (ISLAMABAD)
CREATE TABLE transactions (
    transaction_id SERIAL PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    branch_id INT NOT NULL,
    borrow_date DATE DEFAULT CURRENT_DATE,
    due_date DATE NOT NULL,
    return_date DATE,
    fine_amount DECIMAL(10, 2) DEFAULT 0.00,
    status VARCHAR(20) DEFAULT 'Borrowed',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id),
    CONSTRAINT chk_trans_branch_islamabad CHECK (branch_id = 3),
    CONSTRAINT chk_dates CHECK (due_date > borrow_date),
    CONSTRAINT chk_trans_status CHECK (status IN ('Borrowed', 'Returned', 'Overdue', 'Lost'))
);

COMMENT ON TABLE transactions IS 'Book transactions - Fragment 3: Islamabad transactions only (branch_id = 3)';
COMMENT ON CONSTRAINT chk_trans_branch_islamabad ON transactions IS 'Ensures only Islamabad transactions are stored';

-- Create indexes
CREATE INDEX idx_trans_member ON transactions(member_id);
CREATE INDEX idx_trans_book ON transactions(book_id);
CREATE INDEX idx_trans_branch ON transactions(branch_id);
CREATE INDEX idx_trans_status ON transactions(status);
CREATE INDEX idx_trans_dates ON transactions(borrow_date, due_date);

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================

-- Verify all tables created
SELECT 
    table_name,
    (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = t.table_name) as column_count
FROM information_schema.tables t
WHERE table_schema = 'public' 
    AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- Verify constraints
SELECT 
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type
FROM information_schema.table_constraints tc
WHERE tc.table_schema = 'public'
ORDER BY tc.table_name, tc.constraint_type;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'NODE 3 (ISLAMABAD) - SCHEMA CREATED SUCCESSFULLY';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Tables created: 6';
    RAISE NOTICE '  - branches (replicated)';
    RAISE NOTICE '  - catalog (replicated)';
    RAISE NOTICE '  - books (fragment: branch_id = 3)';
    RAISE NOTICE '  - members (fragment: city = Islamabad)';
    RAISE NOTICE '  - staff (fragment: branch_id = 3)';
    RAISE NOTICE '  - transactions (fragment: branch_id = 3)';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Next: Execute 02_replication_setup.sql';
    RAISE NOTICE '========================================';
END $$;

