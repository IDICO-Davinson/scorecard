SELECT

BUILTIN.DF(c.id) as cus_id_name,
c.companyname as cus_name_corto,
CASE
WHEN c.parent IS NOT NULL THEN BUILTIN.DF(c.entityid) || ' ' || BUILTIN.DF(pc.companyname) || ' : ' || BUILTIN.DF(c.companyname)
ELSE BUILTIN.DF(c.entityid) || ' ' || BUILTIN.DF(c.companyname)
END AS "Customer_name",
BUILTIN.DF(cabea.country) AS "cus_Billing Country"
--BUILTIN.DF(sabea.country) as "cus_SHIPPING COUNTRY_actual"

FROM  customer c

LEFT JOIN customer pc ON pc.id = c.parent

LEFT JOIN customerAddressbook cab ON cab.entity = c.id AND cab.defaultbilling = 'T'
LEFT JOIN customerAddressbookEntityAddress cabea ON cabea.nkey = cab.addressbookaddress

LEFT JOIN customerAddressbook sab ON sab.entity = c.id AND sab.defaultshipping = 'T'
LEFT JOIN customerAddressbookEntityAddress sabea ON sabea.nkey = sab.addressbookaddress
