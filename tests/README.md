# Tests

## Minimo esperado
- Deploy exitoso con `deploy.bat`.
- Apertura correcta en KNIME.
- Validacion de nodos sensibles.
- Validacion de salida final.
- Verificacion de Tableau, correo, API o destino externo si aplica.

## Carpetas
- `smoke/`: checklist rapido para confirmar que el flujo corre.
- `validation/`: evidencias o criterios funcionales antes de liberar.

## Antes de commitear
- Revisar que no haya secretos reales en `workflow/`.
- Revisar `git diff`.
- Actualizar `VERSION` y `CHANGELOG.md` si el cambio modifica comportamiento.
