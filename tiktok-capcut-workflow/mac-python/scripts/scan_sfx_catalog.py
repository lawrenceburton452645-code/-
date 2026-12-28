#!/usr/bin/env python3
"""扫描本地 CapCut / 剪映草稿中的短音效，生成分类音效目录。"""
from __future__ import annotations

import re
from pathlib import Path

import common as c


def main():
    p = c.Parser(__doc__)
    p.opt("output_path", "OutputPath", "输出目录文件，默认为工具目录下的 sfx_catalog.json", default="")
    p.opt("include_cache", "IncludeCache", "额外扫描 CapCut/剪映 Cache/music 中尚未被草稿引用的短音频", action="store_true")
    a = p.parse_args()

    roots = [c.drafts_root(a)] if a.drafts_root else [r for r in c.candidate_roots(a) if r.is_dir()]
    out = c.path_of(a.output_path) if a.output_path else c.KIT_ROOT / "sfx_catalog.json"
    catalog = {"pain": [], "payoff": [], "wow": []}
    seen = set()

    def add(name, path, duration):
        path = Path(path)
        if not path.is_file() or path.stat().st_size >= 400 * 1024:
            return
        key = str(path.resolve())
        if key in seen:
            return
        seen.add(key)
        name = name or path.stem
        entry = {"name": name, "path": c.posix(path), "durationUs": int(duration or 800000)}
        if re.search(r"错误|Wrong|buzz|fail|尖叫|error", name, re.I):
            catalog["pain"].append(entry)
        elif re.search(r"正确|Right|ding|pop|success", name, re.I):
            catalog["payoff"].append(entry)
        else:
            catalog["wow"].append(entry)

    for root in roots:
        for draft in sorted(root.iterdir()):
            if not draft.is_dir():
                continue
            dirs = [draft]
            tl = draft / "Timelines"
            if tl.is_dir():
                dirs.extend(sorted(d for d in tl.iterdir() if d.is_dir()))
            for d in dirs:
                f = c.content_path(d)
                if not f.is_file():
                    continue
                try:
                    dc = c.read_json(f)
                    for audio in (dc.get("materials") or {}).get("audios") or []:
                        if not audio or not audio.get("path"):
                            continue
                        name = audio.get("name") or ""
                        if re.search(r"vo_|voiceover", name, re.I):
                            continue
                        add(name, c.resolve_media(audio["path"], draft), audio.get("duration"))
                except (RuntimeError, OSError, ValueError, TypeError, AttributeError) as exc:
                    c.warn("跳过 {}：{}".format(f, exc))

    if a.include_cache:
        caches = []
        for root in roots:
            if root.parent.name == "Projects":
                caches.append(root.parent.parent / "Cache/music")
        if not a.drafts_root:
            home = Path.home()
            caches += [home / "Movies/CapCut/User Data/Cache/music",
                       home / "Movies/JianyingPro/User Data/Cache/music"]
        for cache in c.unique(caches):
            if not cache.is_dir():
                continue
            for f in sorted(cache.rglob("*")):
                if not f.is_file() or f.suffix.lower() not in (".mp3", ".wav", ".m4a", ".aac", ".flac", ".ogg"):
                    continue
                if f.stat().st_size >= 400 * 1024 or str(f.resolve()) in seen:
                    continue
                if re.search(r"vo_|voiceover", f.name, re.I):
                    continue
                try:
                    duration = int(round(c.probe(f)["duration"] * 1000000))
                    if 0 < duration <= 10000000:
                        add(f.stem, f, duration)
                except RuntimeError as exc:
                    c.warn(str(exc))

    c.write_json(out, catalog)
    print("SFX CATALOG UPDATED: pain={}, payoff={}, wow={} -> {}".format(
        len(catalog["pain"]), len(catalog["payoff"]), len(catalog["wow"]), out))


if __name__ == "__main__":
    c.run_main(main)
