import pandas as pd

# Copiar el input
output_table_1 = input_table_1.copy()

# Asegurar que las columnas sean strings antes de operar
output_table_1['AttendeeName'] = output_table_1['AttendeeName'].astype(str)
output_table_1['attendeename_bueno'] = output_table_1['attendeename_bueno'].astype(str)

# Crear la columna 'Customer_final'
output_table_1['AttendeeName_final'] = output_table_1.apply(
    lambda row: row['attendeename_bueno'] if row['attendeename_bueno'] and row['attendeename_bueno'].lower() != 'none'
    else row['AttendeeName'],
    axis=1
)

# Forzar todo a string para KNIME
output_table_1['AttendeeName_final'] = output_table_1['AttendeeName_final'].astype(str)
