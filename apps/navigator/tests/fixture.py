"""Loopback-only HTTPS, certificate rejection and browser feature fixtures."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import ssl
import threading
import io
import wave

buf = io.BytesIO()
with wave.open(buf, 'wb') as w:
    w.setparams((1, 2, 8000, 0, 'NONE', 'NONE'))
    w.writeframes(bytes(16000))

page = b"""<!doctype html><title>TESTING</title>
<style>#box { width: 112px; height: 10px }</style><div id="box"></div>
<script>
const check=(u,ok)=>new Promise((resolve,reject)=>{
 let x=new XMLHttpRequest(); x.open('GET',u);
 x.onload=()=> ok && x.status===200 ? resolve() : reject(Error('unexpected load'));
 x.onerror=()=> ok ? reject(Error('valid URL rejected')) : resolve();
 x.send();
});
let loaded=new Promise((resolve,reject)=>{
 let a=window.clip=new Audio();
 a.onloadeddata=()=>resolve(); a.onerror=()=>reject(Error('audio'));
 a.preload='auto'; a.src='/sample.wav'; a.load();
});
Promise.all([check('https://localhost:18443/check',true),
 check('https://127.0.0.1:18443/wronghost',false),
 check('https://localhost:18444/untrusted',false),loaded]).then(()=>{
 if(document.getElementById('box').offsetWidth!==112 ||
    !navigator.userAgent.includes('KousakaNavigator/35.1.0'))throw Error('css or UA');
 document.title='KIRINO-PASS';
}).catch(e=>document.title='FAILED '+e);
</script>"""


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        print(self.server.server_port, self.path, self.headers.get('User-Agent'), flush=True)
        data, mime = (page, 'text/html') if self.path == '/' else (b'ok', 'text/plain')
        if self.path == '/sample.wav':
            data, mime = buf.getvalue(), 'audio/wav'
        self.send_response(200)
        self.send_header('Content-Type', mime)
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Content-Length', str(len(data)))
        self.end_headers()
        self.wfile.write(data)


class Server(ThreadingHTTPServer):
    def get_request(self):
        raw, addr = super().get_request()
        try:
            return self.context.wrap_socket(raw, server_side=True), addr
        except ssl.SSLError as exc:
            print('TLS-REJECT', self.server_port, exc.reason, flush=True)
            raw.close()
            raise


for port, cert in [(18443, 'valid'), (18444, 'untrusted')]:
    server = Server(('127.0.0.1', port), Handler)
    server.context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    server.context.load_cert_chain(cert+'.crt', cert+'.key')
    threading.Thread(target=server.serve_forever, daemon=True).start()
Path('ready').touch()
threading.Event().wait()
