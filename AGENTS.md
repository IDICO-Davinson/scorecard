# AGENTS

## Rol de esta guia
Esta guia convierte la plantilla en una skill operativa para LLMs o agentes que deben formalizar workflows KNIME del area de Analitica IDICO en repositorios versionados.

El objetivo no es solo copiar archivos. El objetivo es dejar un proceso entendible, desplegable, sanitizado, documentado y mantenible por el equipo.

## Resultado esperado
Al terminar una migracion, el repo debe permitir:

- entender que hace el workflow y que necesidad cubre
- desplegar una copia configurada al workspace KNIME con `deploy.bat`
- ejecutar el workflow publicado con `deploy\run_prod.bat`
- traer cambios desde KNIME al repo con `sanitize.bat`
- versionar SQL, Python, R y documentacion sin subir secretos
- revisar cambios con Git antes de liberar

## Reglas no negociables
- El repo versiona `workflow/` con placeholders `__KEY__`, no secretos reales.
- Los secretos reales viven en `config/env.local.txt`, que no se versiona.
- `config/env.local.example.txt` si se versiona y debe listar las keys requeridas con valores ficticios.
- `deploy/nodes.map` es el manifiesto de inyeccion de parametros y codigo.
- La fuente de verdad del codigo Python debe vivir en `python/`, no solo dentro del nodo KNIME.
- Si un workflow se edita en KNIME GUI, ejecutar `sanitize.bat` antes de commitear.
- Nunca commitear `.metadata/`, `.artifacts/`, `.knimeLock`, `.savedWithData`, `internal/`, `port_*`, logs reales o outputs productivos.
- No inventar owners, schedules, credenciales, URLs ni SLAs. Si faltan, marcar `Pendiente`.

## Estructura esperada
- `workflow/`: workflow KNIME sanitizado.
- `python/`: scripts Python usados por nodos KNIME o procesos auxiliares.
- `r/`: scripts R, si aplica.
- `sql/extract/`: queries relevantes extraidas desde nodos DB.
- `config/`: ejemplos de configuracion local.
- `deploy/`: scripts de deploy, sanitize, batch y `nodes.map`.
- `docs/`: overview, deployment, lineage, dependencies, ownership, schedule y troubleshooting.
- `tests/`: smoke tests y validaciones funcionales.
- `assets/`: workflow.svg, architecture.svg u otros diagramas.
- `logs/` y `output/`: carpetas locales con `.gitkeep` cuando aplique.

## Flujo recomendado para adaptar un workflow
1. Identificar el workflow fuente y su ruta real en el workspace KNIME.
2. Copiar el workflow a `workflow/` excluyendo artefactos runtime.
3. Detectar nodos sensibles:
   - `DB Connector`
   - `DB Query Reader`
   - nodos nativos de NetSuite
   - Tableau writers o publishers
   - Python/R scripts con endpoints o credenciales
   - llamadas HTTP o integraciones externas
4. Reemplazar secretos y parametros por tokens `__KEY__`.
5. Registrar cada nodo sensible en `deploy/nodes.map`.
6. Mover codigo Python embebido a `python/` y configurar modo `python` en `nodes.map`.
7. Extraer queries SQL relevantes a `sql/extract/`.
8. Actualizar `config/env.local.example.txt` con todas las keys usadas.
9. Documentar funcionalmente en `README.md` y `docs/overview.md`.
10. Documentar lineage, dependencias, ownership y schedule.
11. Ejecutar `deploy.bat`.
12. Abrir KNIME, refrescar `LOCAL` y validar el workflow publicado.
13. Ejecutar smoke test.
14. Revisar `git diff`.
15. Actualizar `VERSION` y `CHANGELOG.md`.

## Contrato de `deploy/nodes.map`
Formato:

```text
<ruta_relativa_settings.xml>    <modo>    [<source_file>]
```

Columnas separadas por 2+ espacios o tabs.

Modos:

- `replace`: reemplaza tokens `__KEY__` dentro del `settings.xml`.
- `python`: lee el archivo fuente indicado, reemplaza tokens y lo inyecta en `sourceCode` del nodo KNIME.

Ejemplo:

```text
DB Connector (#1632)/settings.xml                replace
Python Script _legacy_ (#1296)/settings.xml      python    python/email_notifier.py
```

La ruta siempre es relativa a `workflow/`, no al root del repo.

## Tokens sugeridos
Usar nombres explicitos y estables:

- `__KNIME_WORKSPACE__` solo si realmente debe aparecer dentro de un nodo
- `__WORKFLOW_NAME__` solo si realmente debe aparecer dentro de un nodo
- `__NETSUITE_CONN_MODE__`
- `__NETSUITE_JDBC_URL__`
- `__NETSUITE_USERNAME__`
- `__NETSUITE_PASSWORD__`
- `__NETSUITE_ACCOUNT__`
- `__NETSUITE_ROLE__`
- `__NETSUITE_EMAIL__`
- `__NETSUITE_TOKEN_ID__`
- `__NETSUITE_TOKEN_SECRET__`
- `__NETSUITE_CONSUMER_KEY__`
- `__NETSUITE_CONSUMER_SECRET__`
- `__TABLEAU_SERVER_URL__`
- `__TABLEAU_SITE__`
- `__TABLEAU_PROJECT__`
- `__TABLEAU_TOKEN_NAME__`
- `__TABLEAU_TOKEN_SECRET__`
- `__POWER_AUTOMATE_URL__`
- `__EMAIL_RECIPIENTS__`

Agregar tokens especificos del proceso cuando haga falta. Preferir nombres de negocio claros sobre abreviaturas ambiguas.

## NetSuite
Antes de documentar o tokenizar, identificar el modo real:

- `jdbc`: usualmente aparece como `DB Connector` con driver JDBC y URL.
- `native`: usa nodo oficial de NetSuite en KNIME y credenciales propias del nodo.

Documentar en `docs/dependencies.md`:

- modo de conexion
- driver o extension
- account, role o datasource cuando aplique
- variables requeridas en `config/env.local.example.txt`

No asumir que todos los workflows usan el mismo patron.

## Python
Si hay un nodo `Python Script (legacy)`:

1. Extraer la logica a `python/<nombre>.py`.
2. Dejar en el nodo un placeholder o permitir que `sanitize.bat` lo re-stubbee.
3. Agregar entrada `python` en `deploy/nodes.map`.
4. Documentar dependencias en `python/requirements.txt` si aplica.

Advertencia operativa: si alguien edita el codigo Python desde la GUI de KNIME, `deploy.bat` puede sobrescribirlo. La fuente de verdad debe ser el archivo bajo `python/`.

## SQL
Extraer queries complejas o de negocio a `sql/extract/`.

Convencion sugerida:

- `01_<fuente_o_etapa>.sql`
- `02_<fuente_o_etapa>.sql`
- `03_<fuente_o_etapa>.sql`

El archivo SQL debe facilitar revision humana; no reemplaza necesariamente la configuracion interna del nodo KNIME.

## Tableau
Si aplica Tableau, documentar en `docs/tableau.md`:

- Server o Cloud
- Site
- Project
- datasource o workbook destino
- metodo de autenticacion
- owner y expiracion del token
- dependencia con refresh o schedule externo

Nunca versionar PATs, passwords o tokens reales.

## Documentacion minima
Actualizar siempre:

- `README.md`: resumen ejecutivo y estructura.
- `docs/overview.md`: que hace, necesidad que cubre, impacto si falla.
- `docs/deployment.md`: como desplegar y ejecutar.
- `docs/lineage.md`: fuentes, transformaciones y salidas.
- `docs/dependencies.md`: KNIME, drivers, Python, R, externos.
- `docs/ownership.md`: responsables y aprobadores.
- `docs/schedule.md`: job, frecuencia y ventana.
- `CHANGELOG.md` y `VERSION`: version del repo.

Usar `Pendiente` cuando falte informacion real.

## Checklist antes de entregar
- `config/env.local.txt` no aparece en Git.
- `workflow/` no contiene secretos reales.
- `deploy/nodes.map` solo tiene rutas existentes del workflow real.
- `deploy.bat` termina correctamente.
- `sanitize.bat` no reintroduce secretos.
- `run_prod.bat` apunta al workflow publicado correcto.
- `README.md` y `docs/` describen el proceso, no solo la tecnologia.
- `sql/`, `python/` y `r/` contienen fuente versionable cuando aplica.
- `CHANGELOG.md` y `VERSION` reflejan el cambio.

## Senales de alerta
Detenerse y pedir confirmacion si:

- aparecen credenciales reales en archivos versionados
- hay mas de un workflow con owners o schedules distintos sin criterio claro de agrupacion
- no se puede identificar si NetSuite es JDBC o native
- `nodes.map` necesita rutas que no existen
- el workflow depende de archivos locales no documentados
- la salida afecta usuarios externos y no hay owner confirmado
