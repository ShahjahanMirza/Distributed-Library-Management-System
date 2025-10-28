# Entity-Relationship Diagram
## Distributed Library Management System

```mermaid
erDiagram
    BRANCHES ||--o{ BOOKS : "has"
    BRANCHES ||--o{ STAFF : "employs"
    BRANCHES ||--o{ TRANSACTIONS : "processes"
    MEMBERS ||--o{ TRANSACTIONS : "makes"
    BOOKS ||--o{ TRANSACTIONS : "involved_in"
    CATALOG ||--o{ BOOKS : "references"
    
    BRANCHES {
        int branch_id PK
        varchar branch_name
        varchar city
        varchar address
        varchar phone
        varchar email
    }
    
    BOOKS {
        int book_id PK
        int branch_id FK
        varchar isbn
        varchar title
        varchar author
        varchar publisher
        int publication_year
        varchar category
        int total_copies
        int available_copies
        varchar status
    }
    
    MEMBERS {
        int member_id PK
        varchar first_name
        varchar last_name
        varchar email
        varchar phone
        varchar city
        varchar address
        date registration_date
        varchar membership_type
        varchar status
    }
    
    TRANSACTIONS {
        int transaction_id PK
        int member_id FK
        int book_id FK
        int branch_id FK
        date borrow_date
        date due_date
        date return_date
        decimal fine_amount
        varchar status
    }
    
    STAFF {
        int staff_id PK
        int branch_id FK
        varchar first_name
        varchar last_name
        varchar email
        varchar phone
        varchar position
        date hire_date
        decimal salary
    }
    
    CATALOG {
        int catalog_id PK
        varchar isbn
        varchar title
        varchar author
        varchar publisher
        int publication_year
        varchar category
        text description
    }
```

## Entities Description

### 1. BRANCHES
- **Purpose**: Stores information about library branches
- **Distribution**: Replicated on all nodes
- **Key Attributes**: branch_id (PK), city (for fragmentation)

### 2. BOOKS
- **Purpose**: Stores book inventory at each branch
- **Distribution**: Horizontally fragmented by branch_id
- **Fragmentation Rule**: 
  - Node 1 (Karachi): branch_id = 1
  - Node 2 (Lahore): branch_id = 2
  - Node 3 (Islamabad): branch_id = 3

### 3. MEMBERS
- **Purpose**: Stores library member information
- **Distribution**: Horizontally fragmented by city
- **Fragmentation Rule**:
  - Node 1: city = 'Karachi'
  - Node 2: city = 'Lahore'
  - Node 3: city = 'Islamabad'

### 4. TRANSACTIONS
- **Purpose**: Records book borrowing and returns
- **Distribution**: Horizontally fragmented by branch_id
- **Fragmentation Rule**: Stored at the branch where transaction occurred

### 5. STAFF
- **Purpose**: Stores library staff information
- **Distribution**: Horizontally fragmented by branch_id
- **Fragmentation Rule**: Staff data stored at their assigned branch

### 6. CATALOG
- **Purpose**: Master catalog of all books across all branches
- **Distribution**: Replicated on all nodes
- **Replication Type**: Synchronous replication for consistency

## Relationships

1. **BRANCHES → BOOKS** (1:N)
   - One branch has many books
   - Foreign Key: books.branch_id → branches.branch_id

2. **BRANCHES → STAFF** (1:N)
   - One branch employs many staff members
   - Foreign Key: staff.branch_id → branches.branch_id

3. **BRANCHES → TRANSACTIONS** (1:N)
   - One branch processes many transactions
   - Foreign Key: transactions.branch_id → branches.branch_id

4. **MEMBERS → TRANSACTIONS** (1:N)
   - One member can make many transactions
   - Foreign Key: transactions.member_id → members.member_id

5. **BOOKS → TRANSACTIONS** (1:N)
   - One book can be involved in many transactions
   - Foreign Key: transactions.book_id → books.book_id

6. **CATALOG → BOOKS** (1:N)
   - One catalog entry can reference many physical book copies
   - Relationship: catalog.isbn = books.isbn

## Cardinality Rules

- A branch must have at least 0 books (can be empty initially)
- A member must make at least 0 transactions (new members)
- A book must belong to exactly 1 branch
- A transaction must involve exactly 1 member, 1 book, and 1 branch
- A staff member must work at exactly 1 branch

## How to Use This Diagram

### For Report:
1. Copy the Mermaid code above
2. Go to https://mermaid.live/
3. Paste the code
4. Export as PNG or SVG
5. Insert into your Word/PDF report

### Alternative Tools:
- draw.io: Recreate this diagram manually
- dbdiagram.io: Import schema and generate ER diagram
- Lucidchart: Use ER diagram templates
