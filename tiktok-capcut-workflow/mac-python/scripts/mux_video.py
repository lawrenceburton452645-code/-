#!/usr/bin/env python3
"""保留原视频流，替换为响度归一化后的音频。"""
from __future__ import annotations

import common as c


def main():
    p = c.Parser(__doc__)
    p.opt("video_path", "VideoPath", "输入视频", required=True)
    p.opt("audio_path", "AudioPath", "输入音频", required=True)
    p.opt("output_path", "OutputPath", "输出 MP4", required=True)
    p.opt("no_loud_norm", "NoLoudNorm", "关闭 -16 LUFS 响度归一化", action="store_true")
    a = p.parse_args()
    video = c.require_file(a.video_path, "视频")
    audio = c.require_file(a.audio_path, "音频")
    out = c.ensure_output(a.output_path, [video, audio])
    filt = "[1:a]aformat=sample_rates=44100:channel_layouts=stereo,"
    if not a.no_loud_norm:
        filt += "loudnorm=I=-16:TP=-1.5:LRA=11,"
    filt += "apad[aout]"
    c.ffmpeg(["-i", video, "-i", audio, "-filter_complex", filt,
              "-map", "0:v:0", "-map", "[aout]", "-c:v", "copy",
              "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", out])
    print("Muxed successfully: {}".format(out))


if __name__ == "__main__":
    c.run_main(main)
