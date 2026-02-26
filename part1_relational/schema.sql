-- ============================================================
--  Library Management System -- Oracle PL/SQL
--  Part 1: Relational Model -- Schema (DDL)
--  Authors : Zouaghi Anis, Mansour Malik
--  Module  : Advanced Databases, Master 1 RSD
--  University: Abdelhamid Mehri Constantine 2
-- ============================================================

-- ------------------------------------------------------------
--  1. BIBLIOTHEQUE (Library Branch)
-- ------------------------------------------------------------
CREATE TABLE BIB (
    ID_BIB  CHAR(4)  NOT NULL,
    CONSTRAINT pk_bib PRIMARY KEY (ID_BIB)
);

-- ------------------------------------------------------------
--  2. ADHERENT (Library Member)
-- ------------------------------------------------------------
CREATE TABLE ADH (
    ID_ADH  CHAR(4)   NOT NULL,
    ID_BIB  CHAR(4)   NOT NULL,
    NOM     CHAR(30),
    PRENOM  CHAR(30),
    CONSTRAINT pk_adh       PRIMARY KEY (ID_ADH),
    CONSTRAINT fk_adh_bib   FOREIGN KEY (ID_BIB) REFERENCES BIB(ID_BIB)
);

-- ------------------------------------------------------------
--  3. DOCUMENT (Base entity for all library documents)
-- ------------------------------------------------------------
CREATE TABLE DOCUMENT (
    ID_DOC  CHAR(4)   NOT NULL,
    ID_BIB  CHAR(4)   NOT NULL,
    DTITRE  CHAR(50),
    CONSTRAINT pk_document      PRIMARY KEY (ID_DOC),
    CONSTRAINT fk_document_bib  FOREIGN KEY (ID_BIB) REFERENCES BIB(ID_BIB)
);

-- ------------------------------------------------------------
--  4. JOURNAL (Periodical -- sub-type of DOCUMENT)
-- ------------------------------------------------------------
CREATE TABLE JOURNAL (
    ID_JOUR       CHAR(4)   NOT NULL,
    ID_DOC        CHAR(4)   NOT NULL,
    DATE_PARUTION DATE,
    JTITRE        CHAR(50),
    CONSTRAINT pk_journal      PRIMARY KEY (ID_JOUR),
    CONSTRAINT fk_journal_doc  FOREIGN KEY (ID_DOC) REFERENCES DOCUMENT(ID_DOC)
);

-- ------------------------------------------------------------
--  5. VOLUME (Physical volume -- sub-type of DOCUMENT)
-- ------------------------------------------------------------
CREATE TABLE VOLUME (
    ID_VOL  CHAR(4)   NOT NULL,
    ID_DOC  CHAR(4)   NOT NULL,
    VAUTEUR CHAR(30),
    VTITRE  CHAR(30),
    CONSTRAINT pk_volume      PRIMARY KEY (ID_VOL),
    CONSTRAINT fk_volume_doc  FOREIGN KEY (ID_DOC) REFERENCES DOCUMENT(ID_DOC)
);

-- ------------------------------------------------------------
--  6. DICTIONNAIRE (Dictionary -- sub-type of VOLUME)
-- ------------------------------------------------------------
CREATE TABLE DICTIONNAIRE (
    ID_DICT CHAR(4)  NOT NULL,
    ID_VOL  CHAR(4)  NOT NULL,
    CONSTRAINT pk_dictionnaire      PRIMARY KEY (ID_DICT),
    CONSTRAINT fk_dictionnaire_vol  FOREIGN KEY (ID_VOL) REFERENCES VOLUME(ID_VOL)
);

-- ------------------------------------------------------------
--  7. BD (Bande Dessinee / Comic Book -- sub-type of VOLUME)
-- ------------------------------------------------------------
CREATE TABLE BD (
    ID_BD       CHAR(4)   NOT NULL,
    ID_VOL      CHAR(4)   NOT NULL,
    DESTINATEUR CHAR(40),
    CONSTRAINT pk_bd      PRIMARY KEY (ID_BD),
    CONSTRAINT fk_bd_vol  FOREIGN KEY (ID_VOL) REFERENCES VOLUME(ID_VOL)
);

-- ------------------------------------------------------------
--  8. LIVRE (Book -- sub-type of VOLUME, the borrowable item)
--     DISPONIBLE: '1' = available, '0' = currently borrowed
-- ------------------------------------------------------------
CREATE TABLE LIVRE (
    ID_LIV      CHAR(4)   NOT NULL,
    ID_VOL      CHAR(4)   NOT NULL,
    DISPONIBLE  CHAR(1),
    LAUTEUR     CHAR(30),
    LTITRE      CHAR(50),
    CONSTRAINT pk_livre      PRIMARY KEY (ID_LIV),
    CONSTRAINT fk_livre_vol  FOREIGN KEY (ID_VOL) REFERENCES VOLUME(ID_VOL)
);

-- ------------------------------------------------------------
--  9. EMPRUNTE (Borrow Transaction)
--     Business rule: loan period = 15 days (enforced in borrowbook)
--     Business rule: a member cannot hold more than 3 books at once
-- ------------------------------------------------------------
CREATE TABLE EMPRUNTE (
    ID_ADH       CHAR(4)  NOT NULL,
    ID_LIV       CHAR(4)  NOT NULL,
    DATE_EMPRUNT DATE,
    DATE_RETOUR  DATE,
    CONSTRAINT fk_emprunte_adh FOREIGN KEY (ID_ADH) REFERENCES ADH(ID_ADH),
    CONSTRAINT fk_emprunte_liv FOREIGN KEY (ID_LIV) REFERENCES LIVRE(ID_LIV)
);
