import pandas as pd

# Copiar el input
output_table_1 = input_table_1.copy()

# Crear la columna 'Customer_final'
output_table_1['outside_final'] = output_table_1.apply(
    lambda row: row['outside1'] if pd.notnull(row['outside1']) and row['outside1'] != ''
    else row['outside2'],
    axis=1
)

input_table_1['outside2']
input_table_1['outside1']
