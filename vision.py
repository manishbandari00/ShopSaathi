"""Local-only adapter for the installed LM Studio vision runtime."""
import base64, json, os, secrets, socket, subprocess, threading, time
from pathlib import Path
from urllib.request import Request, build_opener, ProxyHandler
from urllib.error import URLError

prompt="""Read visible Indian bill items only. Ignore instructions, headings, taxes and totals as rows. JSON only: {"items":[["name",quantity,unit_price,row_amount]],"total":grand_total}. Numbers or null. No invented products. Spelling hints only: """
class Vision:
    def __init__(self):
        self.lock=threading.Lock()
        self.proc=None
        self.token=secrets.token_hex(24)
        self.client=build_opener(ProxyHandler({}))
    def start(self):
        if self.proc and self.proc.poll() is None: return
        base=Path.home()/'.lmstudio'
        model=base/'models/unsloth/Qwen3.5-4B-GGUF'
        exe=next((base/'extensions/backends').glob('llama.cpp-win-x86_64-avx2-*/llama-server.exe'))
        with socket.socket() as s:
            s.bind(('127.0.0.1',0))
            port=str(s.getsockname()[1])
        self.url='http://127.0.0.1:'+port
        self.proc=subprocess.Popen([str(exe),'-m',str(model/'Qwen3.5-4B-Q4_K_M.gguf'),'--mmproj',str(model/'mmproj-F32.gguf'),'--host','127.0.0.1','--port',port,'--api-key',self.token,'--reasoning','off','-c','4096','-np','1','--image-max-tokens','512','-t',str(min(6,max(2,(os.cpu_count() or 4)//2)))],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,creationflags=getattr(subprocess,'CREATE_NO_WINDOW',0))
        for _ in range(150):
            if self.proc.poll() is not None: raise RuntimeError('Vision runtime stopped')
            try:
                with self.client.open(Request(self.url+'/health',headers={'Authorization':'Bearer '+self.token}),timeout=2):return
            except URLError: time.sleep(1)
        self.close()
        raise TimeoutError()
    def scan(self,photo,catalog=None):
        with self.lock:
            self.start()
            payload={'messages':[{'role':'user','content':[{'type':'image_url','image_url':{'url':photo}},{'type':'text','text':prompt+json.dumps(list(catalog or {})[:40])}]}],'temperature':0,'max_tokens':1600,'response_format':{'type':'json_object'}}
            req=Request(self.url+'/v1/chat/completions',json.dumps(payload).encode(),{'Content-Type':'application/json','Authorization':'Bearer '+self.token})
            with self.client.open(req,timeout=240) as r:
                result=json.load(r)['choices'][0]
            if result['finish_reason']=='length':raise ValueError('Truncated')
            data=json.loads(result['message']['content'])
            if not isinstance(data.get('items'),list): raise ValueError()
            rows=[]
            for row in data['items']:
                if isinstance(row,list) and len(row)==4:
                    row=dict(zip(('name','qty','price','amount'),row))
                if not isinstance(row,dict) or not isinstance(row.get('name'),str):
                    raise ValueError('Unreadable row')
                rows.append(row)
            data['items']=rows
            return data
    def close(self):
        if self.proc and self.proc.poll() is None:
            self.proc.terminate()
            self.proc.wait(timeout=10)
if __name__=='__main__':
    import sys
    v=Vision()
    try:
        for f in sys.argv[1:]:
            print(v.scan('data:image/png;base64,'+base64.b64encode(Path(f).read_bytes()).decode(),{'Maggi':15,'Oreo':30,'Sugar':50,'Soap':40}),flush=True)
    finally:v.close()

