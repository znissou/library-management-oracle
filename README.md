# 📚 Library Management System — Oracle SQL (Relational & Object-Relational)

> **University Project** · Advanced Databases Module · Master 1 — Distributed Systems & Networks  
> **Institution:** Université Abdelhamid Mehri Constantine 2, Faculty of NTIC  
> **Author:** Zouaghi Anis

---

## 📖 Overview

This project implements a **Library Management System** (Système de Gestion de Bibliothèque) using **Oracle PL/SQL**, showcasing two distinct database paradigms side by side:

1. **Part 1 — Relational Model:** Classic normalized relational schema with stored procedures, functions, and triggers.
2. **Part 2 — Object-Relational Model:** Advanced Oracle object types with inheritance hierarchies, nested tables, object methods (REF, UNDER, type bodies), and object tables.

The system models a library where **members (Adhérents)** can **borrow (Emprunter)** and **return (Rendre)** books, with business rules enforced at the database level.

---

## 🗂️ Repository Structure

```
library-management-oracle/
├── part1_relational/
│   ├── schema.sql          # Table definitions (DDL)
│   ├── procedures.sql      # Stored procedures (INSERT / DELETE)
│   ├── functions.sql       # Business logic functions
│   ├── triggers.sql        # Automation triggers
│   └── demo.sql            # Sample usage / test calls
├── part2_object_relational/
│   ├── types.sql           # Object type declarations
│   ├── type_bodies.sql     # Method implementations (type bodies)
│   └── tables.sql          # Object table creation
├── model-objet-relationnel.txt   # Object-relational model specification
└── README.md
```

---

## 🏗️ Part 1 — Relational Model

### Schema Diagram

```
BIBLIOTHEQUE (BIB)
    │
    ├── ADHERENT (ADH)          — FK → BIB
    │
    └── DOCUMENT                — FK → BIB
            │
            ├── JOURNAL         — FK → DOCUMENT
            │
            └── VOLUME          — FK → DOCUMENT
                    │
                    ├── DICTIONNAIRE   — FK → VOLUME
                    ├── BD             — FK → VOLUME
                    └── LIVRE          — FK → VOLUME
                            │
                            └── EMPRUNTE  — FK → ADH, LIVRE
```

### Tables

| Table         | Key Columns                                            | Description                          |
|---------------|--------------------------------------------------------|--------------------------------------|
| `BIB`         | `ID_BIB` (PK)                                          | Library branches                     |
| `ADH`         | `ID_ADH` (PK), `ID_BIB` (FK)                          | Library members                      |
| `DOCUMENT`    | `ID_DOC` (PK), `ID_BIB` (FK), `DTITRE`                | Generic document entity              |
| `JOURNAL`     | `ID_JOUR` (PK), `ID_DOC` (FK), `DATE_PARUTION`        | Periodical journals                  |
| `VOLUME`      | `ID_VOL` (PK), `ID_DOC` (FK), `VAUTEUR`, `VTITRE`     | Physical volumes                     |
| `DICTIONNAIRE`| `ID_DICT` (PK), `ID_VOL` (FK)                         | Dictionary subtype of Volume         |
| `BD`          | `ID_BD` (PK), `ID_VOL` (FK), `DESTINATEUR`            | Comic book subtype of Volume         |
| `LIVRE`       | `ID_LIV` (PK), `ID_VOL` (FK), `DISPONIBLE`, `LAUTEUR` | Book (borrowable item)               |
| `EMPRUNTE`    | `ID_ADH` (FK), `ID_LIV` (FK), `DATE_EMPRUNT`          | Borrow transaction records           |

### Stored Procedures

| Procedure          | Purpose                                                  |
|--------------------|----------------------------------------------------------|
| `INSERTbib`        | Add a new library branch                                 |
| `INSERTadh`        | Register a new member                                    |
| `DELETEadh`        | Remove a member by ID                                    |
| `INSERTdoc`        | Add a document entry                                     |
| `DELETEdoc`        | Remove a document                                        |
| `INSERTvolume`     | Add a volume linked to a document                        |
| `DELETEvolume`     | Remove a volume                                          |
| `INSERTdict`       | Add a dictionary entry                                   |
| `INSERTbd`         | Add a comic book entry                                   |
| `INSERTlivre`      | Add a book with availability flag                        |
| `DELETElivre`      | Remove a book                                            |
| `borrowbook`       | Full borrow workflow with all business rule checks       |
| `returnbook`       | Return a borrowed book (triggers automatic availability) |

### Functions

| Function      | Returns  | Purpose                                                        |
|---------------|----------|----------------------------------------------------------------|
| `EMPRUNTABLEE`| `NUMBER` | Returns `1` if a book (by title + author) is available, else `0` |
| `maxB`        | `NUMBER` | Counts active loans for a given member                         |

### Business Rules Enforced

- A member **cannot borrow more than 3 books** simultaneously.
- A book **cannot be borrowed** if its `DISPONIBLE` flag is `0`.
- **Loan duration is 15 days** — `DATE_RETOUR` is automatically set to `DATE_EMPRUNT + 15`.

### Triggers

| Trigger           | Event               | Action                                         |
|-------------------|---------------------|------------------------------------------------|
| `updateafterdel`  | `AFTER DELETE` on `EMPRUNTE` | Sets `DISPONIBLE = 1` on the returned book |
| `updateafterins`  | `AFTER INSERT` on `EMPRUNTE` | Manages book availability on new loans     |

---

## 🧬 Part 2 — Object-Relational Model

This part reimplements the system using Oracle's **object-relational extensions**, introducing type inheritance, REF pointers, nested tables, and member methods.

### Type Hierarchy

```
t_document  (NOT FINAL)
    ├── t_journal
    └── t_volume  (NOT FINAL)
            ├── t_dictionnaire
            ├── t_bd
            └── t_livre          ← has member function empruntable()

t_bibliotheque                   ← standalone object type
t_emprunte                       ← object type (REF to t_livre)
t_empruntes                      ← TABLE OF t_emprunte  (nested table)
t_adherent                       ← has nested t_empruntes + methods
```

### Object Types

| Type              | Inherits From  | Notable Attributes / Methods                               |
|-------------------|----------------|------------------------------------------------------------|
| `t_bibliotheque`  | —              | `ajouterAdherent()`, `enleverAdherent()`, `ajouterDocument()`, `enleverDocument()` |
| `t_document`      | —              | `id_document`, `titre`, `bibliotheque REF t_bibliotheque` |
| `t_journal`       | `t_document`   | `id_journal`, `date_parution`                              |
| `t_volume`        | `t_document`   | `id_volume`, `auteur`                                      |
| `t_dictionnaire`  | `t_volume`     | `id_dictionnaire`                                          |
| `t_bd`            | `t_volume`     | `id_bds`, `nom_dessinateur`                                |
| `t_livre`         | `t_volume`     | `id_livre`, `disponible`, `empruntable() RETURN BOOLEAN`   |
| `t_emprunte`      | —              | `livre REF t_livre`, `date_emprunt`, `date_acquitte`       |
| `t_empruntes`     | —              | `TABLE OF t_emprunte` (nested table type)                  |
| `t_adherent`      | —              | `empr t_empruntes`, `emprunterLivre()`, `rendreLivre()`    |

### Object Tables

| Table           | Based On Type   |
|-----------------|-----------------|
| `bibliotheques` | `t_bibliotheque`|
| `documents`     | `t_document`    |
| `journaux`      | `t_journal`     |
| `volumes`       | `t_volume`      |
| `dictionnaires` | `t_dictionnaire`|
| `bds`           | `t_bd`          |
| `livres`        | `t_livre`       |
| `adherents`     | `t_adherent`    |

> The `adherents` table uses a **nested table** (`empr_tab`) to store each member's borrow history inline, demonstrating Oracle's advanced nested table storage clause.

---

## ⚙️ How to Run

### Prerequisites

- Oracle Database (11g or later) with PL/SQL support
- SQL*Plus, SQL Developer, or any Oracle-compatible client

### Execution Order — Part 1

```sql
-- 1. Create tables
@part1_relational/schema.sql

-- 2. Create procedures and functions
@part1_relational/procedures.sql
@part1_relational/functions.sql

-- 3. Create triggers
@part1_relational/triggers.sql

-- 4. Run demo
@part1_relational/demo.sql
```

### Execution Order — Part 2

```sql
-- 1. Declare object types (order matters due to dependencies)
@part2_object_relational/types.sql

-- 2. Implement type bodies
@part2_object_relational/type_bodies.sql

-- 3. Create object tables
@part2_object_relational/tables.sql
```

---

## 💡 Key Concepts Demonstrated

- ✅ **Relational schema design** with normalization and referential integrity
- ✅ **PL/SQL stored procedures** with `%TYPE` anchoring for maintainability
- ✅ **Cursor-based logic** for iterative data processing
- ✅ **DML triggers** for automated state management
- ✅ **Oracle Object Types** with `NOT FINAL`, `UNDER` inheritance
- ✅ **REF pointers** between object types (object graph navigation)
- ✅ **Nested tables** (`TABLE OF`) for one-to-many within a single row
- ✅ **Type bodies** implementing member procedures and functions
- ✅ **Business rule enforcement** at the database layer (no application dependency)

---

## 📄 License

This project is submitted as academic coursework at Université Constantine 2.  
Feel free to use it as a learning reference for Oracle PL/SQL and object-relational database design.
