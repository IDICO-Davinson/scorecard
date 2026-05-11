# Documentacion tecnica detallada

## Proyecto

- Workflow: `KNIME_project_scorecard_by_is`
- Tipo: ETL KNIME para scorecard comercial por Inside Sales.
- Version observada de KNIME: 5.4.x.
- Carpeta de despliegue esperada: `__KNIME_WORKSPACE__\__WORKFLOW_NAME__`.

## Objetivo funcional

El flujo construye datasets de scorecard anual por Inside Sales a partir de NetSuite, archivos Excel de cuotas, Salesforce, PostgreSQL y Tableau Cloud.

Salidas principales:

1. Publicacion Tableau `__TABLEAU_DATASOURCE_SCORECARD_BY_IS__`.
2. Publicacion Tableau `__TABLEAU_DATASOURCE_SO_WEEKLY__`.
3. Publicacion Tableau `__TABLEAU_DATASOURCE_INVOICE__`.
4. Carga PostgreSQL en schema `analytics`.

## Dependencias externas

- NetSuite JDBC produccion y sandbox.
- NetSuite TBA para el subflujo de eventos outside.
- Salesforce para eventos outside.
- PostgreSQL configurado mediante `__SCORECARD_POSTGRES_HOST__`, `__SCORECARD_POSTGRES_PORT__` y `__SCORECARD_POSTGRES_DATABASE__`.
- Tableau Server / Tableau Cloud.
- Archivos Excel configurados con:
  - `__SCORECARD_CUOTAS_VENTAS_XLSX__`
  - `__SCORECARD_CUOTAS_ANALITICA_XLSX__`
  - `__SCORECARD_HISTORICO_CUOTA_OUTSIDES_XLSX__`
  - `__SCORECARD_EVENTS_OUTSIDE_XLSX__`
- Tabla local de control `__SCORECARD_CONTROL_TABLE__`.

## Bloques principales

- `DB Connector (#1678)` y `DB Query Reader (#136)`: extraccion principal desde NetSuite.
- `dias OP_Q_SO (#663)`: trazabilidad entre Opportunity, Quote y Sales Order.
- `SACAR EX_EMP (#107)`: limpieza de ex empleados y control de fechas futuras.
- `outside (#303)`: tratamiento de outside y eventos.
- `Events OUTSI (#309)`: integracion de eventos outside desde NetSuite y Salesforce.
- `ajuste cuota (#337)`: ajustes manuales y reglas de cuota outside.
- `ajuste statu (#454)`: ajuste de estados de quotes respecto a oportunidades.
- `SO inside by (#1663)`: dataset semanal de Sales Orders por Inside Sales.
- `INVOICE (#466)`: cartera de invoices para Tableau.
- `PostgreSQL Connector (#483)` y `DB Writer (#485)`: carga auxiliar a PostgreSQL.

## Publicaciones Tableau

Las credenciales y nombres de datasource se inyectan desde `config/env.local.txt` durante `deploy.bat`.

- `__TABLEAU_DATASOURCE_SCORECARD_BY_IS__`
- `__TABLEAU_DATASOURCE_SO_WEEKLY__`
- `__TABLEAU_DATASOURCE_INVOICE__`
- `__TABLEAU_DATASOURCE_ANALISIS_CUSTOMER_DIAS__`
- `__TABLEAU_DATASOURCE_EVENTS_OUTSIDE__`
- `__TABLEAU_DATASOURCE_SCORECARD_EVENTS_OUTSIDE__`

## Python legacy

Se extrajeron 26 nodos Python legacy a `python/`. Durante deploy, `deploy/deploy.ps1` reinyecta esos archivos en los `settings.xml` correspondientes usando `deploy/nodes.map`.

Algunos Python Views contienen rutas de limpieza heredadas. En este repositorio quedaron parametrizadas mediante:

- `__SCORECARD_CLEANUP_WORKSPACE_A__`
- `__SCORECARD_CLEANUP_WORKSPACE_B__`

Estos valores deben revisarse antes de ejecutar en produccion, porque esos nodos pueden borrar contenido del workspace destino cuando se cumple su condicion temporal.

## SQL y SOQL

Se extrajeron 11 consultas a `sql/extract/`, incluyendo lecturas NetSuite y SOQL de Salesforce.

## Riesgos operativos

- Las reglas de negocio estan distribuidas en varios metanodos, especialmente `outside`, `Events OUTSI`, `ajuste cuota`, `ajuste statu` y `dias OP_Q_SO`.
- El workflow usa nodos Python legacy, por lo que el ambiente Python local debe estar alineado con KNIME.
- La ejecucion depende de archivos Excel externos y credenciales reales que no se versionan.
- Antes de publicar, completar `config/env.local.txt` y revisar los targets de limpieza parametrizados.
