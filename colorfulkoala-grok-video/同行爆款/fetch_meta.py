import csv, json, time, urllib.parse, urllib.request, re
from pathlib import Path
from datetime import datetime, timezone
from zoneinfo import ZoneInfo
ua="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36"
rows=list(csv.DictReader(open('urls.csv',encoding='utf-8')))
out=[]
now=datetime.now(timezone.utc)
for r in rows:
    url=r['url']; vid=url.rstrip('/').split('/')[-1]
    f=Path('raw')/f'{vid}.json'
    if f.exists():
        d=json.loads(f.read_text())
    else:
        for attempt in range(4):
            try:
                req=urllib.request.Request("https://www.tikwm.com/api/?hd=1&url="+urllib.parse.quote(url,safe=''),headers={"User-Agent":ua})
                d=json.loads(urllib.request.urlopen(req,timeout=40).read())
                if d.get('code')==0: break
                time.sleep(2)
            except Exception as e:
                d={'code':-9,'msg':str(e)}; time.sleep(2)
        f.write_text(json.dumps(d,ensure_ascii=False))
        time.sleep(1.3)
    out.append((r,d))
    print(vid,d.get('code'),d.get('msg') if d.get('code')!=0 else (d['data'].get('play_count')))
