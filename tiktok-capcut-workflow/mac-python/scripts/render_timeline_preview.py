#!/usr/bin/env python3
"""直接从 CapCut 时间线渲染带时间码的 480p 预览（仅包含视频内嵌原声）。"""
from __future__ import annotations

import tempfile
from pathlib import Path

import common as c


def tempo_chain(speed):
    chain = []
    rem = speed
    while rem > 2.0:
        chain.append("atempo=2.0")
        rem /= 2.0
    while rem < 0.5:
        chain.append("atempo=0.5")
        rem /= 0.5
    chain.append("atempo={:.4f}".format(rem))
    return ",".join(chain)


def main():
    p = c.Parser(__doc__ + "\n独立的配音、背景音乐和音效轨道不会混入此预览；完整审片请使用导出成片。")
    p.opt("draft_name", "DraftName", "草稿名称", required=True)
    p.opt("timeline_name", "TimelineName", "时间线名称或 ID", required=True)
    p.opt("output_path", "OutputPath", "输出预览 MP4", required=True)
    p.opt("max_height", "MaxHeight", "输出高度，默认 480", type=int, default=480)
    p.opt("video_bitrate", "VideoBitrate", "视频码率，默认 750k", default="750k")
    p.opt("timecode_fps", "TimecodeFps", "时间码更新频率；默认自动选择", type=int, default=0)
    p.opt("no_timecode", "NoTimecode", "不添加时间码", action="store_true")
    a = p.parse_args()
    _, draft = c.get_draft(a, a.draft_name)
    dc = c.read_json(c.select_timeline(draft, a.timeline_name, required=True))
    vt = next((t for t in dc.get("tracks") or [] if t.get("type") == "video"), None)
    if not vt or not vt.get("segments"):
        raise RuntimeError("时间线没有视频片段：{}".format(a.timeline_name))
    videos = {v["id"]: v for v in (dc.get("materials") or {}).get("videos") or []}
    out = c.ensure_output(a.output_path, [c.resolve_media(v.get("path"), draft) for v in videos.values() if v.get("path")])

    with tempfile.TemporaryDirectory(prefix="capcut_preview_") as temp:
        tmp = Path(temp)
        lines = []
        idx = 0
        total = 0.0
        dimensions = None
        for s in sorted(vt["segments"], key=lambda x: x["target_timerange"]["start"]):
            mat = videos.get(s.get("material_id"))
            if not mat:
                c.warn("跳过缺少素材的片段：{}".format(s.get("material_id")))
                continue
            src = c.resolve_media(mat.get("path"), draft)
            if s.get("reverse") and mat.get("reverse_path"):
                reverse = c.resolve_media(mat["reverse_path"], draft)
                if reverse.exists():
                    src = reverse
            if not src.is_file():
                c.warn("跳过不存在的视频素材：{}".format(src))
                continue
            start = float(s["source_timerange"]["start"]) / 1000000.0
            src_dur = float(s["source_timerange"]["duration"]) / 1000000.0
            target_dur = float(s["target_timerange"]["duration"]) / 1000000.0
            speed = src_dur / target_dur if target_dur > 0.01 else 1.0
            if speed <= 0:
                c.warn("跳过时长无效的片段。")
                continue
            info = c.probe(src)
            clip = tmp / ("seg_{:03d}.mp4".format(idx))
            vf = "setpts=PTS/{:.4f},scale=-2:{},fps=24".format(speed, a.max_height)

            # 混合不同画幅时统一尺寸，保证拼接后的视频可正常播放。
            width = max(2, int(round(info["width"] * a.max_height / float(info["height"]) / 2.0)) * 2)
            if dimensions is None:
                dimensions = (width, a.max_height)
            elif dimensions[0] != width:
                vf += ",scale={0}:{1}:force_original_aspect_ratio=decrease,pad={0}:{1}:(ow-iw)/2:(oh-ih)/2,setsar=1".format(*dimensions)

            args = []
            if mat.get("type") == "photo":
                args += ["-loop", "1"]
            args += ["-ss", "{:.3f}".format(start), "-t", "{:.3f}".format(src_dur), "-i", src]
            if info["has_audio"]:
                args += ["-vf", vf, "-af", tempo_chain(speed)]
            else:
                args += ["-f", "lavfi", "-t", "{:.3f}".format(target_dur),
                         "-i", "anullsrc=channel_layout=mono:sample_rate=44100",
                         "-map", "0:v:0", "-map", "1:a:0", "-vf", vf]
            args += c.video_encoder(a.video_bitrate)
            args += ["-c:a", "aac", "-b:a", "64k", "-ac", "1", "-ar", "44100"]
            if not info["has_audio"]:
                args += ["-shortest"]
            args += [clip]
            result = c.ffmpeg(args, check=False)
            if result.returncode == 0 and clip.is_file():
                escaped = c.posix(clip).replace("'", "'\\''")
                lines.append("file '{}'".format(escaped))
                total += target_dur
                idx += 1
            else:
                c.warn("片段渲染失败，已跳过：{}\n{}".format(src, result.stderr[-1000:]))

        if not lines:
            raise RuntimeError("未能从 {} 渲染任何片段。".format(a.timeline_name))
        listing = tmp / "concat.txt"
        listing.write_text("\n".join(lines) + "\n", encoding="utf-8")
        concat = out if a.no_timecode else tmp / "concat_raw.mp4"
        c.ffmpeg(["-f", "concat", "-safe", "0", "-i", listing, "-c", "copy", "-movflags", "+faststart", concat])
        if not a.no_timecode:
            fps = c.make_timecodes(tmp / "tc", max(1.0, total), 0.0, a.timecode_fps)
            c.ffmpeg(["-i", concat, "-framerate", str(fps), "-i", tmp / "tc/tc_%05d.png",
                      "-filter_complex", "[0:v][1:v]overlay=8:8:shortest=1[vout]",
                      "-map", "[vout]", "-map", "0:a:0?"]
                     + c.video_encoder(c.budget_bitrate(total, a.video_bitrate))
                     + ["-c:a", "copy", "-movflags", "+faststart", out])
        c.enforce_size(out, total, True)
    print("PREVIEW OK ({} clips, {:.2f} MB, audio=True, timecode={}): {}".format(
        idx, out.stat().st_size / 1048576.0, not a.no_timecode, out))


if __name__ == "__main__":
    c.run_main(main)
