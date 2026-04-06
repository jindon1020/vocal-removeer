#!/bin/bash
# Setup script for vocal-remover skill dependencies

set -e

echo "Setting up vocal-remover dependencies..."

# Check and install ffmpeg
if ! command -v ffmpeg &> /dev/null; then
    echo "Installing ffmpeg via Homebrew..."
    brew install ffmpeg
else
    echo "ffmpeg already installed: $(ffmpeg -version | head -n1)"
fi

# Check and install yt-dlp
if ! command -v yt-dlp &> /dev/null; then
    echo "Installing yt-dlp via Homebrew..."
    brew install yt-dlp
else
    echo "yt-dlp already installed: $(yt-dlp --version)"
fi

# Create demucs virtual environment
DEMUCS_VENV="$HOME/.venvs/demucs_env"
if [ ! -d "$DEMUCS_VENV" ]; then
    echo "Creating demucs virtual environment..."
    python3 -m venv "$DEMUCS_VENV"
fi

echo "Installing demucs and torchcodec in virtual environment..."
"$DEMUCS_VENV/bin/pip" install -q demucs torchcodec

echo ""
echo "✅ Setup complete! Demucs is installed at: $DEMUCS_VENV"
echo ""
echo "To process a video, run the process.sh script with a video URL."
