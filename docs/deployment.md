
# Deployment

## Configuracion

1. Copiar `config/env.local.example.txt` como `config/env.local.txt`.
2. Completar todas las variables reales.
3. Ejecutar:

```bat
deploy.bat
```

El deploy copia `workflow/` al workspace configurado e inyecta los placeholders desde `config/env.local.txt`.

## Ejecucion batch

```bat
ejecutar_scorecard_by_is.bat
```

## Sanitize

Despues de editar desde KNIME GUI:

```bat
sanitize.bat
```

Luego revisar `git diff` antes de commitear.
