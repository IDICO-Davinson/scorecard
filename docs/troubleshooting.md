# Troubleshooting

## Deploy falla por `config/env.local.txt`
- Confirmar que existe `config/env.local.txt`.
- Copiar desde `config/env.local.example.txt` si falta.
- Validar que `KNIME_WORKSPACE` y `WORKFLOW_NAME` no esten vacios.

## `nodes.map` apunta a archivo inexistente
- Confirmar que la ruta es relativa a `workflow/`.
- Verificar nombre exacto del nodo, incluyendo `(#id)`.
- Recordar que las columnas se separan por 2+ espacios o tabs.

## `Can't load settings` en KNIME
- Revisar `settings.xml` malformado.
- Validar que no quedaron placeholders sin reemplazar en el workflow desplegado.
- Revisar que `sanitize.bat` no haya copiado artefactos runtime innecesarios.

## Nodo Python en rojo
- Validar extension Python legacy en KNIME.
- Editar la logica fuente en `python/`, no directamente en el sourceCode del nodo.
- Ejecutar `deploy.bat` para reinyectar el codigo.
- Revisar dependencias en `python/requirements.txt`, si existe.

## Fallo JDBC / base de datos
- Revisar driver instalado en KNIME.
- Confirmar URL, usuario y password en `config/env.local.txt`.
- Revisar conectividad desde la maquina de ejecucion.

## Fallo NetSuite native node
- Revisar extension instalada.
- Confirmar account, role, email y tokens.
- No asumir que el flujo usa JDBC; documentar modo `native` o `jdbc`.

## Fallo Tableau
- Revisar server/cloud, site, project y destino.
- Confirmar token, expiracion y permisos.
- Validar si el refresh depende de otro schedule.

## Fallo de notificacion
- Confirmar endpoint externo.
- Revisar destinatarios.
- Validar salida HTTP/HTTPS desde la maquina.
