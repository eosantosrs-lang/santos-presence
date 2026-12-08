@echo off
setlocal
cd /d "%~dp0"
mkdir mirror-kit 2>nul
cd mirror-kit

powershell -NoProfile -Command ^
  "$c = @'"
import os,sys,time,zipfile
from urllib.parse import urljoin,urlparse
import requests
from bs4 import BeautifulSoup
P=['/robots.txt','/sitemap.xml','/.git/HEAD','/admin/','/.env','/server-status']
def crawl(b,n=100,d=.4):
 s=requests.Session();s.headers['User-Agent']='scan/1.0';seen,q,out=set(),[b],[]
 while q and len(seen)<n:
  u=q.pop(0)
  if u in seen:continue
  seen.add(u)
  try:r=s.get(u,timeout=8)
  except Exception as e:print('[ERR]',u,e);continue
  print(r.status_code,u)
  if r.status_code==200 and 'html' in r.headers.get('content-type',''):
   out.append((u,r.text))
   for a in BeautifulSoup(r.text,'html.parser').find_all('a',href=True):
    v=urljoin(u,a['href']).split('#')[0]
    if urlparse(v).netloc==urlparse(b).netloc and v not in seen:q.append(v)
  time.sleep(d)
 return out
def probe(b):
 s=requests.Session();s.headers['User-Agent']='scan/1.0'
 for p in P:
  u=urljoin(b,p)
  try:
   r=s.get(u,timeout=6,allow_redirects=False)
   if r.status_code in (200,301,302,403):print(r.status_code,u)
  except:pass
def save(b,pages,o):
 h=urlparse(b).netloc
 for u,t in pages:
  p=urlparse(u).path or '/index.html'
  if p.endswith('/'):p+='index.html'
  f=os.path.join(o,h,p.lstrip('/'));os.makedirs(os.path.dirname(f)or o,exist_ok=True);open(f,'w',encoding='utf-8').write(t)
if __name__=='__main__':
 b=sys.argv[1] if len(sys.argv)>1 else sys.exit('uso: python scan.py https://alvo')
 b=b if b.startswith('http') else 'https://'+b
 pages=crawl(b);print('--- probes ---');probe(b);save(b,pages,'mirror_out')
 with zipfile.ZipFile('mirror_out.zip','w',zipfile.ZIP_DEFLATED) as z:
  for r,_,fs in os.walk('mirror_out'):
   for x in fs:
    p=os.path.join(r,x);z.write(p,os.path.relpath(p,'.'))
 print('ok:',len(pages),'paginas -> mirror_out.zip')
'@; Set-Content -Path scan.py -Value $c -Encoding utf8"

echo.
echo instalando dependencias...
python -m pip install -q requests beautifulsoup4
if errorlevel 1 (
  echo [ERRO] Python ou pip nao encontrado. Instale Python 3.10+ e marque "Add to PATH".
  pause
  exit /b 1
)

echo.
echo pronto. Para rodar:
echo   python scan.py https://teusite.exemplo
echo.
cmd /k
