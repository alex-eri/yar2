import hashlib

while True:
    print( hashlib.sha224(b'GHFGOQHZGmRdmJRTts46zjuVwtcM'+bytes.fromhex(input('Код установки:'))).hexdigest()[:16] )