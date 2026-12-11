import json, urllib.request, urllib.parse, time, subprocess
from pathlib import Path
ids="""7706625899994696992 7517337272388308254 7419330833481321761 7692452433640869150 7697666383991164191 7714653605315218727 7692972789459946783 7694267321111710978 7712340912331820318 7710808624364309791 7713860001017629982 7711565389196578061 7706997430096629006 7714089563932626190 7707126664739769614 7579050132944014605""".split()
ua="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36"
import csv
urls={r['url'].rstrip('/').split('/')[-1]:r['url'] for r in csv.DictReader(open('urls.csv',encoding='utf-8-sig'))}
for vid in ids:
    d=Path(f'videos/{vid}'); d.mkdir(parents=True,exist_ok=True)
    f=d/'video.mp4'
    if f.exists() and f.stat().st_size>10000: continue
    ok=False
    for attempt in range(3):
        try:
            raw=json.loads(Path(f'raw/{vid}.json').read_text())['data'] if attempt==0 else json.loads(urllib.request.urlopen(urllib.request.Request("https://www.tikwm.com/api/?hd=1&url="+urllib.parse.quote(urls[vid],safe=''),headers={"User-Agent":ua}),timeout=40).read())['data']
            u=raw.get('hdplay') or raw.get('play')
            f.write_bytes(urllib.request.urlopen(urllib.request.Request(u,headers={"User-Agent":ua,"Referer":"https://www.tikwm.com/"}),timeout=120).read())
            ok=True;break
        except Exception as e:
            print(vid,'retry',attempt,e); time.sleep(2)
    print(vid,ok,f.stat().st_size if f.exists() else 0)
    time.sleep(1.2)
