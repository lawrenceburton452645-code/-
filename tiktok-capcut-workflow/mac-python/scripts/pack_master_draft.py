#!/usr/bin/env python3
"""将多条时间线打包成一个可编辑的 CapCut 多时间线主草稿。"""
from __future__ import annotations

import argparse
import re
import shutil
import time
from pathlib import Path

import common as c
import create_draft_from_timeline as creator


def parser():
    p = c.Parser(__doc__ + """
清单 JSON 为数组，每项包含：
  tag, srcTl, newTl, audioPath（可选）, enSrtPath, zhSrtPath,
  titleText, titleDurationSec, styleTheme
""")
    p.opt("source_draft", "SourceDraft", "源草稿名称", required=True)
    p.opt("master_draft_name", "MasterDraftName", "新的主草稿名称", required=True)
    p.opt("manifest_json_path", "ManifestJsonPath", "打包清单 JSON", required=True)
    p.opt("sfx_volume", "SfxVolume", "保留的原有音效音量，默认 0.28", type=float, default=0.28)
    p.opt("mute_video_clips", "MuteVideoClips", "静音视频原声；默认保留原声", action="store_true")
    p.opt("normalize_audio", "NormalizeAudio", "将所有配音归一化为 -16 LUFS", action="store_true")
    return p


def manifest_file(value, manifest):
    if not value:
        return ""
    p = c.path_of(value)
    if not p.exists() and not Path(str(value)).expanduser().is_absolute():
        alternative = manifest.parent / str(value)
        if alternative.exists():
            return str(alternative)
    return str(p)


def main():
    a = parser().parse_args()
    root, src = c.get_draft(a, a.source_draft)
    master = root / c.safe_name(a.master_draft_name)
    if master.exists() or master.is_symlink():
        raise RuntimeError("目标草稿已存在，不会覆盖：{}".format(master))
    manifest = c.require_file(a.manifest_json_path, "打包清单")
    items = c.load_list(manifest, "打包清单")
    if not items:
        raise RuntimeError("打包清单为空。")

    tags, names = set(), set()
    for i, it in enumerate(items, 1):
        for key in ("tag", "srcTl", "newTl"):
            if not it.get(key):
                raise RuntimeError("清单第 {} 项缺少 {}".format(i, key))
        tag = c.safe_name(str(it["tag"]))
        if tag in tags:
            raise RuntimeError("清单中的 tag 重复：{}".format(tag))
        tags.add(tag)
        if it["newTl"] in names:
            raise RuntimeError("清单中的新时间线名称重复：{}".format(it["newTl"]))
        names.add(it["newTl"])
        c.read_json(c.select_timeline(src, it["srcTl"], required=True))
        for key in ("audioPath", "enSrtPath", "zhSrtPath"):
            if it.get(key):
                it[key] = str(c.require_file(manifest_file(it[key], manifest), key))

    idx = c.index_path(root, a)
    if idx.is_file():
        c.read_json(idx)

    def build_one(it, name, register):
        args = creator.parser().parse_args([
            "--source-draft", a.source_draft, "--new-draft-name", name,
            "--timeline-name", str(it["srcTl"]), "--preserve-existing-audio-tracks",
        ])
        args.drafts_root = a.drafts_root
        args.audio_path = it.get("audioPath") or ""
        args.srt_path = it.get("enSrtPath") or ""
        args.zh_srt_path = it.get("zhSrtPath") or ""
        args.title_text = it.get("titleText") or ""
        if it.get("titleDurationSec"):
            args.title_duration_sec = float(it["titleDurationSec"])
        if it.get("styleTheme"):
            theme = it["styleTheme"]
            if theme not in creator.THEMES:
                c.warn("未知配色主题 {}，使用 classic_dark。".format(theme))
                theme = "classic_dark"
            args.style_theme = theme
        args.mute_video_clips = a.mute_video_clips
        args.normalize_audio = bool(a.normalize_audio or it.get("normalizeAudio", False))
        return creator.create(args, root=root, register=register, quiet=True)

    resources = master / "Resources"
    timelines = master / "Timelines"
    temp_dirs = []
    created = False

    def patch(built, it, tid):
        directory = built["path"]
        dc = c.read_json(c.content_path(directory))
        dc["id"] = tid
        tag = str(it["tag"])
        vo_ids = set()
        if it.get("audioPath"):
            dest = resources / ("vo_" + tag + ".m4a")
            # 使用创建步骤转换后的音频，保留响度归一化结果。
            shutil.copy2(str(directory / "Resources/okge_voiceover.m4a"), str(dest))
            for audio in dc["materials"].get("audios") or []:
                if audio.get("id") == built["audio_id"]:
                    audio["path"] = c.posix(dest)
                    audio["name"] = dest.name
                    vo_ids.add(audio["id"])
            if not vo_ids:
                raise RuntimeError("找不到时间线 {} 的配音素材。".format(tag))
        for tr in dc.get("tracks") or []:
            if tr.get("type") == "audio":
                for seg in tr.get("segments") or []:
                    seg["volume"] = 1.0 if seg.get("material_id") in vo_ids else a.sfx_volume
        return c.dumps(dc)

    def write_timeline(tid, text, formats):
        d = timelines / tid
        c.write_content(d, text, formats)
        for f in ("attachment_editing.json", "attachment_pc_common.json", "draft.extra", "timeline_layout.json"):
            if (master / f).is_file():
                shutil.copy2(str(master / f), str(d / f))

    try:
        first = build_one(items[0], a.master_draft_name, True)
        created = True
        formats = first["formats"]
        for f in ("attachment_editing.json", "draft.extra", "performance_opt_info.json"):
            if (src / f).is_file():
                shutil.copy2(str(src / f), str(master / f))
        for f in src.iterdir():
            if f.is_file() and f.suffix.lower() == ".mp4":
                dest = master / f.name
                if not dest.exists():
                    c.link_or_copy(f, dest)
        for d in timelines.iterdir():
            if d.is_dir() and not d.is_symlink():
                shutil.rmtree(str(d))
            elif d.is_symlink():
                d.unlink()

        now = int(time.time() * 1000) * 1000
        entries = []
        for i, it in enumerate(items):
            if i == 0:
                built = first
            else:
                tmp_name = "_tmp_pack_{}_{}".format(it["tag"], c.guid()[:8])
                built = build_one(it, tmp_name, False)
                temp_dirs.append(built["path"])
                # 其他时间线可能引用不同的草稿内部缓存，补齐到主草稿。
                raw = c.content_path(built["path"]).read_text(encoding="utf-8")
                for rel in sorted(set(re.findall(r'##_draftpath_placeholder_[^#]+_##/([^"\\]+)', raw))):
                    sa, da = c.inside(built["path"], rel), c.inside(master, rel)
                    if not da.exists() and not da.is_symlink():
                        if sa.is_file():
                            c.link_or_copy(sa, da)
                        elif sa.is_dir():
                            da.parent.mkdir(parents=True, exist_ok=True)
                            da.symlink_to(sa.resolve(), target_is_directory=True)
            tid = c.guid()
            text = patch(built, it, tid)
            write_timeline(tid, text, formats)
            if i == 0:
                c.write_content(master, text, formats)
                old = resources / "okge_voiceover.m4a"
                if old.exists():
                    old.unlink()
            else:
                shutil.rmtree(str(built["path"]))
                temp_dirs.remove(built["path"])
            t = now + i * 1000
            entries.append({"create_time": t, "id": tid, "is_marked_delete": False,
                            "name": it["newTl"], "update_time": t})
            print("PACKED #{}: {}".format(i + 1, it["newTl"]))

        project = {
            "config": {"color_space": -1, "hdr_vivid": False, "mixed_track_mode_on": False,
                       "render_index_track_mode_on": False, "use_float_render": False},
            "create_time": now, "id": c.guid(), "main_timeline_id": entries[0]["id"],
            "timelines": entries, "update_time": now, "version": 0,
        }
        c.write_json(timelines / "project.json", project)
        c.write_json(timelines / "project.json.bak", project)

        print("VERIFYING MASTER DRAFT '{}' ({} timelines)...".format(a.master_draft_name, len(entries)))
        for t in entries:
            dc = c.read_json(c.content_path(timelines / t["id"]))
            if dc.get("id") != t["id"]:
                raise RuntimeError("时间线 ID 校验失败：{}".format(t["name"]))
            audios = []
            for audio in dc["materials"].get("audios") or []:
                exists = c.resolve_media(audio.get("path", ""), master).exists()
                audios.append("{}[exists={}]".format(audio.get("name", ""), exists))
                if not exists:
                    c.warn("音频文件不存在：{}".format(audio.get("path", "")))
            texts = ", ".join("text({})".format(len(tr.get("segments") or []))
                              for tr in dc.get("tracks") or [] if tr.get("type") == "text")
            print("  OK {} | id_match=True | tracks=[{}] | audios={}".format(t["name"], texts, ", ".join(audios)))
    except BaseException:
        if created:
            shutil.rmtree(str(master), ignore_errors=True)
            if idx.is_file():
                try:
                    data = c.read_json(idx)
                    data["all_draft_store"] = [
                        e for e in data.get("all_draft_store") or []
                        if e.get("draft_fold_path") != c.posix(master)
                    ]
                    c.write_json(idx, data)
                except (RuntimeError, OSError):
                    pass
        raise
    finally:
        for d in temp_dirs:
            shutil.rmtree(str(d), ignore_errors=True)


if __name__ == "__main__":
    c.run_main(main)
