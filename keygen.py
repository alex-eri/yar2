import hashlib
import datetime

while True:
    hwid = input('Код установки:')
    till = input('Срок действия:')
    
    if till:
        till = datetime.datetime.fromisoformat(till)
        tsb = ts.to_bytes(4, "big")
        print( tsb.hex() + hashlib.sha224( tsb + b'GH457rthwrn3256hgjuVwtcM'+bytes.fromhex(hwid)).hexdigest()[:16] )
    else:
        print( hashlib.sha224(b'GHFGOQHZGmRdmJRTts46zjuVwtcM'+bytes.fromhex(hwid)).hexdigest()[:16] )