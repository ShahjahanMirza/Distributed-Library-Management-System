-- ============================================================================
-- DISTRIBUTED QUERIES
-- Distributed Library Management System
-- ============================================================================
-- This script demonstrates distributed query processing across all 3 nodes
-- These queries show how data from multiple nodes can be accessed
-- ============================================================================

-- NOTE: In a real distributed system with Foreign Data Wrappers (FDW),
-- these queries would actually fetch data from remote nodes.
-- For this project, run these queries on each node separately and
-- manually combine results to demonstrate distributed query processing.

-- ============================================================================
-- QUERY 1: Find All Books by a Specific Author (Distributed Query)
-- ============================================================================
-- This query needs to search across all 3 nodes
-- Run on each node and combine results

-- Run on Node 1 (Karachi):
SELECT 
    'Karachi' as node,
    book_id,
    title,
    author,
    available_copies,
    total_copies
FROM books
WHERE author LIKE '%Silberschatz%'
ORDER BY title;

-- Run on Node 2 (Lahore):
SELECT 
    'Lahore' as node,
    book_id,
    title,
    author,
    available_copies,
    total_copies
FROM books
WHERE author LIKE '%Silberschatz%'
ORDER BY title;

-- Run on Node 3 (Islamabad):
SELECT 
    'Islamabad' as node,
    book_id,
    title,
    author,
    available_copies,
    total_copies
FROM books
WHERE author LIKE '%Silberschatz%'
ORDER BY title;

-- ============================================================================
-- QUERY 2: Global Book Availability (Aggregation across nodes)
-- ============================================================================
-- Find total availability of a specific book across all branches

-- Run on each node:
SELECT 
    b.branch_name,
    bk.title,
    bk.total_copies,
    bk.available_copies,
    (bk.total_copies - bk.available_copies) as borrowed_copies
FROM books bk
JOIN branches b ON bk.branch_id = b.branch_id
WHERE bk.isbn = '978-0-14-303500-8'  -- Sapiens
ORDER BY b.branch_name;

-- ============================================================================
-- QUERY 3: Total Members Across All Cities (Distributed Count)
-- ============================================================================
-- Count members in each city

-- Run on Node 1:
SELECT 
    'Karachi' as city,
    COUNT(*) as total_members,
    COUNT(*) FILTER (WHERE membership_type = 'Premium') as premium_members,
    COUNT(*) FILTER (WHERE membership_type = 'Student') as student_members,
    COUNT(*) FILTER (WHERE membership_type = 'Regular') as regular_members
FROM members;

-- Run on Node 2:
SELECT 
    'Lahore' as city,
    COUNT(*) as total_members,
    COUNT(*) FILTER (WHERE membership_type = 'Premium') as premium_members,
    COUNT(*) FILTER (WHERE membership_type = 'Student') as student_members,
    COUNT(*) FILTER (WHERE membership_type = 'Regular') as regular_members
FROM members;

-- Run on Node 3:
SELECT 
    'Islamabad' as city,
    COUNT(*) as total_members,
    COUNT(*) FILTER (WHERE membership_type = 'Premium') as premium_members,
    COUNT(*) FILTER (WHERE membership_type = 'Student') as student_members,
    COUNT(*) FILTER (WHERE membership_type = 'Regular') as regular_members
FROM members;

-- ============================================================================
-- QUERY 4: System-Wide Statistics (Distributed Aggregation)
-- ============================================================================
-- Get statistics from all nodes

-- Run on each node:
SELECT 
    b.branch_name,
    b.city,
    (SELECT COUNT(*) FROM books WHERE branch_id = b.branch_id) as total_books,
    (SELECT SUM(available_copies) FROM books WHERE branch_id = b.branch_id) as available_books,
    (SELECT COUNT(*) FROM members WHERE city = b.city) as total_members,
    (SELECT COUNT(*) FROM transactions WHERE branch_id = b.branch_id AND status = 'Borrowed') as active_borrowings,
    (SELECT COUNT(*) FROM transactions WHERE branch_id = b.branch_id AND status = 'Overdue') as overdue_books
FROM branches b
WHERE b.branch_id IN (1, 2, 3)
ORDER BY b.branch_id;

-- ============================================================================
-- QUERY 5: Search Catalog (Replicated Query - Can run on any node)
-- ============================================================================
-- Since catalog is replicated, this query can run on any single node
-- No need for distributed execution

SELECT 
    isbn,
    title,
    author,
    publisher,
    publication_year,
    category
FROM catalog
WHERE category = 'Computer Science'
ORDER BY title;

-- ============================================================================
-- QUERY 6: Most Popular Books (Distributed Join and Aggregation)
-- ============================================================================
-- Find most borrowed books across all branches

-- Run on each node:
SELECT 
    b.branch_name,
    bk.title,
    bk.author,
    COUNT(t.transaction_id) as times_borrowed
FROM transactions t
JOIN books bk ON t.book_id = bk.book_id
JOIN branches b ON t.branch_id = b.branch_id
GROUP BY b.branch_name, bk.title, bk.author
ORDER BY times_borrowed DESC
LIMIT 5;

-- ============================================================================
-- QUERY 7: Overdue Books Across All Branches (Distributed Query)
-- ============================================================================
-- Find all overdue books system-wide

-- Run on each node:
SELECT 
    b.branch_name,
    m.first_name || ' ' || m.last_name as member_name,
    m.email,
    bk.title,
    t.due_date,
    CURRENT_DATE - t.due_date as days_overdue,
    t.fine_amount
FROM transactions t
JOIN books bk ON t.book_id = bk.book_id
JOIN branches b ON t.branch_id = b.branch_id
LEFT JOIN members m ON t.member_id = m.member_id
WHERE t.status = 'Overdue'
ORDER BY days_overdue DESC;

-- ============================================================================
-- QUERY 8: Books by Category Distribution (Distributed Aggregation)
-- ============================================================================
-- Show how books are distributed by category across branches

-- Run on each node:
SELECT 
    b.branch_name,
    bk.category,
    COUNT(*) as book_count,
    SUM(bk.total_copies) as total_copies,
    SUM(bk.available_copies) as available_copies
FROM books bk
JOIN branches b ON bk.branch_id = b.branch_id
GROUP BY b.branch_name, bk.category
ORDER BY b.branch_name, bk.category;

-- ============================================================================
-- QUERY 9: Revenue from Fines (Distributed Aggregation)
-- ============================================================================
-- Calculate total fines collected at each branch

-- Run on each node:
SELECT 
    b.branch_name,
    COUNT(*) FILTER (WHERE t.status = 'Overdue') as overdue_count,
    SUM(t.fine_amount) FILTER (WHERE t.status = 'Overdue') as pending_fines,
    SUM(t.fine_amount) FILTER (WHERE t.status = 'Returned' AND t.fine_amount > 0) as collected_fines,
    SUM(t.fine_amount) as total_fines
FROM transactions t
JOIN branches b ON t.branch_id = b.branch_id
GROUP BY b.branch_name
ORDER BY b.branch_name;

-- ============================================================================
-- QUERY 10: Member Activity Report (Distributed Query)
-- ============================================================================
-- Show member borrowing activity across all branches

-- Run on each node:
SELECT 
    m.first_name || ' ' || m.last_name as member_name,
    m.city,
    m.membership_type,
    COUNT(t.transaction_id) as total_transactions,
    COUNT(*) FILTER (WHERE t.status = 'Borrowed') as currently_borrowed,
    COUNT(*) FILTER (WHERE t.status = 'Returned') as returned_books,
    COUNT(*) FILTER (WHERE t.status = 'Overdue') as overdue_books,
    COALESCE(SUM(t.fine_amount), 0) as total_fines
FROM members m
LEFT JOIN transactions t ON m.member_id = t.member_id
GROUP BY m.member_id, m.first_name, m.last_name, m.city, m.membership_type
HAVING COUNT(t.transaction_id) > 0
ORDER BY total_transactions DESC
LIMIT 10;

-- ============================================================================
-- QUERY 11: Staff Performance by Branch (Local Query per Node)
-- ============================================================================
-- Show staff information at each branch

-- Run on each node:
SELECT 
    b.branch_name,
    s.first_name || ' ' || s.last_name as staff_name,
    s.position,
    s.hire_date,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, s.hire_date)) as years_of_service,
    s.status
FROM staff s
JOIN branches b ON s.branch_id = b.branch_id
ORDER BY b.branch_name, s.position, s.hire_date;

-- ============================================================================
-- QUERY 12: Book Utilization Rate (Distributed Analytics)
-- ============================================================================
-- Calculate how efficiently books are being utilized

-- Run on each node:
SELECT 
    b.branch_name,
    bk.title,
    bk.total_copies,
    bk.available_copies,
    ROUND((bk.total_copies - bk.available_copies)::NUMERIC / bk.total_copies * 100, 2) as utilization_percentage,
    CASE 
        WHEN (bk.total_copies - bk.available_copies)::NUMERIC / bk.total_copies > 0.7 THEN 'High Demand'
        WHEN (bk.total_copies - bk.available_copies)::NUMERIC / bk.total_copies > 0.4 THEN 'Medium Demand'
        ELSE 'Low Demand'
    END as demand_level
FROM books bk
JOIN branches b ON bk.branch_id = b.branch_id
WHERE bk.total_copies > 0
ORDER BY utilization_percentage DESC
LIMIT 10;

-- ============================================================================
-- DEMONSTRATION NOTES
-- ============================================================================

/*
For your project report and presentation:

1. DISTRIBUTED QUERY PROCESSING:
   - Queries 1, 2, 3, 4, 6, 7, 8, 9, 10, 12 demonstrate distributed queries
   - These require data from multiple nodes
   - Results must be combined (UNION) from all nodes

2. REPLICATED QUERY:
   - Query 5 demonstrates replicated data access
   - Can run on any single node (no distribution needed)
   - Shows benefit of replication for read performance

3. LOCAL QUERY:
   - Query 11 demonstrates local query execution
   - Each node processes its own fragment independently

4. QUERY OPTIMIZATION:
   - Use EXPLAIN ANALYZE to show query plans
   - Compare performance of local vs distributed queries
   - Show index usage

5. FOR SCREENSHOTS:
   - Run each query on appropriate node(s)
   - Capture results
   - Show how results are combined
   - Include execution times

6. DISTRIBUTED JOIN:
   - Queries 6, 7, 10 show joins across fragmented tables
   - Demonstrate semi-join and bloom filter concepts

Example for combining results:
*/

-- Combine results from all nodes (conceptual - for documentation):
/*
SELECT * FROM (
    -- Results from Node 1
    SELECT 'Karachi' as node, * FROM karachi_query_result
    UNION ALL
    -- Results from Node 2
    SELECT 'Lahore' as node, * FROM lahore_query_result
    UNION ALL
    -- Results from Node 3
    SELECT 'Islamabad' as node, * FROM islamabad_query_result
) combined_results
ORDER BY node;
*/

-- ============================================================================
-- END OF DISTRIBUTED QUERIES
-- ============================================================================
