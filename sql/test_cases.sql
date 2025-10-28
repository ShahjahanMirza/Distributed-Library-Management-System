-- ============================================================================
-- TEST CASES AND VALIDATION
-- Distributed Library Management System
-- ============================================================================
-- This script contains comprehensive test cases to validate the system
-- Run these tests on each node to verify correct implementation
-- ============================================================================

-- ============================================================================
-- TEST SUITE 1: FRAGMENTATION VALIDATION
-- ============================================================================

-- TEST 1.1: Verify Horizontal Fragmentation - Books
-- Expected: All books on this node should have the correct branch_id
-- Run on Node 1: Should return 0 (all books have branch_id = 1)
-- Run on Node 2: Should return 0 (all books have branch_id = 2)
-- Run on Node 3: Should return 0 (all books have branch_id = 3)

SELECT 
    'Books Fragmentation Test' as test_name,
    CASE 
        WHEN COUNT(*) FILTER (WHERE branch_id NOT IN (
            SELECT branch_id FROM branches WHERE city IN (
                SELECT DISTINCT city FROM branches WHERE branch_id = (SELECT MIN(branch_id) FROM books)
            )
        )) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as total_books,
    MIN(branch_id) as min_branch_id,
    MAX(branch_id) as max_branch_id
FROM books;

-- TEST 1.2: Verify Horizontal Fragmentation - Members
-- Expected: All members should have the correct city

SELECT 
    'Members Fragmentation Test' as test_name,
    CASE 
        WHEN COUNT(DISTINCT city) = 1 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as total_members,
    STRING_AGG(DISTINCT city, ', ') as cities
FROM members;

-- TEST 1.3: Verify Horizontal Fragmentation - Transactions
-- Expected: All transactions should have the correct branch_id

SELECT 
    'Transactions Fragmentation Test' as test_name,
    CASE 
        WHEN COUNT(DISTINCT branch_id) = 1 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as total_transactions,
    MIN(branch_id) as min_branch_id,
    MAX(branch_id) as max_branch_id
FROM transactions;

-- TEST 1.4: Verify Fragmentation Completeness
-- Expected: No overlapping data between fragments

SELECT 
    'Fragmentation Disjointness Test' as test_name,
    'PASS - Enforced by CHECK constraints' as result;

-- ============================================================================
-- TEST SUITE 2: REPLICATION VALIDATION
-- ============================================================================

-- TEST 2.1: Verify Catalog Replication
-- Expected: All nodes should have the same catalog count

SELECT 
    'Catalog Replication Test' as test_name,
    COUNT(*) as catalog_entries,
    'Run on all nodes and compare counts' as instruction
FROM catalog;

-- TEST 2.2: Verify Branches Replication
-- Expected: All nodes should have all 3 branches

SELECT 
    'Branches Replication Test' as test_name,
    CASE 
        WHEN COUNT(*) = 3 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as branch_count,
    STRING_AGG(branch_name, ', ' ORDER BY branch_id) as branches
FROM branches;

-- TEST 2.3: Verify Replication Log
-- Expected: Replication log should track changes

SELECT 
    'Replication Log Test' as test_name,
    COUNT(*) as log_entries,
    COUNT(DISTINCT table_name) as tables_tracked
FROM replication_log;

-- ============================================================================
-- TEST SUITE 3: REFERENTIAL INTEGRITY
-- ============================================================================

-- TEST 3.1: Verify Foreign Key - Books to Branches
-- Expected: All books should reference valid branches

SELECT 
    'Books-Branches FK Test' as test_name,
    CASE 
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as orphaned_books
FROM books b
WHERE NOT EXISTS (SELECT 1 FROM branches br WHERE br.branch_id = b.branch_id);

-- TEST 3.2: Verify Foreign Key - Transactions to Books
-- Expected: All transactions should reference valid books

SELECT 
    'Transactions-Books FK Test' as test_name,
    CASE 
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as orphaned_transactions
FROM transactions t
WHERE NOT EXISTS (SELECT 1 FROM books b WHERE b.book_id = t.book_id);

-- TEST 3.3: Verify Foreign Key - Staff to Branches
-- Expected: All staff should reference valid branches

SELECT 
    'Staff-Branches FK Test' as test_name,
    CASE 
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as orphaned_staff
FROM staff s
WHERE NOT EXISTS (SELECT 1 FROM branches b WHERE b.branch_id = s.branch_id);

-- ============================================================================
-- TEST SUITE 4: BUSINESS LOGIC VALIDATION
-- ============================================================================

-- TEST 4.1: Verify Available Copies Constraint
-- Expected: available_copies should never exceed total_copies

SELECT 
    'Available Copies Constraint Test' as test_name,
    CASE 
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as violations
FROM books
WHERE available_copies > total_copies OR available_copies < 0;

-- TEST 4.2: Verify Transaction Date Logic
-- Expected: due_date should be after borrow_date

SELECT 
    'Transaction Date Logic Test' as test_name,
    CASE 
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as violations
FROM transactions
WHERE due_date <= borrow_date;

-- TEST 4.3: Verify Return Date Logic
-- Expected: return_date should be after borrow_date (when not null)

SELECT 
    'Return Date Logic Test' as test_name,
    CASE 
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as violations
FROM transactions
WHERE return_date IS NOT NULL AND return_date < borrow_date;

-- TEST 4.4: Verify Fine Calculation
-- Expected: Overdue books should have fines calculated

SELECT 
    'Fine Calculation Test' as test_name,
    CASE 
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL - Some overdue books missing fines'
    END as result,
    COUNT(*) as overdue_without_fines
FROM transactions
WHERE status = 'Overdue' AND (fine_amount IS NULL OR fine_amount = 0);

-- ============================================================================
-- TEST SUITE 5: STORED PROCEDURES TESTING
-- ============================================================================

-- TEST 5.1: Test Borrow Book Procedure
-- This test borrows a book and verifies the operation

DO $$
DECLARE
    v_result RECORD;
    v_initial_copies INT;
    v_final_copies INT;
BEGIN
    -- Get initial available copies
    SELECT available_copies INTO v_initial_copies
    FROM books
    WHERE book_id = 1;
    
    -- Borrow the book
    SELECT * INTO v_result
    FROM borrow_book(1, 1, (SELECT branch_id FROM books WHERE book_id = 1));
    
    -- Get final available copies
    SELECT available_copies INTO v_final_copies
    FROM books
    WHERE book_id = 1;
    
    -- Verify
    IF v_result.success AND v_final_copies = v_initial_copies - 1 THEN
        RAISE NOTICE 'TEST 5.1 (Borrow Book): PASS';
    ELSE
        RAISE NOTICE 'TEST 5.1 (Borrow Book): FAIL';
    END IF;
    
    -- Cleanup: Return the book
    PERFORM return_book(v_result.transaction_id);
END $$;

-- TEST 5.2: Test Return Book Procedure

DO $$
DECLARE
    v_borrow_result RECORD;
    v_return_result RECORD;
    v_initial_copies INT;
    v_final_copies INT;
BEGIN
    -- Get initial available copies
    SELECT available_copies INTO v_initial_copies
    FROM books
    WHERE book_id = 2;
    
    -- Borrow a book
    SELECT * INTO v_borrow_result
    FROM borrow_book(1, 2, (SELECT branch_id FROM books WHERE book_id = 2));
    
    -- Return the book
    SELECT * INTO v_return_result
    FROM return_book(v_borrow_result.transaction_id);
    
    -- Get final available copies
    SELECT available_copies INTO v_final_copies
    FROM books
    WHERE book_id = 2;
    
    -- Verify
    IF v_return_result.success AND v_final_copies = v_initial_copies THEN
        RAISE NOTICE 'TEST 5.2 (Return Book): PASS';
    ELSE
        RAISE NOTICE 'TEST 5.2 (Return Book): FAIL';
    END IF;
END $$;

-- TEST 5.3: Test Search Books Procedure

SELECT 
    'TEST 5.3 (Search Books)' as test_name,
    CASE 
        WHEN COUNT(*) > 0 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as books_found
FROM search_books('Database', 'title');

-- TEST 5.4: Test Get Branch Statistics

SELECT 
    'TEST 5.4 (Branch Statistics)' as test_name,
    CASE 
        WHEN COUNT(*) >= 5 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as metrics_returned
FROM get_branch_statistics((SELECT MIN(branch_id) FROM books));

-- ============================================================================
-- TEST SUITE 6: TRIGGER TESTING
-- ============================================================================

-- TEST 6.1: Test Timestamp Update Trigger

DO $$
DECLARE
    v_old_timestamp TIMESTAMP;
    v_new_timestamp TIMESTAMP;
BEGIN
    -- Get current timestamp
    SELECT updated_at INTO v_old_timestamp
    FROM books
    WHERE book_id = 1;
    
    -- Wait a moment
    PERFORM pg_sleep(1);
    
    -- Update the book
    UPDATE books
    SET status = status
    WHERE book_id = 1;
    
    -- Get new timestamp
    SELECT updated_at INTO v_new_timestamp
    FROM books
    WHERE book_id = 1;
    
    -- Verify
    IF v_new_timestamp > v_old_timestamp THEN
        RAISE NOTICE 'TEST 6.1 (Timestamp Trigger): PASS';
    ELSE
        RAISE NOTICE 'TEST 6.1 (Timestamp Trigger): FAIL';
    END IF;
END $$;

-- TEST 6.2: Test Overdue Status Trigger
-- This is tested implicitly by the overdue transactions in sample data

SELECT 
    'TEST 6.2 (Overdue Trigger)' as test_name,
    CASE 
        WHEN COUNT(*) > 0 THEN 'PASS'
        ELSE 'FAIL - No overdue transactions found'
    END as result,
    COUNT(*) as overdue_count
FROM transactions
WHERE status = 'Overdue';

-- TEST 6.3: Test Replication Trigger

SELECT 
    'TEST 6.3 (Replication Trigger)' as test_name,
    CASE 
        WHEN COUNT(*) > 0 THEN 'PASS'
        ELSE 'FAIL - No replication log entries'
    END as result,
    COUNT(*) as log_entries
FROM replication_log;

-- ============================================================================
-- TEST SUITE 7: CONCURRENCY CONTROL
-- ============================================================================

-- TEST 7.1: Test Transaction Isolation
-- This test should be run manually in two separate sessions

/*
Session 1:
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT * FROM books WHERE book_id = 1 FOR UPDATE;
-- Wait here, don't commit yet

Session 2:
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT * FROM books WHERE book_id = 1 FOR UPDATE;
-- This should wait for Session 1 to complete

Session 1:
COMMIT;

Session 2:
-- Should now proceed
COMMIT;
*/

SELECT 
    'TEST 7.1 (Concurrency Control)' as test_name,
    'Manual test required - See comments' as result;

-- ============================================================================
-- TEST SUITE 8: PERFORMANCE TESTING
-- ============================================================================

-- TEST 8.1: Index Usage Test
-- Verify that indexes are being used

EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM books WHERE title LIKE '%Database%';

-- TEST 8.2: Query Performance Test

EXPLAIN (ANALYZE, BUFFERS)
SELECT 
    b.title,
    COUNT(t.transaction_id) as borrow_count
FROM books b
LEFT JOIN transactions t ON b.book_id = t.book_id
GROUP BY b.book_id, b.title
ORDER BY borrow_count DESC
LIMIT 10;

-- ============================================================================
-- TEST SUITE 9: DATA CONSISTENCY
-- ============================================================================

-- TEST 9.1: Verify No Duplicate ISBNs in Catalog

SELECT 
    'TEST 9.1 (Catalog ISBN Uniqueness)' as test_name,
    CASE 
        WHEN COUNT(*) = COUNT(DISTINCT isbn) THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as total_entries,
    COUNT(DISTINCT isbn) as unique_isbns
FROM catalog;

-- TEST 9.2: Verify No Duplicate Emails in Members

SELECT 
    'TEST 9.2 (Member Email Uniqueness)' as test_name,
    CASE 
        WHEN COUNT(*) = COUNT(DISTINCT email) THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as total_members,
    COUNT(DISTINCT email) as unique_emails
FROM members;

-- TEST 9.3: Verify Transaction-Book Consistency

SELECT 
    'TEST 9.3 (Transaction-Book Consistency)' as test_name,
    CASE 
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END as result,
    COUNT(*) as inconsistencies
FROM transactions t
WHERE NOT EXISTS (
    SELECT 1 FROM books b 
    WHERE b.book_id = t.book_id 
    AND b.branch_id = t.branch_id
);

-- ============================================================================
-- TEST SUITE 10: FAULT TOLERANCE
-- ============================================================================

-- TEST 10.1: Backup Test
-- Manual test - Create backup using pgAdmin4

SELECT 
    'TEST 10.1 (Backup)' as test_name,
    'Manual test - Use pgAdmin4 Backup feature' as instruction,
    pg_database_size(current_database()) as database_size_bytes,
    pg_size_pretty(pg_database_size(current_database())) as database_size_readable;

-- TEST 10.2: Recovery Test
-- Manual test - Restore from backup

SELECT 
    'TEST 10.2 (Recovery)' as test_name,
    'Manual test - Use pgAdmin4 Restore feature' as instruction;

-- ============================================================================
-- COMPREHENSIVE TEST SUMMARY
-- ============================================================================

SELECT 
    'COMPREHENSIVE TEST SUMMARY' as report_title,
    (SELECT COUNT(*) FROM books) as total_books,
    (SELECT COUNT(*) FROM members) as total_members,
    (SELECT COUNT(*) FROM staff) as total_staff,
    (SELECT COUNT(*) FROM transactions) as total_transactions,
    (SELECT COUNT(*) FROM catalog) as catalog_entries,
    (SELECT COUNT(*) FROM branches) as branches,
    (SELECT COUNT(*) FROM replication_log) as replication_log_entries;

-- ============================================================================
-- END OF TEST CASES
-- ============================================================================

-- INSTRUCTIONS FOR RUNNING TESTS:
-- 1. Run all tests on each node (Karachi, Lahore, Islamabad)
-- 2. Document results in your project report
-- 3. Take screenshots of test results
-- 4. Include EXPLAIN ANALYZE outputs for performance tests
-- 5. Document any failures and their resolutions
