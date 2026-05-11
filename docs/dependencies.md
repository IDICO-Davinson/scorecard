
# Dependencies

## KNIME

- KNIME Analytics Platform 5.4.x.
- KNIME Database nodes.
- KNIME Excel nodes.
- KNIME Salesforce Integration.
- KNIME Tableau Integration.
- Python legacy nodes.

## Sistemas externos

- NetSuite JDBC produccion y sandbox.
- NetSuite TBA para eventos outside.
- Salesforce.
- PostgreSQL.
- Tableau Server / Tableau Cloud.
- Archivos Excel locales o compartidos.

## Notas operativas

- Los Python Views heredados tienen targets de limpieza parametrizados como `SCORECARD_CLEANUP_WORKSPACE_A` y `SCORECARD_CLEANUP_WORKSPACE_B`.
- Revisar esos targets antes de ejecutar en produccion.
