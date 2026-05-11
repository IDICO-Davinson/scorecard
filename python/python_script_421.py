import pandas as pd

# Asegurarse de que 'fecha_join' sea tipo fecha (sin hora)
input_table_1['fecha_join'] = pd.to_datetime(input_table_1['fecha_join']).dt.date

# Ajustar la variable 'fecha_hoy' al primer día del mes
fecha_hoy_dt = pd.to_datetime(flow_variables['fecha_hoy'])  # Variable KNIME
fecha_hoy_primer_dia = fecha_hoy_dt.replace(day=1).date()

# Filtrar registros donde fecha_join < fecha_hoy ajustada
filtered_df = input_table_1[input_table_1['fecha_join'] < fecha_hoy_primer_dia].copy()

# Convertir fecha_join a string en formato YYYY-MM-DD para evitar que muestre T00:00
filtered_df['fecha_join'] = filtered_df['fecha_join'].astype(str)

# Salida
output_table_1 = filtered_df
