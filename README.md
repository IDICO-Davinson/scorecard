
# knime-scorecard-by-is

Repositorio KNIME standalone para el workflow `KNIME_project_scorecard_by_is`.

## Proposito

Versionar y desplegar el ETL de Scorecard by IS, que consolida informacion comercial desde NetSuite, Salesforce, archivos Excel y PostgreSQL, y publica salidas en Tableau Server.

## Entradas principales

- NetSuite JDBC produccion.
- NetSuite JDBC sandbox.
- Salesforce.
- PostgreSQL `ods`.
- Excel de cuotas e historico de cuotas.

## Salidas principales

- Datasources Tableau Server / Tableau Cloud en el proyecto `CED`.
- Tabla PostgreSQL usada por el flujo.
- Archivo Excel de eventos outside.
- Tabla local de control de envio.

## Estructura

- `workflow/`: workflow KNIME sanitizado con placeholders.
- `python/`: codigo de nodos Python legacy extraido.
- `sql/extract/`: SQL y SOQL extraidos.
- `config/env.local.example.txt`: variables esperadas sin secretos.
- `deploy/`: scripts de deploy, sanitize y ejecucion batch.
- `assets/workflow.svg`: vista visual exportada desde KNIME.

## Operacion

1. Copiar `config/env.local.example.txt` como `config/env.local.txt`.
2. Completar valores reales fuera de Git.
3. Publicar el workflow al workspace:

```bat
deploy.bat
```

4. Ejecutar en batch:

```bat
ejecutar_scorecard_by_is.bat
```
