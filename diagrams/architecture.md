# System Architecture Diagram
## Distributed Library Management System

```mermaid
graph TB
    subgraph "Client Layer"
        C1[Library Staff - Karachi]
        C2[Library Staff - Lahore]
        C3[Library Staff - Islamabad]
        C4[Members - Any Location]
    end
    
    subgraph "Application Layer"
        APP[Library Management Application<br/>Query Router & Transaction Manager]
    end
    
    subgraph "Distributed Database Layer"
        subgraph "Node 1 - Karachi"
            DB1[(PostgreSQL<br/>library_karachi)]
            T1[Books Fragment 1<br/>Members Fragment 1<br/>Transactions Fragment 1]
            R1[Catalog Replica 1<br/>Branches Replica 1]
            DB1 --> T1
            DB1 --> R1
        end
        
        subgraph "Node 2 - Lahore"
            DB2[(PostgreSQL<br/>library_lahore)]
            T2[Books Fragment 2<br/>Members Fragment 2<br/>Transactions Fragment 2]
            R2[Catalog Replica 2<br/>Branches Replica 2]
            DB2 --> T2
            DB2 --> R2
        end
        
        subgraph "Node 3 - Islamabad"
            DB3[(PostgreSQL<br/>library_islamabad)]
            T3[Books Fragment 3<br/>Members Fragment 3<br/>Transactions Fragment 3]
            R3[Catalog Replica 3<br/>Branches Replica 3]
            DB3 --> T3
            DB3 --> R3
        end
    end
    
    C1 --> APP
    C2 --> APP
    C3 --> APP
    C4 --> APP
    
    APP --> DB1
    APP --> DB2
    APP --> DB3
    
    DB1 -.Replication.-> DB2
    DB2 -.Replication.-> DB3
    DB3 -.Replication.-> DB1
    
    style DB1 fill:#e1f5ff
    style DB2 fill:#fff3e0
    style DB3 fill:#f3e5f5
    style APP fill:#c8e6c9
```

## Architecture Components

### 1. Client Layer
- **Library Staff**: Access from their respective branch locations
- **Members**: Can access from any location
- **Interface**: pgAdmin4 Query Tool (for this project)

### 2. Application Layer
- **Query Router**: Routes queries to appropriate nodes based on fragmentation rules
- **Transaction Manager**: Handles distributed transactions using 2-phase commit
- **Replication Manager**: Maintains data consistency across replicas

### 3. Distributed Database Layer

#### Node 1 - Karachi (Port 5432)
- **Fragmented Data**:
  - Books with branch_id = 1
  - Members with city = 'Karachi'
  - Transactions at Karachi branch
  - Staff at Karachi branch
- **Replicated Data**:
  - Complete catalog
  - All branch information

#### Node 2 - Lahore (Port 5432)
- **Fragmented Data**:
  - Books with branch_id = 2
  - Members with city = 'Lahore'
  - Transactions at Lahore branch
  - Staff at Lahore branch
- **Replicated Data**:
  - Complete catalog
  - All branch information

#### Node 3 - Islamabad (Port 5432)
- **Fragmented Data**:
  - Books with branch_id = 3
  - Members with city = 'Islamabad'
  - Transactions at Islamabad branch
  - Staff at Islamabad branch
- **Replicated Data**:
  - Complete catalog
  - All branch information

---

## Data Distribution Strategy

```mermaid
graph LR
    subgraph "Horizontal Fragmentation"
        HF[Books Table]
        HF --> F1[Fragment 1<br/>Karachi Books]
        HF --> F2[Fragment 2<br/>Lahore Books]
        HF --> F3[Fragment 3<br/>Islamabad Books]
    end
    
    subgraph "Replication"
        REP[Catalog Table]
        REP --> R1[Replica 1<br/>Karachi]
        REP --> R2[Replica 2<br/>Lahore]
        REP --> R3[Replica 3<br/>Islamabad]
    end
    
    style HF fill:#ffcdd2
    style REP fill:#c5cae9
```

---

## Query Processing Flow

```mermaid
sequenceDiagram
    participant User
    participant Router
    participant Node1
    participant Node2
    participant Node3
    
    User->>Router: Search "Database Systems" book
    Router->>Node1: Query Fragment 1
    Router->>Node2: Query Fragment 2
    Router->>Node3: Query Fragment 3
    Node1-->>Router: Results from Karachi
    Node2-->>Router: Results from Lahore
    Node3-->>Router: Results from Islamabad
    Router->>Router: Merge Results
    Router-->>User: Combined Results
```

---

## Distributed Transaction Flow (2-Phase Commit)

```mermaid
sequenceDiagram
    participant TM as Transaction Manager
    participant N1 as Node 1 (Karachi)
    participant N2 as Node 2 (Lahore)
    
    Note over TM,N2: Member from Karachi borrows book in Lahore
    
    TM->>N1: Phase 1: Prepare (Update member record)
    TM->>N2: Phase 1: Prepare (Update book availability)
    N1-->>TM: Ready to Commit
    N2-->>TM: Ready to Commit
    
    TM->>N1: Phase 2: Commit
    TM->>N2: Phase 2: Commit
    N1-->>TM: Committed
    N2-->>TM: Committed
    
    TM-->>TM: Transaction Complete
```

---

## Replication Strategy

### Synchronous Replication (Catalog & Branches)
```
Write Operation:
1. Update on primary node
2. Propagate to all replicas
3. Wait for acknowledgment from all
4. Confirm write success

Read Operation:
1. Read from local replica
2. No network overhead
3. Always consistent data
```

### Benefits:
- ✅ Strong consistency
- ✅ High availability for reads
- ✅ Fault tolerance

### Trade-offs:
- ⚠️ Slower writes (wait for all nodes)
- ⚠️ Network dependency

---

## Fault Tolerance Mechanism

```mermaid
graph TB
    subgraph "Normal Operation"
        N1[Node 1 ✓]
        N2[Node 2 ✓]
        N3[Node 3 ✓]
    end
    
    subgraph "Node 1 Failure"
        N1F[Node 1 ✗<br/>Failed]
        N2F[Node 2 ✓<br/>Continues]
        N3F[Node 3 ✓<br/>Continues]
    end
    
    subgraph "Recovery"
        N1R[Node 1 ✓<br/>Restored from Backup]
        N2R[Node 2 ✓<br/>Sync Data]
        N3R[Node 3 ✓<br/>Sync Data]
    end
    
    N1 --> N1F
    N2 --> N2F
    N3 --> N3F
    
    N1F --> N1R
    N2F --> N2R
    N3F --> N3R
```

---

## Concurrency Control

### Isolation Levels Used:
- **READ COMMITTED**: Default for most queries
- **SERIALIZABLE**: For critical distributed transactions
- **Locking**: Row-level locks for updates

### Example:
```sql
BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
-- Update book availability
-- Update member transaction history
COMMIT;
```

---

## How to Use These Diagrams

### For Report:
1. Go to https://mermaid.live/
2. Copy each Mermaid code block
3. Paste and render
4. Export as PNG/SVG
5. Insert into report with captions

### For Presentation:
- Use these diagrams on slides 4-7
- Explain each component
- Show data flow
- Demonstrate fault tolerance

### Alternative:
- Recreate in draw.io or Lucidchart
- Use PowerPoint SmartArt
- Hand-draw and scan (not recommended)
