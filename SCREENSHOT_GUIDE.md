# Screenshot Guide for Final Submission
## Distributed Library Management System

---

## 📸 Required Screenshots Checklist

### ✅ **SECTION 1: Database Setup (3 screenshots)**

#### Screenshot 1.1: All Databases in pgAdmin4
**What to show:**
- Left panel in pgAdmin4 showing all 4 databases:
  - library_karachi
  - library_lahore
  - library_islamabad
  - library_coordinator

**How to capture:**
1. In pgAdmin4, expand "Databases" in left panel
2. Make sure all 4 databases are visible
3. Take screenshot of entire pgAdmin4 window

**Label:** "Figure 1: Distributed Database Architecture - All Four Databases"

---

#### Screenshot 1.2: Tables in Each Node
**What to show:**
- Tables structure in one of the nodes (e.g., Karachi)

**How to capture:**
1. Expand library_karachi → Schemas → public → Tables
2. Show all 6 tables (branches, catalog, books, members, staff, transactions)
3. Take screenshot

**Label:** "Figure 2: Database Schema - Tables in Karachi Node"

---

#### Screenshot 1.3: Coordinator Database Tables
**What to show:**
- Foreign tables and views in coordinator database

**How to capture:**
1. Expand library_coordinator → Schemas → public
2. Show both "Foreign Tables" and "Views" sections
3. Take screenshot

**Label:** "Figure 3: Coordinator Database - Foreign Tables and Unified Views"

---

#### Screenshot 1.4: Foreign Servers in Coordinator
**What to show:**
- Foreign servers configured in coordinator database

**How to capture:**
1. In library_coordinator, expand "Foreign Data Wrappers"
2. Expand "postgres_fdw"
3. Show all 3 foreign servers (karachi_server, lahore_server, islamabad_server)
4. Take screenshot

**Label:** "Figure 3b: Foreign Data Wrapper - Server Connections"

---

### ✅ **SECTION 2: Data Verification (5 screenshots)**

#### Screenshot 2.1: Data Counts Per Node
**Query to run on EACH database (Karachi, Lahore, Islamabad):**

```sql
SELECT 'Branches' as table_name, COUNT(*) as record_count FROM branches
UNION ALL
SELECT 'Catalog', COUNT(*) FROM catalog
UNION ALL
SELECT 'Books', COUNT(*) FROM books
UNION ALL
SELECT 'Members', COUNT(*) FROM members
UNION ALL
SELECT 'Staff', COUNT(*) FROM staff
UNION ALL
SELECT 'Transactions', COUNT(*) FROM transactions
ORDER BY table_name;
```

**How to capture:**
1. Run query on library_karachi - take screenshot
2. Run query on library_lahore - take screenshot
3. Run query on library_islamabad - take screenshot

**Label:** 
- "Figure 4a: Data Distribution - Karachi Node"
- "Figure 4b: Data Distribution - Lahore Node"
- "Figure 4c: Data Distribution - Islamabad Node"

---

#### Screenshot 2.2: Fragmentation Verification
**Query to run on EACH database:**

```sql
-- Shows which branch_id this node stores
SELECT 
    'Books Fragmentation' as check_type,
    branch_id,
    COUNT(*) as book_count,
    SUM(total_copies) as total_copies
FROM books
GROUP BY branch_id;
```

**Expected Results:**
- Karachi: branch_id = 1
- Lahore: branch_id = 2
- Islamabad: branch_id = 3

**Label:** "Figure 5: Horizontal Fragmentation - Books by Branch ID"

---

#### Screenshot 2.3: Replication Verification
**Query to run on ANY ONE database:**

```sql
-- Shows replicated data is same on all nodes
SELECT 
    'Branches (Replicated)' as table_type,
    COUNT(*) as record_count
FROM branches
UNION ALL
SELECT 
    'Catalog (Replicated)',
    COUNT(*)
FROM catalog;
```

**Expected Result:** 
- Branches: 3
- Catalog: 25

**Label:** "Figure 6: Data Replication - Replicated Tables"

---

### ✅ **SECTION 3: FDW & Distributed Queries (8 screenshots)**

#### Screenshot 3.1: FDW Foreign Tables List
**Database:** library_coordinator

```sql
SELECT 
    foreign_table_name,
    foreign_server_name
FROM information_schema.foreign_tables
ORDER BY foreign_table_name;
```

**Label:** "Figure 7: Foreign Data Wrapper - Foreign Tables List"

---

#### Screenshot 3.2: System-Wide Statistics
**Database:** library_coordinator

```sql
SELECT * FROM system_statistics;
```

**Label:** "Figure 8: System-Wide Statistics Across All Nodes (via FDW)"

---

#### Screenshot 3.3: All Books Count (FDW Unified View)
**Database:** library_coordinator

```sql
SELECT 
    source_node,
    COUNT(*) as book_count,
    SUM(total_copies) as total_copies,
    SUM(available_copies) as available_copies
FROM all_books
GROUP BY source_node
ORDER BY source_node;
```

**Label:** "Figure 9: Total Books Distribution via FDW Unified View"

---

#### Screenshot 3.4: Books by Category (System-Wide via FDW)
**Database:** library_coordinator

```sql
SELECT * FROM books_by_category
ORDER BY book_count DESC;
```

**Label:** "Figure 10: Books by Category - System-Wide Analysis via FDW"

---

#### Screenshot 3.5: Find Book Across All Branches (FDW)
**Database:** library_coordinator

```sql
SELECT 
    b.branch_name,
    bk.title,
    bk.author,
    bk.total_copies,
    bk.available_copies
FROM all_books bk
JOIN branches b ON bk.branch_id = b.branch_id
WHERE bk.title LIKE '%Database System Concepts%'
ORDER BY b.branch_name;
```

**Label:** "Figure 11: FDW Distributed Query - Finding Book Across All Branches"

---

#### Screenshot 3.6: Total System Overview (FDW)
**Database:** library_coordinator

```sql
SELECT 
    (SELECT COUNT(*) FROM all_books) as total_books,
    (SELECT SUM(total_copies) FROM all_books) as total_copies,
    (SELECT COUNT(*) FROM all_members) as total_members,
    (SELECT COUNT(*) FROM all_staff) as total_staff,
    (SELECT COUNT(*) FROM all_transactions) as total_transactions,
    (SELECT COUNT(*) FROM branches) as total_branches;
```

**Label:** "Figure 12: Complete System Overview via FDW"

---

#### Screenshot 3.7: Popular Books (FDW View)
**Database:** library_coordinator

```sql
SELECT * FROM popular_books
LIMIT 10;
```

**Label:** "Figure 13: Most Popular Books via FDW Unified View"

---

#### Screenshot 3.8: FDW Query Execution Plan
**Database:** library_coordinator

```sql
EXPLAIN ANALYZE
SELECT * FROM all_books WHERE author LIKE '%Silberschatz%';
```

**Label:** "Figure 14: FDW Query Execution Plan - Shows Remote Query Optimization"

---

### ✅ **SECTION 4: Stored Procedures (4 screenshots)**

#### Screenshot 4.1: Borrow Book
**Database:** library_karachi (or any node)

```sql
-- Test borrowing a book
SELECT * FROM borrow_book(1, 1, 1);
```

**Label:** "Figure 13: Stored Procedure - Borrow Book Transaction"

---

#### Screenshot 4.2: Search Books
**Database:** library_karachi (or any node)

```sql
-- Search for books by author
SELECT * FROM search_books('Silberschatz', 'author');
```

**Label:** "Figure 14: Stored Procedure - Search Books by Author"

---

#### Screenshot 4.3: Get Overdue Books
**Database:** library_karachi (or any node)

```sql
SELECT * FROM get_overdue_books();
```

**Label:** "Figure 15: Stored Procedure - Overdue Books Report"

---

#### Screenshot 4.4: Branch Statistics
**Database:** library_karachi

```sql
SELECT * FROM get_branch_statistics(1);
```

**Label:** "Figure 16: Stored Procedure - Branch Statistics"

---

### ✅ **SECTION 5: Triggers & Data Integrity (3 screenshots)**

#### Screenshot 5.1: List All Triggers
**Database:** library_karachi (or any node)

```sql
SELECT 
    trigger_name,
    event_manipulation,
    event_object_table,
    action_timing
FROM information_schema.triggers
WHERE trigger_schema = 'public'
ORDER BY event_object_table, trigger_name;
```

**Label:** "Figure 17: Database Triggers for Data Integrity"

---

#### Screenshot 5.2: Test Constraint (Books Fragmentation)
**Database:** library_lahore

```sql
-- This should FAIL because Lahore can only store branch_id = 2
INSERT INTO books (branch_id, isbn, title, author, publisher, publication_year, category, total_copies, available_copies)
VALUES (1, '978-0-00-000000-0', 'Test Book', 'Test Author', 'Test Publisher', 2024, 'Test', 1, 1);
```

**Expected:** Error message showing constraint violation

**Label:** "Figure 18: Fragmentation Constraint - Preventing Invalid Data"

---

#### Screenshot 5.3: Member Audit Log
**Database:** library_karachi (or any node)

```sql
SELECT * FROM member_audit_log
ORDER BY changed_at DESC
LIMIT 10;
```

**Label:** "Figure 19: Audit Trail - Member Activity Log"

---

### ✅ **SECTION 6: Advanced Queries (4 screenshots)**

#### Screenshot 6.1: Member Activity
**Database:** library_coordinator

```sql
SELECT * FROM member_activity
ORDER BY total_borrows DESC
LIMIT 10;
```

**Label:** "Figure 20: Member Activity Analysis"

---

#### Screenshot 6.2: Books Available at Multiple Branches
**Database:** library_coordinator

```sql
SELECT 
    bk.title,
    bk.author,
    COUNT(DISTINCT bk.branch_id) as available_at_branches,
    SUM(bk.total_copies) as total_copies_system,
    SUM(bk.available_copies) as available_copies_system
FROM all_books bk
GROUP BY bk.title, bk.author
HAVING COUNT(DISTINCT bk.branch_id) > 1
ORDER BY available_at_branches DESC, total_copies_system DESC
LIMIT 10;
```

**Label:** "Figure 21: Books Available at Multiple Branches"

---

#### Screenshot 6.3: Revenue from Fines
**Database:** library_coordinator

```sql
SELECT 
    b.branch_name,
    COUNT(t.transaction_id) as overdue_count,
    SUM(t.fine_amount) as total_fines
FROM all_transactions t
JOIN branches b ON t.branch_id = b.branch_id
WHERE t.fine_amount > 0
GROUP BY b.branch_name
ORDER BY total_fines DESC;
```

**Label:** "Figure 22: Revenue Analysis - Fines by Branch"

---

#### Screenshot 6.4: System-Wide Overdue Books
**Database:** library_coordinator

```sql
SELECT * FROM overdue_books_system
ORDER BY days_overdue DESC
LIMIT 10;
```

**Label:** "Figure 23: System-Wide Overdue Books Report"

---

## 📋 **Screenshot Organization**

### **Recommended Structure:**

```
screenshots/
├── 01_setup/
│   ├── fig01_all_databases.png
│   ├── fig02_karachi_tables.png
│   └── fig03_coordinator_tables.png
│
├── 02_data_verification/
│   ├── fig04a_karachi_counts.png
│   ├── fig04b_lahore_counts.png
│   ├── fig04c_islamabad_counts.png
│   ├── fig05_fragmentation.png
│   └── fig06_replication.png
│
├── 03_distributed_queries/
│   ├── fig07_system_statistics.png
│   ├── fig08_books_distribution.png
│   ├── fig09_books_by_category.png
│   ├── fig10_find_book_distributed.png
│   ├── fig11_system_overview.png
│   └── fig12_popular_books.png
│
├── 04_stored_procedures/
│   ├── fig13_borrow_book.png
│   ├── fig14_search_books.png
│   ├── fig15_overdue_books.png
│   └── fig16_branch_statistics.png
│
├── 05_triggers_integrity/
│   ├── fig17_triggers_list.png
│   ├── fig18_constraint_test.png
│   └── fig19_audit_log.png
│
└── 06_advanced_queries/
    ├── fig20_member_activity.png
    ├── fig21_multi_branch_books.png
    ├── fig22_revenue_analysis.png
    └── fig23_overdue_system.png
```

---

## 🎯 **Tips for Good Screenshots**

1. **Clear and Readable:**
   - Use full screen or maximize pgAdmin4
   - Make sure query results are visible
   - Include the query in the screenshot

2. **Consistent Format:**
   - Same zoom level for all screenshots
   - Same pgAdmin4 theme
   - Show database name in the screenshot

3. **Annotate if Needed:**
   - Use arrows or highlights for important parts
   - Add text boxes to explain key points

4. **Quality:**
   - Use PNG format (better quality than JPG)
   - Don't crop too much - show context
   - Make sure text is readable

---

## 📝 **For Your Report**

### **Suggested Report Structure:**

1. **Introduction**
   - Project overview
   - Distributed database concepts

2. **System Architecture**
   - 3 distributed nodes + 1 coordinator
   - Screenshots from Section 1

3. **Data Distribution**
   - Horizontal fragmentation
   - Replication strategy
   - Screenshots from Section 2

4. **Distributed Queries**
   - How queries work across nodes
   - FDW implementation
   - Screenshots from Section 3

5. **Database Operations**
   - Stored procedures
   - Triggers and constraints
   - Screenshots from Sections 4 & 5

6. **Analysis & Results**
   - System performance
   - Data analysis
   - Screenshots from Section 6

7. **Conclusion**
   - Achievements
   - Future improvements

---

## ⏱️ **Time Estimate**

- Taking screenshots: 30-45 minutes
- Organizing files: 10 minutes
- Adding to report: 20-30 minutes
- **Total: ~1-1.5 hours**

---

## ✅ **Final Checklist**

Before submission, verify:

- [ ] All 23+ screenshots captured
- [ ] Screenshots are clear and readable
- [ ] Files are organized in folders
- [ ] Each screenshot has a descriptive filename
- [ ] Screenshots are referenced in report
- [ ] All queries executed successfully
- [ ] Database names visible in screenshots
- [ ] Query results are complete (not truncated)

---

**Good luck with your submission!** 🚀
