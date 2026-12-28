#!/usr/bin/env python3
"""克隆指定 CapCut 时间线为新草稿，并加入配音、中英双语字幕和开场钩子标题。"""
from __future__ import annotations

import random
import re
import shutil
import time
from pathlib import Path

import common as c
from capcut_schema import build

THEMES = {
    "classic_dark": dict(enRgb=[1.0, 1.0, 1.0], enHex="#FFFFFF", zhRgb=[1.0, 0.886, 0.290], zhHex="#FFE24A",
                         tRgb=[1.0, 1.0, 1.0], tHex="#FFFFFF", tStrokeRgb=[0.0, 0.0, 0.0], tStrokeHex="#000000",
                         tBgHex="#000000", tBgAlpha=0.72),
    "vivid_yellow": dict(enRgb=[1.0, 1.0, 1.0], enHex="#FFFFFF", zhRgb=[0.486, 0.910, 1.0], zhHex="#7CE8FF",
                         tRgb=[0.05, 0.05, 0.05], tHex="#0D0D0D", tStrokeRgb=[1.0, 0.886, 0.290], tStrokeHex="#FFE24A",
                         tBgHex="#FFE24A", tBgAlpha=0.95),
    "clean_white": dict(enRgb=[1.0, 0.886, 0.290], enHex="#FFE24A", zhRgb=[1.0, 1.0, 1.0], zhHex="#FFFFFF",
                        tRgb=[0.07, 0.07, 0.07], tHex="#121212", tStrokeRgb=[1.0, 1.0, 1.0], tStrokeHex="#FFFFFF",
                        tBgHex="#FFFFFF", tBgAlpha=0.93),
    "electric_blue": dict(enRgb=[1.0, 0.941, 0.471], enHex="#FFF078", zhRgb=[1.0, 1.0, 1.0], zhHex="#FFFFFF",
                          tRgb=[1.0, 1.0, 1.0], tHex="#FFFFFF", tStrokeRgb=[0.0, 0.0, 0.0], tStrokeHex="#000000",
                          tBgHex="#005CE6", tBgAlpha=0.90),
    "alert_red": dict(enRgb=[1.0, 1.0, 1.0], enHex="#FFFFFF", zhRgb=[1.0, 0.886, 0.290], zhHex="#FFE24A",
                      tRgb=[1.0, 1.0, 1.0], tHex="#FFFFFF", tStrokeRgb=[0.0, 0.0, 0.0], tStrokeHex="#000000",
                      tBgHex="#D92027", tBgAlpha=0.92),
}


def text_content(text, rgb, stroke, font, size):
    return c.dumps({
        "styles": [{
            "fill": {"content": {"render_type": "solid", "solid": {"color": rgb}}},
            "strokes": [{"content": {"solid": {"color": stroke}}, "width": 0.08}],
            "font": {"id": "", "path": font},
            "range": [0, c.utf16_len(text)],
            "size": size,
            "bold": True,
        }],
        "text": text,
    })


def add_subtitle_track(dc, tracks, path, lang, font, rgb, hex_color, pos_y, font_size, base_idx, track_idx):
    captions = c.parse_srt(c.require_file(path, "字幕文件"))
    group = "{}_{}_{}".format(lang, int(time.time() * 1000), random.randrange(9999))
    segments = []
    for ci, cap in enumerate(captions, 1):
        tid, aid = c.guid(), c.guid()
        content = text_content(cap["text"], rgb, [0.0, 0.0, 0.0], font, font_size)
        dc["materials"]["texts"].append(build(
            "text_material", font_size=font_size, hex_color=hex_color, lang=lang,
            font_path=font, text=cap["text"], content=content, group_id=group, text_id=tid))
        dc["materials"]["material_animations"].append(
            {"id": aid, "type": "sticker_animation", "animations": [], "multi_language_current": "none"})
        segments.append(build(
            "text_segment", pos_y=pos_y, track_render_index=track_idx, anim_id=aid,
            text_id=tid, render_index=base_idx + ci, duration=int(cap["dur_us"]), start=int(cap["start_us"])))
    tracks.append(c.track("text", segments))
    return len(segments)


def wrap_title(title):
    wrapped = title.strip()
    if "\n" not in wrapped and c.utf16_len(wrapped) > 20:
        words = re.split(r"\s+", wrapped)
        if len(words) >= 3:
            best, best_diff = 1, 999
            for i in range(1, len(words)):
                diff = abs(c.utf16_len(" ".join(words[:i])) - c.utf16_len(" ".join(words[i:])))
                if diff < best_diff:
                    best, best_diff = i, diff
            wrapped = " ".join(words[:best]) + "\n" + " ".join(words[best:])
    return wrapped


def parser():
    p = c.Parser(__doc__)
    p.opt("source_draft", "SourceDraft", "源草稿名称", required=True)
    p.opt("timeline_name", "TimelineName", "源时间线名称或 ID；省略则使用草稿主文件", default="")
    p.opt("new_draft_name", "NewDraftName", "新草稿名称；已存在时停止，不覆盖", required=True)
    p.opt("audio_path", "AudioPath", "配音音频路径", default="")
    p.opt("srt_path", "SrtPath", "英文字幕 SRT", default="")
    p.opt("zh_srt_path", "ZhSrtPath", "中文字幕 SRT", default="")
    p.opt("title_text", "TitleText", "开场钩子标题", default="")
    p.opt("title_duration_sec", "TitleDurationSec", "标题持续秒数，默认 3.5", type=float, default=3.5)
    p.opt("style_theme", "StyleTheme", "配色主题", choices=list(THEMES), default="classic_dark")
    p.opt("keep_only_main_video_track", "KeepOnlyMainVideoTrack", "只保留主视频轨道", action="store_true")
    p.opt("mute_video_clips", "MuteVideoClips", "静音视频原声", action="store_true")
    p.opt("first_clip_volume", "FirstClipVolume", "静音时保留第一个视频片段的音量", type=float, default=-1.0)
    p.opt("preserve_existing_audio_tracks", "PreserveExistingAudioTracks", "添加配音时保留原有音频轨道", action="store_true")
    p.opt("audio_start_sec", "AudioStartSec", "配音开始时间（秒）", type=float, default=0.0)
    p.opt("normalize_audio", "NormalizeAudio", "将配音响度归一化为 -16 LUFS", action="store_true")
    return p


def create(a, root=None, register=True, quiet=False):
    if root is None:
        root, src = c.get_draft(a, a.source_draft)
    else:
        root = Path(root)
        src = root / c.safe_name(a.source_draft)
    if not src.is_dir():
        raise RuntimeError("源草稿不存在：{}".format(src))
    new = root / c.safe_name(a.new_draft_name)
    if new.exists() or new.is_symlink():
        raise RuntimeError("目标草稿已存在，不会覆盖：{}。请换一个新名称。".format(new))

    src_content = c.select_timeline(src, a.timeline_name)
    src_content = c.require_file(src_content, "源时间线")
    dc = c.read_json(src_content)
    meta = c.read_json(c.require_file(src / "draft_meta_info.json", "草稿元数据"))
    formats = c.draft_format(src)
    selected_name = src_content.name
    if selected_name not in formats:
        formats.append(selected_name)

    # 写入前检查所有输入，避免产生半成品。
    if a.audio_path:
        c.require_file(a.audio_path, "配音文件")
        c.find_binary("ffmpeg")
    for srt in (a.srt_path, a.zh_srt_path):
        if srt:
            c.parse_srt(c.require_file(srt, "字幕文件"))
    if a.audio_start_sec < 0:
        raise RuntimeError("配音开始时间不能小于 0。")
    if a.title_duration_sec <= 0:
        raise RuntimeError("标题时长必须大于 0。")

    idx_path = c.index_path(root, a)
    index = c.read_json(idx_path) if register and idx_path.is_file() else None

    font = c.find_font("en")
    zh_font = c.find_font("zh") or font
    if (a.srt_path or a.zh_srt_path or a.title_text) and not font:
        c.warn("未找到字体，CapCut 将使用默认字体。")

    new.mkdir(parents=False, exist_ok=False)
    try:
        for sub in ("adjust_mask", "common_attachment", "matting", "qr_upload", "Resources",
                    "smart_crop", "subdraft", "Timelines", "video"):
            (new / sub).mkdir(parents=True, exist_ok=True)
        for f in ("draft_agency_config.json", "draft_biz_config.json", "draft_cover.jpg", "draft_settings",
                  "draft_virtual_store.json", "key_value.json", "timeline_layout.json", "attachment_pc_common.json"):
            if (src / f).is_file():
                shutil.copy2(str(src / f), str(new / f))

        raw = src_content.read_text(encoding="utf-8-sig")
        rels = sorted(set(re.findall(r'##_draftpath_placeholder_[^#]+_##/([^"\\]+)', raw)))
        for rel in rels:
            sa, da = c.inside(src, rel), c.inside(new, rel)
            if da.exists() or da.is_symlink():
                continue
            if sa.is_file():
                c.link_or_copy(sa, da)
            elif sa.is_dir():
                da.parent.mkdir(parents=True, exist_ok=True)
                da.symlink_to(sa.resolve(), target_is_directory=True)

        draft_id, timeline_id = c.guid(), c.guid()
        now_us = int(time.time() * 1000) * 1000
        now_sec = int(time.time())
        dc.update(id=timeline_id, name=a.new_draft_name, create_time=now_sec, update_time=now_sec)

        tracks = []
        main_video = next((t for t in dc.get("tracks", []) if t.get("type") == "video"), None)
        if a.keep_only_main_video_track:
            source_tracks = [main_video] if main_video else []
        else:
            source_tracks = dc.get("tracks", [])
        for tr in source_tracks:
            if tr.get("type") == "video" and a.mute_video_clips:
                for si, seg in enumerate(tr.get("segments") or []):
                    seg["volume"] = a.first_clip_volume if si == 0 and a.first_clip_volume >= 0 else 0.0
            if not a.keep_only_main_video_track:
                if a.audio_path and not a.preserve_existing_audio_tracks and tr.get("type") == "audio":
                    continue
                if a.srt_path and tr.get("type") == "text":
                    continue
            tracks.append(tr)

        video_dur = int(dc.get("duration") or 0)
        if main_video and main_video.get("segments"):
            max_end = max(int(s["target_timerange"]["start"]) + int(s["target_timerange"]["duration"])
                          for s in main_video["segments"])
            if max_end > 0:
                video_dur = max_end

        materials = dc.setdefault("materials", {})
        for name in ("audios", "texts", "speeds", "placeholder_infos", "beats",
                     "sound_channel_mappings", "vocal_separations", "material_animations"):
            if materials.get(name) is None:
                materials[name] = []

        added_path, added_size = "", 0
        added_audio_id = None
        if a.audio_path:
            dest = new / "Resources/okge_voiceover.m4a"
            af = "aformat=sample_rates=44100:channel_layouts=stereo"
            if a.normalize_audio:
                af += ",loudnorm=I=-16:TP=-1.5:LRA=11"
            c.ffmpeg(["-i", c.path_of(a.audio_path), "-vn", "-af", af, "-c:a", "aac", "-b:a", "192k", dest])
            audio_start = int(round(a.audio_start_sec * 1000000))
            audio_dur = int(round(c.probe(dest)["duration"] * 1000000))
            if audio_dur <= 0:
                raise RuntimeError("无法读取配音时长：{}".format(dest))
            clip_dur = min(audio_dur, max(0, video_dur - audio_start))
            added_path, added_size = c.posix(dest), dest.stat().st_size
            added_audio_id = c.guid()
            refs = c.audio_extras(materials)
            materials["audios"].append(build("voice_material", audio_path=added_path,
                                             audio_id=added_audio_id, audio_duration=audio_dur))
            seg = build("voice_segment", audio_id=added_audio_id, audio_start=audio_start,
                        clip_duration=clip_dur, speed_id=refs[0], placeholder_id=refs[1],
                        beats_id=refs[2], channel_id=refs[3], vocal_id=refs[4])
            tracks.append(c.track("audio", [seg]))

        pal = THEMES.get(a.style_theme, THEMES["classic_dark"])
        count = 0
        if a.srt_path:
            count += add_subtitle_track(dc, tracks, a.srt_path, "en-US", font, pal["enRgb"], pal["enHex"],
                                        -0.56 if a.zh_srt_path else -0.60, 8.0, 14000, 2)
        if a.zh_srt_path:
            count += add_subtitle_track(dc, tracks, a.zh_srt_path, "zh-CN", zh_font, pal["zhRgb"], pal["zhHex"],
                                        -0.73, 7.5, 15000, 3)

        if a.title_text and a.title_text.strip():
            title = wrap_title(a.title_text)
            tid, aid = c.guid(), c.guid()
            content = text_content(title, pal["tRgb"], pal["tStrokeRgb"], font, 9.0)
            materials["texts"].append(build(
                "title_material", font_path=font, bg_alpha=pal["tBgAlpha"], bg_hex=pal["tBgHex"],
                hex_color=pal["tHex"], stroke_hex=pal["tStrokeHex"], content=content, text_id=tid, text=title))
            materials["material_animations"].append(
                {"id": aid, "type": "sticker_animation", "animations": [], "multi_language_current": "none"})
            seg = build("title_segment", anim_id=aid, text_id=tid,
                        duration=min(video_dur, int(round(a.title_duration_sec * 1000000))))
            tracks.append(c.track("text", [seg]))

        dc["tracks"] = tracks
        dc["duration"] = video_dur
        c.write_content(new, dc, formats)
        tl_dir = new / "Timelines" / timeline_id
        c.write_content(tl_dir, dc, formats, template=False)
        if (new / "timeline_layout.json").is_file():
            shutil.copy2(str(new / "timeline_layout.json"), str(tl_dir / "timeline_layout.json"))

        project = {
            "config": {"color_space": -1, "hdr_vivid": False, "mixed_track_mode_on": False,
                       "render_index_track_mode_on": False, "use_float_render": False},
            "create_time": now_us, "id": c.guid(), "main_timeline_id": timeline_id,
            "timelines": [{"create_time": now_us, "id": timeline_id, "is_marked_delete": False,
                           "name": "Timeline 01", "update_time": now_us}],
            "update_time": now_us, "version": 0,
        }
        c.write_json(new / "Timelines/project.json", project)
        c.write_json(new / "Timelines/project.json.bak", project)

        meta.update(draft_id=draft_id, draft_name=a.new_draft_name, draft_fold_path=c.posix(new),
                    draft_root_path=c.posix(root), tm_draft_create=now_us, tm_draft_modified=now_us,
                    tm_duration=video_dur)
        if "draft_timeline_materials_size" in meta:
            meta["draft_timeline_materials_size"] = added_size
        c.write_json(new / "draft_meta_info.json", meta)

        if register:
            if index is not None:
                shutil.copy2(str(idx_path), str(idx_path) + ".bak_agy")
            else:
                index = {"all_draft_store": []}
            entry = build(
                "root_entry", root_path=c.posix(root), draft_name=a.new_draft_name, audio_size=added_size,
                cover_path=c.posix(new / "draft_cover.jpg") if (new / "draft_cover.jpg").is_file() else "",
                draft_path=c.posix(new), json_file=c.posix(c.content_path(new)), draft_id=draft_id,
                now=now_us, duration=video_dur)
            existing = [e for e in (index.get("all_draft_store") or [])
                        if e.get("draft_fold_path") != c.posix(new) and e.get("draft_name") != a.new_draft_name]
            index["all_draft_store"] = [entry] + existing
            c.write_json(idx_path, index)
    except BaseException:
        shutil.rmtree(str(new), ignore_errors=True)
        raise

    if not quiet:
        print("SUCCESS: 已创建 CapCut 草稿 '{}'".format(a.new_draft_name))
        print("  Path     : {}".format(new))
        print("  Duration : {}s".format(round(video_dur / 1000000.0, 3)))
        print("  Tracks   : {} (audio={}, captions={})".format(len(tracks), bool(added_path), count))
    return {"path": new, "formats": formats, "audio_id": added_audio_id}


def main():
    a = parser().parse_args()
    create(a)


if __name__ == "__main__":
    c.run_main(main)
