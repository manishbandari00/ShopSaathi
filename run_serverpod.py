"""Local development fallback for Windows environments without Unix socket support."""
from pathlib import Path
import threading, scanner_worker
import os, secrets, subprocess, socket
project=Path(__file__).resolve().parent
server=project/'shopsaathi_server'
os.chdir(server)
area=server/'.serverpod'
area.mkdir(exist_ok=True)
pg=area/'pg-bin'/'bin'
if not (pg/'pg_ctl.exe').exists():
    pg=project.parent/'work/tooldata/serverpod/Cache/pg-binaries/16.13.0-r2/windows-x64/bin'
if not (pg/'pg_ctl.exe').exists():raise SystemExit('Use serverpod start on a normal App Studio installation.')
for port in (8080,8081,8082):
    with socket.socket() as probe:
        probe.settimeout(.5)
        if probe.connect_ex(('127.0.0.1',port))==0:
            raise SystemExit(f'Port {port} is in use. If ShopSaathi is already running, stop the previous launcher with Ctrl+C before restarting.')
data=area/'shop-local'
pwfile=area/'local-db-password'
if not data.exists():
    pwfile.write_text(secrets.token_hex(24))
    subprocess.run([pg/'initdb.exe','-U','postgres','--auth=scram-sha-256','--pwfile='+str(pwfile),'--locale=C','--encoding=UTF8','-D',data],check=True)
env=os.environ.copy()
env.update(SERVERPOD_DATABASE_HOST='127.0.0.1',SERVERPOD_DATABASE_DATA_PATH=' ',SERVERPOD_DATABASE_PORT='18766',SERVERPOD_DATABASE_NAME='shopsaathi',SERVERPOD_DATABASE_PASSWORD=pwfile.read_text())
ctl=[pg/'pg_ctl.exe','-D',data]
started_here = subprocess.run(ctl+['status'],stdout=subprocess.DEVNULL).returncode != 0
if started_here:
    subprocess.run(ctl+['-l',area/'localpg.log','-o','-h 127.0.0.1 -p 18766','-w','start'],check=True)
try:
    args=['-h','127.0.0.1','-p','18766','-U','postgres']
    pg_env=dict(env,PGPASSWORD=pwfile.read_text())
    if not (data/'shop-ready').exists():
        subprocess.run([pg/'createdb.exe',*args,'shopsaathi'],env=pg_env,check=True)
        (data/'shop-ready').touch()
    dart=Path.home()/'develop/flutter/bin/cache/dart-sdk/bin/dart.exe'
    print('Open http://localhost:8082 when Serverpod starts. Leave this terminal open.',flush=True)
    env['SHOP_LOCAL_WORKER']=secrets.token_urlsafe(33)
    stop=threading.Event()
    worker=threading.Thread(target=scanner_worker.run,args=(env['SHOP_LOCAL_WORKER'],stop),daemon=True)
    worker.start()
    subprocess.run([dart,'--suppress-analytics','run','bin/main.dart','--apply-migrations'],env=env,check=True)
except KeyboardInterrupt: pass
finally:
    if 'stop' in globals():
        stop.set()
        worker.join(timeout=5)
    if started_here: subprocess.run(ctl+['-m','fast','-w','stop'])
