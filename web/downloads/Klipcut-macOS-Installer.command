#!/bin/bash
set -e

echo "============================================"
echo "  Klipcut Local Installer for macOS"
echo "============================================"

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew not found. Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

brew install git ffmpeg python@3.12 || true

INSTALL_DIR="$HOME/Klipcut"
if [ ! -d "$INSTALL_DIR" ]; then
  git clone https://github.com/shivrajkumar3699-oss/Klipcut.git "$INSTALL_DIR"
else
  git -C "$INSTALL_DIR" pull
fi

cd "$INSTALL_DIR"
PYTHON_BIN="$(brew --prefix python@3.12)/bin/python3.12"
if [ ! -x "$PYTHON_BIN" ]; then
  PYTHON_BIN="python3"
fi

"$PYTHON_BIN" -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

echo ""
echo "Klipcut is ready! Opening http://127.0.0.1:8765 ..."
(sleep 2 && open http://127.0.0.1:8765) &
python -m studio.server
