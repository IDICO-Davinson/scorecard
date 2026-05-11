-- Query: Quotes Legacy con Opportunity origen
SELECT
    q.tranid AS "Quote Number",
    q.trandate AS "Quote Date",
    (q.foreigntotal - NVL(q.taxtotal, 0)) * q.exchangerate AS "Q Amount",
    BUILTIN.DF(q.employee) AS "Quote Sales Rep",
    BUILTIN.DF(q.entity) AS Customer,
    BUILTIN.DF(q.status) AS "Quote Status",

    opp.tranid AS "Opportunity Number",
    opp.trandate AS "Opportunity Date",
    BUILTIN.DF(opp.status) AS "Opportunity Status",

    so.tranid AS "SO Number",
    so.trandate AS "SO Date",
    (so.foreigntotal - NVL(so.taxtotal, 0)) * so.exchangerate AS "SO Amount"

FROM transaction q

INNER JOIN transactionLine ql
    ON ql.transaction = q.id
    AND ql.itemtype IN ('InvtPart', 'Service')

INNER JOIN CustomerSubsidiaryRelationship csr
    ON csr.entity = q.entity
    AND csr.isprimarysub  = 'T'

-- Oportunidad hacia atrás (Quote ← OppEst)
LEFT JOIN PreviousTransactionLink ptl
    ON ptl.nextdoc = q.id
    AND ptl.linktype = 'OppEst'

LEFT JOIN transaction opp
    ON opp.id = ptl.previousdoc
    AND opp.type = 'Opprtnty'

-- Sales Order hacia adelante (Quote → SO)
LEFT JOIN NextTransactionLink q_to_so
    ON q_to_so.previousdoc = q.id
    AND q_to_so.linktype = 'EstInvc'

LEFT JOIN transaction so
    ON so.id = q_to_so.nextdoc
    AND so.type = 'SalesOrd'

LEFT JOIN transactionLine sol
    ON sol.transaction = so.id
    AND sol.itemtype IN ('InvtPart', 'Service')
    AND sol.item = ql.item

WHERE q.type = 'Estimate';
