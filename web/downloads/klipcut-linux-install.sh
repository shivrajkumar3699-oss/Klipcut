#!/usr/bin/env bash
set -euo pipefail

echo "============================================"
echo "  Klipcut Local Installer for Linux"
echo "============================================"

if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update
  sudo apt-get install -y git ffmpeg python3 python3-venv python3-pip
elif command -v dnf >/dev/null 2>&1; then
  sudo dnf install -y git ffmpeg python3 python3-pip
elif command -v pacman >/dev/null 2>&1; then
  sudo pacman -Sy --noconfirm git ffmpeg python python-pip
else
  echo "Please ensure git, ffmpeg, python3 (3.10+), and python3-venv are installed."
fi

INSTALL_DIR="${HOME}/Klipcut"
if [ ! -d "$INSTALL_DIR" ]; then
  git clone https://github.com/shivrajkumar3699-oss/Klipcut.git "$INSTALL_DIR"
else
  git -C "$INSTALL_DIR" pull
fi

cd "$INSTALL_DIR"
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

echo ""
echo "Klipcut is ready! Starting at http://127.0.0.1:8765 ..."
(sleep 2 && xdg-open http://127.0.0.1:8765 >/dev/null 2>&1 || true) &
python -m studio.server
