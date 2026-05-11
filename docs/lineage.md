
# Lineage

## Fuentes

- NetSuite: oportunidades, quotes, sales orders, invoices y entidades relacionadas.
- Salesforce: accounts y eventos outside.
- Excel: cuotas comerciales e historico de cuotas outside.
- PostgreSQL: persistencia auxiliar en `ods`.

## Transformaciones

- Normalizacion de fechas y estados.
- Ajustes de cuotas.
- Ajustes de outside, pais y clientes.
- Calculos de dias entre Opportunity, Quote y Sales Order.
- Consolidacion de indicadores para Scorecard by IS.

## Salidas

- Publicaciones Tableau:
  - `__TABLEAU_DATASOURCE_SCORECARD_BY_IS__`
  - `__TABLEAU_DATASOURCE_SO_WEEKLY__`
  - `__TABLEAU_DATASOURCE_INVOICE__`
  - `__TABLEAU_DATASOURCE_ANALISIS_CUSTOMER_DIAS__`
  - `__TABLEAU_DATASOURCE_EVENTS_OUTSIDE__`
  - `__TABLEAU_DATASOURCE_SCORECARD_EVENTS_OUTSIDE__`
- Escritura PostgreSQL.
- Archivo Excel `__SCORECARD_EVENTS_OUTSIDE_XLSX__`.
- Tabla local de control `__SCORECARD_CONTROL_TABLE__`.
