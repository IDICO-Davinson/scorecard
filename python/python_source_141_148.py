import pandas as pd
from datetime import date, timedelta

# Rango deseado
start = date(2025, 10, 1)
end = date(2026, 6, 30)

# Mapeo nombres de día en español
map_day = {0: "Lunes", 1: "Martes", 2: "Miércoles", 3: "Jueves", 4: "Viernes", 5: "Sábado", 6: "Domingo"}

rows = []
d = start
while d <= end:
    wd = d.weekday()  # 0=Lunes ... 6=Domingo
    nombre = map_day[wd]
    # Si Sábado -> lunes siguiente (+2), Domingo -> lunes siguiente (+1)
    if wd == 5:
        adj = d + timedelta(days=2)
    elif wd == 6:
        adj = d + timedelta(days=1)
    else:
        adj = d
    rows.append({
        "Date_original": d.strftime("%Y-%m-%d"),
        "dia_nombre": nombre,
        "Date_ajustada": adj.strftime("%Y-%m-%d")
    })
    d += timedelta(days=1)

df = pd.DataFrame(rows)

# Salida para KNIME
output_table = df.copy()
