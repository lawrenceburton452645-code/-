#!/usr/bin/env python3
"""生成不超过 4 MB、带自适应时间码和音轨的 480p 审片代理视频。"""
from __future__ import annotations

import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "scripts"))
import common as c


def main():
    p = c.Parser(__doc__ + "\n仅用于内部审片，不要作为发布成片交付。")
    p.opt("input_path", "InputPath", "输入视频（MOV/MP4 等）", required=True)
    p.opt("output_path", "OutputPath", "输出路径，默认为原视频旁的 <名称>_proxy.mp4", default="")
    p.opt("max_height", "MaxHeight", "输出高度，默认 480", type=int, default=480)
    p.opt("video_bitrate", "VideoBitrate", "视频码率，默认 750k", default="750k")
    p.opt("start_sec", "StartSec", "截取开始时间（秒）；时间码仍显示原片时间", type=float, default=-1)
    p.opt("duration_sec", "DurationSec", "截取时长（秒）", type=float, default=-1)
    p.opt("timecode_fps", "TimecodeFps", "时间码更新频率；默认 <=60 秒为 10，>60 秒为 5", type=int, default=0)
    p.opt("no_timecode", "NoTimecode", "不添加时间码", action="store_true")
    a = p.parse_args()

    src = c.require_file(a.input_path, "输入视频")
    out = c.ensure_output(a.output_path or str(src.with_name(src.stem + "_proxy.mp4")), [src])
    if a.max_height < 2:
        raise RuntimeError("输出高度必须至少为 2。")
    info = c.probe(src)
    if not info["has_video"]:
        raise RuntimeError("输入文件没有视频流：{}".format(src))
    total = info["duration"]
    start = a.start_sec if a.start_sec > 0 else 0.0
    if total > 0 and start >= total:
        raise RuntimeError("开始时间超出视频时长（{:.2f}s）。".format(total))
    duration = a.duration_sec if a.duration_sec > 0 else max(1.0, total - start)
    if total > 0:
        duration = min(duration, total - start)
    has_audio = info["has_audio"]

    with tempfile.TemporaryDirectory(prefix="capcut_proxy_") as tmp:
        args = []
        if a.start_sec > 0:
            args += ["-ss", "{:.3f}".format(a.start_sec)]
        if a.duration_sec > 0:
            args += ["-t", "{:.3f}".format(a.duration_sec)]
        args += ["-i", src]
        scale = "scale=-2:{},fps=24".format(a.max_height)
        if not a.no_timecode:
            fps = c.make_timecodes(Path(tmp) / "tc", duration, start, a.timecode_fps)
            args += ["-framerate", str(fps), "-i", Path(tmp) / "tc/tc_%05d.png",
                     "-filter_complex", "[0:v]{}[base];[base][1:v]overlay=8:8:shortest=1[vout]".format(scale),
                     "-map", "[vout]"]
            if has_audio:
                args += ["-map", "0:a:0?"]
        else:
            args += ["-vf", scale]
        args += c.video_encoder(c.budget_bitrate(duration, a.video_bitrate, has_audio))
        if has_audio:
            args += ["-c:a", "aac", "-b:a", "64k", "-ac", "1"]
        else:
            args += ["-an"]
        args += ["-movflags", "+faststart", out]
        c.ffmpeg(args)
        c.enforce_size(out, duration, has_audio)

    print("PROXY OK ({:.2f} MB, dur={:.1f}s, audio={}, timecode={}): {}".format(
        out.stat().st_size / 1048576.0, duration, has_audio, not a.no_timecode, out))


if __name__ == "__main__":
    c.run_main(main)
