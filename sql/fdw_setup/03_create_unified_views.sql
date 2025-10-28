-- ============================================================================
-- FOREIGN DATA WRAPPER - CREATE UNIFIED VIEWS
-- Distributed Library Management System
-- ============================================================================
-- This script creates unified views that combine data from all nodes
-- Execute in library_coordinator database AFTER running 02_create_foreign_tables.sql
-- ============================================================================

-- ============================================================================
-- VIEW: All Books (System-Wide)
-- ============================================================================
CREATE OR REPLACE VIEW all_books AS
SELECT 
    'Karachi' as source_node,
    book_id,
    branch_id,
    isbn,
    title,
    author,
    publisher,
    publication_year,
    category,
    total_copies,
    available_copies,
    status,
    created_at,
    updated_at
FROM books_karachi
UNION ALL
SELECT 
    'Lahore' as source_node,
    book_id,
    branch_id,
    isbn,
    title,
    author,
    publisher,
    publication_year,
    category,
    total_copies,
    available_copies,
    status,
    created_at,
    updated_at
FROM books_lahore
UNION ALL
SELECT 
    'Islamabad' as source_node,
    book_id,
    branch_id,
    isbn,
    title,
    author,
    publisher,
    publication_year,
    category,
    total_copies,
    available_copies,
    status,
    created_at,
    updated_at
FROM books_islamabad;

COMMENT ON VIEW all_books IS 'Unified view of all books across all distributed nodes';

-- ============================================================================
-- VIEW: All Members (System-Wide)
-- ============================================================================
CREATE OR REPLACE VIEW all_members AS
SELECT 
    'Karachi' as source_node,
    member_id,
    first_name,
    last_name,
    email,
    phone,
    city,
    address,
    registration_date,
    membership_type,
    status,
    created_at
FROM members_karachi
UNION ALL
SELECT 
    'Lahore' as source_node,
    member_id,
    first_name,
    last_name,
    email,
    phone,
    city,
    address,
    registration_date,
    membership_type,
    status,
    created_at
FROM members_lahore
UNION ALL
SELECT 
    'Islamabad' as source_node,
    member_id,
    first_name,
    last_name,
    email,
    phone,
    city,
    address,
    registration_date,
    membership_type,
    status,
    created_at
FROM members_islamabad;

COMMENT ON VIEW all_members IS 'Unified view of all members across all distributed nodes';

-- ============================================================================
-- VIEW: All Transactions (System-Wide)
-- ============================================================================
CREATE OR REPLACE VIEW all_transactions AS
SELECT 
    'Karachi' as source_node,
    transaction_id,
    member_id,
    book_id,
    branch_id,
    borrow_date,
    due_date,
    return_date,
    fine_amount,
    status,
    created_at
FROM transactions_karachi
UNION ALL
SELECT 
    'Lahore' as source_node,
    transaction_id,
    member_id,
    book_id,
    branch_id,
    borrow_date,
    due_date,
    return_date,
    fine_amount,
    status,
    created_at
FROM transactions_lahore
UNION ALL
SELECT 
    'Islamabad' as source_node,
    transaction_id,
    member_id,
    book_id,
    branch_id,
    borrow_date,
    due_date,
    return_date,
    fine_amount,
    status,
    created_at
FROM transactions_islamabad;

COMMENT ON VIEW all_transactions IS 'Unified view of all transactions across all distributed nodes';

-- ============================================================================
-- VIEW: All Staff (System-Wide)
-- ============================================================================
CREATE OR REPLACE VIEW all_staff AS
SELECT 
    'Karachi' as source_node,
    staff_id,
    branch_id,
    first_name,
    last_name,
    email,
    phone,
    position,
    hire_date,
    salary,
    status,
    created_at
FROM staff_karachi
UNION ALL
SELECT 
    'Lahore' as source_node,
    staff_id,
    branch_id,
    first_name,
    last_name,
    email,
    phone,
    position,
    hire_date,
    salary,
    status,
    created_at
FROM staff_lahore
UNION ALL
SELECT 
    'Islamabad' as source_node,
    staff_id,
    branch_id,
    first_name,
    last_name,
    email,
    phone,
    position,
    hire_date,
    salary,
    status,
    created_at
FROM staff_islamabad;

COMMENT ON VIEW all_staff IS 'Unified view of all staff across all distributed nodes';

-- ============================================================================
-- VIEW: System-Wide Statistics
-- ============================================================================
CREATE OR REPLACE VIEW system_statistics AS
SELECT 
    b.branch_id,
    b.branch_name,
    b.city,
    COUNT(DISTINCT bk.book_id) as unique_books,
    SUM(bk.total_copies) as total_copies,
    SUM(bk.available_copies) as available_copies,
    COUNT(DISTINCT m.member_id) as total_members,
    COUNT(DISTINCT s.staff_id) as total_staff,
    COUNT(t.transaction_id) as total_transactions,
    COUNT(CASE WHEN t.status = 'Borrowed' THEN 1 END) as active_borrows,
    COUNT(CASE WHEN t.status = 'Overdue' THEN 1 END) as overdue_books,
    COALESCE(SUM(CASE WHEN t.status IN ('Overdue', 'Returned') THEN t.fine_amount ELSE 0 END), 0) as total_fines
FROM branches b
LEFT JOIN all_books bk ON b.branch_id = bk.branch_id
LEFT JOIN all_members m ON b.city = m.city
LEFT JOIN all_staff s ON b.branch_id = s.branch_id
LEFT JOIN all_transactions t ON b.branch_id = t.branch_id
GROUP BY b.branch_id, b.branch_name, b.city
ORDER BY b.branch_id;

COMMENT ON VIEW system_statistics IS 'Comprehensive statistics across all distributed nodes';

-- ============================================================================
-- VIEW: Books by Category (System-Wide)
-- ============================================================================
CREATE OR REPLACE VIEW books_by_category AS
SELECT 
    category,
    COUNT(*) as book_count,
    SUM(total_copies) as total_copies,
    SUM(available_copies) as available_copies,
    ROUND(AVG(available_copies::NUMERIC / NULLIF(total_copies, 0) * 100), 2) as availability_percentage
FROM all_books
GROUP BY category
ORDER BY book_count DESC;

COMMENT ON VIEW books_by_category IS 'Book statistics by category across all nodes';

-- ============================================================================
-- VIEW: Popular Books (Most Borrowed)
-- ============================================================================
CREATE OR REPLACE VIEW popular_books AS
SELECT 
    bk.title,
    bk.author,
    bk.category,
    COUNT(t.transaction_id) as times_borrowed,
    STRING_AGG(DISTINCT b.branch_name, ', ') as available_at_branches
FROM all_books bk
LEFT JOIN all_transactions t ON bk.book_id = t.book_id AND bk.branch_id = t.branch_id
LEFT JOIN branches b ON bk.branch_id = b.branch_id
GROUP BY bk.title, bk.author, bk.category
ORDER BY times_borrowed DESC
LIMIT 20;

COMMENT ON VIEW popular_books IS 'Top 20 most borrowed books across all nodes';

-- ============================================================================
-- VIEW: Member Activity Summary
-- ============================================================================
CREATE OR REPLACE VIEW member_activity AS
SELECT 
    m.member_id,
    m.first_name || ' ' || m.last_name as member_name,
    m.city,
    m.membership_type,
    COUNT(t.transaction_id) as total_borrows,
    COUNT(CASE WHEN t.status = 'Borrowed' THEN 1 END) as current_borrows,
    COUNT(CASE WHEN t.status = 'Overdue' THEN 1 END) as overdue_books,
    COALESCE(SUM(t.fine_amount), 0) as total_fines
FROM all_members m
LEFT JOIN all_transactions t ON m.member_id = t.member_id
GROUP BY m.member_id, m.first_name, m.last_name, m.city, m.membership_type
ORDER BY total_borrows DESC;

COMMENT ON VIEW member_activity IS 'Member borrowing activity across all nodes';

-- ============================================================================
-- VIEW: Overdue Books (System-Wide)
-- ============================================================================
CREATE OR REPLACE VIEW overdue_books_system AS
SELECT 
    b.branch_name,
    m.first_name || ' ' || m.last_name as member_name,
    m.email,
    m.phone,
    bk.title,
    t.borrow_date,
    t.due_date,
    CURRENT_DATE - t.due_date as days_overdue,
    t.fine_amount
FROM all_transactions t
JOIN all_members m ON t.member_id = m.member_id
JOIN all_books bk ON t.book_id = bk.book_id AND t.branch_id = bk.branch_id
JOIN branches b ON t.branch_id = b.branch_id
WHERE t.status IN ('Overdue', 'Borrowed') 
  AND t.due_date < CURRENT_DATE
ORDER BY days_overdue DESC;

COMMENT ON VIEW overdue_books_system IS 'All overdue books across all nodes';

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================

-- Test all views
SELECT 'all_books' as view_name, COUNT(*) as record_count FROM all_books
UNION ALL
SELECT 'all_members', COUNT(*) FROM all_members
UNION ALL
SELECT 'all_transactions', COUNT(*) FROM all_transactions
UNION ALL
SELECT 'all_staff', COUNT(*) FROM all_staff;

-- Show system statistics
SELECT * FROM system_statistics;

-- Show books by category
SELECT * FROM books_by_category;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
DO $$
BEGIN
    RAISE NOTICE '========================================';
    RAISE NOTICE 'UNIFIED VIEWS CREATED SUCCESSFULLY';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Views created:';
    RAISE NOTICE '  ✓ all_books - All books from all nodes';
    RAISE NOTICE '  ✓ all_members - All members from all nodes';
    RAISE NOTICE '  ✓ all_transactions - All transactions from all nodes';
    RAISE NOTICE '  ✓ all_staff - All staff from all nodes';
    RAISE NOTICE '  ✓ system_statistics - Comprehensive stats';
    RAISE NOTICE '  ✓ books_by_category - Category analysis';
    RAISE NOTICE '  ✓ popular_books - Most borrowed books';
    RAISE NOTICE '  ✓ member_activity - Member statistics';
    RAISE NOTICE '  ✓ overdue_books_system - All overdue books';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'COORDINATOR DATABASE READY!';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Try these queries:';
    RAISE NOTICE '  SELECT * FROM system_statistics;';
    RAISE NOTICE '  SELECT * FROM all_books LIMIT 10;';
    RAISE NOTICE '  SELECT * FROM books_by_category;';
    RAISE NOTICE '  SELECT * FROM popular_books;';
    RAISE NOTICE '========================================';
END $$;
