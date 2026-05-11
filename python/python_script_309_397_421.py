import pandas as pd

# Copiar el input
output_table_1 = input_table_1.copy()

# Crear la columna 'Customer_final'
output_table_1['cus_name_corto_final'] = output_table_1.apply(
    lambda row: row['cus_name_corto'] if pd.notnull(row['cus_name_corto']) and row['cus_name_corto'] != ''
    else row['cus_name_corto2'],
    axis=1
)
