SELECT
t.id AS "Internal Id",
(SELECT TOP 1 BUILTIN.DF(tl.subsidiary)
FROM transactionline tl WHERE tl.transaction = t.id
AND tl.subsidiary IS NOT NULL) AS "Subsidiary",
t.createddate AS "Date Created",
t.trandate AS "Date",
t.source AS "Source",
--t.type AS "Type",
CASE
WHEN t.type = 'Opprtnty' THEN 'Opportunity'
WHEN t.type = 'Estimate' THEN 'Quote'
WHEN t.type = 'SalesOrd' THEN 'Sales Order'
END AS "Type",
t.tranid AS "Document Number",
ts.name AS "Status",
BUILTIN.DF(t.custbody_evol_idico_services_campo) AS "Idico Service",
e.firstname || ' ' || e.lastname AS "Sales Rep",
--BUILTIN.DF(t.entity) AS "Customer",
CASE
WHEN c.parent IS NOT NULL THEN BUILTIN.DF(c.entityid) || ' ' || BUILTIN.DF(pc.companyname) || ' : ' || BUILTIN.DF(c.companyname)
ELSE BUILTIN.DF(c.entityid) || ' ' || BUILTIN.DF(c.companyname)
END AS "Customer",
CASE
WHEN c.custentity25 = 'F' THEN 'No'
ELSE 'Yes'
END AS "Abm Target",
BUILTIN.DF(t.custbody_evol_quote_to) AS "Quote To",
BUILTIN.DF(t.currency) AS "Currency",
t.foreigntotal AS "Amount (Foreign Currency)",
(t.foreigntotal * t.exchangerate) AS "Net Amount Usd",
--t.taxtotal AS "Tax Total",
(t.taxtotal * t.exchangerate) AS "Tax Total Usd",
t.custbody_evol_total_freight_price AS "Total Freight Price",
(t.custbody_evol_total_freight_price * t.exchangerate) AS "Total Freight Usd",
t.custbody3 AS "Items Gpp",
t.custbody_items_g_profit_pc_vrq_cost AS "Items Gpp (Vrq Cost)",
t.custbody5 AS "Gp Amount (Fi)",
(t.custbody5 * t.exchangerate) AS "Gp Amount (Fi) Usd",
t.custbody_evol_gross_profit_percent AS "Gpp (Fi)",
t.custbodygross_profit_amt_fr_vc AS "Gp Amount (Fi) Vc",
(t.custbodygross_profit_amt_fr_vc * t.exchangerate) AS "Gp Amount (Fi) Vc Usd",
t.custbody_gross_profit_percent_final_vc AS "Gpp (Fi) Vc",
BUILTIN.DF(t.custbody_evol_freight_as) AS "Freight As",
t.custbody_evol_only_budget AS "Tran Only Budget",
t.custbody_transaccion_chile AS "Transaccion Chile",
BUILTIN.DF(cabea.country) AS "Billing Country",
BUILTIN.DF(sabea.country) as "SHIPPING COUNTRY",
t.custbody7 AS "Duplicate",
BUILTIN.DF(t.entitystatus) AS "Loss Reason",
t.custbody_create_by_agent AS "Created by Agent",
BUILTIN.DF(c.custentity10) as "Customer Type",
t.title AS Title,
BUILTIN.DF(t.custbody_inc) AS "INCOTERM 2020",
BUILTIN.DF(t.custbody_city) AS "INCOTERM CITY",
t.custbody_total_items_price_usd AS "TOTAL ITEM PRICE USD",
t.custbody_total_freight_price_usd AS "TOTAL FREIGHT PRICE USD",
t.custbody_final_gm_item_freight AS "FINAL GM ITEMS + FREIGHT"
FROM transaction t
INNER JOIN customer c ON c.id = t.entity
LEFT JOIN customer pc ON pc.id = c.parent
INNER JOIN transactionStatus ts ON ts.id = t.status AND ts.trantype = t.type
LEFT JOIN customerAddressbook cab ON cab.entity = c.id AND cab.defaultbilling = 'T'
LEFT JOIN customerAddressbookEntityAddress cabea ON cabea.nkey = cab.addressbookaddress
LEFT JOIN customerAddressbook sab ON sab.entity = c.id AND sab.defaultshipping = 'T'
LEFT JOIN customerAddressbookEntityAddress sabea ON sabea.nkey = sab.addressbookaddress
INNER JOIN employee e ON e.id = t.employee
WHERE t.type IN ('Opprtnty', 'Estimate', 'SalesOrd')
