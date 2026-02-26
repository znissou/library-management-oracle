-- ============================================================
--  Library Management System -- Oracle PL/SQL
--  Part 2: Object-Relational Model -- Object Table Creation
--  Authors : Zouaghi Anis, Mansour Malik
--
--  Each table is an object table typed to its corresponding
--  object type. Run AFTER types.sql and type_bodies.sql.
-- ============================================================

-- ------------------------------------------------------------
--  bibliotheques (of t_bibliotheque)
-- ------------------------------------------------------------
CREATE TABLE bibliotheques OF t_bibliotheque (
    CONSTRAINT pk_bibliotheque PRIMARY KEY (id_bibliotheque)
);

-- ------------------------------------------------------------
--  documents (of t_document)
-- ------------------------------------------------------------
CREATE TABLE documents OF t_document (
    CONSTRAINT pk_document PRIMARY KEY (id_document)
);

-- ------------------------------------------------------------
--  journaux (of t_journal)
-- ------------------------------------------------------------
CREATE TABLE journaux OF t_journal (
    CONSTRAINT pk_journal PRIMARY KEY (id_journal)
);

-- ------------------------------------------------------------
--  volumes (of t_volume)
-- ------------------------------------------------------------
CREATE TABLE volumes OF t_volume (
    CONSTRAINT pk_volume PRIMARY KEY (id_volume)
);

-- ------------------------------------------------------------
--  dictionnaires (of t_dictionnaire)
-- ------------------------------------------------------------
CREATE TABLE dictionnaires OF t_dictionnaire (
    CONSTRAINT pk_dictionnaire PRIMARY KEY (id_dictionnaire)
);

-- ------------------------------------------------------------
--  bds (of t_bd)
-- ------------------------------------------------------------
CREATE TABLE bds OF t_bd (
    CONSTRAINT pk_bd PRIMARY KEY (id_bds)
);

-- ------------------------------------------------------------
--  livres (of t_livre)
--  - disponible defaults to 1 (available)
--  - CHECK constraint enforces boolean-like 0/1 values
-- ------------------------------------------------------------
CREATE TABLE livres OF t_livre (
    disponible DEFAULT 1,
    CONSTRAINT pk_livre         PRIMARY KEY (id_livre),
    CONSTRAINT ck_disponible    CHECK (disponible IN (0, 1))
);

-- ------------------------------------------------------------
--  adherents (of t_adherent)
--  - nested table 'empr' stored in a separate segment: empr_tab
-- ------------------------------------------------------------
CREATE TABLE adherents OF t_adherent (
    CONSTRAINT pk_adherent PRIMARY KEY (id_adherent)
) NESTED TABLE empr STORE AS empr_tab;
