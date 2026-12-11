import csv, json, re
from pathlib import Path
from datetime import datetime, timezone
from zoneinfo import ZoneInfo
tz=ZoneInfo('America/Los_Angeles')
now=datetime(2026,12,7,4,30,tzinfo=timezone.utc)  # fetch time approx
rows=list(csv.DictReader(open('urls.csv',encoding='utf-8-sig')))
out=[]
for r in rows:
    vid=r['url'].rstrip('/').split('/')[-1]
    d=json.loads(Path(f'raw/{vid}.json').read_text())
    rec=dict(query=r['query'],video_id=vid,url=r['url'],handle=r['handle'],csv_title=r['title'])
    if d.get('code')!=0:
        rec.update(status='抓取失败: '+str(d.get('msg')))
        out.append(rec); continue
    x=d['data']
    ct=x.get('create_time')
    dt=datetime.fromtimestamp(ct,timezone.utc)
    days=max((now-dt).total_seconds()/86400,0.5)
    pc=x.get('play_count') or 0
    # product anchors
    prod='';brand=''
    for a in x.get('anchors') or []:
        try:
            ex=json.loads(a.get('extra') or '[]')
            for it in ex:
                inner=it.get('extra')
                inner=json.loads(inner) if isinstance(inner,str) else inner
                if isinstance(inner,dict) and inner.get('title'):
                    prod+=inner['title'][:90]+f" (pid {inner.get('product_id')}) | "
        except Exception as e: pass
    tags=' '.join(re.findall(r'#\w+',x.get('title') or ''))
    ae=x.get('anchors_extras') or ''
    rec.update(status='ok',author=(x.get('author') or {}).get('unique_id'),nickname=(x.get('author') or {}).get('nickname'),
      post_date_pt=dt.astimezone(tz).strftime('%Y-%m-%d'),days_since=round(days,1),duration_s=x.get('duration'),
      views=pc,likes=x.get('digg_count'),comments=x.get('comment_count'),shares=x.get('share_count'),saves=x.get('collect_count'),
      like_rate_pct=round(100*x.get('digg_count')/pc,2) if pc else '',
      save_rate_pct=round(100*x.get('collect_count')/pc,2) if pc else '',
      comment_rate_pct=round(100*x.get('comment_count')/pc,3) if pc else '',
      share_rate_pct=round(100*x.get('share_count')/pc,3) if pc else '',
      views_per_day=round(pc/days),
      is_ad=x.get('is_ad'),is_ec_video=('"is_ec_video":1' in ae),has_product_anchor=bool(prod),linked_product=prod.strip(' |'),
      music=(x.get('music_info') or {}).get('title'),caption=(x.get('title') or '').replace('\n',' '),hashtags=tags)
    out.append(rec)
keys=['query','video_id','url','handle','status','nickname','post_date_pt','days_since','duration_s','views','likes','comments','shares','saves','like_rate_pct','save_rate_pct','comment_rate_pct','share_rate_pct','views_per_day','is_ad','is_ec_video','has_product_anchor','linked_product','music','hashtags','caption','csv_title']
with open('metrics.csv','w',newline='',encoding='utf-8-sig') as f:
    w=csv.DictWriter(f,fieldnames=keys,extrasaction='ignore'); w.writeheader(); w.writerows(out)
for o in sorted([o for o in out if o.get('status')=='ok'],key=lambda o:-o['views']):
    print(o['query'],o['video_id'],o['handle'],o['views'],o['likes'],o['saves'],o['like_rate_pct'],o['save_rate_pct'],o['views_per_day'],o['duration_s'],o['post_date_pt'],'AD' if o['is_ad'] else '','EC' if o['is_ec_video'] else '',('P' if o['has_product_anchor'] else ''))
