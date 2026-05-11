# Smoke Test

## Objetivo
Validar rapidamente que el workflow desplegado abre, ejecuta y entrega la salida esperada sin revisar todos los casos funcionales.

## Checklist
- `deploy.bat` termina en `Deploy OK`.
- KNIME abre el workflow publicado.
- Los conectores principales validan credenciales.
- El workflow ejecuta sin nodos en error.
- La salida final se genera o publica.
- Los logs no muestran errores criticos.
