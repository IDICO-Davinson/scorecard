
#Reemplazar amoun trasacciones son 4 ordenes que se ajustaron 3 de feb y 1 de enero
input_table_1.loc[input_table_1['Billing Country'] == 'Chile', 'outside'] = 'TAMARA PAMELA FUENTES BAHAMONDES'
input_table_1.loc[input_table_1['Billing Country'] == 'Peru', 'outside'] = 'CARLOS A ESQUERRE BARNUEVO'
input_table_1.loc[input_table_1['Billing Country'] == 'Dominican Republic', 'outside'] = 'CHRISTIAN VALLEJO'



# Asigna el resultado a la tabla de salida
output_table_1 = input_table_1
