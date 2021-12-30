
WSDL='http://1c83.centr-san.ru/stepanov/ws/EquipmentService.1cws?wsdl'
USER='eri'
PASSWORD='adsx'
DEVID='testtest'

WSDL='http://1c83.centr-san.ru/IS/ws/EquipmentService.1cws?wsdl'
USER='IT_RUSH'
PASSWORD='234210'
DEVID='testtest'

# from requests.auth import HTTPBasicAuth
# from requests import Session
# from zeep import Client, Plugin
# from zeep.transports import Transport
import lxml.etree
import glob
import logging
from suds.client import Client
from suds.xsd.doctor import ImportDoctor, Import
import os.path

# session = Session()
# session.auth = HTTPBasicAuth(USER, PASSWORD)

# client = Client(WSDL,  transport=Transport(session = session))

# for xsd in glob.glob('./*.xsd'):
#     client.wsdl.types.add_document_by_url(xsd)


# proxy = client.bind('EquipmentService','EquipmentServiceSoap12')
# proxy.Connect(DEVID)
# proxy.GetVersion(DEVID)
# price = proxy.GetPriceList(DEVID)

# pricexml = lxml.etree.fromstring(price.encode())

# pricedata = client.get_type(pricexml.tag).parse_xmlelement(pricexml, client.wsdl)

#WSDL='http://1c83.centr-san.ru/IS/ws/CustomerOrdersExchange.1cws?wsdl'

# class MyLoggingPlugin(Plugin):

#     def ingress(self, envelope, http_headers, operation):
#         print( lxml.etree.tostring(envelope, pretty_print=True))
#         return envelope, http_headers

#     def egress(self, envelope, http_headers, operation, binding_options):
#         print( lxml.etree.tostring(envelope, pretty_print=True))
#         return envelope, http_headers




# client = Client(WSDL,  transport=Transport(session = session), plugins=[MyLoggingPlugin()])


def importxsd(xsdfile):
    ns = lxml.etree.parse(xsdfile).getroot().get('targetNamespace')
    return Import(ns, location='file://' + os.path.abspath(xsdfile))


imps = [ importxsd(xsdfile) for xsdfile in glob.glob('./1c.xsd/*.xsd') ]

doctor = ImportDoctor(*imps)

logging.getLogger('suds.client').setLevel(logging.DEBUG)

client = Client(WSDL, username=USER, password=PASSWORD, doctor=doctor)

print(client)

client.service.Connect(DEVID)

price = client.service.GetPriceList(DEVID)