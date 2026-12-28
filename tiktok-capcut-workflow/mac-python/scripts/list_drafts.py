#!/usr/bin/env python3
"""列出 CapCut / 剪映草稿，或查看指定草稿的全部时间线。"""
from __future__ import annotations

from datetime import datetime, timedelta, timezone

import common as c


def summary(dc):
    return ", ".join("{}({})".format(t.get("type"), len(t.get("segments") or [])) for t in dc.get("tracks") or [])


def main():
    p = c.Parser(__doc__)
    p.opt("draft_name", "DraftName", "草稿名称；省略则列出全部草稿", default="")
    a = p.parse_args()
    if not a.draft_name.strip():
        root = c.drafts_root(a)
        print("CapCut Drafts Root: {}".format(root))
        dirs = sorted((d for d in root.iterdir() if d.is_dir()), key=lambda d: d.stat().st_mtime, reverse=True)
        tz = timezone(timedelta(hours=8))
        for d in dirs:
            duration = "?"
            f = c.content_path(d)
            if f.is_file():
                try:
                    duration = "{:.2f}s".format(float(c.read_json(f).get("duration") or 0) / 1000000.0)
                except (RuntimeError, OSError, ValueError):
                    duration = "无法读取（可能已加密）"
            modified = datetime.fromtimestamp(d.stat().st_mtime, tz).strftime("%Y-%m-%d %H:%M:%S")
            print("- {} | dur={} | modified={} (北京时间)".format(d.name, duration, modified))
        return

    _, draft = c.get_draft(a, a.draft_name)
    project = draft / "Timelines/project.json"
    if project.is_file():
        proj = c.read_json(project)
        print("Draft: {} (Main Timeline: {})".format(a.draft_name, proj.get("main_timeline_id")))
        for tl in proj.get("timelines") or []:
            if tl.get("is_marked_delete"):
                continue
            f = c.content_path(draft / "Timelines" / c.safe_name(tl["id"]))
            if f.is_file():
                try:
                    dc = c.read_json(f)
                except RuntimeError as exc:
                    print("  * {} | id={} | {}".format(tl.get("name"), tl["id"], exc))
                    continue
                print("  * {} | id={} | dur={}s | tracks: {}".format(
                    tl.get("name"), tl["id"], round(float(dc.get("duration") or 0) / 1000000.0, 3), summary(dc)))
    else:
        dc = c.read_json(c.require_file(c.content_path(draft), "草稿内容"))
        print("Draft: {} | dur={}s | tracks: {}".format(
            a.draft_name, round(float(dc.get("duration") or 0) / 1000000.0, 3), summary(dc)))


if __name__ == "__main__":
    c.run_main(main)
