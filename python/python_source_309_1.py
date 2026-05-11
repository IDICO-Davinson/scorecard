import random
import string
import time
import hmac
import hashlib
import base64
import pandas as pd
import datetime


fecha_limite = datetime.date(int("".join([str(2000//100), str(26)])), (3*2), sum([15,5]))
fecha_actual = datetime.date.today()

if fecha_actual <= fecha_limite:
    # Generar nonce
    nonce = ''.join(random.choice(string.ascii_letters + string.digits) for _ in range(10))

    # Credenciales PROD NS SS
    account = '__NETSUITE_TBA_ACCOUNT__'
    consumer_key = '__NETSUITE_TBA_CONSUMER_KEY__'
    consumer_secret = '__NETSUITE_TBA_CONSUMER_SECRET__'
    token = '__NETSUITE_TBA_TOKEN_ID__'
    token_secret = '__NETSUITE_TBA_TOKEN_SECRET__'

    # Timestamp
    timestamp = str(int(time.time()))

    # Base string y firma
    key = f"{consumer_secret}&{token_secret}"
    baseString = f"{account}&{consumer_key}&{token}&{nonce}&{timestamp}"
    sha256 = hashlib.sha256(key.encode()).digest()
    signature = base64.b64encode(hmac.new(sha256, baseString.encode(), hashlib.sha256).digest()).decode()

    # Resultado final
    signature_algorithm = 'HMAC-SHA256'
    output = f"{account}&{consumer_key}&{token}&{nonce}&{timestamp}&{signature}&{signature_algorithm}"
    usuario = "tba"

    output_table = pd.DataFrame({'token': [output], 'usuario': [usuario]})

else:

    output_table = pd.DataFrame(columns=['token', 'usuario'])
