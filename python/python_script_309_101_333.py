import pandas as pd

# Copiar el input
output_table_1 = input_table_1.copy()

# Asegurar que las columnas sean strings antes de operar
output_table_1['organizer'] = output_table_1['organizer'].astype(str)
output_table_1['organizer_bueno'] = output_table_1['organizer_bueno'].astype(str)

# Crear la columna 'Customer_final'
output_table_1['organizer_final'] = output_table_1.apply(
    lambda row: row['organizer_bueno'] if row['organizer_bueno'] and row['organizer_bueno'].lower() != 'none'
    else row['organizer'],
    axis=1
)

# Forzar todo a string para KNIME
output_table_1['organizer_final'] = output_table_1['organizer_final'].astype(str)
