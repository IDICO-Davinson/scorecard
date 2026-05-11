# Task Scheduler

## Uso recomendado

Separar la operacion en dos pasos:

1. `deploy.bat`
   Publica el workflow tokenizado del repo al workspace KNIME con credenciales y parametros reales.
2. `deploy\run_prod.bat`
   Ejecuta en batch el workflow ya publicado.

## Configuracion previa

Antes de programar, ajustar `deploy\run_prod.bat`:

- `KNIME_EXE`
- `KNIME_WORKSPACE`
- `WORKFLOW_NAME`

## Sugerencia de programacion

- Tarea 1: publicar con `deploy.bat`
- Tarea 2: ejecutar con `deploy\run_prod.bat`

Si se prefiere una sola tarea, usar un wrapper externo que llame primero `deploy.bat` y luego `deploy\run_prod.bat`.

## Validaciones

- El usuario de Windows debe tener acceso al workspace KNIME.
- La maquina debe tener conectividad a las fuentes.
- Los drivers y extensiones KNIME deben estar instalados.
- `config/env.local.txt` debe existir en la maquina de ejecucion.
- Los logs deben quedar en una ubicacion revisable por soporte.
