import asyncio
import logging
from functools import partial
import glob
import aiohttp
import sys
"""

xrandr --output HDMI-1 --set underscan on --set "underscan vborder" 25 --set "underscan hborder" 40


#chrome=google-chrome-stable
chrome=chromium

fullscreen="--start-fullscreen --disable-experimental-fullscreen-exit-ui --kiosk "
#fullscreen="--auto-open-devtools-for-tabs "

$chrome \
  $fullscreen \
  --load-extension=keyboard/,noblank/ \
  --disable-site-isolation-trials --disable-web-security --user-data-dir=profile/chromium-kiosk/ \
  --touch-devices=2 http://localhost:3000 
  
"""


import fcntl
import os
from pathlib import Path
import hashlib

def serial():
    try:
        return open('/sys/block/sda/device/wwid','r').read().split()[-1]
    except:
        pass
    try:
        return open('/sys/block/vda/serial','r').read().split()[-1] + '-virtual'
    except:
        pass
    try:
        return open('/sys/block/nvme0n1/device/serial','r').read().split()[-1]
    except:
        pass
    return 'diskless'


def code(ser):
    return hashlib.sha224(b'0EoGrvw6QIUnjysp7Upkp2QA1m14'+ser.encode()).hexdigest()[:16]


def keyonline(hardware_code):
    


def hardware_check(hardware_code, hardware_key):

    if len(hardware_key) == 16:
        return  hashlib.sha224(b'GHFGOQHZGmRdmJRTts46zjuVwtcM'+bytes.fromhex(hardware_code)).hexdigest()[:16] == hardware_key
    elif len(hardware_key) == 20:
        #till = datetime.datetime.fromisoformat(till)
        #tsb = ts.to_bytes(4, "big")
        #print( tsb.hex() + hashlib.sha224( tsb + b'GH457rthwrn3256hgjuVwtcM'+bytes.fromhex(hwid)).hexdigest()[:16] )
        tsh, hardware_keyh  = hardware_key[:4], hardware_key[4:]
        tsb = bytes.fromhex(tsh)
        till = int.from_bytes(tsb, 'big')
        if till > time.time():
            hashlib.sha224( tsb + b'GH457rthwrn3256hgjuVwtcM'+bytes.fromhex(hardware_code)).hexdigest()[:16] == hardware_keyh
    else:
        return hardware_check(hardware_code, keyonline(hardware_code) )

async def view_main(ready):
    await asyncio.sleep(5)
    def clear(driver):
        driver.delete_all_cookies()
        driver.get(HOME)

    while True:

        logging.info('starting view')
        pkg_path = Path(__file__).parent
        loop = asyncio.get_event_loop()

        hardware_code = code(serial())
        hid = 1

        await ready.wait()
        try:
            async with aiohttp.ClientSession() as session:
                resp = await session.post('http://localhost:3001/api/hardware/serial', json={ 'serial': hardware_code})
                hid = await resp.json()
                resp = await session.get(f'http://localhost:3001/api/hardware/{hid}')
                conf = await resp.json()
                logging.debug("Client config %s",(conf))
        except Exception as e:
            logging.critical(e)
            await asyncio.sleep(1)
            continue
        
        touch_id = None
        touch_name=conf.get('touch_name')


        rotations = {
            'normal': "1 0 0 0 1 0 0 0 1",
            'left': "0 1 0 -1 0 1 0 0 1",
            'right': "0 -1 1 1 0 0 0 0 1",
            'inverted': "-1 0 1 0 -1 1 0 0 1"
        }

        if touch_name:
            touch_id = os.popen(f'xinput list --id-only "{touch_name}"').read().strip()
            
            if conf.get('touch_matrix'):
                os.system(f'xinput set-float-prop "{touch_name}" "libinput Calibration Matrix" {conf["touch_matrix"]}')
            if conf.get('touch_rotation') in rotations.keys():
                touch_rotation = rotations[conf.get('touch_rotation')]
                os.system(f'xinput set-float-prop "{touch_name}" "Coordinate Transformation Matrix" {touch_rotation}')

        if conf.get('monitor_rotation'):
            monitor_rotation = conf.get('monitor_rotation')
            os.system(f'xrandr -o {monitor_rotation}')

        if hardware_check(hardware_code, conf.get('hwkey')):
            HOME = f'http://localhost.eri.su:3001/?hid={hid}'
            TEST = ('--test' in sys.argv)
        else:
            HOME = f'http://localhost.eri.su:3001/license?hid={hid}'
            TEST = True

        args = []

        if not TEST:
            args += f"--kiosk --disable-experimental-fullscreen-exit-ui  --app={HOME}".split()
        args += "--disable-site-isolation-trials --disable-web-security --autoplay-policy=no-user-gesture-required".split()

        extensions = glob.glob(f'{pkg_path}/extensions/*')
        args += ["--load-extension=" + ','.join(extensions) ]
        args += ["--disable-infobars"]

        if "--force-device-scale-factor=2" in sys.argv:
            args += ["--force-device-scale-factor=2"]
        elif "--force-device-scale-factor=3" in sys.argv:
            args += ["--force-device-scale-factor=3"]

        #touch_id = touch_id or 2 # all pointers
        #if touch_id:
        #    args += [f"--touch-devices={touch_id}", "--touch-events"]

        logging.info(args)

        from selenium import webdriver
        op = webdriver.ChromeOptions()
        for arg in args:
            op.add_argument(arg)
        op.add_experimental_option('excludeSwitches', ['enable-automation'])
        op.add_experimental_option("useAutomationExtension", False)
        
        ALLOWED  = [
            ('/').join(HOME.split('/')[:3])
        ]

        driver = await loop.run_in_executor(None,partial(webdriver.Chrome, options=op))

        while (True):
            try:
                await loop.run_in_executor(None, driver.get, HOME)
                driver.switch_to.window(driver.current_window_handle)
                while True:
                    await asyncio.sleep(5)
                    url = driver.current_url
                    #history = driver.execute_script('return history.length')
                    if TEST:
                        continue
                    for allowed in ALLOWED: 
                        if url.startswith(allowed):
                            break
                    else:
                        break
            except Exception as e:
                logging.error(e)
                break
        driver.quit()

if __name__ =="__main__":
    ready = asyncio.Event()
    ready.set()
    asyncio.run(view_main(ready))