-- ============================================================================
-- FOREIGN DATA WRAPPER - CREATE FOREIGN TABLES
-- Distributed Library Management System
-- ============================================================================
-- This script creates foreign table references to all distributed nodes
-- Execute in library_coordinator database AFTER running 01_create_coordinator_database.sql
-- ============================================================================

-- ============================================================================
-- FOREIGN TABLES: BOOKS (Fragmented Data)
-- ============================================================================

-- Books from Karachi (branch_id = 1)
CREATE FOREIGN TABLE books_karachi (
    book_id INT,
    branch_id INT,
    isbn VARCHAR(20),
    title VARCHAR(200),
    author VARCHAR(100),
    publisher VARCHAR(100),
    publication_year INT,
    category VARCHAR(50),
    total_copies INT,
    available_copies INT,
    status VARCHAR(20),
    created_at TIMESTAMP,
    updated_at TIMESTAMP
)
SERVER karachi_server
OPTIONS (schema_name 'public', table_name 'books');

-- Books from Lahore (branch_id = 2)
CREATE FOREIGN TABLE books_lahore (
    book_id INT,
    branch_id INT,
    isbn VARCHAR(20),
    title VARCHAR(200),
    author VARCHAR(100),
    publisher VARCHAR(100),
    publication_year INT,
    category VARCHAR(50),
    total_copies INT,
    available_copies INT,
    status VARCHAR(20),
    created_at TIMESTAMP,
    updated_at TIMESTAMP
)
SERVER lahore_server
OPTIONS (schema_name 'public', table_name 'books');

-- Books from Islamabad (branch_id = 3)
CREATE FOREIGN TABLE books_islamabad (
    book_id INT,
    branch_id INT,
    isbn VARCHAR(20),
    title VARCHAR(200),
    author VARCHAR(100),
    publisher VARCHAR(100),
    publication_year INT,
    category VARCHAR(50),
    total_copies INT,
    available_copies INT,
    status VARCHAR(20),
    created_at TIMESTAMP,
    updated_at TIMESTAMP
)
SERVER islamabad_server
OPTIONS (schema_name 'public', table_name 'books');

-- ============================================================================
-- FOREIGN TABLES: MEMBERS (Fragmented Data)
-- ============================================================================

-- Members from Karachi
CREATE FOREIGN TABLE members_karachi (
    member_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    city VARCHAR(50),
    address TEXT,
    registration_date DATE,
    membership_type VARCHAR(20),
    status VARCHAR(20),
    created_at TIMESTAMP
)
SERVER karachi_server
OPTIONS (schema_name 'public', table_name 'members');

-- Members from Lahore
CREATE FOREIGN TABLE members_lahore (
    member_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    city VARCHAR(50),
    address TEXT,
    registration_date DATE,
    membership_type VARCHAR(20),
    status VARCHAR(20),
    created_at TIMESTAMP
)
SERVER lahore_server
OPTIONS (schema_name 'public', table_name 'members');

-- Members from Islamabad
CREATE FOREIGN TABLE members_islamabad (
    member_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    city VARCHAR(50),
    address TEXT,
    registration_date DATE,
    membership_type VARCHAR(20),
    status VARCHAR(20),
    created_at TIMESTAMP
)
SERVER islamabad_server
OPTIONS (schema_name 'public', table_name 'members');

-- ============================================================================
-- FOREIGN TABLES: TRANSACTIONS (Fragmented Data)
-- ============================================================================

-- Transactions from Karachi
CREATE FOREIGN TABLE transactions_karachi (
    transaction_id INT,
    member_id INT,
    book_id INT,
    branch_id INT,
    borrow_date DATE,
    due_date DATE,
    return_date DATE,
    fine_amount DECIMAL(10, 2),
    status VARCHAR(20),
    created_at TIMESTAMP
)
SERVER karachi_server
OPTIONS (schema_name 'public', table_name 'transactions');

-- Transactions from Lahore
CREATE FOREIGN TABLE transactions_lahore (
    transaction_id INT,
    member_id INT,
    book_id INT,
    branch_id INT,
    borrow_date DATE,
    due_date DATE,
    return_date DATE,
    fine_amount DECIMAL(10, 2),
    status VARCHAR(20),
    created_at TIMESTAMP
)
SERVER lahore_server
OPTIONS (schema_name 'public', table_name 'transactions');

-- Transactions from Islamabad
CREATE FOREIGN TABLE transactions_islamabad (
    transaction_id INT,
    member_id INT,
    book_id INT,
    branch_id INT,
    borrow_date DATE,
    due_date DATE,
    return_date DATE,
    fine_amount DECIMAL(10, 2),
    status VARCHAR(20),
    created_at TIMESTAMP
)
SERVER islamabad_server
OPTIONS (schema_name 'public', table_name 'transactions');

-- ============================================================================
-- FOREIGN TABLES: STAFF (Fragmented Data)
-- ============================================================================

-- Staff from Karachi
CREATE FOREIGN TABLE staff_karachi (
    staff_id INT,
    branch_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    position VARCHAR(50),
    hire_date DATE,
    salary DECIMAL(10, 2),
    status VARCHAR(20),
    created_at TIMESTAMP
)
SERVER karachi_server
OPTIONS (schema_name 'public', table_name 'staff');

-- Staff from Lahore
CREATE FOREIGN TABLE staff_lahore (
    staff_id INT,
    branch_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    position VARCHAR(50),
    hire_date DATE,
    salary DECIMAL(10, 2),
    status VARCHAR(20),
    created_at TIMESTAMP
)
SERVER lahore_server
OPTIONS (schema_name 'public', table_name 'staff');

-- Staff from Islamabad
CREATE FOREIGN TABLE staff_islamabad (
    staff_id INT,
    branch_id INT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100),
    phone VARCHAR(20),
    position VARCHAR(50),
    hire_date DATE,
    salary DECIMAL(10, 2),
    status VARCHAR(20),
    created_at TIMESTAMP
)
SERVER islamabad_server
OPTIONS (schema_name 'public', table_name 'staff');

-- ============================================================================
-- FOREIGN TABLES: BRANCHES (Replicated Data - Use from any node)
-- ============================================================================

CREATE FOREIGN TABLE branches (
    branch_id INT,
    branch_name VARCHAR(100),
    city VARCHAR(50),
    address TEXT,
    phone VARCHAR(20),
    email VARCHAR(100),
    created_at TIMESTAMP
)
SERVER karachi_server
OPTIONS (schema_name 'public', table_name 'branches');

-- ============================================================================
-- FOREIGN TABLES: CATALOG (Replicated Data - Use from any node)
-- ============================================================================

CREATE FOREIGN TABLE catalog (
    catalog_id INT,
    isbn VARCHAR(20),
    title VARCHAR(200),
    author VARCHAR(100),
    publisher VARCHAR(100),
    publication_year INT,
    category VARCHAR(50),
    description TEXT,
    created_at TIMESTAMP,
    updated_at TIMESTAMP
)
SERVER karachi_server
OPTIONS (schema_name 'public', table_name 'catalog');

-- ============================================================================
-- VERIFICATION
-- ============================================================================

-- List all foreign tables
SELECT 
    foreign_table_name,
    foreign_server_name
FROM information_schema.foreign_tables
ORDER BY foreign_table_name;

-- Test queries
SELECT 'Karachi Books' as source, COUNT(*) as count FROM books_karachi
UNION ALL
SELECT 'Lahore Books', COUNT(*) FROM books_lahore
UNION ALL
SELECT 'Islamabad Books', COUNT(*) FROM books_islamabad
UNION ALL
SELECT 'Karachi Members', COUNT(*) FROM members_karachi
UNION ALL
SELECT 'Lahore Members', COUNT(*) FROM members_lahore
UNION ALL
SELECT 'Islamabad Members', COUNT(*) FROM members_islamabad;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'FOREIGN TABLES CREATED SUCCESSFULLY';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Foreign tables created:';
    RAISE NOTICE '  Books: books_karachi, books_lahore, books_islamabad';
    RAISE NOTICE '  Members: members_karachi, members_lahore, members_islamabad';
    RAISE NOTICE '  Transactions: transactions_karachi, transactions_lahore, transactions_islamabad';
    RAISE NOTICE '  Staff: staff_karachi, staff_lahore, staff_islamabad';
    RAISE NOTICE '  Replicated: branches, catalog';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Next: Execute 03_create_unified_views.sql';
    RAISE NOTICE '========================================';
END $$;
