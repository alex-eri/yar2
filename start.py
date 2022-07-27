import logging
logging.basicConfig(level=logging.DEBUG)
import pyximport
pyximport.install( language_level=3, inplace=True)
import asyncio
import fsline.kiosk

fsline.kiosk.main()


async def start(loop):
    server_ready = asyncio.Event()
    loop.create_task(fsline.kiosk.server_main(server_ready))
    loop.create_task(fsline.kiosk.view_main(server_ready))

def main():
    logging.basicConfig(level=logging.DEBUG)
    loop = asyncio.get_event_loop()
    loop.create_task(start(loop))
    loop.run_forever()

#main()
