#!/usr/bin/env python3

import hashlib
import json
import sys
import urllib.parse
import urllib.request
from pathlib import Path

CACHE_DIR = Path.home() / ".cache" / "quickshell" / "lyrics_es"
CACHE_DIR.mkdir(parents=True, exist_ok=True)
ENDPOINT = "https://translate.googleapis.com/translate_a/single"
MAX_CHUNK_CHARS = 1800


def call_translate(text, source="auto", target="es"):
    params = urllib.parse.urlencode({
        "client": "gtx",
        "sl": source,
        "tl": target,
        "dt": "t",
        "q": text,
    })
    url = f"{ENDPOINT}?{params}"
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=8) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    translated = "".join(part[0] for part in (data[0] or []) if part and part[0])
    detected = data[2] if len(data) > 2 and isinstance(data[2], str) else ""
    return detected.lower(), translated


def detect_english(lines):
    sample = "\n".join(line for line in lines if line.strip())[:700]
    if not sample.strip():
        return False
    lang, _ = call_translate(sample, source="auto", target="es")
    return lang.startswith("en")


def translate_chunk(chunk):
    # Numbered markers keep line alignment intact when translate merges sentences.
    joined = "\n".join(chunk)
    _, out = call_translate(joined, source="en", target="es")
    parts = out.split("\n")
    if len(parts) == len(chunk):
        return [p.strip() for p in parts]
    result = []
    for line in chunk:
        if not line.strip():
            result.append("")
            continue
        try:
            _, single = call_translate(line, source="en", target="es")
            result.append(single.strip())
        except Exception:
            result.append("")
    return result


def translate_lines(lines):
    if not lines:
        return {"available": False, "isEnglish": False, "translations": []}

    digest = hashlib.sha1("\n".join(lines).encode("utf-8")).hexdigest()[:16]
    cache_file = CACHE_DIR / f"{digest}.json"
    if cache_file.exists():
        try:
            return json.loads(cache_file.read_text(encoding="utf-8"))
        except Exception:
            pass

    if not detect_english(lines):
        payload = {"available": True, "isEnglish": False, "translations": []}
        try:
            cache_file.write_text(json.dumps(payload, ensure_ascii=False), encoding="utf-8")
        except Exception:
            pass
        return payload

    translations = []
    chunk = []
    chunk_len = 0
    for line in lines:
        if chunk and (chunk_len + len(line) + 1) > MAX_CHUNK_CHARS:
            translations.extend(translate_chunk(chunk))
            chunk = []
            chunk_len = 0
        chunk.append(line)
        chunk_len += len(line) + 1
    if chunk:
        translations.extend(translate_chunk(chunk))

    payload = {
        "available": True,
        "isEnglish": True,
        "translations": translations,
    }
    try:
        cache_file.write_text(json.dumps(payload, ensure_ascii=False), encoding="utf-8")
    except Exception:
        pass
    return payload


def main():
    raw = sys.stdin.read().strip()
    if not raw:
        print(json.dumps({"available": False, "isEnglish": False, "translations": []}))
        return
    try:
        lines = json.loads(raw)
        if not isinstance(lines, list):
            raise ValueError("expected JSON list")
        lines = [str(x) for x in lines]
        print(json.dumps(translate_lines(lines), ensure_ascii=False))
    except Exception as exc:
        sys.stderr.write(f"[ERROR] translate_lyrics: {exc}\n")
        print(json.dumps({"available": False, "isEnglish": False, "translations": []}))


if __name__ == "__main__":
    main()
