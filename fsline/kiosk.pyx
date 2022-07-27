import asyncio
import logging
import sys


async def start(loop):
    tasks = []
    server_ready = asyncio.Event()
    if '--server' in sys.argv:
        logging.info('starting server')
        tasks.append(
            loop.create_task(server_main(server_ready))
        )
    else:
        server_ready.set()
    if '--view' in sys.argv:
        logging.info('starting view')
        tasks.append(
            loop.create_task(view_main(server_ready))
        )

    done, tasks = await asyncio.wait(tasks)


def main():
    if '--debug' in sys.argv:
        level = logging.DEBUG
    else:
        level = logging.INFO

    logging.basicConfig(level=level)

    if '--no-journal' not in sys.argv:
        try:
            from systemd.journal import JournalHandler
            handlers=[JournalHandler(SYSLOG_IDENTIFIER='fsline')]
            logging.basicConfig(level=level, handlers=handlers)
        except:
            pass

    loop = asyncio.get_event_loop()
    loop.create_task(start(loop))
    loop.run_forever()


include "view.pxi" # pylint: disable=syntax-error
include "server.pxi" # pylint: disable=syntax-error

if __name__ == "__main__":
    main()