-- ============================================================
--  Library Management System -- Oracle PL/SQL
--  Part 2: Object-Relational Model -- Object Type Declarations
--  Authors : Zouaghi Anis, Mansour Malik
--
--  Execution order is critical: types referencing other types
--  must be created AFTER their dependencies.
-- ============================================================

-- ------------------------------------------------------------
--  1. t_bibliotheque
--     Represents a library branch.
--     Provides methods to manage members and documents.
-- ------------------------------------------------------------
CREATE TYPE t_bibliotheque AS OBJECT (
    id_bibliotheque NUMBER,
    adresse         VARCHAR(30),
    MEMBER PROCEDURE ajouterAdherent(
        id     NUMBER,
        nm     VARCHAR,
        preno  VARCHAR,
        date_n DATE
    ),
    MEMBER PROCEDURE enleverAdherent(adherent_id NUMBER),
    MEMBER PROCEDURE ajouterDocument(title VARCHAR, id NUMBER),
    MEMBER PROCEDURE enleverDocument(id NUMBER)
);
/

-- ------------------------------------------------------------
--  2. t_document (NOT FINAL -- base type for inheritance)
--     Linked to a library branch via a REF pointer.
-- ------------------------------------------------------------
CREATE TYPE t_document AS OBJECT (
    id_document NUMBER,
    titre       VARCHAR(50),
    bibliotheque REF t_bibliotheque
) NOT FINAL;
/

-- ------------------------------------------------------------
--  3. t_journal UNDER t_document
--     Represents a periodical journal.
-- ------------------------------------------------------------
CREATE TYPE t_journal UNDER t_document (
    id_journal    NUMBER,
    date_parution DATE
);
/

-- ------------------------------------------------------------
--  4. t_volume UNDER t_document (NOT FINAL -- parent for subtypes)
--     Represents a physical volume.
-- ------------------------------------------------------------
CREATE TYPE t_volume UNDER t_document (
    id_volume NUMBER,
    auteur    VARCHAR(20)
) NOT FINAL;
/

-- ------------------------------------------------------------
--  5. t_dictionnaire UNDER t_volume
-- ------------------------------------------------------------
CREATE TYPE t_dictionnaire UNDER t_volume (
    id_dictionnaire NUMBER
);
/

-- ------------------------------------------------------------
--  6. t_bd UNDER t_volume
--     Represents a comic book (Bande Dessinee).
-- ------------------------------------------------------------
CREATE TYPE t_bd UNDER t_volume (
    id_bds          NUMBER,
    nom_dessinateur VARCHAR(20)
);
/

-- ------------------------------------------------------------
--  7. t_livre UNDER t_volume
--     Borrowable item. Includes empruntable() method.
--     disponible: 1 = available, 0 = borrowed
-- ------------------------------------------------------------
CREATE TYPE t_livre UNDER t_volume (
    id_livre   NUMBER,
    disponible NUMBER(1),
    MEMBER FUNCTION empruntable RETURN BOOLEAN
);
/

-- ------------------------------------------------------------
--  8. t_emprunte
--     Represents a single borrow transaction.
--     Uses a REF pointer to t_livre to navigate the book object.
-- ------------------------------------------------------------
CREATE TYPE t_emprunte AS OBJECT (
    livre         REF t_livre,
    date_emprunt  DATE,
    date_acquitte DATE
);
/

-- ------------------------------------------------------------
--  9. t_empruntes
--     A nested table type storing all borrow records for a member.
--     Used as an attribute within t_adherent.
-- ------------------------------------------------------------
CREATE TYPE t_empruntes AS TABLE OF t_emprunte;
/

-- ------------------------------------------------------------
--  10. t_adherent
--      Represents a library member.
--      Embeds borrow history via nested t_empruntes.
--      Provides emprunterLivre() and rendreLivre() methods.
-- ------------------------------------------------------------
CREATE TYPE t_adherent AS OBJECT (
    id_adherent  NUMBER,
    nom          VARCHAR(15),
    prenom       VARCHAR(15),
    date_naissance DATE,
    bibliotheque REF t_bibliotheque,
    empr         t_empruntes,
    MEMBER PROCEDURE emprunterLivre(livre_id IN NUMBER),
    MEMBER PROCEDURE rendreLivre(livre_id IN NUMBER)
);
/
