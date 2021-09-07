import asyncio
import logging
import sys


async def start(loop):
    server_ready = asyncio.Event()
    if '--server' in sys.argv:
        loop.create_task(server_main(server_ready))
    else:
        server_ready.set()
    if '--view' in sys.argv:
        loop.create_task(view_main(server_ready))


def main():
    try:
        from systemd.journal import JournalHandler
        handlers=[JournalHandler(SYSLOG_IDENTIFIER='fsline')]
    except:
        handlers=None

    logging.basicConfig(level=logging.DEBUG,handlers=handlers)
    loop = asyncio.get_event_loop()
    loop.create_task(start(loop))
    loop.run_forever()


include "view.pxi" # pylint: disable=syntax-error
include "server.pxi" # pylint: disable=syntax-error