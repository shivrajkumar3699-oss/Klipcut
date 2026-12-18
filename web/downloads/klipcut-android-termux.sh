#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "============================================"
echo "  Klipcut Local Installer for Android (Termux)"
echo "============================================"

pkg update -y && pkg upgrade -y
pkg install -y git python ffmpeg

cd "$HOME"
if [ ! -d "Klipcut" ]; then
  git clone https://github.com/shivrajkumar3699-oss/Klipcut.git Klipcut
else
  cd Klipcut && git pull && cd "$HOME"
fi

cd "$HOME/Klipcut"
python -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

echo ""
echo "Klipcut is running! Open Chrome and go to: http://127.0.0.1:8765"
python -m studio.server
