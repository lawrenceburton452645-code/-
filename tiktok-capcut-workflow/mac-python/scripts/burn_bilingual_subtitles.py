#!/usr/bin/env python3
"""按需将中英双语 SRT 烧录到独立 MP4；仅在用户明确要求时使用。"""
from __future__ import annotations

import math
import re
import sys
import tempfile
from pathlib import Path

import common as c


def parse_bilingual(path):
    items = []
    for a, b, lines in c.srt_blocks(path):
        if not lines:
            continue
        start = c.srt_ms(a, strict=False) / 1000.0
        end = c.srt_ms(b, strict=False) / 1000.0
        en = lines[0].strip()
        zh = " ".join(lines[1:]).strip()
        if end > start and (en or zh):
            items.append({"start": start, "end": end, "en": en, "zh": zh})
    return items


def estimated_width(text, size):
    width = 0.0
    for ch in text:
        if ord(ch) >= 0x2E80:
            width += 1.0
        elif ch.isspace():
            width += 0.30
        elif ch in "ilI.,'!:;|":
            width += 0.30
        elif ch.isupper() or ch in "mwMW@%":
            width += 0.75
        else:
            width += 0.57
    return width * size


def measure(text, font, size, native):
    if native:
        return native.measure(text, font, size)[0]
    return estimated_width(text, size)


def wrap(text, font, size, max_width, native):
    if not text:
        return []
    tokens = re.findall(r"\s+|[^\s\u2e80-\uffff]+|[\u2e80-\uffff]", text)
    lines, current = [], ""
    for token in tokens:
        candidate = current + token
        if current and not token.isspace() and measure(candidate.rstrip(), font, size, native) > max_width:
            lines.append(current.rstrip())
            current = token.lstrip()
        else:
            current = candidate
        # 单个超长单词按字符拆分。
        while current and measure(current, font, size, native) > max_width and len(current) > 1:
            cut = len(current) - 1
            while cut > 1 and measure(current[:cut], font, size, native) > max_width:
                cut -= 1
            lines.append(current[:cut])
            current = current[cut:]
    if current.strip():
        lines.append(current.strip())
    return lines


def render_subtitle(en, zh, width, height, out, tmp):
    native = None
    if sys.platform == "darwin":
        try:
            native = c.mac_text()
        except (OSError, AttributeError) as exc:
            c.warn("macOS 原生字体渲染不可用：{}".format(exc))
    en_font = c.find_font("en", required=True)
    zh_font = c.find_font("zh") or en_font
    scale = width / 480.0
    pad_x = int(round(18 * scale))
    pad_y = int(round(10 * scale))
    max_width = max(10, width - pad_x * 2)
    en_size, zh_size = 16.5 * scale, 17.5 * scale
    en_lines = wrap(en, en_font, en_size, max_width, native)
    zh_lines = wrap(zh, zh_font, zh_size, max_width, native)
    en_lh, zh_lh = en_size * 1.25, zh_size * 1.30
    en_h, zh_h = len(en_lines) * en_lh, len(zh_lines) * zh_lh
    gap = int(round(5 * scale))
    widths = [measure(x, en_font, en_size, native) for x in en_lines]
    widths += [measure(x, zh_font, zh_size, native) for x in zh_lines]
    content_w = min(max_width, int(math.ceil(max(widths or [0])))) + int(round(24 * scale))
    content_w = min(width - 2, content_w)
    content_h = int(math.ceil(en_h + zh_h + gap)) + pad_y * 2
    box_h = max(int(round(230 * scale)), content_h + int(round(8 * scale)) + 2)
    margin = int(round(height * 0.11))
    box_h = min(box_h, max(2, height - margin))
    bg_x = int((width - content_w) / 2)
    bg_y = max(2, box_h - content_h - int(round(6 * scale)))
    background = {"rect": (bg_x, bg_y, content_w, content_h),
                  "color": (10, 12, 16, 165), "radius": int(round(12 * scale))}

    foreground = []
    y = float(bg_y + pad_y)
    for lines, font, size, lh, color in (
        (en_lines, en_font, en_size, en_lh, (255, 255, 255, 255)),
        (zh_lines, zh_font, zh_size, zh_lh, (255, 226, 74, 255)),
    ):
        for line in lines:
            tw = measure(line, font, size, native)
            foreground.append({"text": line, "font": font, "size": size, "color": color,
                               "x": (width - tw) / 2.0, "y": y})
            y += lh
        if lines is en_lines and en_lines:
            y += gap

    if native:
        texts = []
        for t in foreground:
            for ox in (-1, 0, 1):
                for oy in (-1, 0, 1):
                    if ox or oy:
                        shadow = dict(t)
                        shadow.update(x=t["x"] + ox, y=t["y"] + oy, color=(0, 0, 0, 230))
                        texts.append(shadow)
        native.render(out, width, box_h, background, texts + foreground)
        return

    if "drawtext" not in c.capability("filters"):
        raise RuntimeError("当前环境无法渲染字幕：需要 macOS 自带 CoreText，或带 drawtext 滤镜的 ffmpeg。请安装完整版 ffmpeg。")
    bg = Path(tmp) / "background.png"
    c.write_png(bg, width, box_h, c.background_rgba(width, box_h, background))
    filters = ["format=rgba"]
    for i, t in enumerate(foreground):
        tf = Path(tmp) / ("line_{}.txt".format(i))
        tf.write_text(t["text"], encoding="utf-8")
        r, g, b, _ = t["color"]
        # 居中位置交给 ffmpeg 实际测量；描边使用黑色阴影。
        filters.append(
            "drawtext=fontfile={}:textfile={}:expansion=none:fontsize={:.2f}:fontcolor=0x{:02X}{:02X}{:02X}:"
            "borderw=1:bordercolor=black@0.9:x=(w-text_w)/2:y={:.2f}".format(
                c.filter_escape(t["font"]), c.filter_escape(tf), t["size"], r, g, b, t["y"]))
    c.ffmpeg(["-i", bg, "-vf", ",".join(filters), "-frames:v", "1", "-pix_fmt", "rgba", out])


def check_language(path, language):
    if not language or language.lower().startswith("en"):
        return
    raw = c.require_file(path, "字幕文件").read_text(encoding="utf-8-sig")
    phrases = ["BE HONEST", "EYEBALLED", "STOP USING", "LINKED BELOW"]
    found = [p for p in phrases if p.lower() in raw.lower()]
    if found:
        raise RuntimeError("非英语字幕中残留英文模板用语：{}".format(", ".join(found)))


def main():
    p = c.Parser(__doc__ + "\nSRT 每条字幕第一行为英文，第二行为中文。")
    p.opt("video_path", "VideoPath", "输入视频", required=True)
    p.opt("bilingual_srt_path", "BilingualSrtPath", "双语 SRT 字幕", required=True)
    p.opt("output_path", "OutputPath", "输出 MP4", required=True)
    p.opt("language", "Language", "可选：视频主要语言代码；非英语时检查残留英文模板用语", default="en")
    a = p.parse_args()
    video = c.require_file(a.video_path, "视频")
    srt = c.require_file(a.bilingual_srt_path, "字幕文件")
    out = c.ensure_output(a.output_path, [video, srt])
    check_language(srt, a.language)
    info = c.probe(video)
    subs = parse_bilingual(srt)
    if not subs:
        raise RuntimeError("字幕文件中没有有效字幕：{}".format(srt))

    with tempfile.TemporaryDirectory(prefix="capcut_bilingual_") as tmp:
        args = ["-i", video]
        filters = []
        previous = "[0:v]"
        margin = int(round(info["height"] * 0.11))
        for i, sub in enumerate(subs):
            png = Path(tmp) / ("sub_{:03d}.png".format(i))
            render_subtitle(sub["en"], sub["zh"], info["width"], info["height"], png, tmp)
            args += ["-i", png]
            label = "[vout]" if i == len(subs) - 1 else "[v{}]".format(i + 1)
            filters.append("{}[{}:v]overlay=0:(H-h-{}):enable='between(t,{:.3f},{:.3f})'{}".format(
                previous, i + 1, margin, sub["start"], sub["end"], label))
            previous = label
        args += ["-filter_complex", ";".join(filters), "-map", "[vout]", "-map", "0:a:0?"]
        args += c.video_encoder("2500k")
        args += ["-c:a", "copy", "-movflags", "+faststart", out]
        c.ffmpeg(args)
    print("BURNED OK ({} bilingual captions): {}".format(len(subs), out))


if __name__ == "__main__":
    c.run_main(main)
