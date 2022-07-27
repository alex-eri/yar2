import asyncio
import aiosqlite
import aiosql
import aiohttp
from aiohttp import web
import datetime
import logging
import os
import sqlite3
import json
from pathlib import Path
import hashlib
import jwt
import time
#import sensors #PySensors
import secrets
from functools import partial
import shlex

routes = web.RouteTableDef()
SECRET = secrets.token_hex(21)

import codecs
import subprocess
import uuid
import traceback
import atm.sber.web
import atm.cashcode.web
# import gi
# gi.require_version('Gst', '1.0')
# from gi.repository import Gst
# Gst.init(None)


def adapt_list(data):
    return json.dumps(data)

def convert_list(data):
    return json.loads(data)



async def atol_shift_close(kkt, params, op):
    data = {
        "uuid": str(uuid.uuid4()),
        "request": [
            {
            "type": op,
            "electronically": params.get('electronically', True)
            }
        ]
    }
    try:
        async with aiohttp.ClientSession(kkt['options'].get('url','http://localhost:16732/')) as session:
            async with session.post('/api/v2/requests', json=data) as resp:
                task = await resp.json()
    except aiohttp.client_exceptions.ClientConnectorError as e:
        task = {
            "error": {
                "code": -1,
                "description": "Ошибка"
            }
        }
    return task


async def shtrih_shift_close(kkt, params, op):
    import pyshtrih
    import pyshtrih.excepts
    device = pyshtrih.ShtrihAllCommands(kkt['options']['port'], baudrate=kkt['options']['baudrate'], timeout=None)
    device.connect()
    res = None
    try:
        if op == "openShift":
            res = device.open_shift()
        elif  op == "closeShift":
            res = device.z_report()
        task = {'raw': res.params, 'error': { 'code': res.params.get(pyshtrih.handlers.commands.ERROR_CODE_STR) } }
    except pyshtrih.excepts.Error as e:
        task = {'error': { 'code': e.code, 'description':  "{}: {}".format(e.cmd_name, e.code_desc) }}
    return task


@routes.post('/api/shift/{op}')
async def shiftclose(request):
    op = request.match_info.get('op') # openShift, closeShift, reportX
    params = await request.json()
    if list(filter( lambda x: x['type'] == 'fiscal' and  x['driver'] == 'atolkkt',  request.app.peripheral)):
        kkt = next(filter( lambda x: x['type'] == 'fiscal' and x['driver'] == 'atolkkt',  request.app.peripheral))
        task = await atol_shift_close(kkt, params, op)
    elif list(filter( lambda x: x['type'] == 'fiscal' and  x['driver'] == 'pyshtrih',  request.app.peripheral)):
        kkt = next(filter( lambda x: x['type'] == 'fiscal' and  x['driver'] == 'pyshtrih',  request.app.peripheral))
        task = await shtrih_shift_close(kkt, params, op)
    return web.json_response(task)


@routes.post('/api/receipt/order')
async def receiptorder(request):
    order = await  request.json()
    kkt = next(filter( lambda x: x['type']=='printer' and x['driver'] == 'atolkkt',  request.app.peripheral))

    preItems = [
            {
                'type':'text',
                'text': str(e['count']) + ' * ' +e['title'] + '/'.join([' '] + e.get('option',[])),
                'wrap': 'chars',
                'alignment': 'left'
            } for e in order['goods']
        ]
    preItems.insert(0,
            {
                'type':'text',
                'text': f'Заказ № {order.get("id")}',
                "alignment": "center"
            }
        )

    data = {
        "uuid": str(uuid.uuid4()),
        "request":  
            [{
                "type": "nonFiscal",
                "items": preItems
            }]
    }
    try:
        async with aiohttp.ClientSession(kkt['options'].get('url','http://localhost:16732/')) as session:
            async with session.post('/api/v2/requests', json=data) as resp:
                task = await resp.json()
    except aiohttp.client_exceptions.ClientConnectorError as e:
        task = {
            "error": {
                "code": -1,
                "description": "Ошибка"
            }
        }
    return web.json_response(task)
    

async def atol_sell(kkt, order):

    def paymentObject(e):
        if e['good_type'] in ['weight', 'piece']: return 'commodity'
        if e['good_type'] in ['service']: return 'service'
        return ''

    def is_piece(e):
        return e['good_type'] in ['service', 'piece']

    items = [
        {
            'tax': {'type': 'none'},
            'type':'position',
            'name': e['title'] + '/'.join([' '] + e.get('option',[])),
            "quantity": e['count'],
            "amount": e['count']*e['price'],
            'price': e['price'],
            'piece': is_piece(e)
        } for e in order['goods']
    ]

    def ptype(text):
        d={
            "cash":0,
            "electronicaly":1,
            "prepaid":2,
            "credit":3,
            "credir":3
        }
        return str(d.get(text,4))
        
    payments = [
        {
            'type': ptype(p['type']),
            'sum': p['ammount']
        } for p in order['payments'] if p.get('ammount')
    ]

    receipt = {
        'type': 'sell',
        'items': items,
        'payments': payments
    }
    id =  str(uuid.uuid4())
    data = {
        "uuid": id,
        "request": [receipt] 
    }
    results=[]
    try:
        async with aiohttp.ClientSession(kkt['options'].get('url','http://localhost:16732/')) as session:
            async with session.post('/api/v2/requests', json=data) as resp:
                task = await resp.json()
    except aiohttp.client_exceptions.ClientConnectorError as e:
        task = {
            "error": {
                "code": -1,
                "description": "Ошибка"
            }
        }
    return task

#02 3C 80 01 00 00 00 E8 03 00 00 00 64 00 00 00 00 01 00 00 00 00 C1 F3 EB EA E0 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 E0 

async def shtrih_sell(kkt, order, retry=1):
    import pyshtrih
    import functools
    try:
        device = pyshtrih.ShtrihAllCommands(kkt['options']['port'], baudrate=kkt['options']['baudrate'], timeout=None)
        device.connect()
        try:
            res = device.cancel_check()
            logging.info('check %s', res)
        except:
            pass
        items = [
            {
                'name': e['title'] + '/'.join([' '] + e.get('option',[])),
                "quantity": e['count'],
                'price': e['price'],
                'good_type': e['good_type']
            } for e in order['goods']
        ]

        for item in items:
            i = [item['name'], item['quantity'] * 1000000, item['price'] * 100]
            if item['good_type'] in ['service']:
                subject = 4
            else:
                subject = 1
            logging.info('item %s', i)
            ro = device.operation_v2(1, i, subject=subject, method=4)
            logging.info('operation_v2 %s', ro)

        payments = [
            {
                'type': p['type'],
                'sum': p['ammount']
            } for p in order['payments'] if p.get('ammount')
        ]

        logging.info('payments %s', payments)
        cash = functools.reduce( lambda a,b: a+b['sum'], filter(lambda x: x['type'] in ['cash', 0], payments), 0)
        electronicaly = functools.reduce( lambda a,b: a+b['sum'], filter(lambda x: x['type'] == 'electronicaly', payments), 0)

        logging.info('payments %s', [cash, electronicaly])
        res = device.close_check(cash*100, payment_type2=electronicaly*100)
        logging.info('check %s', res)
        task = {'raw': res.params, 'error': { 'code':  res.params.get(pyshtrih.handlers.commands.ERROR_CODE_STR)  } }

    except pyshtrih.excepts.Error as e:
        task = {'error': { 'code': e.code, 'description':  "{}: {}".format(e.cmd_name, e.code_desc) }}
        logging.error(task)
        if retry:
            task2 = await shtrih_sell(kkt,order,retry=retry-1)
            task2['retry'] = task
            task = task2
    except Exception as e:
        task = {'error': { 'code': -1, 'description':  repr(e) }}
        logging.error(task)



    return task    

@routes.post('/api/receipt/sell')
async def receiptsell(request):
    order = await  request.json()
    if list(filter( lambda x:x['type'] == 'fiscal' and x['driver'] == 'atolkkt',  request.app.peripheral)):
        kkt = next(filter( lambda x:x['type'] == 'fiscal' and x['driver'] == 'atolkkt',  request.app.peripheral))
        task = await atol_sell(kkt, order)
    elif list(filter( lambda x:x['type'] == 'fiscal' and x['driver'] == 'pyshtrih',  request.app.peripheral)):
        kkt = next(filter( lambda x:x['type'] == 'fiscal' and x['driver'] == 'pyshtrih',  request.app.peripheral))
        task = await shtrih_sell(kkt, order)
    return web.json_response(task)




@routes.get('/api/receipt/status/{id}')
async def receiptsell(request):
    id = request.match_info.get('id')
    async with aiohttp.ClientSession('http://localhost:16732/') as session:
        async with session.get('/api/v2/requests/'+id) as resp:
            return web.json_response( await resp.json())



@routes.post('/api/hardware/serial')
async def hardware(request):
    data = await request.json()
    await request.app.queries.hardware_insert(request.app.db, **data)
    hid = await request.app.queries.hardware_serial(request.app.db, **data)
    await request.app.queries.frame_insert(request.app.db, id=hid)
    asyncio.create_task(request.app.db.commit())
    return web.json_response(hid)

@routes.post('/api/auth/change')
async def changepass(request):
    data = await request.json()
    uid = None
    data['password'] = hashlib.sha1(data['password'].encode()).hexdigest()
    uid = await request.app.queries.check_auth(request.app.db, **data)
    if not uid:
        raise web.HTTPUnauthorized()
    newdata = {
        'id': uid,
        'username': data['newusername'],
        'password': hashlib.sha1(data['newpassword1'].encode()).hexdigest()
    }
    uid = await request.app.queries.change_auth(request.app.db, **newdata)
    asyncio.create_task(request.app.db.commit())
    return web.json_response(uid)


@routes.post('/api/auth/login')
async def login(request):
    try:
        data = await request.json()
        uid = None
        if 'username' in data.keys():
            data['password'] = hashlib.sha1(data['password'].encode()).hexdigest()
            uid = await request.app.queries.check_auth(request.app.db, **data)
        else:
            jwt_data = jwt.decode(data['refresh_token'], SECRET, algorithms=["HS256"])
            uid = jwt_data['uid']
        if not uid:
            raise web.HTTPUnauthorized()
        exp1 = time.time() + 1800
        exp2 = time.time() + 60 * 60 * 24 * 30
        token1 = jwt.encode({"exp": exp1, 'uid': uid}, SECRET, algorithm="HS256")
        token2 = jwt.encode({"exp": exp2, 'uid': uid}, SECRET, algorithm="HS256")
        resp = {'token': token1, 'refresh_token': token2}
        return web.json_response(resp)
    except Exception as e:
        resp={'error': repr(e)}
        return web.json_response(resp, status=401)

@routes.post('/api/auth/logout')
async def logout(request):
    resp = {}
    return web.json_response(resp)

@routes.get('/api/auth/user')
async def user(request):
    try:
        tok = request.headers['Authorization'].split()[-1]
        jwt_data = jwt.decode(tok, SECRET, algorithms=["HS256"])
        uid = jwt_data['uid']
        resp = await request.app.queries.user_get(request.app.db, id=uid)
        return web.json_response({'user':dict(resp)})
    except Exception as e:
        logging.error(e)
        raise web.HTTPUnauthorized()


async def recode_video(filename, content_type):
    if "image" in content_type:
        cmd = (
            f'ffmpeg -hide_banner -err_detect ignore_err  -r 1/5 -i "{filename}" '
            ' -codec:v libx264 -vf "fps=25,format=yuv420p" '
            ' -f segment -preset fast -segment_format mpegts '
            ' -segment_list_type hls -segment_list stream.m3u8 '
            ' -segment_time 10 '
            ' frame%d.ts '
        )
    else:
        cmd = (
            f'ffmpeg -hide_banner -err_detect ignore_err -i "{filename}"'
            ' -r 24 -codec:v libx264  -codec:a aac -ac 2 -ar 48k '
            ' -f segment -preset fast -segment_format mpegts '
            ' -segment_list_type hls -segment_list stream.m3u8'
            ' -segment_time 10 -force_key_frames  "expr: gte(t, n_forced * 0.5)"'
            ' frame%d.ts'
        )
    os.chdir(filename.parent)
    logging.info(shlex.split(cmd))
    proc = await asyncio.create_subprocess_exec(*shlex.split(cmd))
    await proc.wait()
    os.remove(filename)


@routes.get('/video/playlist/{id}')
async def videoplaylist(request: web.Request):
    pk =  request.match_info.get('id')
    resp = await getattr(request.app.queries, 'videopage_get')(request.app.db, id=pk)

    m3u = ("#EXTM3U\n"
        "#EXT-X-VERSION:3\n"
        "#EXT-X-MEDIA-SEQUENCE:0\n"
        "#EXT-X-ALLOW-CACHE:YES\n")

    for item in resp['urls']:
        m3u += item['url'] + '\n'

    m3u += "#EXT-X-ENDLIST\n"

    return web.Response(text=m3u,content_type='application/x-mpegurl')



@routes.post('/upload/video')
async def videoupload(request: web.Request):
    reader = await request.multipart()
    field = await reader.next()
    filename = field.filename
    now = datetime.datetime.now()

    path = [str(x).zfill(2) for x in (now.year, now.month, now.day )]

    url = Path.home() / 'fsline' / 'uploads'/ 'video' / os.path.join(*path) / filename
    os.makedirs(url, exist_ok=True)
    url = url / filename

    with open(url, 'wb') as f:
        while True:
            chunk = await field.read_chunk()
            if not chunk:
                break
            f.write(chunk)
        streamurl = '/' + str(url.relative_to(Path.home() / 'fsline' ).parent / 'stream.m3u8')

        data = {
            "url" : streamurl,
            "path" : str(url.parent),
            "type" : "video"
        }

        db_id = await request.app.queries.upload_insert(request.app.db, **data)
        asyncio.create_task(request.app.db.commit())

        resp = {
            "id" : db_id,
            "fileName": filename,
            "uploaded": 1,
            "url": streamurl
        }
    asyncio.create_task(recode_video(url, field.headers.get(aiohttp.hdrs.CONTENT_TYPE)))
    return web.json_response(dict(resp))


@routes.post('/upload')
async def upload(request):
    """
    {"fileName":"mylogo-hi_svg.png","uploaded":1,"error":{"number":207,"message":"The uploaded file was renamed to \u0022mylogo-hi_svg.png\u0022."},"url":"https:\/\/ckeditor.com\/apps\/ckfinder\/userfiles\/files\/mylogo-hi_svg.png"}
    """
    reader = await request.multipart()
    field = await reader.next()
    filename = field.filename
    now = datetime.datetime.now()

    path = [str(x).zfill(2) for x in (now.year, now.month, now.day )]

    url = Path.home() / 'fsline' / 'uploads'/ os.path.join(*path)
    os.makedirs(url, exist_ok=True)
    url = url / filename

    with open(url, 'wb') as f:
        while True:
            chunk = await field.read_chunk()
            if not chunk:
                break
            f.write(chunk)

    data = {
        "url" : '/' + str(url.relative_to(Path.home() / 'fsline' )),
        "path" : str(url),
        "type" : None
    }

    db_id = await request.app.queries.upload_insert(request.app.db, **data)

    asyncio.create_task(request.app.db.commit())
    resp = {
        "id" : db_id,
        "fileName": filename,
        "uploaded": 1,
        "url": '/' + str(url.relative_to(Path.home() / 'fsline' ))
    }
    
    return web.json_response(dict(resp))


@routes.post('/api/{query}/{id}')
async def update(request):
    query = request.match_info['query']
    pk =  request.match_info.get('id')
    data = await request.json()
    if pk and pk.isdecimal():
        data['id']=int(pk)
    elif data.get('id'):
        pass
    else:
        data['id']=None
    if query+'_upsert' in request.app.queries.available_queries:
        resp = await getattr(request.app.queries, query+'_upsert')(request.app.db, **data)
        asyncio.create_task(request.app.db.commit())
        if type(resp) == sqlite3.Row:
            resp = dict(resp)
        return web.json_response(resp)
    elif {query+'_update', query+'_insert'}.issubset({*request.app.queries.available_queries}):
        pk = await getattr(request.app.queries, query+'_insert')(request.app.db, **data)
        if pk:
            data['id'] = pk
        resp = await getattr(request.app.queries, query+'_update')(request.app.db, **data)
        asyncio.create_task(request.app.db.commit())
        if type(resp) == sqlite3.Row:
            resp = dict(resp)
        return web.json_response(resp)
    else:
        raise web.HTTPBadRequest(text=query)



@routes.post('/api/{query}s')
async def update(request):
    query = request.match_info['query']
    datas = await request.json()

    if type(datas) != list:
        raise web.HTTPBadRequest(text=query)

    if query+'_upsert' in request.app.queries.available_queries:
        resps = []
        for data in datas:
            resp = await getattr(request.app.queries, query+'_upsert')(request.app.db, **data)
            asyncio.create_task(request.app.db.commit())
            if type(resp) == sqlite3.Row:
                resp = dict(resp)
            resps.append(resp)
        return web.json_response(resps)
    else:
        raise web.HTTPBadRequest(text=query)


@routes.get('/api/{query}s')
async def query_list(request):
    query = request.match_info['query']
    query += '_list'
    data = dict(request.query)
    if query in request.app.queries.available_queries:
        resp = await getattr(request.app.queries, query)(request.app.db, **data)
        return web.json_response([dict(r) for r in resp])
    else:
        raise web.HTTPBadRequest(text=query)


@routes.delete('/api/{query}/{id}')
async def remove_one(request):
    query = request.match_info['query']
    pk =  request.match_info.get('id')
    data = {}
    query+='_remove'
    data['id']=pk
    if query in request.app.queries.available_queries:
        resp = await getattr(request.app.queries, query)(request.app.db, **data)
        asyncio.create_task(request.app.db.commit())
        return web.json_response(resp)
    else:
        raise web.HTTPBadRequest(text=query)


@routes.get('/api/{query}/{id}')
async def query_one(request):
    query = request.match_info['query']
    pk =  request.match_info.get('id')
    data = {}
    query+='_get'
    data['id']=pk
    if query in request.app.queries.available_queries:
        resp = await getattr(request.app.queries, query)(request.app.db, **data)
        if resp is None:
            raise web.HTTPNotFound()
        if type(resp) == list:
            return web.json_response([dict(l) for l in resp])
        else:
            return web.json_response(dict(resp))
    else:
        raise web.HTTPBadRequest(text=query)

# ^-select one

pkg_path = Path(__file__).parent
static_dir_path = Path(__file__).parent /  Path('front/dist')


@routes.get('/{tail:.*}')
async def static_serve(request):
    try:
        relative_file_path = Path(request.path).relative_to('/')
        file_path = static_dir_path / relative_file_path
        if file_path.is_dir():
            file_path = static_dir_path / 'index.html'
        if not file_path.is_file():
            raise FileNotFoundError(file_path)
    except FileNotFoundError:
        file_path = static_dir_path / 'index.html'
    return web.FileResponse(file_path)

#static_serve.__middleware_version__ = 1

os.makedirs(Path.home() / 'fsline' / 'uploads',  exist_ok=True)

async def server_main(ready):
    aiosqlite.register_adapter(list, adapt_list)
    aiosqlite.register_adapter(dict, adapt_list)
    aiosqlite.register_converter("JSON", convert_list)
    stop = asyncio.Event()

    db = await aiosqlite.connect(Path.home() / 'fsline' / "fsline.sqlite", detect_types=sqlite3.PARSE_DECLTYPES)

    def dict_factory(cursor, row):
        d = {}
        for idx, col in enumerate(cursor.description):
            d[col[0]] = row[idx]
        return d

    db.row_factory = sqlite3.Row
    logging.debug("%s", (pkg_path))
    queries = aiosql.from_path(pkg_path / "sql/", "aiosqlite")

    for query in queries.available_queries:
        if query.startswith('create_table'):
            asyncio.create_task(getattr(queries, query)(db))

    app = web.Application() #middlewares=[static_middleware_factory])
    app.queries = queries
    app.db = db
    app.router.add_static('/uploads/', Path.home() / 'fsline' / 'uploads')

    hid = 1

    hardware_code = code(serial())
    hid = (await queries.hardware_serial(db, serial=hardware_code)) or hid
    logging.debug("%s", (hid))

    configs = await queries.peripheral_list(db, hid=hid)

    app.peripheral = configs

    app.add_routes(routes)

    for cfg in configs:
        logging.debug("DEVICE CONFIGURATION %s", str(dict(cfg)))
    try:
        for dev in configs:

            try:
                mod = __import__(dev['driver'], fromlist=('web',) )
                print('\n\n\n\n', mod)
                await mod.web.setup(app, dev['options'])
            except ImportError as e:
                logging.error('ImportError %s', e)
                logging.warning("Not supported: {}".format(dict(dev)))
            except AttributeError as e:
                logging.error('AttributeError %s', e)
                logging.warning("Not supported: {}".format(dict(dev)))
                
    except Exception as e:
        logging.error(traceback.format_exc())


    logging.debug("%s", '\n'.join(list(map(str, app.router.routes()))))

    logging.debug('\n\n\n\n')
    
    for resource in app.router.resources():
        print(resource)

    logging.debug('\n\n\n\n')

    runner = web.AppRunner(app)
    await runner.setup()
    site = web.TCPSite(runner, '0.0.0.0', 3001)
    await site.start()
    ready.set()
    logging.info('site started')
    await stop.wait()
    return stop, site

if __name__ == "__main__":

    logging.basicConfig(level=logging.DEBUG)
    asyncio.run(server_main(asyncio.Event()))
