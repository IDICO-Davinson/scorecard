SELECT
%%00009t.tranid AS "DOCUMENT NUMBER",
%%00009TO_CHAR(t.trandate, 'YYYY-MM-DD') AS "DATE",
%%00009TO_CHAR(t.duedate, 'YYYY-MM-DD') AS "DUE DATE",
%%00009BUILTIN.DF(t.entity) AS "Name",
%%00009e.firstname || ' ' || e.lastname AS "SALES REP",
%%00009ts.name AS "STATUS",
%%00009t.foreigntotal * t.exchangerate AS "AMOUNT",
%%00009BUILTIN.DF(t.terms) AS "TERMS"
FROM transaction t
INNER JOIN transactionStatus ts ON ts.id = t.status AND ts.trantype = 'CustInvc'
INNER JOIN employee e ON e.id = t.employee
WHERE t.type = 'CustInvc'
--AND t.tranid = 'FE2085';
