#!/bin/bash
# Process a video URL to extract instrumental track
# Usage: process.sh "VIDEO_URL" [OUTPUT_NAME]

set -e

VIDEO_URL="$1"
OUTPUT_NAME="$2"
DEMUCS_VENV="$HOME/.venvs/demucs_env"
WORK_DIR="$HOME/music_extract"

if [ -z "$VIDEO_URL" ]; then
    echo "Usage: process.sh \"VIDEO_URL\" [OUTPUT_NAME]"
    echo "Example: process.sh \"https://youtube.com/watch?v=xxx\" \"my_song\""
    exit 1
fi

# Default output name from video title if not provided
if [ -z "$OUTPUT_NAME" ]; then
    OUTPUT_NAME="track"
fi

mkdir -p "$WORK_DIR"
cd "$WORK_DIR"

echo "=== Step 1: Checking dependencies ==="
command -v ffmpeg >/dev/null || { echo "ffmpeg not found. Run setup.sh first."; exit 1; }
command -v yt-dlp >/dev/null || { echo "yt-dlp not found. Run setup.sh first."; exit 1; }
[ -d "$DEMUCS_VENV" ] || { echo "demucs venv not found. Run setup.sh first."; exit 1; }

echo "=== Step 2: Downloading video ==="
# Try audio-only first, fallback to video
if yt-dlp --list-formats "$VIDEO_URL" 2>/dev/null | grep -q "audio only"; then
    echo "Downloading audio..."
    yt-dlp -f "bestaudio[ext=m4a]" --audio-format wav --audio-quality 0 -o "${OUTPUT_NAME}.%(ext)s" "$VIDEO_URL"
    AUDIO_FILE="${OUTPUT_NAME}.wav"
else
    echo "Downloading video (will extract audio)..."
    yt-dlp -f "bestaudio" -o "${OUTPUT_NAME}.%(ext)s" "$VIDEO_URL" || \
    yt-dlp -f "bestvideo+bestaudio" -o "${OUTPUT_NAME}.%(ext)s" "$VIDEO_URL"
    # Find downloaded file and convert to wav
    SOURCE_FILE=$(ls "${OUTPUT_NAME}".* 2>/dev/null | head -1)
    AUDIO_FILE="${OUTPUT_NAME}.wav"
    echo "Extracting audio with ffmpeg..."
    ffmpeg -i "$SOURCE_FILE" -vn -acodec pcm_s16le -ar 44100 -ac 2 "$AUDIO_FILE" -y
    rm -f "$SOURCE_FILE"
fi

echo "=== Step 3: Separating vocals with Demucs AI ==="
"$DEMUCS_VENV/bin/demucs" --two-stems=vocals "$AUDIO_FILE"

# Find the separated track directory
TRACK_DIR=$(ls -d "$WORK_DIR"/separated/htdemucs/*/ 2>/dev/null | grep "$(basename "$AUDIO_FILE" .wav)" | head -1)
if [ -z "$TRACK_DIR" ]; then
    TRACK_DIR=$(ls -d "$WORK_DIR"/separated/htdemucs/*/ 2>/dev/null | tail -1)
fi

INSTRUMENTAL_WAV="$TRACK_DIR/no_vocals.wav"
FINAL_MP3="$WORK_DIR/${OUTPUT_NAME}_instrumental.mp3"

echo "=== Step 4: Converting to MP3 ==="
ffmpeg -i "$INSTRUMENTAL_WAV" -vn -acodec libmp3lame -b:a 320k -ar 44100 "$FINAL_MP3" -y

echo ""
echo "✅ Done! Instrumental saved to:"
echo "   $FINAL_MP3"
echo ""
echo "Vocals also available at:"
echo "   ${TRACK_DIR}vocals.wav"
