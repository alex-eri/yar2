from setuptools import setup
from distutils.extension import Extension
from Cython.Distutils import build_ext
from Cython.Build import cythonize
from glob import glob

import os, sys


#from distutils.command.build_ext import build_ext

from datetime import datetime

data_files=[]
package_data=[]

for path0 in ['front/dist/', 'sql/', 'extensions/']:
    for path1, dirs, files in os.walk(path0):
        if files:
            files1 =  [os.path.join(path1, f) for f in files]
            data_files.append((path1, files1))
            package_data.extend(files1)

os.system('pushd front;yarn generate --force-build --spa --modern;popd;')
os.system('rm -f dist/*')
os.system('tar cf dist/services.tar.gz -C services/ --group=root --owner=root .')

setup(
    name="FSLine",
    version="1." + datetime.now().strftime('%Y.%m.%d-%H%M'),

    install_requires=[
          "aiohttp", "selenium", "aiosqlite", "aiosql==3.3.1", "pyjwt>=2.1.0"
    ],
    packages=['fsline'],
    package_data={'fsline':package_data },
    #include_package_data=True,

#data_files=data_files,

    ext_modules = cythonize(
         "fsline/kiosk.pyx",
         compiler_directives={'language_level' : "3"}
    ),
    python_requires='>=3.6',
    entry_points={
        'console_scripts' : ['fsline = fsline.kiosk:main']
    }
)


# tar cf dist/services.tar.gz -C services/ --group=root --owner=root .
