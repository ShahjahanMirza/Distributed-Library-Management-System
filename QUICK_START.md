# Quick Start Guide
## Get Your Project Running in 1 Hour

---

## ⚡ Super Fast Setup

### Prerequisites
- ✅ PostgreSQL installed with pgAdmin4
- ✅ Windows operating system
- ✅ This project folder

---

## 🚀 5-Step Setup (60 minutes)

### STEP 1: Create Databases (5 minutes)

1. Open pgAdmin4
2. Right-click "Databases" → Create → Database
3. Create these 3 databases:
   - `library_karachi`
   - `library_lahore`
   - `library_islamabad`

**✅ Checkpoint:** You should see 3 databases in pgAdmin4

---

### STEP 2: Setup Node 1 - Karachi (15 minutes)

1. Click on `library_karachi` database
2. Click Tools → Query Tool (or press Alt+Shift+Q)
3. Execute these files **in order**:

```
File 1: sql/node1_karachi/01_schema.sql
   → Click ⚡ Execute (F5)
   → Wait for "Query returned successfully"

File 2: sql/node1_karachi/02_replication_setup.sql
   → Click ⚡ Execute (F5)

File 3: sql/node1_karachi/03_sample_data.sql
   → Click ⚡ Execute (F5)

File 4: sql/node1_karachi/04_stored_procedures.sql
   → Click ⚡ Execute (F5)

File 5: sql/node1_karachi/05_triggers.sql
   → Click ⚡ Execute (F5)
```

**✅ Checkpoint:** Run this query:
```sql
SELECT 'Books' as table_name, COUNT(*) FROM books
UNION ALL
SELECT 'Members', COUNT(*) FROM members;
```
Should show: Books=16, Members=15

---

### STEP 3: Setup Node 2 - Lahore (15 minutes)

1. Click on `library_lahore` database
2. Open Query Tool
3. Execute these files **in order**:

```
File 1: sql/node2_lahore/01_schema.sql
File 2: sql/node2_lahore/02_replication_setup.sql
File 3: sql/node2_lahore/03_sample_data.sql
File 4: sql/node2_lahore/04_stored_procedures.sql
File 5: sql/node2_lahore/05_triggers.sql
```

**✅ Checkpoint:** Run this query:
```sql
SELECT 'Books' as table_name, COUNT(*) FROM books
UNION ALL
SELECT 'Members', COUNT(*) FROM members;
```
Should show: Books=17, Members=15

---

### STEP 4: Setup Node 3 - Islamabad (15 minutes)

1. Click on `library_islamabad` database
2. Open Query Tool
3. Execute these files **in order**:

```
File 1: sql/node3_islamabad/01_schema.sql
File 2: sql/node3_islamabad/02_replication_setup.sql
File 3: sql/node3_islamabad/03_sample_data.sql
File 4: sql/node3_islamabad/04_stored_procedures.sql
File 5: sql/node3_islamabad/05_triggers.sql
```

**✅ Checkpoint:** Run this query:
```sql
SELECT 'Books' as table_name, COUNT(*) FROM books
UNION ALL
SELECT 'Members', COUNT(*) FROM members;
```
Should show: Books=18, Members=15

---

### STEP 5: Verify Everything Works (10 minutes)

Run these verification queries on **each database**:

**Query 1: Check Fragmentation**
```sql
-- On Karachi: Should return 1
SELECT DISTINCT branch_id FROM books;

-- On Lahore: Should return 2
SELECT DISTINCT branch_id FROM books;

-- On Islamabad: Should return 3
SELECT DISTINCT branch_id FROM books;
```

**Query 2: Check Replication**
```sql
-- On ALL nodes: Should return 25
SELECT COUNT(*) FROM catalog;

-- On ALL nodes: Should return 3
SELECT COUNT(*) FROM branches;
```

**Query 3: Test Stored Procedure**
```sql
-- Try borrowing a book
SELECT * FROM borrow_book(1, 1, 1);
```

**✅ Final Checkpoint:** All queries work? **YOU'RE DONE!** 🎉

---

## 📸 Take Screenshots NOW (10 minutes)

While everything is fresh, take these essential screenshots:

1. **pgAdmin4 showing all 3 databases**
   - Expand "Databases" in left panel
   - Screenshot

2. **Tables in each database**
   - Expand library_karachi → Schemas → public → Tables
   - Screenshot
   - Repeat for Lahore and Islamabad

3. **Sample data**
   ```sql
   SELECT * FROM books LIMIT 5;
   ```
   - Run on each database
   - Screenshot results

4. **Data counts**
   ```sql
   SELECT 'Branches' as table_name, COUNT(*) FROM branches
   UNION ALL SELECT 'Catalog', COUNT(*) FROM catalog
   UNION ALL SELECT 'Books', COUNT(*) FROM books
   UNION ALL SELECT 'Members', COUNT(*) FROM members
   UNION ALL SELECT 'Staff', COUNT(*) FROM staff
   UNION ALL SELECT 'Transactions', COUNT(*) FROM transactions;
   ```
   - Run on each database
   - Screenshot results

5. **Distributed query**
   ```sql
   -- Run on ALL 3 databases
   SELECT 
       'Node X' as node,  -- Change X to 1, 2, or 3
       title,
       author,
       available_copies
   FROM books
   WHERE author LIKE '%Silberschatz%';
   ```
   - Screenshot results from all 3 nodes

---

## 🎯 Quick Demo Queries

### Demo 1: Search Books (Local Query)
```sql
SELECT * FROM search_books('Database', 'title');
```

### Demo 2: Borrow a Book
```sql
SELECT * FROM borrow_book(1, 1, 1);
```

### Demo 3: Return a Book
```sql
SELECT * FROM return_book(1);
```

### Demo 4: Get Overdue Books
```sql
SELECT * FROM get_overdue_books();
```

### Demo 5: Branch Statistics
```sql
SELECT * FROM get_branch_statistics(1);
```

### Demo 6: Distributed Query (Run on all nodes)
```sql
SELECT 
    b.branch_name,
    COUNT(*) as total_books,
    SUM(available_copies) as available
FROM books bk
JOIN branches b ON bk.branch_id = b.branch_id
GROUP BY b.branch_name;
```

---

## 🐛 Troubleshooting

### Problem: "relation does not exist"
**Solution:** You're in the wrong database. Check which database is selected in pgAdmin4.

### Problem: "duplicate key value violates unique constraint"
**Solution:** You ran the data script twice. Drop tables and start over:
```sql
DROP TABLE IF EXISTS transactions CASCADE;
DROP TABLE IF EXISTS staff CASCADE;
DROP TABLE IF EXISTS books CASCADE;
DROP TABLE IF EXISTS members CASCADE;
DROP TABLE IF EXISTS catalog CASCADE;
DROP TABLE IF EXISTS branches CASCADE;
```

### Problem: "new row violates check constraint"
**Solution:** You're trying to insert data for the wrong node. Check branch_id and city values.

### Problem: Script takes too long
**Solution:** Check for syntax errors. Look at the error message in the output panel.

---

## 📝 Next Steps

Now that your system is running:

1. **Test Everything:**
   - Open `sql/test_cases.sql`
   - Run tests on each node
   - Document results

2. **Try Distributed Queries:**
   - Open `sql/distributed_queries.sql`
   - Run queries on appropriate nodes
   - Take screenshots

3. **Create Report:**
   - Open `report/PROJECT_REPORT_TEMPLATE.md`
   - Follow the template
   - Add your screenshots

4. **Create Presentation:**
   - Open `presentation/PRESENTATION_OUTLINE.md`
   - Create PowerPoint
   - Add visuals

---

## 🎓 Understanding Your System

### What You Just Built:

**3 Distributed Nodes:**
- Each node is an independent PostgreSQL database
- Each stores data for its geographic location
- They work together as one logical system

**Fragmentation:**
- Books are split by branch (Karachi books in Karachi DB)
- Members are split by city (Lahore members in Lahore DB)
- This is called "horizontal fragmentation"

**Replication:**
- Catalog is copied to all nodes (you can search locally)
- Branches info is copied to all nodes (needed for joins)
- This improves read performance

**Why This is Better:**
- ✅ Faster: Local queries don't need network
- ✅ Reliable: If one node fails, others work
- ✅ Scalable: Easy to add more cities
- ✅ Autonomous: Each branch can operate independently

---

## 💡 Pro Tips

1. **Save Your Work:**
   - Backup your databases regularly
   - Keep screenshots organized
   - Save query results

2. **Document As You Go:**
   - Note any issues you encounter
   - Record query execution times
   - Keep track of test results

3. **Practice Your Demo:**
   - Run through all queries multiple times
   - Know what each query does
   - Be ready to explain

4. **Understand the Concepts:**
   - Know why you used fragmentation
   - Understand replication benefits
   - Be able to explain distributed queries

---

## 🚨 Before You Submit

- [ ] All 3 databases working
- [ ] All tables created
- [ ] Sample data loaded
- [ ] Stored procedures working
- [ ] Triggers functioning
- [ ] Screenshots captured
- [ ] Test cases run
- [ ] Distributed queries tested

---

## 🎉 Congratulations!

You now have a fully functional distributed database system!

**What you accomplished:**
- ✅ Set up 3 distributed nodes
- ✅ Implemented horizontal fragmentation
- ✅ Configured replication
- ✅ Created stored procedures
- ✅ Set up triggers
- ✅ Loaded realistic data

**You're ready to:**
- Create your report
- Build your presentation
- Demo your system
- Submit your project

---

## 📚 Additional Resources

- **Full Setup Guide:** See `SETUP_GUIDE.md`
- **Project Structure:** See `PROJECT_STRUCTURE.md`
- **Submission Checklist:** See `FINAL_SUBMISSION_CHECKLIST.md`
- **Report Template:** See `report/PROJECT_REPORT_TEMPLATE.md`
- **Presentation Outline:** See `presentation/PRESENTATION_OUTLINE.md`

---

## ❓ Need Help?

1. Check `SETUP_GUIDE.md` for detailed instructions
2. Look at error messages in pgAdmin4 output panel
3. Verify you're in the correct database
4. Make sure scripts are executed in order (01, 02, 03, 04, 05)

---

**Time to complete:** ~60 minutes
**Difficulty:** Medium
**Result:** Fully functional distributed database system

**Good luck!** 🚀
