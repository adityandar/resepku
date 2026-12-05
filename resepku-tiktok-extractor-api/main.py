import os
import re
import tempfile
from typing import Optional
from urllib.parse import urlparse

import yt_dlp
from fastapi import FastAPI, HTTPException, Query
from pydantic import BaseModel, HttpUrl

app = FastAPI(title="TikTok Transcript & Caption Extractor API")

PREFERRED_LANG_PREFIXES = ("ind", "id")


class ExtractRequest(BaseModel):
    url: HttpUrl
    include_comments: bool = False


def is_valid_tiktok_url(url: str) -> bool:
    host = (urlparse(url).hostname or "").lower()
    return host == "tiktok.com" or host.endswith(".tiktok.com")


def parse_vtt_to_text(vtt_content: str) -> str:
    cleaned_lines: list[str] = []

    for raw_line in vtt_content.splitlines():
        line = raw_line.strip()
        if (
            not line
            or line == "WEBVTT"
            or line.startswith(("Kind:", "Language:", "NOTE"))
            or "-->" in line
            or line.isdigit()
        ):
            continue

        plain = re.sub(r"<[^>]+>", "", line).strip()
        if plain and (not cleaned_lines or cleaned_lines[-1] != plain):
            cleaned_lines.append(plain)

    return " ".join(cleaned_lines)


def select_primary_transcript(
    transcripts_by_lang: dict[str, str],
) -> tuple[Optional[str], Optional[str]]:
    if not transcripts_by_lang:
        return None, None

    # Prioritaskan track Bahasa Indonesia (ind-ID, id-ID, id, ind)
    for lang, text in transcripts_by_lang.items():
        if lang.lower().startswith(PREFERRED_LANG_PREFIXES) and text:
            return text, lang

    # Fallback ke bahasa lain yang tersedia (misal eng-US)
    first_lang = next(iter(transcripts_by_lang))
    return transcripts_by_lang[first_lang], first_lang


def run_extraction(tiktok_url: str, include_comments: bool = False) -> dict:
    with tempfile.TemporaryDirectory(prefix="tiktok_") as temp_dir:
        ydl_opts = {
            "source_address": "0.0.0.0",  # Paksa IPv4 (-4)
            "skip_download": True,
            "writesubtitles": True,
            "writeautomaticsub": True,
            "subtitleslangs": ["all"],  # Ambil semua bahasa, jangan default ke "en" saja
            "subtitlesformat": "vtt",
            "outtmpl": os.path.join(temp_dir, "%(id)s.%(ext)s"),
            "quiet": True,
            "no_warnings": True,
        }

        if include_comments:
            ydl_opts["getcomments"] = True
            ydl_opts["extractor_args"] = {"tiktok": {"max_comments": ["10"]}}

        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(tiktok_url, download=True)

        transcripts_by_lang: dict[str, str] = {}
        for filename in sorted(os.listdir(temp_dir)):
            if filename.endswith(".vtt"):
                parts = filename.split(".")
                lang = parts[-2] if len(parts) >= 3 else "default"
                file_path = os.path.join(temp_dir, filename)
                with open(file_path, "r", encoding="utf-8") as f:
                    transcripts_by_lang[lang] = parse_vtt_to_text(f.read())

        primary_transcript, selected_lang = select_primary_transcript(transcripts_by_lang)

        available_langs = sorted(
            set((info.get("subtitles") or {}).keys())
            | set((info.get("automatic_captions") or {}).keys())
        )

        result = {
            "id": info.get("id"),
            "url": info.get("webpage_url") or tiktok_url,
            "author": {
                "username": info.get("uploader_id"),
                "name": info.get("uploader"),
            },
            "caption": info.get("description") or info.get("title") or "",
            "duration": info.get("duration"),
            "transcript": primary_transcript,
            "transcript_language": selected_lang,
            "available_subtitle_langs": available_langs,
            "transcripts_by_lang": transcripts_by_lang,
            "has_subtitle": len(transcripts_by_lang) > 0,
        }

        if include_comments:
            raw_comments = info.get("comments") or []
            result["comments"] = [
                {
                    "author": c.get("author"),
                    "text": c.get("text"),
                    "likes": c.get("like_count"),
                }
                for c in raw_comments
            ]

        return result


@app.get("/health")
def health_check():
    return {"status": "ok"}


@app.post("/api/tiktok/extract")
def extract_post(payload: ExtractRequest):
    url_str = str(payload.url)
    if not is_valid_tiktok_url(url_str):
        raise HTTPException(status_code=400, detail="URL harus berasal dari domain tiktok.com")

    try:
        data = run_extraction(url_str, include_comments=payload.include_comments)
        return {"success": True, "data": data}
    except yt_dlp.utils.DownloadError as exc:
        raise HTTPException(status_code=502, detail=f"Gagal mengambil data TikTok: {exc}") from exc
    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc


@app.get("/api/tiktok/extract")
def extract_get(
    url: str = Query(..., description="URL video TikTok"),
    include_comments: bool = Query(False, description="Sertakan komentar teratas"),
):
    if not is_valid_tiktok_url(url):
        raise HTTPException(status_code=400, detail="URL harus berasal dari domain tiktok.com")

    try:
        data = run_extraction(url, include_comments=include_comments)
        return {"success": True, "data": data}
    except yt_dlp.utils.DownloadError as exc:
        raise HTTPException(status_code=502, detail=f"Gagal mengambil data TikTok: {exc}") from exc
    except Exception as exc:
        raise HTTPException(status_code=500, detail=str(exc)) from exc