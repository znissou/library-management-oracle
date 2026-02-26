-- ============================================================
--  Library Management System -- Oracle PL/SQL
--  Part 1: Relational Model -- Triggers
--  Authors : Zouaghi Anis, Mansour Malik
-- ============================================================

-- ------------------------------------------------------------
--  updateafterdel
--
--  Fires AFTER DELETE on EMPRUNTE (i.e., after a book is returned).
--  Automatically sets the returned book's DISPONIBLE flag back to '1'.
--
--  This ensures availability is always in sync with borrow records,
--  without requiring manual updates in the application layer.
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER updateafterdel
    AFTER DELETE ON EMPRUNTE
    FOR EACH ROW
BEGIN
    UPDATE LIVRE
    SET    DISPONIBLE = '1'
    WHERE  ID_LIV = :OLD.ID_LIV;
END;
/

-- ------------------------------------------------------------
--  updateafterins
--
--  Fires AFTER INSERT on EMPRUNTE (i.e., after a new borrow record).
--  Sets the borrowed book's DISPONIBLE flag to '0'.
--
--  Note: borrowbook already sets DISPONIBLE = 0 before inserting,
--  but this trigger acts as a safety net to maintain consistency
--  even if records are inserted directly into EMPRUNTE.
-- ------------------------------------------------------------
CREATE OR REPLACE TRIGGER updateafterins
    AFTER INSERT ON EMPRUNTE
    FOR EACH ROW
BEGIN
    UPDATE LIVRE
    SET    DISPONIBLE = '0'
    WHERE  ID_LIV = :NEW.ID_LIV;
END;
/
