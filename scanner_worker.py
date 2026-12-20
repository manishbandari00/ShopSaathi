"""Pair with a single signed-in shop. Keep this process open for jury scans."""
import base64, getpass, hashlib, json, time
from urllib.parse import urlsplit
from urllib.request import Request, urlopen
from vision import Vision

def run(token=None, stop=None):
    local = token is not None
    server='http://127.0.0.1:8080' if local else input('Serverpod API URL [http://localhost:8080]: ').strip().rstrip('/') or 'http://localhost:8080'
    host=urlsplit(server)
    if host.scheme!='https' and not(host.scheme=='http' and host.hostname in ('localhost','127.0.0.1')):
        raise ValueError('HTTPS required for a remote server')
    token=token or getpass.getpass('Paste temporary pairing key from ShopSaathi (hidden): ').strip()
    if len(token)!=44: raise ValueError('Copy the full pairing key')
    ai=Vision()
    try:
        print('Loading Qwen once…',flush=True)
        ai.start()
        reply=''
        print('Model loaded. Connecting to shop…',flush=True)
        first=True
        while not (stop and stop.is_set()):
            req=Request(server+'/scanner/poll',json.dumps({'key':token,'reply':reply}).encode(),{'Content-Type':'application/json'})
            try:
                with urlopen(req,timeout=20) as res:
                    job=json.load(res)
                    if isinstance(job,str):job=json.loads(job)
            except (OSError,ValueError) as e:
                if local and first:
                    stop.wait(1)
                    continue
                print('Cannot reach scanner endpoint:',str(e)[:80],flush=True)
                time.sleep(5)
                continue
            if job.get('error'): print('Pairing expired. Generate a new key.');break
            if first:print('Ready. Keep this terminal open.',flush=True);first=False
            reply=''
            if 'photo' not in job:
                if local: stop.wait(0.45)
                else: time.sleep(3)
                continue
            print('Reading bill…',flush=True)
            try:
                start=time.monotonic()
                result=ai.scan(job['photo'],job['catalog'])
                print(f'Read in {time.monotonic()-start:.1f} seconds.',flush=True)
                result['hash']=hashlib.sha256(job['photo'].encode()).hexdigest()
            except Exception as exc:
                print('Scan failed:',type(exc).__name__)
                result={'error':'The laptop could not read this photo.'}
            reply=json.dumps({'job':job['job'],'result':result})
    finally:ai.close()

if __name__=='__main__':
    try:run()
    except KeyboardInterrupt:pass
