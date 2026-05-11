import pandas as pd

# Copiar el input
output_table_1 = input_table_1.copy()

# Crear la columna 'Customer_final'
output_table_1['cus_Billing Country_final'] = output_table_1.apply(
    lambda row: row['cus_Billing Country'] if pd.notnull(row['cus_Billing Country']) and row['cus_Billing Country'] != ''
    else row['cus_Billing Country_legacy2'],
    axis=1
)
