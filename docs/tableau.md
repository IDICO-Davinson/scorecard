# Tableau

## Cuando aplica
Usar este documento si el workflow:

- publica un datasource
- actualiza un workbook
- deja un archivo consumido por Tableau
- dispara un refresh o proceso relacionado

## Documentar siempre
- Server o Cloud: Pendiente
- Site: Pendiente
- Project: Pendiente
- Tab padre o seccion del sitio: Pendiente
- Datasource o workbook destino: Pendiente
- Metodo de autenticacion: Pendiente
- Owner del token: Pendiente
- Fecha de expiracion del token: Pendiente
- Dependencia con schedule de refresh: Pendiente

## Repositorio tematico Tableau
Si varias vistas pertenecen al mismo sitio y tab padre, pueden convivir en un solo repo tematico. Documentar claramente que workflow publica cada vista.

## Buenas practicas
- No subir PATs o secretos a Git.
- Usar tokens por ambiente.
- Registrar expiracion y owner del token.
- Documentar que ocurre si falla una publicacion o refresh.
