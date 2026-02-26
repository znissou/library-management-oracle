-- ============================================================
--  Library Management System -- Oracle PL/SQL
--  Part 1: Relational Model -- Functions
--  Authors : Zouaghi Anis, Mansour Malik
-- ============================================================

-- ------------------------------------------------------------
--  EMPRUNTABLEE
--  Checks whether an available copy of a given book exists.
--
--  Parameters:
--    p_ltitre  : Book title to search for
--    p_lauteur : Book author to search for
--
--  Returns:
--    1  if at least one available copy exists (DISPONIBLE = 1)
--    0  if no available copy exists
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION EMPRUNTABLEE (
    p_ltitre  IN LIVRE.LTITRE%TYPE,
    p_lauteur IN LIVRE.LAUTEUR%TYPE
) RETURN NUMBER IS

    CURSOR c_books (
        c_ltitre  LIVRE.LTITRE%TYPE,
        c_lauteur LIVRE.LAUTEUR%TYPE
    ) IS
        SELECT *
        FROM   LIVRE
        WHERE  DISPONIBLE = '1'
          AND  LTITRE     = c_ltitre
          AND  LAUTEUR    = c_lauteur;

    v_row   c_books%ROWTYPE;
    v_count NUMBER := 0;

BEGIN
    FOR v_row IN c_books(p_ltitre, p_lauteur) LOOP
        v_count := v_count + 1;
    END LOOP;

    RETURN CASE WHEN v_count > 0 THEN 1 ELSE 0 END;
END EMPRUNTABLEE;
/

-- ------------------------------------------------------------
--  maxB
--  Counts the number of books currently borrowed by a member.
--
--  Parameters:
--    p_id_adh : The member ID to check
--
--  Returns:
--    NUMBER -- count of active borrow records for this member
-- ------------------------------------------------------------
CREATE OR REPLACE FUNCTION maxB (
    p_id_adh IN ADH.ID_ADH%TYPE
) RETURN NUMBER IS

    CURSOR c_borrows (c_id_adh ADH.ID_ADH%TYPE) IS
        SELECT *
        FROM   EMPRUNTE
        WHERE  ID_ADH = c_id_adh;

    v_row   c_borrows%ROWTYPE;
    v_count NUMBER := 0;

BEGIN
    FOR v_row IN c_borrows(p_id_adh) LOOP
        v_count := v_count + 1;
    END LOOP;

    RETURN v_count;
END maxB;
/

-- ------------------------------------------------------------
--  Utility wrapper procedures for DBMS_OUTPUT testing
-- ------------------------------------------------------------

CREATE OR REPLACE PROCEDURE printEmpruntable (
    p_ltitre  IN LIVRE.LTITRE%TYPE,
    p_lauteur IN LIVRE.LAUTEUR%TYPE
) IS
BEGIN
    DBMS_OUTPUT.PUT_LINE(
        'Available [' || p_ltitre || ' by ' || p_lauteur || ']: '
        || EMPRUNTABLEE(p_ltitre, p_lauteur)
    );
END printEmpruntable;
/

CREATE OR REPLACE PROCEDURE printBorrowCount (
    p_id_adh IN ADH.ID_ADH%TYPE
) IS
BEGIN
    DBMS_OUTPUT.PUT_LINE(
        'Active borrows for member ' || p_id_adh || ': ' || maxB(p_id_adh)
    );
END printBorrowCount;
/
