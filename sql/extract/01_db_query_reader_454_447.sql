-- Quote con Opportunity origen
SELECT

  q.tranid AS "Quote Number",
  q.trandate AS "Quote Date",
  BUILTIN.DF(q.status) AS "Quote Status",

  opp.tranid AS "Opportunity Number",
  opp.trandate AS "Opportunity Date",
  BUILTIN.DF(opp.status) AS "Opportunity Status"

FROM transaction q

LEFT JOIN PreviousTransactionLink ptl
  ON ptl.nextdoc = q.id   -- Quote es el siguiente
  AND ptl.linktype = 'OppEst'  -- ajusta según lo que te salga en el DISTINCT

LEFT JOIN transaction opp
  ON opp.id = ptl.previousdoc
  AND opp.type = 'Opprtnty'

WHERE q.type = 'Estimate';
