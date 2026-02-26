-- ============================================================
--  Library Management System -- Oracle PL/SQL
--  Part 1: Relational Model -- Demo / Sample Usage
--  Run this AFTER schema.sql, procedures.sql, functions.sql,
--  and triggers.sql have been executed successfully.
-- ============================================================

SET SERVEROUTPUT ON;

-- 1. Create a library branch
CALL INSERTbib(1);

-- 2. Add members to the library
CALL INSERTadh(1, 1, 'Zouaghi', 'Anis');
CALL INSERTadh(2, 1, 'Mansour', 'Malik');
CALL INSERTadh(3, 1, 'Saidouni', 'Imed');

-- 3. Add a document, then a volume linked to that document
CALL INSERTdoc(1, 1, 'Oracle PL/SQL Programming');
CALL INSERTvolume(1, 1, 'Steven Feuerstein', 'Oracle Advanced');

-- 4. Add a book (borrowable item) linked to the volume
CALL INSERTlivre(1, 1, 'Oracle Advanced', 'Steven Feuerstein', '1');

-- 5. Check if the book is available (expects: 1)
SELECT EMPRUNTABLEE('Oracle Advanced', 'Steven Feuerstein') AS IS_AVAILABLE FROM DUAL;

-- 6. Member 1 borrows the book
CALL borrowbook(1, 'Steven Feuerstein', 'Oracle Advanced', 1, TO_DATE('05-02-2024','DD-MM-YYYY'));

-- 7. Check borrow count for member 1 (expects: 1)
CALL printBorrowCount(1);

-- 8. Check availability again (expects: 0 -- book is now borrowed)
SELECT EMPRUNTABLEE('Oracle Advanced', 'Steven Feuerstein') AS IS_AVAILABLE FROM DUAL;

-- 9. Return the book
CALL returnbook(1);

-- 10. Confirm availability is restored (expects: 1)
SELECT EMPRUNTABLEE('Oracle Advanced', 'Steven Feuerstein') AS IS_AVAILABLE FROM DUAL;

-- 11. Cleanup demo data
CALL DELETElivre(1);
CALL DELETEvolume(1);
CALL DELETEdoc(1);
CALL DELETEadh(1);
CALL DELETEadh(2);
CALL DELETEadh(3);
