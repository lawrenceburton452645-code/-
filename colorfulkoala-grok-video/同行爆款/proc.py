import subprocess, json, wave, sys
from pathlib import Path
import numpy as np
from faster_whisper import WhisperModel
m=WhisperModel("small",device="cpu",compute_type="int8")
for d in sorted(Path('.').iterdir()):
    if not d.is_dir(): continue
    v=d/'video.mp4'
    dur=float(subprocess.check_output(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',str(v)]).decode())
    # hook sheet 0..3s every 0.5s
    subprocess.run(['ffmpeg','-y','-v','error','-i',str(v),'-t','3.2','-vf','fps=2,scale=270:480,tile=7x1',str(d/'hook_sheet.jpg')])
    # overview sheet: ~ 24 frames evenly
    step=max(dur/24,1.0)
    subprocess.run(['ffmpeg','-y','-v','error','-i',str(v),'-vf',f'fps=1/{step:.3f},scale=216:384,tile=8x3',str(d/'overview_sheet.jpg')])
    # per-second frames 
    (d/'frames').mkdir(exist_ok=True)
    subprocess.run(['ffmpeg','-y','-v','error','-i',str(v),'-vf','fps=1','-q:v','3',str(d/'frames'/'s_%03d.jpg')])
    subprocess.run(['ffmpeg','-y','-v','error','-i',str(v),'-vn','-ac','1','-ar','16000',str(d/'a.wav')])
    with wave.open(str(d/'a.wav')) as w:
        a=np.frombuffer(w.readframes(w.getnframes()),dtype=np.int16).astype(np.float32)/32768
    segs,info=m.transcribe(a,beam_size=5,vad_filter=False)
    out=[(round(s.start,1),round(s.end,1),s.text.strip()) for s in segs]
    (d/'transcript.json').write_text(json.dumps({'lang':info.language,'p':info.language_probability,'dur':dur,'segments':out},ensure_ascii=False,indent=1))
    print('=====',d.name,round(dur,1),info.language,round(info.language_probability,2)); 
    for o in out: print(o)
    sys.stdout.flush()
