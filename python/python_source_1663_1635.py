# Generar columna fecha y semana del año (Week N) — listo para KNIME (Python Script legacy)
import pandas as pd
from datetime import date, timedelta

# ---- Config (si no llega tabla de entrada) ----
start_str = '2025-01-01'
end_str   = '2026-12-31'
# -----------------------------------------------

# 1) obtener DataFrame de entrada si existe (nombres comunes en KNIME)
df = None
for cand in ("input_table", "input_table_0", "input_table_1", "table", "input_table"):
    if cand in globals():
        df = globals()[cand]
        break

# 2) si no hay tabla de entrada, crear rango de fechas diario
if df is None:
    rng = pd.date_range(start=start_str, end=end_str, freq='D')
    df = pd.DataFrame({'date': rng})
else:
    if 'date' not in df.columns:
        raise ValueError("La tabla de entrada debe tener una columna llamada 'date'.")

# 3) normalizar columna date -> datetime.date y formatear YYYY-MM-DD
df['date'] = pd.to_datetime(df['date']).dt.date
df['date'] = df['date'].apply(lambda d: d)  # asegurar tipo date
df['date'] = df['date'].astype('datetime64[ns]').dt.date  # defensa adicional

# 4) calcular número de semana ISO y etiqueta "Week N"
# usamos .isocalendar()[1] para obtener el número de semana del año (ISO)
def week_iso_label(d):
    # d es datetime.date
    week_num = d.isocalendar()[1]
    return f"Week {week_num}"

df['week_number'] = df['date'].apply(lambda d: d.isocalendar()[1])
df['week_label'] = df['date'].apply(week_iso_label)

# 5) salida con formato YYYY-MM-DD
out = df[['date', 'week_number', 'week_label']].copy()
out['date'] = out['date'].apply(lambda d: d.isoformat())

# Entregar como tabla de salida para KNIME
output_table = out.copy()
