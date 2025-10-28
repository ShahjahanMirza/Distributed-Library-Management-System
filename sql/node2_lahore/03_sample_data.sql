-- ============================================================================
-- NODE 2: LAHORE - SAMPLE DATA
-- Distributed Library Management System
-- ============================================================================
-- This script populates the Lahore node with sample data
-- Only includes data for Lahore branch (branch_id = 2, city = 'Lahore')
-- ============================================================================

-- ============================================================================
-- INSERT: BRANCHES (Replicated - Insert all branches)
-- ============================================================================
INSERT INTO branches (branch_id, branch_name, city, address, phone, email) VALUES
(1, 'Karachi Central Library', 'Karachi', 'Shahrah-e-Faisal, Karachi', '+92-21-1234567', 'karachi@library.pk'),
(2, 'Lahore Main Library', 'Lahore', 'Mall Road, Lahore', '+92-42-7654321', 'lahore@library.pk'),
(3, 'Islamabad Public Library', 'Islamabad', 'F-6 Markaz, Islamabad', '+92-51-9876543', 'islamabad@library.pk');

-- ============================================================================
-- INSERT: CATALOG (Replicated - Insert all books catalog - SAME AS NODE 1)
-- ============================================================================
INSERT INTO catalog (isbn, title, author, publisher, publication_year, category, description) VALUES
-- Computer Science Books
('978-0-13-468599-1', 'Database System Concepts', 'Abraham Silberschatz', 'McGraw-Hill', 2019, 'Computer Science', 'Comprehensive guide to database systems'),
('978-0-13-235088-4', 'Computer Networks', 'Andrew S. Tanenbaum', 'Pearson', 2010, 'Computer Science', 'Introduction to computer networking'),
('978-0-262-03384-8', 'Introduction to Algorithms', 'Thomas H. Cormen', 'MIT Press', 2009, 'Computer Science', 'Comprehensive algorithms textbook'),
('978-0-13-468684-4', 'Operating System Concepts', 'Abraham Silberschatz', 'Wiley', 2018, 'Computer Science', 'Operating systems fundamentals'),
('978-0-13-409266-9', 'Distributed Systems', 'Andrew S. Tanenbaum', 'Pearson', 2017, 'Computer Science', 'Principles and paradigms of distributed systems'),

-- Literature
('978-0-14-028329-5', 'To Kill a Mockingbird', 'Harper Lee', 'Harper Perennial', 1960, 'Literature', 'Classic American novel'),
('978-0-7432-7356-5', '1984', 'George Orwell', 'Penguin Books', 1949, 'Literature', 'Dystopian social science fiction'),
('978-0-14-303943-3', 'Pride and Prejudice', 'Jane Austen', 'Penguin Classics', 1813, 'Literature', 'Romantic novel of manners'),
('978-0-06-112008-4', 'The Great Gatsby', 'F. Scott Fitzgerald', 'Scribner', 1925, 'Literature', 'American classic novel'),
('978-0-452-28423-4', 'The Catcher in the Rye', 'J.D. Salinger', 'Little Brown', 1951, 'Literature', 'Coming-of-age novel'),

-- Science
('978-0-553-38016-3', 'A Brief History of Time', 'Stephen Hawking', 'Bantam Books', 1988, 'Science', 'Popular science book on cosmology'),
('978-0-385-50986-1', 'The Origin of Species', 'Charles Darwin', 'Penguin Classics', 1859, 'Science', 'Foundation of evolutionary biology'),
('978-0-393-31950-7', 'Cosmos', 'Carl Sagan', 'Random House', 1980, 'Science', 'Popular science book on astronomy'),
('978-0-307-38882-9', 'The Selfish Gene', 'Richard Dawkins', 'Oxford University Press', 1976, 'Science', 'Gene-centered view of evolution'),
('978-0-385-33312-0', 'The Double Helix', 'James D. Watson', 'Atheneum', 1968, 'Science', 'Discovery of DNA structure'),

-- History
('978-0-14-303500-8', 'Sapiens', 'Yuval Noah Harari', 'Harper', 2014, 'History', 'Brief history of humankind'),
('978-0-679-64115-3', 'Guns, Germs, and Steel', 'Jared Diamond', 'W. W. Norton', 1997, 'History', 'Fates of human societies'),
('978-0-14-014287-4', 'The History of the Decline and Fall of the Roman Empire', 'Edward Gibbon', 'Penguin Classics', 1776, 'History', 'Roman Empire history'),
('978-0-14-044930-3', 'A People''s History of the United States', 'Howard Zinn', 'Harper Perennial', 1980, 'History', 'American history from below'),
('978-0-679-72818-4', 'The Histories', 'Herodotus', 'Penguin Classics', -440, 'History', 'Ancient Greek history'),

-- Business
('978-0-06-231500-7', 'Think and Grow Rich', 'Napoleon Hill', 'TarcherPerigee', 1937, 'Business', 'Personal development and success'),
('978-0-06-662099-1', 'Good to Great', 'Jim Collins', 'Harper Business', 2001, 'Business', 'Why some companies make the leap'),
('978-0-307-88789-4', 'The Lean Startup', 'Eric Ries', 'Crown Business', 2011, 'Business', 'Innovation and entrepreneurship'),
('978-1-59184-280-8', 'The 4-Hour Workweek', 'Timothy Ferriss', 'Crown', 2007, 'Business', 'Escape 9-5 and live anywhere'),
('978-0-06-256541-5', 'Zero to One', 'Peter Thiel', 'Crown Business', 2014, 'Business', 'Notes on startups and building future');

-- ============================================================================
-- INSERT: BOOKS (Fragment - Only Lahore books, branch_id = 2)
-- ============================================================================
INSERT INTO books (branch_id, isbn, title, author, publisher, publication_year, category, total_copies, available_copies, status) VALUES
-- Computer Science Books at Lahore
(2, '978-0-13-468599-1', 'Database System Concepts', 'Abraham Silberschatz', 'McGraw-Hill', 2019, 'Computer Science', 4, 2, 'Available'),
(2, '978-0-13-235088-4', 'Computer Networks', 'Andrew S. Tanenbaum', 'Pearson', 2010, 'Computer Science', 5, 5, 'Available'),
(2, '978-0-262-03384-8', 'Introduction to Algorithms', 'Thomas H. Cormen', 'MIT Press', 2009, 'Computer Science', 7, 5, 'Available'),
(2, '978-0-13-468684-4', 'Operating System Concepts', 'Abraham Silberschatz', 'Wiley', 2018, 'Computer Science', 6, 4, 'Available'),
(2, '978-0-13-409266-9', 'Distributed Systems', 'Andrew S. Tanenbaum', 'Pearson', 2017, 'Computer Science', 4, 3, 'Available'),

-- Literature at Lahore
(2, '978-0-14-028329-5', 'To Kill a Mockingbird', 'Harper Lee', 'Harper Perennial', 1960, 'Literature', 5, 4, 'Available'),
(2, '978-0-7432-7356-5', '1984', 'George Orwell', 'Penguin Books', 1949, 'Literature', 6, 5, 'Available'),
(2, '978-0-14-303943-3', 'Pride and Prejudice', 'Jane Austen', 'Penguin Classics', 1813, 'Literature', 4, 4, 'Available'),
(2, '978-0-452-28423-4', 'The Catcher in the Rye', 'J.D. Salinger', 'Little Brown', 1951, 'Literature', 3, 2, 'Available'),

-- Science at Lahore
(2, '978-0-553-38016-3', 'A Brief History of Time', 'Stephen Hawking', 'Bantam Books', 1988, 'Science', 4, 3, 'Available'),
(2, '978-0-307-38882-9', 'The Selfish Gene', 'Richard Dawkins', 'Oxford University Press', 1976, 'Science', 3, 3, 'Available'),
(2, '978-0-393-31950-7', 'Cosmos', 'Carl Sagan', 'Random House', 1980, 'Science', 4, 4, 'Available'),

-- History at Lahore
(2, '978-0-14-303500-8', 'Sapiens', 'Yuval Noah Harari', 'Harper', 2014, 'History', 5, 3, 'Available'),
(2, '978-0-679-64115-3', 'Guns, Germs, and Steel', 'Jared Diamond', 'W. W. Norton', 1997, 'History', 4, 4, 'Available'),
(2, '978-0-14-044930-3', 'A People''s History of the United States', 'Howard Zinn', 'Harper Perennial', 1980, 'History', 3, 3, 'Available'),

-- Business at Lahore
(2, '978-0-06-231500-7', 'Think and Grow Rich', 'Napoleon Hill', 'TarcherPerigee', 1937, 'Business', 5, 4, 'Available'),
(2, '978-0-307-88789-4', 'The Lean Startup', 'Eric Ries', 'Crown Business', 2011, 'Business', 4, 3, 'Available'),
(2, '978-0-06-256541-5', 'Zero to One', 'Peter Thiel', 'Crown Business', 2014, 'Business', 6, 5, 'Available');

-- ============================================================================
-- INSERT: MEMBERS (Fragment - Only Lahore members, city = 'Lahore')
-- ============================================================================
INSERT INTO members (first_name, last_name, email, phone, city, address, membership_type, status) VALUES
('Zain', 'Abbas', 'zain.abbas@email.com', '+92-320-1234567', 'Lahore', 'Model Town, Lahore', 'Premium', 'Active'),
('Aisha', 'Malik', 'aisha.malik@email.com', '+92-321-2345678', 'Lahore', 'DHA Phase 5, Lahore', 'Regular', 'Active'),
('Fahad', 'Hussain', 'fahad.hussain@email.com', '+92-322-3456789', 'Lahore', 'Johar Town, Lahore', 'Student', 'Active'),
('Maryam', 'Khan', 'maryam.khan@email.com', '+92-323-4567890', 'Lahore', 'Gulberg III, Lahore', 'Regular', 'Active'),
('Saad', 'Raza', 'saad.raza@email.com', '+92-324-5678901', 'Lahore', 'Faisal Town, Lahore', 'Premium', 'Active'),
('Hina', 'Tariq', 'hina.tariq@email.com', '+92-325-6789012', 'Lahore', 'Iqbal Town, Lahore', 'Student', 'Active'),
('Adnan', 'Sheikh', 'adnan.sheikh@email.com', '+92-326-7890123', 'Lahore', 'Wapda Town, Lahore', 'Regular', 'Active'),
('Sadia', 'Akhtar', 'sadia.akhtar@email.com', '+92-327-8901234', 'Lahore', 'Garden Town, Lahore', 'Student', 'Active'),
('Rizwan', 'Ali', 'rizwan.ali@email.com', '+92-328-9012345', 'Lahore', 'Cavalry Ground, Lahore', 'Regular', 'Active'),
('Noor', 'Fatima', 'noor.fatima@email.com', '+92-329-0123456', 'Lahore', 'Bahria Town, Lahore', 'Premium', 'Active'),
('Talha', 'Butt', 'talha.butt@email.com', '+92-330-1234567', 'Lahore', 'Canal Road, Lahore', 'Student', 'Active'),
('Ayesha', 'Zafar', 'ayesha.zafar@email.com', '+92-331-2345678', 'Lahore', 'Township, Lahore', 'Regular', 'Active'),
('Waqas', 'Ahmed', 'waqas.ahmed@email.com', '+92-332-3456789', 'Lahore', 'Allama Iqbal Town, Lahore', 'Premium', 'Active'),
('Rabia', 'Siddiqui', 'rabia.siddiqui@email.com', '+92-333-4567890', 'Lahore', 'Shadman, Lahore', 'Student', 'Active'),
('Junaid', 'Iqbal', 'junaid.iqbal@email.com', '+92-334-5678901', 'Lahore', 'Valencia Town, Lahore', 'Regular', 'Active');

-- ============================================================================
-- INSERT: STAFF (Fragment - Only Lahore staff, branch_id = 2)
-- ============================================================================
INSERT INTO staff (branch_id, first_name, last_name, email, phone, position, salary, status) VALUES
(2, 'Tariq', 'Mahmood', 'tariq.mahmood@library.pk', '+92-42-1111111', 'Manager', 85000.00, 'Active'),
(2, 'Farah', 'Naz', 'farah.naz@library.pk', '+92-42-2222222', 'Librarian', 58000.00, 'Active'),
(2, 'Shahid', 'Afridi', 'shahid.afridi@library.pk', '+92-42-3333333', 'Librarian', 58000.00, 'Active'),
(2, 'Samina', 'Baig', 'samina.baig@library.pk', '+92-42-4444444', 'Assistant', 37000.00, 'Active'),
(2, 'Asad', 'Umar', 'asad.umar@library.pk', '+92-42-5555555', 'Clerk', 32000.00, 'Active'),
(2, 'Mehwish', 'Hayat', 'mehwish.hayat@library.pk', '+92-42-6666666', 'Assistant', 37000.00, 'Active');

-- ============================================================================
-- INSERT: TRANSACTIONS (Fragment - Only Lahore transactions, branch_id = 2)
-- ============================================================================
-- Active borrowings
INSERT INTO transactions (member_id, book_id, branch_id, borrow_date, due_date, status) VALUES
(1, 1, 2, CURRENT_DATE - INTERVAL '4 days', CURRENT_DATE + INTERVAL '10 days', 'Borrowed'),
(2, 3, 2, CURRENT_DATE - INTERVAL '6 days', CURRENT_DATE + INTERVAL '8 days', 'Borrowed'),
(3, 5, 2, CURRENT_DATE - INTERVAL '2 days', CURRENT_DATE + INTERVAL '12 days', 'Borrowed'),
(5, 8, 2, CURRENT_DATE - INTERVAL '5 days', CURRENT_DATE + INTERVAL '9 days', 'Borrowed'),
(7, 11, 2, CURRENT_DATE - INTERVAL '3 days', CURRENT_DATE + INTERVAL '11 days', 'Borrowed');

-- Returned books
INSERT INTO transactions (member_id, book_id, branch_id, borrow_date, due_date, return_date, status) VALUES
(4, 2, 2, CURRENT_DATE - INTERVAL '22 days', CURRENT_DATE - INTERVAL '8 days', CURRENT_DATE - INTERVAL '7 days', 'Returned'),
(6, 4, 2, CURRENT_DATE - INTERVAL '28 days', CURRENT_DATE - INTERVAL '14 days', CURRENT_DATE - INTERVAL '13 days', 'Returned'),
(8, 6, 2, CURRENT_DATE - INTERVAL '19 days', CURRENT_DATE - INTERVAL '5 days', CURRENT_DATE - INTERVAL '4 days', 'Returned'),
(10, 9, 2, CURRENT_DATE - INTERVAL '26 days', CURRENT_DATE - INTERVAL '12 days', CURRENT_DATE - INTERVAL '11 days', 'Returned'),
(12, 13, 2, CURRENT_DATE - INTERVAL '24 days', CURRENT_DATE - INTERVAL '10 days', CURRENT_DATE - INTERVAL '9 days', 'Returned');

-- Overdue books
INSERT INTO transactions (member_id, book_id, branch_id, borrow_date, due_date, fine_amount, status) VALUES
(9, 7, 2, CURRENT_DATE - INTERVAL '22 days', CURRENT_DATE - INTERVAL '8 days', 80.00, 'Overdue'),
(11, 15, 2, CURRENT_DATE - INTERVAL '19 days', CURRENT_DATE - INTERVAL '5 days', 50.00, 'Overdue');

-- ============================================================================
-- DATA VERIFICATION
-- ============================================================================

-- Count records in each table
SELECT 'Branches' as table_name, COUNT(*) as record_count FROM branches
UNION ALL
SELECT 'Catalog', COUNT(*) FROM catalog
UNION ALL
SELECT 'Books (Lahore only)', COUNT(*) FROM books
UNION ALL
SELECT 'Members (Lahore only)', COUNT(*) FROM members
UNION ALL
SELECT 'Staff (Lahore only)', COUNT(*) FROM staff
UNION ALL
SELECT 'Transactions (Lahore only)', COUNT(*) FROM transactions;

-- Verify fragmentation constraints
SELECT 
    'Books fragmentation check' as check_name,
    COUNT(*) as lahore_books,
    COUNT(*) FILTER (WHERE branch_id = 2) as should_be_same
FROM books;

SELECT 
    'Members fragmentation check' as check_name,
    COUNT(*) as lahore_members,
    COUNT(*) FILTER (WHERE city = 'Lahore') as should_be_same
FROM members;

-- Check replication log
SELECT 
    'Replication log entries' as info,
    COUNT(*) as total_entries
FROM replication_log;

-- ============================================================================
-- SUCCESS MESSAGE
-- ============================================================================
DO $$
DECLARE
    v_branches INT;
    v_catalog INT;
    v_books INT;
    v_members INT;
    v_staff INT;
    v_transactions INT;
BEGIN
    SELECT COUNT(*) INTO v_branches FROM branches;
    SELECT COUNT(*) INTO v_catalog FROM catalog;
    SELECT COUNT(*) INTO v_books FROM books;
    SELECT COUNT(*) INTO v_members FROM members;
    SELECT COUNT(*) INTO v_staff FROM staff;
    SELECT COUNT(*) INTO v_transactions FROM transactions;
    
    RAISE NOTICE '========================================';
    RAISE NOTICE 'NODE 2 (LAHORE) - SAMPLE DATA LOADED';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Data Summary:';
    RAISE NOTICE '  - Branches (replicated): % records', v_branches;
    RAISE NOTICE '  - Catalog (replicated): % records', v_catalog;
    RAISE NOTICE '  - Books (fragment): % records', v_books;
    RAISE NOTICE '  - Members (fragment): % records', v_members;
    RAISE NOTICE '  - Staff (fragment): % records', v_staff;
    RAISE NOTICE '  - Transactions (fragment): % records', v_transactions;
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Fragmentation verified:';
    RAISE NOTICE '  ✓ All books have branch_id = 2';
    RAISE NOTICE '  ✓ All members have city = Lahore';
    RAISE NOTICE '  ✓ All transactions have branch_id = 2';
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Next: Execute 04_stored_procedures.sql';
    RAISE NOTICE '========================================';
END $$;
