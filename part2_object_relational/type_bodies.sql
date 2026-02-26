-- ============================================================
--  Library Management System -- Oracle PL/SQL
--  Part 2: Object-Relational Model -- Type Body Implementations
--  Authors : Zouaghi Anis, Mansour Malik
-- ============================================================

-- ------------------------------------------------------------
--  t_livre body
--  empruntable: Returns TRUE if the book is available (disponible > 0)
-- ------------------------------------------------------------
CREATE TYPE BODY t_livre AS

    MEMBER FUNCTION empruntable RETURN BOOLEAN IS
    BEGIN
        RETURN CASE WHEN SELF.disponible > 0 THEN TRUE ELSE FALSE END;
    END empruntable;

END;
/

-- ------------------------------------------------------------
--  t_adherent body
--
--  emprunterLivre: Borrows a book if:
--    - The member does not already hold 3 books
--    - The target book is available (empruntable() = TRUE)
--  Sets disponible = 0 and records the borrow with a 15-day term.
--
--  rendreLivre: Returns a borrowed book.
--  Sets disponible = 1 and removes the borrow record.
-- ------------------------------------------------------------
CREATE TYPE BODY t_adherent AS

    MEMBER PROCEDURE emprunterLivre(livre_id IN NUMBER) IS
        v_count    NUMBER;
        v_emprunt  t_emprunte;
        v_livre    t_livre;
    BEGIN
        -- Retrieve the book object
        SELECT VALUE(l) INTO v_livre
        FROM   livres l
        WHERE  l.id_livre = livre_id;

        -- Count current active borrows for this member
        SELECT COUNT(*) INTO v_count FROM TABLE(SELF.empr);

        IF v_count >= 3 THEN
            DBMS_OUTPUT.PUT_LINE('[ERROR] Member already holds 3 books.');

        ELSIF NOT v_livre.empruntable() THEN
            DBMS_OUTPUT.PUT_LINE('[ERROR] This book is not available for borrowing.');

        ELSE
            -- Build the borrow record
            v_emprunt := t_emprunte(NULL, TRUNC(SYSDATE), TRUNC(SYSDATE) + 15);
            SELECT REF(l) INTO v_emprunt.livre
            FROM   livres l
            WHERE  l.id_livre = livre_id;

            -- Add to member's nested borrow table
            INSERT INTO TABLE(SELF.empr) VALUES (v_emprunt);

            -- Mark book as borrowed
            v_livre.disponible := 0;
            DELETE FROM livres WHERE id_livre = livre_id;
            INSERT INTO livres VALUES (v_livre);

            DBMS_OUTPUT.PUT_LINE('[SUCCESS] Book borrowed. Due: ' || TO_CHAR(TRUNC(SYSDATE) + 15, 'DD-MM-YYYY'));
        END IF;
    END emprunterLivre;

    MEMBER PROCEDURE rendreLivre(livre_id IN NUMBER) IS
        v_count NUMBER;
        v_livre t_livre;
    BEGIN
        -- Retrieve the book object
        SELECT VALUE(l) INTO v_livre
        FROM   livres l
        WHERE  l.id_livre = livre_id;

        -- Count borrow records for this member
        SELECT COUNT(*) INTO v_count FROM TABLE(SELF.empr);

        IF v_count = 0 THEN
            DBMS_OUTPUT.PUT_LINE('[ERROR] This member has no borrowed books.');
        ELSE
            -- Remove the borrow record for this specific book
            DELETE FROM TABLE(SELF.empr) e
            WHERE  e.livre = (SELECT REF(l) FROM livres l WHERE l.id_livre = livre_id);

            -- Mark book as available again
            v_livre.disponible := 1;
            DELETE FROM livres WHERE id_livre = livre_id;
            INSERT INTO livres VALUES (v_livre);

            DBMS_OUTPUT.PUT_LINE('[SUCCESS] Book returned successfully.');
        END IF;
    END rendreLivre;

END;
/

-- ------------------------------------------------------------
--  t_bibliotheque body
--
--  ajouterAdherent : Inserts a new member linked to this library.
--  enleverAdherent : Removes a member by ID.
--  ajouterDocument : Inserts a document if it does not already exist.
--  enleverDocument : Deletes a document if it exists.
-- ------------------------------------------------------------
CREATE TYPE BODY t_bibliotheque AS

    MEMBER PROCEDURE ajouterAdherent(
        id     NUMBER,
        nm     VARCHAR,
        preno  VARCHAR,
        date_n DATE
    ) IS
        v_adherent t_adherent;
    BEGIN
        v_adherent := t_adherent(
            id, nm, preno, date_n,
            (SELECT REF(b) FROM bibliotheques b WHERE b.id_bibliotheque = SELF.id_bibliotheque),
            t_empruntes()
        );
        INSERT INTO adherents VALUES (v_adherent);
        DBMS_OUTPUT.PUT_LINE('[SUCCESS] Member added: ' || nm || ' ' || preno);
    END ajouterAdherent;

    MEMBER PROCEDURE enleverAdherent(adherent_id NUMBER) IS
    BEGIN
        DELETE FROM adherents a WHERE a.id_adherent = adherent_id;
        DBMS_OUTPUT.PUT_LINE('[SUCCESS] Member ' || adherent_id || ' removed.');
    END enleverAdherent;

    MEMBER PROCEDURE ajouterDocument(title VARCHAR, id NUMBER) IS
        v_count    NUMBER;
        v_document t_document;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM documents WHERE id_document = id;

        IF v_count >= 1 THEN
            DBMS_OUTPUT.PUT_LINE('[WARNING] Document ID ' || id || ' already exists.');
        ELSE
            v_document := t_document(
                id, title,
                (SELECT REF(b) FROM bibliotheques b WHERE b.id_bibliotheque = SELF.id_bibliotheque)
            );
            INSERT INTO documents VALUES (v_document);
            DBMS_OUTPUT.PUT_LINE('[SUCCESS] Document added: ' || title);
        END IF;
    END ajouterDocument;

    MEMBER PROCEDURE enleverDocument(id NUMBER) IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM documents WHERE id_document = id;

        IF v_count < 1 THEN
            DBMS_OUTPUT.PUT_LINE('[WARNING] Document ID ' || id || ' not found.');
        ELSE
            DELETE FROM documents WHERE id_document = id;
            DBMS_OUTPUT.PUT_LINE('[SUCCESS] Document ' || id || ' removed.');
        END IF;
    END enleverDocument;

END;
/
