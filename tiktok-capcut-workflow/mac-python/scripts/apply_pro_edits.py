#!/usr/bin/env python3
"""按剪辑计划删除重复片段、保持音调变速、添加缩放关键帧并轮换本地音效。"""
from __future__ import annotations

import os
import shutil
import time
from pathlib import Path

import common as c
from capcut_schema import build


def bezier_scale_keyframes(zoom, seg_dur):
    from_val = float(zoom["from"]) if zoom.get("from") is not None else 1.0
    to_val = float(zoom["to"]) if zoom.get("to") is not None else 1.16
    t0 = int(round(float(zoom["startOffsetSec"]) * 1000000)) if zoom.get("startOffsetSec") is not None else 0
    t1 = int(round(float(zoom["endOffsetSec"]) * 1000000)) if zoom.get("endOffsetSec") is not None else min(seg_dur, t0 + 900000)
    t0 = max(0, min(t0, seg_dur))
    t1 = max(t0 + 150000, min(t1, seg_dur))

    result = []
    for prop in ("KFTypeScaleX", "KFTypeScaleY"):
        kfs = []

        def add(t, value):
            # 原脚本实际写入 curveType="Line"，同时保留左右控制点；此处保持相同数据结构。
            kfs.append({
                "curveType": "Line", "graphID": "", "id": c.guid(), "string_value": "",
                "left_control": {"x": -0.33, "y": 0.0},
                "right_control": {"x": 0.33, "y": 0.0},
                "time_offset": int(t), "values": [value],
            })

        if t0 > 0:
            add(0, from_val)
        add(t0, from_val)
        add(t1, to_val)
        if zoom.get("holdUntilSec") is not None:
            hold = min(seg_dur, int(round(float(zoom["holdUntilSec"]) * 1000000)))
            if hold > t1:
                add(hold, to_val)
        if zoom.get("returnOffsetSec") is not None:
            end = min(seg_dur, int(round(float(zoom["returnOffsetSec"]) * 1000000)))
            if end > kfs[-1]["time_offset"]:
                add(end, from_val)
        result.append({"id": c.guid(), "keyframe_list": kfs, "material_id": "", "property_type": prop})
    return result


def parser():
    p = c.Parser(__doc__ + """
剪辑计划 JSON：
[{"timelineName":"01_...", "cuts":[
  {"start":0.2,"end":4.5,"speed":1.0,
   "zoom":{"from":1.0,"to":1.18,"startOffsetSec":0.0,"endOffsetSec":1.2,
           "holdUntilSec":1.8,"returnOffsetSec":2.6}}],
  "sfx":[{"timeSec":2.4,"category":"pain","volume":0.30}]}]
cuts 的 start/end 是源素材时间；zoom 和 sfx 使用剪辑后的时间。
未列入 cuts 的重复或失误片段会被删除。
""")
    p.opt("draft_name", "DraftName", "要编辑的草稿名称", required=True)
    p.opt("edit_plan_json_path", "EditPlanJsonPath", "剪辑计划 JSON", required=True)
    p.opt("sfx_catalog", "SfxCatalog", "音效目录 JSON，默认为工具目录下的 sfx_catalog.json", default="")
    p.opt("new_draft_name", "NewDraftName", "可选：先复制为这个新草稿，再编辑副本", default="")
    p.opt("dedupe_cuts", "DedupeCuts", "可选：跳过源时间范围完全相同的重复剪切", action="store_true")
    return p


def clone_for_edit(root, draft, new_name, a):
    dest = root / c.safe_name(new_name)
    if dest.exists() or dest.is_symlink():
        raise RuntimeError("目标草稿已存在，不会覆盖：{}".format(dest))
    idx_path = c.index_path(root, a)
    index = c.read_json(idx_path) if idx_path.is_file() else {"all_draft_store": []}
    meta = c.read_json(c.require_file(draft / "draft_meta_info.json", "草稿元数据"))

    def copy_file(src, dst):
        # 媒体使用硬链接；JSON 等可编辑文件必须独立复制。
        if Path(src).suffix.lower() in (".mp4", ".mov", ".m4a", ".mp3", ".wav", ".aac"):
            c.link_or_copy(src, dst)
        else:
            shutil.copy2(src, dst)
        return dst

    try:
        shutil.copytree(str(draft), str(dest), symlinks=True, copy_function=copy_file,
                        ignore=shutil.ignore_patterns(".locked", ".lock", "draft.locked"))
        new_id = c.guid()
        now = int(time.time() * 1000) * 1000
        old_prefix, new_prefix = c.posix(draft) + "/", c.posix(dest) + "/"

        def relocate(obj):
            if isinstance(obj, dict):
                return {k: relocate(v) for k, v in obj.items()}
            if isinstance(obj, list):
                return [relocate(v) for v in obj]
            if isinstance(obj, str) and obj.startswith(old_prefix):
                return new_prefix + obj[len(old_prefix):]
            return obj

        dirs = [dest]
        if (dest / "Timelines").is_dir():
            dirs += [d for d in (dest / "Timelines").iterdir() if d.is_dir()]
        for d in dirs:
            for name in ("draft_content.json", "draft_info.json"):
                p = d / name
                if p.is_file():
                    data = relocate(c.read_json(p))
                    c.write_text(p, c.dumps(data))
                    c.write_text(d / (name + ".bak"), c.dumps(data))
            primary = c.content_path(d)
            if primary.is_file() and (d / "template-2.tmp").is_file():
                c.write_text(d / "template-2.tmp", primary.read_text(encoding="utf-8"))

        meta = relocate(meta)
        meta.update(draft_id=new_id, draft_name=new_name, draft_fold_path=c.posix(dest),
                    draft_root_path=c.posix(root), tm_draft_create=now, tm_draft_modified=now)
        c.write_json(dest / "draft_meta_info.json", meta)
        entry = build("root_entry", root_path=c.posix(root), draft_name=new_name,
                      audio_size=meta.get("draft_timeline_materials_size", 0),
                      cover_path=c.posix(dest / "draft_cover.jpg") if (dest / "draft_cover.jpg").is_file() else "",
                      draft_path=c.posix(dest), json_file=c.posix(c.content_path(dest)),
                      draft_id=new_id, now=now, duration=meta.get("tm_duration", 0))
        if idx_path.is_file():
            shutil.copy2(str(idx_path), str(idx_path) + ".bak_agy")
        index["all_draft_store"] = [entry] + [
            e for e in index.get("all_draft_store") or []
            if e.get("draft_name") != new_name and e.get("draft_fold_path") != c.posix(dest)]
        c.write_json(idx_path, index)
    except BaseException:
        shutil.rmtree(str(dest), ignore_errors=True)
        raise
    return dest


def apply_plan(dc, plan, catalog, dedupe=False):
    materials = dc.setdefault("materials", {})
    cursor = int(dc.get("duration") or 0)
    cuts = plan.get("cuts") or []
    if cuts:
        vt = next((t for t in dc.get("tracks") or [] if t.get("type") == "video"), None)
        if not vt or not vt.get("segments"):
            raise RuntimeError("时间线没有视频轨道：{}".format(plan.get("timelineName")))
        template = vt["segments"][0]
        segments = []
        cursor = 0
        seen = set()
        arrays = ("speeds", "canvases", "sound_channel_mappings", "vocal_separations",
                  "placeholder_infos", "material_animations", "beats")
        for cut in cuts:
            start = int(round(float(cut["start"]) * 1000000))
            end = int(round(float(cut["end"]) * 1000000))
            if start < 0 or end <= start:
                raise RuntimeError("无效剪切范围：{} - {}".format(cut["start"], cut["end"]))
            speed = float(cut["speed"]) if cut.get("speed") is not None and float(cut["speed"]) > 0 else 1.0
            key = (start, end)
            if dedupe and key in seen:
                c.warn("跳过重复剪切：{} - {}".format(cut["start"], cut["end"]))
                continue
            seen.add(key)
            src_dur = end - start
            target_dur = int(round(src_dur / speed))
            seg = c.clone(template)
            if segments:
                seg["id"] = c.guid()
                refs = []
                for ref in template.get("extra_material_refs") or []:
                    cloned_id = ref
                    for name in arrays:
                        match = next((m for m in materials.get(name) or [] if m.get("id") == ref), None)
                        if match is not None:
                            copied = c.clone(match)
                            cloned_id = c.guid()
                            copied["id"] = cloned_id
                            if name == "speeds":
                                copied["speed"] = speed
                                copied["mode"] = 0
                            materials[name].append(copied)
                            break
                    refs.append(cloned_id)
                seg["extra_material_refs"] = refs
            else:
                for ref in seg.get("extra_material_refs") or []:
                    match = next((m for m in materials.get("speeds") or [] if m.get("id") == ref), None)
                    if match is not None:
                        match["speed"] = speed
                        match["mode"] = 0
            seg["speed"] = speed
            seg["is_tone_modify"] = True
            seg["source_timerange"]["start"] = start
            seg["source_timerange"]["duration"] = src_dur
            seg["target_timerange"]["start"] = cursor
            seg["target_timerange"]["duration"] = target_dur
            seg["volume"] = float(cut["volume"]) if cut.get("volume") is not None else 1.0
            seg["last_nonzero_volume"] = 1.0
            seg["common_keyframes"] = bezier_scale_keyframes(cut["zoom"], target_dur) if cut.get("zoom") is not None else []
            cursor += target_dur
            segments.append(seg)

        vt["segments"] = segments
        dc["duration"] = cursor
        for tr in dc.get("tracks") or []:
            if tr.get("type") == "audio":
                for seg in tr.get("segments") or []:
                    target = seg["target_timerange"]
                    if int(target["start"]) + int(target["duration"]) > cursor:
                        target["duration"] = max(0, cursor - int(target["start"]))
                        if seg.get("source_timerange") is not None:
                            seg["source_timerange"]["duration"] = target["duration"]

    sfx_segments = []
    counters = {}
    for ev in plan.get("sfx") or []:
        sfx_path, name, duration = None, "SFX", 800000
        if ev.get("path") and c.path_of(ev["path"]).exists():
            sfx_path = c.posix(c.path_of(ev["path"]))
            name = ev.get("name") or Path(sfx_path).stem
            if ev.get("durationUs"):
                duration = int(ev["durationUs"])
        elif ev.get("category") and catalog and ev["category"] in catalog:
            pool = catalog[ev["category"]] or []
            if isinstance(pool, dict):
                pool = [pool]
            if pool:
                category = ev["category"]
                if ev.get("index") is not None:
                    pick = int(ev["index"]) % len(pool)
                else:
                    counter = counters.get(category, 0)
                    pick = counter % len(pool)
                    counters[category] = counter + 1
                chosen = pool[pick]
                if c.path_of(chosen["path"]).exists():
                    sfx_path = c.posix(c.path_of(chosen["path"]))
                    name = chosen.get("name") or Path(sfx_path).stem
                    duration = int(chosen.get("durationUs") or 800000)
        if not sfx_path:
            c.warn("跳过不可用音效：{}".format(c.dumps(ev)))
            continue
        start = int(round(float(ev["timeSec"]) * 1000000))
        if start < 0:
            raise RuntimeError("音效时间不能小于 0。")
        if start >= cursor:
            c.warn("音效超出时间线末尾，已跳过：{}s".format(ev["timeSec"]))
            continue
        clip_dur = min(duration, cursor - start)
        volume = float(ev["volume"]) if ev.get("volume") is not None else 0.30
        aid = c.guid()
        refs = c.audio_extras(materials)
        if materials.get("audios") is None:
            materials["audios"] = []
        materials["audios"].append(build("sfx_material", audio_id=aid, audio_duration=duration,
                                         name=name, audio_path=sfx_path))
        sfx_segments.append(build(
            "sfx_segment", audio_id=aid, clip_duration=clip_dur, start=start, volume=volume,
            speed_id=refs[0], placeholder_id=refs[1], beats_id=refs[2], channel_id=refs[3], vocal_id=refs[4]))
    if sfx_segments:
        dc.setdefault("tracks", []).append(c.track("audio", sfx_segments))
    return cursor, len(sfx_segments)


def main():
    a = parser().parse_args()
    root, draft = c.get_draft(a, a.draft_name)
    plans = c.load_list(a.edit_plan_json_path, "剪辑计划")
    if not plans:
        raise RuntimeError("剪辑计划为空。")
    cat_path = c.path_of(a.sfx_catalog) if a.sfx_catalog else c.KIT_ROOT / "sfx_catalog.json"
    catalog = c.read_json(cat_path) if cat_path.is_file() else None
    if a.sfx_catalog and not cat_path.is_file():
        raise RuntimeError("音效目录不存在：{}".format(cat_path))

    if a.new_draft_name:
        draft = clone_for_edit(root, draft, a.new_draft_name, a)
    elif c.is_locked(draft):
        raise RuntimeError("草稿已被 CapCut 锁定：{}。请关闭草稿，或使用 --new-draft-name 创建副本。".format(draft))

    project = c.read_json(c.require_file(draft / "Timelines/project.json", "多时间线项目文件"))
    idx_path = c.index_path(root, a)
    index = c.read_json(idx_path) if idx_path.is_file() else None

    # 先计算全部时间线，全部成功后再写入。
    prepared = []
    current = {}
    for plan in plans:
        tl = next((t for t in project.get("timelines") or []
                   if t.get("name") == plan.get("timelineName") and not t.get("is_marked_delete")), None)
        if tl is None:
            raise RuntimeError("找不到时间线：{}".format(plan.get("timelineName")))
        d = draft / "Timelines" / c.safe_name(tl["id"])
        dc = current.get(tl["id"])
        if dc is None:
            dc = c.read_json(c.content_path(d))
        duration, count = apply_plan(dc, plan, catalog, a.dedupe_cuts)
        current[tl["id"]] = dc
        prepared.append((tl, d, c.clone(dc), duration, count))

    first_duration = prepared[0][3]
    for tl, d, dc, duration, count in prepared:
        formats = c.draft_format(d)
        c.write_content(d, dc, formats, template=(d / "template-2.tmp").exists())
        if tl["id"] == project.get("main_timeline_id"):
            c.write_content(draft, dc, c.draft_format(draft))
        vt = next((t for t in dc.get("tracks") or [] if t.get("type") == "video"), None)
        zooms = sum(1 for s in (vt or {}).get("segments") or [] if s.get("common_keyframes"))
        print("PRO EDIT OK: {} | dur={}s | zoom_segs={} | sfx={}".format(
            tl["name"], round(duration / 1000000.0, 2), zooms, count))

    main_id = project.get("main_timeline_id")
    if main_id in current:
        duration = int(current[main_id]["duration"])
    else:
        duration = first_duration
    if index is not None:
        for entry in index.get("all_draft_store") or []:
            if entry.get("draft_name") == draft.name:
                entry["tm_duration"] = duration
        c.write_json(idx_path, index)
    meta_path = draft / "draft_meta_info.json"
    if meta_path.is_file():
        meta = c.read_json(meta_path)
        meta["tm_duration"] = duration
        c.write_json(meta_path, meta)
    if a.new_draft_name:
        print("NEW DRAFT: {}".format(draft))


if __name__ == "__main__":
    c.run_main(main)
