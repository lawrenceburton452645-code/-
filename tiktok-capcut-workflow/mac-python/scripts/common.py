#!/usr/bin/env python3
"""macOS CapCut / 剪映专业版自动化工具的公共函数（仅使用 Python 标准库）。"""
from __future__ import annotations

import argparse
import copy
import ctypes as C
import functools
import glob
import json
import math
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import time
import uuid
import zlib
from pathlib import Path

KIT_ROOT = Path(__file__).resolve().parent.parent
MAX_PROXY_BYTES = 4 * 1024 * 1024
PLACEHOLDER = re.compile(r"##_draftpath_placeholder_[^#]+_##/")


def path_of(value):
    return Path(os.path.abspath(os.path.expanduser(str(value))))


def posix(value):
    return Path(value).as_posix()


def guid():
    return str(uuid.uuid4()).upper()


def clone(obj):
    return copy.deepcopy(obj)


def dumps(obj):
    return json.dumps(obj, ensure_ascii=False, separators=(",", ":"))


def warn(message):
    print("警告：" + str(message), file=sys.stderr)


def read_json(path):
    path = Path(path)
    try:
        return json.loads(path.read_text(encoding="utf-8-sig"))
    except (UnicodeDecodeError, json.JSONDecodeError) as exc:
        raise RuntimeError(
            "无法读取 {}：文件不是明文 JSON，可能已被剪映/CapCut 加密或已损坏。"
            "请使用保存为明文草稿的 CapCut 版本；本工具不会尝试解密。".format(path)
        ) from exc


def write_text(path, text):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp = tempfile.mkstemp(prefix="." + path.name + ".", dir=str(path.parent))
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(text)
        os.chmod(tmp, 0o644)
        os.replace(tmp, str(path))
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)


def write_json(path, obj):
    write_text(path, dumps(obj))


def require_file(value, label="文件"):
    if not value:
        raise RuntimeError("缺少" + label)
    p = path_of(value)
    if not p.is_file():
        raise RuntimeError("{}不存在：{}".format(label, p))
    return p


def safe_name(name):
    if name is None or not str(name).strip():
        raise RuntimeError("草稿名称或标签不能为空。")
    name = str(name)
    if name in (".", "..") or "/" in name or "\\" in name or "\x00" in name:
        raise RuntimeError("名称不能包含路径分隔符或为 . / ..：{}".format(name))
    return name


def inside(base, relative):
    base = Path(base)
    rel = str(relative).replace("\\", "/")
    if os.path.isabs(rel):
        raise RuntimeError("草稿内部路径不能是绝对路径：" + rel)
    target = base / rel
    b = os.path.abspath(str(base))
    t = os.path.abspath(str(target))
    if os.path.commonpath([b, t]) != b or t == b:
        raise RuntimeError("草稿内部路径越界：" + rel)
    return target


class Parser(argparse.ArgumentParser):
    def __init__(self, description):
        super().__init__(
            description=description,
            formatter_class=argparse.RawDescriptionHelpFormatter,
            allow_abbrev=False,
        )
        self.add_argument(
            "--drafts-root", "--draft-root", "-DraftsRoot", "-DraftRoot",
            dest="drafts_root",
            help="CapCut/剪映草稿根目录；默认自动检测 macOS 目录，也可用环境变量 CAPCUT_DRAFT_ROOT",
        )

    def opt(self, name, original, help="", **kwargs):
        flags = ["--" + name.replace("_", "-")]
        if original:
            flags.append("-" + original)
        return self.add_argument(*flags, dest=name, help=help, **kwargs)


def default_roots():
    home = Path.home()
    roots = [
        home / "Movies/CapCut/User Data/Projects/com.lveditor.draft",
        home / "Movies/JianyingPro/User Data/Projects/com.lveditor.draft",
        home / "Library/Containers/com.lemon.lvoverseas/Data/Movies/CapCut/User Data/Projects/com.lveditor.draft",
    ]
    return roots


def unique(items):
    out = []
    seen = set()
    for item in items:
        p = path_of(item)
        if str(p) not in seen:
            seen.add(str(p))
            out.append(p)
    return out


def candidate_roots(args=None):
    override = getattr(args, "drafts_root", None)
    if override:
        return [path_of(override)]
    roots = []
    env = os.environ.get("CAPCUT_DRAFT_ROOT")
    if env:
        roots.append(path_of(env))
    roots.extend(default_roots())
    return unique(roots)


def drafts_root(args=None, draft_name=None):
    roots = candidate_roots(args)
    if getattr(args, "drafts_root", None):
        if not roots[0].is_dir():
            raise RuntimeError("草稿根目录不存在：{}".format(roots[0]))
        return roots[0]
    if draft_name:
        safe_name(draft_name)
        for r in roots:
            if (r / draft_name).is_dir():
                return r
    for r in roots:
        if r.is_dir():
            return r
    raise RuntimeError(
        "未找到 CapCut 或剪映草稿目录。请先打开应用并创建一个草稿，或使用 --drafts-root 指定。\n"
        + "\n".join(str(r) for r in roots)
    )


def get_draft(args, name):
    root = drafts_root(args, name)
    d = root / safe_name(name)
    if not d.is_dir():
        raise RuntimeError("草稿不存在：{}".format(d))
    return root, d


def content_path(directory):
    directory = Path(directory)
    names = ["draft_info.json", "draft_content.json"] if sys.platform == "darwin" else ["draft_content.json", "draft_info.json"]
    for n in names:
        if (directory / n).is_file():
            return directory / n
    return directory / names[0]


def draft_format(directory):
    """返回该草稿使用的主文件名集合。"""
    directory = Path(directory)
    found = [n for n in ("draft_content.json", "draft_info.json") if (directory / n).is_file()]
    if not found:
        found = ["draft_info.json" if sys.platform == "darwin" else "draft_content.json"]
    return found


def write_content(directory, dc, formats, template=True):
    directory = Path(directory)
    text = dc if isinstance(dc, str) else dumps(dc)
    for n in formats:
        write_text(directory / n, text)
        write_text(directory / (n + ".bak"), text)
    if template:
        write_text(directory / "template-2.tmp", text)


def select_timeline(draft, timeline_name="", required=False):
    draft = Path(draft)
    project = draft / "Timelines/project.json"
    if project.is_file() and (timeline_name or required):
        proj = read_json(project)
        for tl in proj.get("timelines") or []:
            if not tl.get("is_marked_delete") and (
                tl.get("name") == timeline_name or tl.get("id") == timeline_name
            ):
                return content_path(draft / "Timelines" / safe_name(tl["id"]))
        raise RuntimeError("在 {} 中找不到时间线：{}".format(draft.name, timeline_name))
    return content_path(draft)


def index_path(root, args=None):
    root = Path(root)
    local = root / "root_meta_info.json"
    if local.is_file() or getattr(args, "drafts_root", None):
        return local
    # 自定义环境目录时，全局索引通常仍保存在应用默认草稿目录。
    for r in default_roots():
        p = r / "root_meta_info.json"
        if p.is_file():
            return p
    return local


def is_locked(draft):
    draft = Path(draft)
    return any((draft / n).exists() for n in (".locked", ".lock", "draft.locked"))


def link_or_copy(src, dst):
    src, dst = Path(src), Path(dst)
    dst.parent.mkdir(parents=True, exist_ok=True)
    try:
        os.link(str(src), str(dst))
    except OSError:
        shutil.copy2(str(src), str(dst))


def resolve_media(value, draft):
    if not value:
        return Path("")
    value = str(value)
    m = PLACEHOLDER.match(value)
    if m:
        return Path(draft) / value[m.end():]
    p = Path(os.path.expanduser(value))
    if not p.is_absolute():
        return Path(draft) / p
    return p


def app_dirs():
    home = Path.home()
    out = []
    for base in (Path("/Applications"), home / "Applications"):
        for name in ("CapCut.app", "JianyingPro.app", "VideoFusion-macOS.app", "剪映专业版.app"):
            p = base / name
            if p.is_dir():
                out.append(p)
    return out


@functools.lru_cache(maxsize=None)
def find_binary(name, required=True):
    env = os.environ.get("CAPCUT_" + name.upper())
    if env:
        p = path_of(env)
        if p.is_file() and os.access(str(p), os.X_OK):
            return str(p)
        raise RuntimeError("环境变量 CAPCUT_{} 指向的程序不可执行：{}".format(name.upper(), p))
    found = shutil.which(name)
    if found:
        return found
    for d in ("/opt/homebrew/bin", "/usr/local/bin"):
        p = Path(d) / name
        if p.is_file() and os.access(str(p), os.X_OK):
            return str(p)
    for app in app_dirs():
        for sub in ("Contents/Resources", "Contents/MacOS", "Contents/Frameworks", "Contents/Helpers"):
            p = app / sub / name
            if p.is_file() and os.access(str(p), os.X_OK):
                return str(p)
        matches = []
        for depth in range(1, 6):
            pattern = str(app / "Contents") + "/*" * depth + "/" + name
            matches.extend(glob.glob(pattern))
        matches = [m for m in matches if os.path.isfile(m) and os.access(m, os.X_OK)]
        if matches:
            matches.sort(key=lambda m: os.path.getmtime(m), reverse=True)
            return matches[0]
    if required:
        raise RuntimeError("找不到 {}。请在 macOS 终端运行：brew install ffmpeg".format(name))
    return None


def run(args, check=True, binary=False):
    cmd = [str(a) for a in args]
    if binary:
        p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    else:
        p = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, universal_newlines=True, errors="replace")
    if check and p.returncode != 0:
        err = p.stderr.decode("utf-8", "replace") if binary else p.stderr
        raise RuntimeError("命令执行失败（退出码 {}）：{}\n{}".format(p.returncode, cmd[0], err[-4000:]))
    return p


def ffmpeg(args, check=True):
    return run([find_binary("ffmpeg"), "-y", "-hide_banner", "-loglevel", "error"] + list(args), check=check)


@functools.lru_cache(maxsize=None)
def capability(kind):
    p = run([find_binary("ffmpeg"), "-hide_banner", "-" + kind], check=False)
    names = set()
    for line in (p.stdout + "\n" + p.stderr).splitlines():
        parts = line.split()
        if len(parts) >= 2:
            names.add(parts[1])
    return frozenset(names)


def video_encoder(bitrate):
    enc = capability("encoders")
    if "libx264" in enc:
        codec = ["-c:v", "libx264", "-preset", "veryfast"]
    elif "h264_videotoolbox" in enc:
        codec = ["-c:v", "h264_videotoolbox"]
    elif "h264_mf" in enc:
        codec = ["-c:v", "h264_mf"]
    elif "mpeg4" in enc:
        codec = ["-c:v", "mpeg4"]
    else:
        raise RuntimeError("当前 ffmpeg 没有可用的视频编码器，请运行 brew install ffmpeg。")
    return codec + ["-b:v", str(bitrate), "-pix_fmt", "yuv420p"]


def parse_bitrate(value):
    m = re.fullmatch(r"\s*(\d+(?:\.\d+)?)\s*([kKmM]?)\s*", str(value))
    if not m:
        raise RuntimeError("无效码率：{}".format(value))
    n = float(m.group(1))
    mult = {"": 1, "k": 1000, "m": 1000000}[m.group(2).lower()]
    return int(n * mult)


@functools.lru_cache(maxsize=256)
def _probe_cached(path, mtime, size):
    fp = find_binary("ffprobe", required=False)
    info = {"duration": 0.0, "has_audio": False, "has_video": False, "width": 480, "height": 854}
    if fp:
        p = run([fp, "-v", "error", "-show_format", "-show_streams", "-of", "json", path], check=False)
        if p.returncode == 0:
            data = json.loads(p.stdout or "{}")
            streams = data.get("streams") or []
            duration = (data.get("format") or {}).get("duration")
            try:
                info["duration"] = float(duration)
            except (TypeError, ValueError):
                for s in streams:
                    try:
                        info["duration"] = max(info["duration"], float(s.get("duration", 0)))
                    except (TypeError, ValueError):
                        pass
            videos = [s for s in streams if s.get("codec_type") == "video" and not (s.get("disposition") or {}).get("attached_pic")]
            info["has_audio"] = any(s.get("codec_type") == "audio" for s in streams)
            info["has_video"] = bool(videos)
            if videos:
                v = videos[0]
                w, h = int(v.get("width") or 480), int(v.get("height") or 854)
                rotation = 0
                try:
                    rotation = float((v.get("tags") or {}).get("rotate", 0))
                except (TypeError, ValueError):
                    pass
                for side in v.get("side_data_list") or []:
                    if "rotation" in side:
                        rotation = float(side["rotation"])
                if int(round(rotation)) % 180 == 90:
                    w, h = h, w
                info["width"], info["height"] = w, h
            return info
    p = run([find_binary("ffmpeg"), "-hide_banner", "-i", path], check=False)
    text = p.stderr
    m = re.search(r"Duration:\s*(\d+):(\d+):(\d+(?:\.\d+)?)", text)
    if m:
        info["duration"] = int(m.group(1)) * 3600 + int(m.group(2)) * 60 + float(m.group(3))
    info["has_audio"] = bool(re.search(r"Stream #\d+:\d+.*Audio:", text))
    vm = re.search(r"Stream #\d+:\d+.*Video:.*", text)
    if vm:
        info["has_video"] = True
        dm = re.search(r",\s*(\d{2,5})x(\d{2,5})(?:[\s,\[])", vm.group(0))
        if dm:
            info["width"], info["height"] = int(dm.group(1)), int(dm.group(2))
    return info


def probe(path):
    p = require_file(path, "媒体文件")
    st = p.stat()
    return dict(_probe_cached(str(p), st.st_mtime_ns, st.st_size))


@functools.lru_cache(maxsize=None)
def find_font(kind="en", required=False):
    """kind: en（英文）、zh（简体中文）、mono（时间码）。"""
    env = os.environ.get({"zh": "CAPCUT_FONT_ZH", "mono": "CAPCUT_FONT_MONO"}.get(kind, "CAPCUT_FONT_EN"))
    if env:
        return str(require_file(env, "字体文件"))
    bundled = []
    for app in app_dirs():
        font_dir = app / "Contents/Resources/Font/SystemFont"
        if kind == "zh":
            bundled.append(font_dir / "zh-hans.ttf")
        else:
            bundled.append(font_dir / "en.ttf")
        for pattern in ("Contents/Resources/**/Font/SystemFont/" + ("zh-hans.ttf" if kind == "zh" else "en.ttf"),):
            bundled.extend(Path(x) for x in glob.glob(str(app / pattern), recursive=True))
    home = Path.home()
    pingfang = [
        Path("/System/Library/Fonts/PingFang.ttc"),
        Path("/Library/Fonts/PingFang.ttc"),
    ]
    pingfang += [Path(x) for x in sorted(glob.glob("/System/Library/AssetsV2/com_apple_MobileAsset_Font*/*/AssetData/PingFang*.ttc"))]
    arial = [
        Path("/System/Library/Fonts/Supplemental/Arial Bold.ttf"),
        Path("/Library/Fonts/Arial Bold.ttf"),
        Path("/System/Library/Fonts/Supplemental/Arial.ttf"),
        Path("/Library/Fonts/Arial.ttf"),
        home / "Library/Fonts/Arial.ttf",
    ]
    helvetica = [Path("/System/Library/Fonts/Helvetica.ttc"), Path("/System/Library/Fonts/HelveticaNeue.ttc")]
    chinese = pingfang + [
        Path("/System/Library/Fonts/Hiragino Sans GB.ttc"),
        Path("/System/Library/Fonts/STHeiti Medium.ttc"),
        Path("/System/Library/Fonts/STHeiti Light.ttc"),
    ]
    if kind == "zh":
        candidates = bundled + chinese
    elif kind == "mono":
        candidates = [Path("/System/Library/Fonts/Menlo.ttc"), Path("/System/Library/Fonts/Monaco.ttf")] + arial + bundled + helvetica
    else:
        candidates = bundled + arial + helvetica

    for p in candidates:
        if p.is_file():
            return str(p)

    # Linux 云端环境回退；macOS 上也可通过 fontconfig 查找其他字体。
    fc = shutil.which("fc-match")
    if fc:
        query = {"zh": ":lang=zh-cn:weight=bold", "mono": "monospace:weight=bold"}.get(kind, "Arial:weight=bold")
        try:
            p = run([fc, "-f", "%{file}", query], check=False)
            if p.returncode == 0 and p.stdout.strip() and Path(p.stdout.strip()).is_file():
                return p.stdout.strip()
        except OSError:
            pass
    for p in (
        "/usr/share/fonts/opentype/noto/NotoSansCJK-Bold.ttc",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    ):
        if Path(p).is_file():
            return p
    if required:
        raise RuntimeError("找不到可用字体，请设置 CAPCUT_FONT_EN / CAPCUT_FONT_ZH。")
    return ""


def srt_ms(value, strict=True):
    m = re.search(r"(\d+):(\d+):(\d+)[,.](\d+)", value)
    if not m:
        if strict:
            raise RuntimeError("无效的 SRT 时间戳：{}".format(value))
        return 0
    h, mi, s = int(m.group(1)), int(m.group(2)), int(m.group(3))
    ms = int(m.group(4).ljust(3, "0")[:3])
    return ((h * 3600 + mi * 60 + s) * 1000 + ms)


def srt_blocks(path):
    raw = require_file(path, "字幕文件").read_text(encoding="utf-8-sig").strip()
    for block in re.split(r"(?:\r?\n){2,}", raw):
        lines = [x for x in re.split(r"\r?\n", block) if x.strip()]
        ti = next((i for i, x in enumerate(lines) if "-->" in x), -1)
        if ti < 0:
            continue
        parts = re.split(r"\s*-->\s*", lines[ti])
        if len(parts) < 2:
            continue
        yield parts[0].strip(), parts[1].strip(), lines[ti + 1:]


def parse_srt(path):
    items = []
    for a, b, lines in srt_blocks(path):
        start, end = srt_ms(a) * 1000, srt_ms(b) * 1000
        text = "\n".join(lines).strip()
        if end > start and text:
            items.append({"start_us": start, "end_us": end, "dur_us": end - start, "text": text})
    return items


def utf16_len(text):
    # CapCut 与原 PowerShell 脚本均按 UTF-16 代码单元计算文本范围。
    return len(text.encode("utf-16-le")) // 2


def audio_extras(materials, speed=1.0):
    ids = [guid() for _ in range(5)]
    spd, ph, bt, sc, vs = ids
    values = {
        "speeds": {"id": spd, "type": "speed", "mode": 0, "speed": speed, "curve_speed": None},
        "placeholder_infos": {"id": ph, "type": "placeholder_info", "meta_type": "none", "res_path": "", "res_text": "", "error_path": "", "error_text": ""},
        "beats": {"id": bt, "type": "beats", "enable_ai_beats": False, "gear": 404, "gear_count": 0, "mode": 404,
                  "user_beats": [], "user_delete_ai_beats": None,
                  "ai_beats": {"melody_url": "", "melody_path": "", "beats_url": "", "beats_path": "", "melody_percents": [0.0], "beat_speed_infos": []}},
        "sound_channel_mappings": {"id": sc, "type": "none", "audio_channel_mapping": 0, "is_config_open": False},
        "vocal_separations": {"id": vs, "type": "vocal_separation", "choice": 0, "removed_sounds": [], "time_range": None,
                              "production_path": "", "final_algorithm": "", "enter_from": ""},
    }
    for key, value in values.items():
        if materials.get(key) is None:
            materials[key] = []
        materials[key].append(value)
    return ids


def track(kind, segments):
    return {"attribute": 0, "flag": 0, "id": guid(), "is_default_name": True, "name": "", "segments": segments, "type": kind}


def load_list(path, label):
    data = read_json(require_file(path, label))
    if isinstance(data, dict):
        data = [data]
    if not isinstance(data, list) or any(not isinstance(x, dict) for x in data):
        raise RuntimeError("{}必须是 JSON 对象数组。".format(label))
    return data


def ensure_output(output, inputs=()):
    out = path_of(output)
    for src in inputs:
        if src:
            s = path_of(src)
            if out == s or (out.exists() and s.exists() and os.path.samefile(str(out), str(s))):
                raise RuntimeError("输出路径不能覆盖输入文件：{}".format(out))
    out.parent.mkdir(parents=True, exist_ok=True)
    return out


def filter_escape(value):
    """转义 ffmpeg 滤镜选项值。"""
    s = str(value)
    # 第一层：选项解析；第二层：滤镜图解析。
    s = s.replace("\\", "\\\\").replace(":", "\\:").replace("'", "\\'")
    for ch in ("\\", "'", "[", "]", ",", ";"):
        s = s.replace(ch, "\\" + ch)
    return s


def write_png(path, width, height, rgba):
    stride = width * 4
    raw = bytearray()
    for y in range(height):
        raw.append(0)
        raw.extend(rgba[y * stride:(y + 1) * stride])

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xffffffff)

    data = b"\x89PNG\r\n\x1a\n"
    data += chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0))
    data += chunk(b"IDAT", zlib.compress(bytes(raw), 3))
    data += chunk(b"IEND", b"")
    Path(path).write_bytes(data)


class MacText:
    """通过 ctypes 调用 macOS 自带 CoreText/CoreGraphics，无需第三方 Python 包。"""

    class Point(C.Structure):
        _fields_ = [("x", C.c_double), ("y", C.c_double)]

    class Size(C.Structure):
        _fields_ = [("width", C.c_double), ("height", C.c_double)]

    def __init__(self):
        def lib(name):
            return C.CDLL("/System/Library/Frameworks/{0}.framework/{0}".format(name))
        self.cf, self.cg, self.ct = lib("CoreFoundation"), lib("CoreGraphics"), lib("CoreText")
        P = C.c_void_p

        class Rect(C.Structure):
            _fields_ = [("origin", MacText.Point), ("size", MacText.Size)]
        self.Rect = Rect

        def fn(l, n, res, *args):
            f = getattr(l, n)
            f.restype = res
            f.argtypes = list(args)

        cf, cg, ct = self.cf, self.cg, self.ct
        fn(cf, "CFStringCreateWithCString", P, P, C.c_char_p, C.c_uint32)
        fn(cf, "CFRelease", None, P)
        fn(cf, "CFDictionaryCreate", P, P, C.POINTER(P), C.POINTER(P), C.c_long, P, P)
        fn(cf, "CFURLCreateFromFileSystemRepresentation", P, P, C.c_char_p, C.c_long, C.c_bool)
        fn(cf, "CFArrayGetCount", C.c_long, P)
        fn(cf, "CFArrayGetValueAtIndex", P, P, C.c_long)
        fn(cf, "CFAttributedStringCreate", P, P, P, P)
        fn(cg, "CGColorSpaceCreateDeviceRGB", P)
        fn(cg, "CGBitmapContextCreate", P, P, C.c_size_t, C.c_size_t, C.c_size_t, C.c_size_t, P, C.c_uint32)
        fn(cg, "CGContextSetRGBFillColor", None, P, C.c_double, C.c_double, C.c_double, C.c_double)
        fn(cg, "CGContextFillRect", None, P, Rect)
        fn(cg, "CGContextSetTextPosition", None, P, C.c_double, C.c_double)
        fn(cg, "CGContextRelease", None, P)
        fn(ct, "CTFontManagerCreateFontDescriptorsFromURL", P, P)
        fn(ct, "CTFontCreateWithFontDescriptor", P, P, C.c_double, P)
        fn(ct, "CTFontCreateWithName", P, P, C.c_double, P)
        fn(ct, "CTFontCreateCopyWithSymbolicTraits", P, P, C.c_double, P, C.c_uint32, C.c_uint32)
        fn(ct, "CTLineCreateWithAttributedString", P, P)
        fn(ct, "CTLineGetTypographicBounds", C.c_double, P, C.POINTER(C.c_double), C.POINTER(C.c_double), C.POINTER(C.c_double))
        fn(ct, "CTLineDraw", None, P, P)
        self.fonts = {}
        self.lines = {}

    def string(self, text):
        return self.cf.CFStringCreateWithCString(None, text.encode("utf-8"), 0x08000100)

    def font(self, path, size):
        key = (path, size)
        if key in self.fonts:
            return self.fonts[key]
        cf, ct = self.cf, self.ct
        f = None
        if path:
            b = os.fsencode(path)
            u = cf.CFURLCreateFromFileSystemRepresentation(None, b, len(b), False)
            arr = ct.CTFontManagerCreateFontDescriptorsFromURL(u)
            cf.CFRelease(u)
            if arr:
                if cf.CFArrayGetCount(arr):
                    f = ct.CTFontCreateWithFontDescriptor(cf.CFArrayGetValueAtIndex(arr, 0), size, None)
                cf.CFRelease(arr)
        if not f:
            n = self.string("Helvetica-Bold")
            f = ct.CTFontCreateWithName(n, size, None)
            cf.CFRelease(n)
        bold = ct.CTFontCreateCopyWithSymbolicTraits(f, size, None, 2, 2)
        if bold:
            cf.CFRelease(f)
            f = bold
        self.fonts[key] = f
        return f

    def line(self, text, path, size):
        key = (text, path, size)
        if key in self.lines:
            return self.lines[key]
        cf, ct = self.cf, self.ct
        P = C.c_void_p
        f = self.font(path, size)
        k1 = P.in_dll(ct, "kCTFontAttributeName").value
        k2 = P.in_dll(ct, "kCTForegroundColorFromContextAttributeName").value
        yes = P.in_dll(cf, "kCFBooleanTrue").value
        d = cf.CFDictionaryCreate(None, (P * 2)(k1, k2), (P * 2)(f, yes), 2, None, None)
        st = self.string(text)
        a = cf.CFAttributedStringCreate(None, st, d)
        line = ct.CTLineCreateWithAttributedString(a)
        for x in (a, st, d):
            cf.CFRelease(x)
        asc, desc, lead = C.c_double(), C.c_double(), C.c_double()
        width = ct.CTLineGetTypographicBounds(line, C.byref(asc), C.byref(desc), C.byref(lead))
        result = (line, width, asc.value, desc.value)
        if len(self.lines) > 256:
            old = self.lines.pop(next(iter(self.lines)))
            cf.CFRelease(old[0])
        self.lines[key] = result
        return result

    def measure(self, text, path, size):
        _, w, a, d = self.line(text, path, size)
        return w, a + d

    def render(self, out, width, height, background, texts):
        cf, cg = self.cf, self.cg
        buf = (C.c_ubyte * (width * height * 4))()
        cs = cg.CGColorSpaceCreateDeviceRGB()
        # RGBA，预乘 alpha，大端字节顺序。
        ctx = cg.CGBitmapContextCreate(buf, width, height, 8, width * 4, cs, 1 | (4 << 12))
        if not ctx:
            raise RuntimeError("无法创建 macOS 绘图上下文。")
        try:
            if background:
                bg = background_rgba(width, height, background)
                # 背景颜色转换为预乘 alpha。
                r, g, b, a = background["color"]
                pre = bytes([round(r * a / 255), round(g * a / 255), round(b * a / 255), a])
                bg = premultiply_constant(bg, background["color"], pre)
                C.memmove(buf, bytes(bg), len(bg))
            for t in texts:
                line, tw, asc, desc = self.line(t["text"], t["font"], t["size"])
                r, g, b, a = t["color"]
                cg.CGContextSetRGBFillColor(ctx, r / 255, g / 255, b / 255, a / 255)
                cg.CGContextSetTextPosition(ctx, t["x"], height - t["y"] - asc)
                self.ct.CTLineDraw(line, ctx)
            data = bytearray(bytes(buf))
            # 仅处理半透明像素；透明和完全不透明像素无需转换。
            alphas = data[3::4]
            if any(v not in (0, 255) for v in set(alphas)):
                cache = {}
                for i in range(0, len(data), 4):
                    a = data[i + 3]
                    if 0 < a < 255:
                        px = bytes(data[i:i + 4])
                        converted = cache.get(px)
                        if converted is None:
                            converted = bytes([min(255, round(data[i + j] * 255 / a)) for j in range(3)] + [a])
                            cache[px] = converted
                        data[i:i + 4] = converted
            write_png(out, width, height, data)
        finally:
            cg.CGContextRelease(ctx)
            cf.CFRelease(cs)


def premultiply_constant(bg, color, pre):
    # 背景只有一种颜色；抗锯齿边缘的 alpha 不同。
    r, g, b, _ = color
    original = bytes(color)
    if bytes(pre) == original:
        return bg
    out = bytearray(bg)
    # 逐像素转换仅在 macOS 背景上发生；用缓存减少重复计算。
    cache = {original: bytes(pre), b"\x00\x00\x00\x00": b"\x00\x00\x00\x00"}
    for y_start in range(0, len(out), 4):
        px = bytes(out[y_start:y_start + 4])
        if px[3] == 0:
            continue
        v = cache.get(px)
        if v is None:
            a = px[3]
            v = bytes([round(r * a / 255), round(g * a / 255), round(b * a / 255), a])
            cache[px] = v
        out[y_start:y_start + 4] = v
    return out


def background_rgba(width, height, bg):
    x, y, w, h = bg["rect"]
    radius = max(0, bg.get("radius", 0))
    color = bytes(bg["color"])
    data = bytearray(width * height * 4)
    for row in range(max(0, int(math.floor(y))), min(height, int(math.ceil(y + h)))):
        cy = row + 0.5
        if cy < y or cy >= y + h:
            continue
        inset = 0.0
        if radius:
            if cy < y + radius:
                dy = y + radius - cy
                inset = radius - math.sqrt(max(0.0, radius * radius - dy * dy))
            elif cy > y + h - radius:
                dy = cy - (y + h - radius)
                inset = radius - math.sqrt(max(0.0, radius * radius - dy * dy))
        left = x + inset
        right = x + w - inset
        l0 = max(0, min(width, int(math.ceil(left))))
        r0 = max(l0, min(width, int(math.floor(right))))
        start = (row * width + l0) * 4
        data[start:(row * width + r0) * 4] = color * (r0 - l0)
        for col, coverage in ((l0 - 1, l0 - left), (r0, right - r0)):
            if 0 <= col < width and 0 < coverage < 1:
                idx = (row * width + col) * 4
                data[idx:idx + 4] = color[:3] + bytes([round(color[3] * coverage)])
    return data


@functools.lru_cache(maxsize=1)
def mac_text():
    return MacText()


def timecode_fps(duration, requested=0):
    if requested and requested > 0:
        return int(requested)
    return 10 if duration <= 60.0 else 5


def timecode_label(sec):
    # 避免浮点误差导致 0.3 显示为 0.2。
    tenths = int(round(sec * 10))
    minutes, rem = divmod(tenths, 600)
    return "{:02d}:{:02d}.{}".format(minutes, rem // 10, rem % 10)


# 无字体渲染能力时的最终回退：纯标准库 5x7 数字字模。
DIGITS = {
    "0": ["01110","10001","10011","10101","11001","10001","01110"],
    "1": ["00100","01100","00100","00100","00100","00100","01110"],
    "2": ["01110","10001","00001","00010","00100","01000","11111"],
    "3": ["11110","00001","00001","01110","00001","00001","11110"],
    "4": ["00010","00110","01010","10010","11111","00010","00010"],
    "5": ["11111","10000","10000","11110","00001","00001","11110"],
    "6": ["00110","01000","10000","11110","10001","10001","01110"],
    "7": ["11111","00001","00010","00100","01000","01000","01000"],
    "8": ["01110","10001","10001","01110","10001","10001","01110"],
    "9": ["01110","10001","10001","01110","00001","00010","01100"],
    ":": ["00000","00100","00100","00000","00100","00100","00000"],
    ".": ["00000","00000","00000","00000","00000","00110","00110"],
}


def bitmap_timecode(out, label):
    w, h, scale = 132, 34, 2
    data = bytearray(bytes([0, 0, 0, 190]) * (w * h))
    tw = len(label) * 6 * scale - scale
    x0, y0 = (w - tw) // 2, (h - 7 * scale) // 2
    for i, ch in enumerate(label):
        for gy, row in enumerate(DIGITS.get(ch, ["00000"] * 7)):
            for gx, bit in enumerate(row):
                if bit == "1":
                    for yy in range(scale):
                        for xx in range(scale):
                            x = x0 + (i * 6 + gx) * scale + xx
                            y = y0 + gy * scale + yy
                            if 0 <= x < w and 0 <= y < h:
                                idx = (y * w + x) * 4
                                data[idx:idx + 4] = bytes([255, 230, 0, 255])
    write_png(out, w, h, data)


def make_timecodes(directory, duration, start=0.0, requested=0):
    directory = Path(directory)
    directory.mkdir(parents=True, exist_ok=True)
    fps = timecode_fps(duration, requested)
    count = int(math.ceil(duration * fps)) + 2
    font = find_font("mono")
    native = None
    if sys.platform == "darwin":
        try:
            native = mac_text()
        except (OSError, AttributeError) as exc:
            warn("macOS 原生字体渲染不可用：{}".format(exc))
    if native:
        for i in range(count):
            label = timecode_label(start + i / float(fps))
            size = 20.0
            tw, th = native.measure(label, font, size)
            native.render(directory / ("tc_{:05d}.png".format(i)), 132, 34,
                          {"rect": (0, 0, 132, 34), "color": (0, 0, 0, 190), "radius": 0},
                          [{"text": label, "font": font, "size": size, "color": (255, 230, 0, 255),
                            "x": (132 - tw) / 2, "y": (34 - th) / 2}])
    elif "drawtext" in capability("filters") and font:
        # 一次 ffmpeg 调用生成整组时间码，避免逐帧启动进程。
        # 使用分段表达式会过长，因此用 drawtext 的数值表达式计算。
        expr = timecode_expression(start, fps, variable="n")
        vf = "format=rgba,colorchannelmixer=aa=0,drawbox=x=0:y=0:w=iw:h=ih:color=black@0.745:t=fill:replace=1,"
        vf += "drawtext=fontfile={}:text='{}':fontsize=20:fontcolor=0xFFE600:x=(w-text_w)/2:y=(h-text_h)/2".format(
            filter_escape(font), expr)
        p = ffmpeg(["-f", "lavfi", "-i", "color=c=black:s=132x34:r={}".format(fps),
                    "-vf", vf, "-frames:v", str(count), "-start_number", "0",
                    "-pix_fmt", "rgba", str(directory / "tc_%05d.png")], check=False)
        if p.returncode != 0:
            warn("ffmpeg 时间码渲染失败，改用内置字模：" + p.stderr[-500:])
            for i in range(count):
                bitmap_timecode(directory / ("tc_{:05d}.png".format(i)), timecode_label(start + i / float(fps)))
    else:
        for i in range(count):
            bitmap_timecode(directory / ("tc_{:05d}.png".format(i)), timecode_label(start + i / float(fps)))
    return fps


def timecode_expression(start, fps, variable="n"):
    # drawtext 文本位于单引号内；逗号和冒号需要转义。
    if variable == "n":
        sec = "({:.6f}+n/{})".format(start, fps)
    else:
        sec = "({:.6f}+floor(t*{})/{})".format(start, fps, fps)
    ticks = "floor({}*10+0.0001)".format(sec)
    minutes = "floor({}/600)".format(ticks)
    seconds = "mod(floor({}/10)\\,60)".format(ticks)
    tenth = "mod({}\\,10)".format(ticks)
    return "%{{eif\\:{}\\:d\\:2}}\\:%{{eif\\:{}\\:d\\:2}}.%{{eif\\:{}\\:d}}".format(minutes, seconds, tenth)


def budget_bitrate(duration, requested, has_audio=True):
    """为长视频预先降低码率，使审片代理尽量不超过 4 MB。"""
    requested_bps = parse_bitrate(requested)
    if duration <= 0:
        return str(requested)
    available = int(MAX_PROXY_BYTES * 8 * 0.90 / duration) - (64000 if has_audio else 0)
    if available >= requested_bps:
        return str(requested)
    return str(max(20000, available))


def enforce_size(output, duration, has_audio=True):
    """必要时重新编码，确保审片文件不超过 4 MB。"""
    output = Path(output)
    if output.stat().st_size <= MAX_PROXY_BYTES:
        return
    duration = duration or probe(output)["duration"]
    if duration <= 0:
        raise RuntimeError("无法确定视频时长，不能压缩到 4 MB 以内。")
    tmp = output.with_name("." + output.stem + ".resize.mp4")
    try:
        for attempt in range(4):
            size = output.stat().st_size
            factor = min(0.85, MAX_PROXY_BYTES / float(size) * 0.88)
            audio_bps = 64000 if has_audio else 0
            total = MAX_PROXY_BYTES * 8 / duration
            video = int((total * (0.85 ** (attempt + 1))) - audio_bps)
            if attempt:
                video = int(video * factor / 0.85)
            video = max(12000, video)
            args = ["-i", output, "-map", "0:v:0", "-map", "0:a:0?"]
            args += video_encoder(str(video))
            if has_audio:
                args += ["-c:a", "aac", "-b:a", "64k", "-ac", "1"]
            else:
                args += ["-an"]
            args += ["-movflags", "+faststart", tmp]
            ffmpeg(args)
            os.replace(str(tmp), str(output))
            if output.stat().st_size <= MAX_PROXY_BYTES:
                return
        raise RuntimeError("视频仍然超过 4 MB，请使用 --start-sec 和 --duration-sec 分段生成。")
    finally:
        if tmp.exists():
            tmp.unlink()


def run_main(main):
    try:
        result = main()
        if isinstance(result, int):
            sys.exit(result)
    except (RuntimeError, OSError, ValueError, KeyError, TypeError) as exc:
        print("错误：{}".format(exc), file=sys.stderr)
        sys.exit(1)
    except KeyboardInterrupt:
        sys.exit(130)


if __name__ == "__main__":
    p = Parser(__doc__)
    p.opt("diagnose", "", help="显示自动检测到的草稿目录、ffmpeg、ffprobe 和字体", action="store_true")
    a = p.parse_args()
    print(json.dumps({
        "drafts_roots": [str(r) for r in candidate_roots(a)],
        "existing_drafts_roots": [str(r) for r in candidate_roots(a) if r.is_dir()],
        "ffmpeg": find_binary("ffmpeg", required=False),
        "ffprobe": find_binary("ffprobe", required=False),
        "fonts": {k: find_font(k) for k in ("en", "zh", "mono")},
    }, ensure_ascii=False, indent=2))
