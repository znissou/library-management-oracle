-- ============================================================
--  Library Management System -- Oracle PL/SQL
--  Part 1: Relational Model -- Stored Procedures
--  Authors : Zouaghi Anis, Mansour Malik
-- ============================================================

-- ------------------------------------------------------------
--  BIBLIOTHEQUE Procedures
-- ------------------------------------------------------------

CREATE OR REPLACE PROCEDURE INSERTbib (
    p_id_bib  IN BIB.ID_BIB%TYPE
) IS
BEGIN
    INSERT INTO BIB (ID_BIB)
    VALUES (p_id_bib);
    COMMIT;
END INSERTbib;
/

-- ------------------------------------------------------------
--  ADHERENT Procedures
-- ------------------------------------------------------------

CREATE OR REPLACE PROCEDURE INSERTadh (
    p_id_adh  IN ADH.ID_ADH%TYPE,
    p_id_bib  IN ADH.ID_BIB%TYPE,
    p_nom     IN ADH.NOM%TYPE,
    p_prenom  IN ADH.PRENOM%TYPE
) IS
BEGIN
    INSERT INTO ADH (ID_ADH, ID_BIB, NOM, PRENOM)
    VALUES (p_id_adh, p_id_bib, p_nom, p_prenom);
    COMMIT;
END INSERTadh;
/

CREATE OR REPLACE PROCEDURE DELETEadh (
    p_id_adh  IN ADH.ID_ADH%TYPE
) IS
BEGIN
    DELETE FROM ADH WHERE ID_ADH = p_id_adh;
    COMMIT;
END DELETEadh;
/

-- ------------------------------------------------------------
--  DOCUMENT Procedures
-- ------------------------------------------------------------

CREATE OR REPLACE PROCEDURE INSERTdoc (
    p_id_doc  IN DOCUMENT.ID_DOC%TYPE,
    p_id_bib  IN DOCUMENT.ID_BIB%TYPE,
    p_titre   IN DOCUMENT.DTITRE%TYPE
) IS
BEGIN
    INSERT INTO DOCUMENT (ID_DOC, ID_BIB, DTITRE)
    VALUES (p_id_doc, p_id_bib, p_titre);
    COMMIT;
END INSERTdoc;
/

CREATE OR REPLACE PROCEDURE DELETEdoc (
    p_id_doc  IN DOCUMENT.ID_DOC%TYPE
) IS
BEGIN
    DELETE FROM DOCUMENT WHERE ID_DOC = p_id_doc;
    COMMIT;
END DELETEdoc;
/

-- ------------------------------------------------------------
--  VOLUME Procedures
-- ------------------------------------------------------------

CREATE OR REPLACE PROCEDURE INSERTvolume (
    p_id_vol  IN VOLUME.ID_VOL%TYPE,
    p_id_doc  IN VOLUME.ID_DOC%TYPE,
    p_auteur  IN VOLUME.VAUTEUR%TYPE,
    p_titre   IN VOLUME.VTITRE%TYPE
) IS
BEGIN
    INSERT INTO VOLUME (ID_VOL, ID_DOC, VAUTEUR, VTITRE)
    VALUES (p_id_vol, p_id_doc, p_auteur, p_titre);
    COMMIT;
END INSERTvolume;
/

CREATE OR REPLACE PROCEDURE DELETEvolume (
    p_id_vol  IN VOLUME.ID_VOL%TYPE
) IS
BEGIN
    DELETE FROM VOLUME WHERE ID_VOL = p_id_vol;
    COMMIT;
END DELETEvolume;
/

-- ------------------------------------------------------------
--  DICTIONNAIRE Procedures
-- ------------------------------------------------------------

CREATE OR REPLACE PROCEDURE INSERTdict (
    p_id_dict IN DICTIONNAIRE.ID_DICT%TYPE,
    p_id_vol  IN DICTIONNAIRE.ID_VOL%TYPE
) IS
BEGIN
    INSERT INTO DICTIONNAIRE (ID_DICT, ID_VOL)
    VALUES (p_id_dict, p_id_vol);
    COMMIT;
END INSERTdict;
/

CREATE OR REPLACE PROCEDURE DELETEdict (
    p_id_dict IN DICTIONNAIRE.ID_DICT%TYPE
) IS
BEGIN
    DELETE FROM DICTIONNAIRE WHERE ID_DICT = p_id_dict;
    COMMIT;
END DELETEdict;
/

-- ------------------------------------------------------------
--  BD (Bande Dessinee) Procedures
-- ------------------------------------------------------------

CREATE OR REPLACE PROCEDURE INSERTbd (
    p_id_bd  IN BD.ID_BD%TYPE,
    p_id_vol IN BD.ID_VOL%TYPE
) IS
BEGIN
    INSERT INTO BD (ID_BD, ID_VOL)
    VALUES (p_id_bd, p_id_vol);
    COMMIT;
END INSERTbd;
/

CREATE OR REPLACE PROCEDURE DELETEbd (
    p_id_bd  IN BD.ID_BD%TYPE
) IS
BEGIN
    DELETE FROM BD WHERE ID_BD = p_id_bd;
    COMMIT;
END DELETEbd;
/

-- ------------------------------------------------------------
--  LIVRE (Book) Procedures
-- ------------------------------------------------------------

CREATE OR REPLACE PROCEDURE INSERTlivre (
    p_id_liv     IN LIVRE.ID_LIV%TYPE,
    p_id_vol     IN LIVRE.ID_VOL%TYPE,
    p_ltitre     IN LIVRE.LTITRE%TYPE,
    p_lauteur    IN LIVRE.LAUTEUR%TYPE,
    p_disponible IN LIVRE.DISPONIBLE%TYPE
) IS
BEGIN
    INSERT INTO LIVRE (ID_LIV, ID_VOL, DISPONIBLE, LTITRE, LAUTEUR)
    VALUES (p_id_liv, p_id_vol, p_disponible, p_ltitre, p_lauteur);
    COMMIT;
END INSERTlivre;
/

CREATE OR REPLACE PROCEDURE DELETElivre (
    p_id_liv IN LIVRE.ID_LIV%TYPE
) IS
BEGIN
    DELETE FROM LIVRE WHERE ID_LIV = p_id_liv;
    COMMIT;
END DELETElivre;
/

-- ------------------------------------------------------------
--  BORROW / RETURN Procedures
--
--  borrowbook: Enforces all business rules:
--    1. The specific copy (ID_LIV) must not already be borrowed
--    2. The member must not already hold 3 or more books
--    3. An available copy of the requested title/author must exist
--    4. Loan duration is set to 15 days automatically
-- ------------------------------------------------------------

CREATE OR REPLACE PROCEDURE borrowbook (
    p_id_adh   IN ADH.ID_ADH%TYPE,
    p_lauteur  IN LIVRE.LAUTEUR%TYPE,
    p_ltitre   IN LIVRE.LTITRE%TYPE,
    p_id_liv   IN LIVRE.ID_LIV%TYPE,
    p_date_emprunt IN DATE
) IS
    v_disponible LIVRE.DISPONIBLE%TYPE;
BEGIN
    -- Check if this specific copy is available
    SELECT DISPONIBLE INTO v_disponible
    FROM LIVRE
    WHERE ID_LIV = p_id_liv;

    IF v_disponible < 1 THEN
        DBMS_OUTPUT.PUT_LINE('[ERROR] This copy is already borrowed.');

    -- Check if member has reached the borrow limit (3 books)
    ELSIF maxB(p_id_adh) >= 3 THEN
        DBMS_OUTPUT.PUT_LINE('[ERROR] Member has reached the maximum borrow limit (3 books).');

    -- Check if any available copy of this title/author exists
    ELSIF EMPRUNTABLEE(p_ltitre, p_lauteur) < 1 THEN
        DBMS_OUTPUT.PUT_LINE('[ERROR] No available copy found for this title and author.');

    ELSE
        -- Mark the book as borrowed
        UPDATE LIVRE SET DISPONIBLE = 0 WHERE ID_LIV = p_id_liv;

        -- Record the borrow transaction (15-day loan period)
        INSERT INTO EMPRUNTE (ID_ADH, ID_LIV, DATE_EMPRUNT, DATE_RETOUR)
        VALUES (p_id_adh, p_id_liv, p_date_emprunt, p_date_emprunt + 15);

        DBMS_OUTPUT.PUT_LINE('[SUCCESS] Book borrowed successfully. Due date: ' || TO_CHAR(p_date_emprunt + 15, 'DD-MM-YYYY'));
    END IF;
END borrowbook;
/

CREATE OR REPLACE PROCEDURE returnbook (
    p_id_liv IN LIVRE.ID_LIV%TYPE
) IS
BEGIN
    -- Removing the borrow record triggers updateafterdel
    -- which automatically sets DISPONIBLE = 1 on the book
    DELETE FROM EMPRUNTE WHERE ID_LIV = p_id_liv;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('[SUCCESS] Book returned successfully.');
END returnbook;
/
