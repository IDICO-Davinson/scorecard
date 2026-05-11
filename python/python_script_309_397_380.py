import pandas as pd

# Copiar el input
output_table_1 = input_table_1.copy()

# Crear la columna 'Customer_final'
output_table_1['customer_final'] = output_table_1.apply(
    lambda row: row['Customer_name'] if pd.notnull(row['Customer_name']) and row['Customer_name'] != ''
    else row['Customer_name2'],
    axis=1
)

input_table_1['Customer_name']
input_table_1['Customer_name2']
