# --- Passthrough inicial ---
output_table_1 = input_table_1.copy()

# --------- Control de ventana (último día del mes, 09:00–10:00) ----------
from datetime import datetime, time, timedelta

now = datetime.now()  # hora local del equipo donde corre KNIME



def es_ultimo_dia(d):
    # True si d es el último día de su mes
    return (d + timedelta(days=1)).day == 1

en_ventana = es_ultimo_dia(now.date()) and (time(9, 0) <= now.time() < time(11, 0))

if not en_ventana:
    # Devolver tabla vacía y salir sin errores
    try:
        output_table_1 = input_table_1.iloc[0:0].copy()
    except Exception:
        pass
else:
    # ================== TU CÓDIGO ORIGINAL ==================
    import requests
    import pandas as pd
    from io import BytesIO
    from datetime import date
    import math
    import zipfile

    API_URL = ('https://defaultdd3881f7d5fe4f9083f0dd74977579.51.environment.api.powerplatform.com:443/'
               'powerautomate/automations/direct/workflows/b44f408ccdcb4c2a86ef5bee87fa0438/triggers/manual/'
               'paths/invoke?api-version=1&sp=%2Ftriggers%2Fmanual%2Frun&sv=1.0&sig=BwPPE_0vjxDjcscBBEYzNg9cDMAKOccRCy2obe0gHyU')

    # ---------- Utilidades para crear un .xlsx mínimo sin openpyxl/xlsxwriter ----------
    def _col_to_name(col_idx):
        name = ""
        n = col_idx + 1
        while n > 0:
            n, rem = divmod(n - 1, 26)
            name = chr(65 + rem) + name
        return name

    def _xml_escape(s):
        if s is None:
            return ""
        s = str(s)
        return (s.replace("&", "&amp;")
                 .replace("<", "&lt;")
                 .replace(">", "&gt;")
                 .replace('"', "&quot;"))

    def df_to_xlsx_bytes_inline(df, sheet_name="Datos"):
        # Encabezados
        rows = []
        r = 1
        cells = []
        for c, col in enumerate(df.columns):
            ref = f"{_col_to_name(c)}{r}"
            cells.append(f'<c r="{ref}" t="inlineStr"><is><t>{_xml_escape(col)}</t></is></c>')
        rows.append(f'<row r="{r}">{"".join(cells)}</row>')

        # Filas de datos
        for i, (_, row) in enumerate(df.iterrows(), start=2):
            cells = []
            for c, val in enumerate(row):
                ref = f"{_col_to_name(c)}{i}"
                if val is None or (isinstance(val, float) and math.isnan(val)):
                    cells.append(f'<c r="{ref}"/>')
                elif isinstance(val, (int, float)) and not isinstance(val, bool):
                    cells.append(f'<c r="{ref}"><v>{val}</v></c>')
                elif isinstance(val, pd.Timestamp):
                    cells.append(f'<c r="{ref}" t="inlineStr"><is><t>{_xml_escape(val.isoformat())}</t></is></c>')
                elif isinstance(val, bool):
                    cells.append(f'<c r="{ref}" t="b"><v>{"1" if val else "0"}</v></c>')
                else:
                    cells.append(f'<c r="{ref}" t="inlineStr"><is><t>{_xml_escape(val)}</t></is></c>')
            rows.append(f'<row r="{i}">{"".join(cells)}</row>')

        sheet_xml = f'''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"
 xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheetData>
    {''.join(rows)}
  </sheetData>
</worksheet>'''

        workbook_xml = f'''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"
 xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="{_xml_escape(sheet_name)}" sheetId="1" r:id="rId1"/>
  </sheets>
</workbook>'''

        rels_xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
</Relationships>'''

        root_rels_xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>'''

        content_types_xml = '''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
</Types>'''

        buf = BytesIO()
        with zipfile.ZipFile(buf, "w", compression=zipfile.ZIP_DEFLATED) as zf:
            zf.writestr("_rels/.rels", root_rels_xml)
            zf.writestr("[Content_Types].xml", content_types_xml)
            zf.writestr("xl/workbook.xml", workbook_xml)
            zf.writestr("xl/_rels/workbook.xml.rels", rels_xml)
            zf.writestr("xl/worksheets/sheet1.xml", sheet_xml)
        buf.seek(0)
        return buf.getvalue()

    # ---------- Construimos el XLSX y enviamos ----------
    hoy = now.strftime("%Y-%m-%d")
    xlsx_name = f"Events_Salesforce_{hoy}.xlsx"
    xlsx_bytes = df_to_xlsx_bytes_inline(input_table_1, sheet_name="Datos")

    class EmailSender:
        def __init__(self, subject, recipients, message, attachment_bytes=None, attachment_filename='Adjunto.xlsx'):
            self.subject = subject
            self.recipients = recipients
            self.message = message
            self.attachment_bytes = attachment_bytes
            self.attachment_filename = attachment_filename
            self.api_url = API_URL

        def send_email(self):
            form_data = {
                "subject": self.subject,
                "recipients": self.recipients,
                "message": self.message
            }
            files = {
                "document": (
                    self.attachment_filename,
                    self.attachment_bytes,
                    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
                )
            }
            resp = requests.post(self.api_url, data=form_data, files=files, timeout=120)
            resp.raise_for_status()
            print("Email enviado correctamente. Código:", resp.status_code)

    EmailSender(
        subject=f"Reporte Detallado Eventos Salesforce {hoy}",
        recipients="yelien@idico.com; eddyescobar@idico.com ; juancarlosescobar@idico.com;arleytulande@idico.com;cristianorrego@idico.com",
        message=(f"Buen dia,<br><br> Espero que se encuentre bien, la presente es para compartir la informacion "
                 f"solicitada de los eventos de los outsides a corte de {hoy}. Muchas gracias por la atencion "
                 f"brindada, estare atento a comentarios.<br> <br>Atentamente <br> NexusOpsAgent."),
        attachment_bytes=xlsx_bytes,
        attachment_filename=xlsx_name
    ).send_email()
