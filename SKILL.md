---
name: vocal-remover
description: "Extract audio from video URLs and use AI (Demucs) to remove vocals, creating high-quality instrumental tracks. Use when user wants to: remove vocals from a song/video to create karaoke tracks, extract and isolate instrumental from music videos, or create accompaniment tracks from performances. Supports YouTube, Tencent Video, Bilibili, and most video platforms supported by yt-dlp."
---

# Vocal Remover

## Overview

Downloads video/audio from a URL, then uses Meta's Demucs AI model to separate vocals from instrumentals, outputting a clean instrumental MP3 track.

## Workflow

### Step 1: Setup Environment

Check for required tools and install if missing:

```bash
which ffmpeg || brew install ffmpeg
which yt-dlp || brew install yt-dlp
```

For Demucs, check if virtual environment exists:

```bash
DEMUCS_VENV="$HOME/.venvs/demucs_env"
if [ ! -d "$DEMUCS_VENV" ]; then
    python3 -m venv "$DEMUCS_VENV"
    "$DEMUCS_VENV/bin/pip" install -q demucs torchcodec
fi
```

### Step 2: Download Video

```bash
mkdir -p ~/music_extract && cd ~/music_extract
yt-dlp -f "bestaudio[ext=m4a]" --audio-format wav --audio-quality 0 -o "%(title)s.%(ext)s" "VIDEO_URL"
```

If no audio-only format available, download best video and extract audio:
```bash
yt-dlp -f "FORMAT_ID" -o "%(title)s.%(ext)s" "VIDEO_URL"
# Then extract with ffmpeg:
ffmpeg -i "video.mp4" -vn -acodec pcm_s16le -ar 44100 -ac 2 "audio.wav"
```

Get available formats first: `yt-dlp --list-formats "VIDEO_URL"`

### Step 3: Separate Vocals with Demucs

```bash
DEMUCS_VENV="$HOME/.venvs/demucs_env"
"$DEMUCS_VENV/bin/demucs" --two-stems=vocals "audio.wav"
```

Output location: `~/music_extract/separated/htdemucs/<track>/`
- `no_vocals.wav` = instrumental (what user wants)
- `vocals.wav` = isolated vocal track

### Step 4: Convert to MP3

```bash
ffmpeg -i "no_vocals.wav" -vn -acodec libmp3lame -b:a 320k -ar 44100 "output.mp3"
```

## Supported Platforms

yt-dlp supports: YouTube, Bilibili, Tencent Video, Vimeo, Twitter/X, and 1000+ other sites.

## Quality Notes

- Demucs `htdemucs` model (default) is latest Hybrid Transformer — best quality but may occasionally need `mdx_extra_q` for certain tracks
- Output MP3 is 320kbps CBR by default
- Separation quality depends on audio complexity; some residual vocals may remain in complex mixes
