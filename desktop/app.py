"""Native desktop app entry point for Klipcut (Windows / macOS / Linux)."""
import os
import socket
import sys
import threading
import time
import urllib.request
from pathlib import Path


def _app_data_dir() -> Path:
    if sys.platform == "win32":
        base = Path(os.environ.get("LOCALAPPDATA") or Path.home() / "AppData" / "Local")
    elif sys.platform == "darwin":
        base = Path.home() / "Library" / "Application Support"
    else:
        base = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local" / "share")
    d = base / "Klipcut"
    d.mkdir(parents=True, exist_ok=True)
    return d


def _redirect_stdio(log_dir: Path) -> None:
    """In PyInstaller --windowed mode, sys.stdout/stderr can be None."""
    log_file = log_dir / "klipcut.log"
    if sys.stdout is None:
        sys.stdout = open(log_file, "a", encoding="utf-8", buffering=1)
    if sys.stderr is None:
        sys.stderr = open(log_file, "a", encoding="utf-8", buffering=1)


def _add_ffmpeg_to_path() -> None:
    if sys.platform != "win32":
        return
    extra = []
    winget_pkgs = Path(os.environ.get("LOCALAPPDATA", "")) / "Microsoft" / "WinGet" / "Packages"
    if winget_pkgs.is_dir():
        for exe in winget_pkgs.glob("Gyan.FFmpeg*/*/bin/ffmpeg.exe"):
            extra.append(str(exe.parent))
    if getattr(sys, "frozen", False):
        meipass = Path(getattr(sys, "_MEIPASS", Path(sys.executable).parent))
        for candidate in (meipass / "ffmpeg", Path(sys.executable).parent / "ffmpeg", Path(sys.executable).parent):
            if (candidate / "ffmpeg.exe").is_file():
                extra.append(str(candidate))
    if extra:
        os.environ["PATH"] = os.pathsep.join(extra) + os.pathsep + os.environ.get("PATH", "")


def _pick_port(preferred: int = 8765) -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        if s.connect_ex(("127.0.0.1", preferred)) != 0:
            return preferred
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


def _wait_ready(url: str, timeout: float = 30.0) -> bool:
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            with urllib.request.urlopen(url, timeout=1.5) as r:
                if r.status == 200:
                    return True
        except Exception:
            time.sleep(0.25)
    return False


def main() -> None:
    app_dir = _app_data_dir()
    _redirect_stdio(app_dir)
    _add_ffmpeg_to_path()

    data_dir = app_dir / "data"
    data_dir.mkdir(parents=True, exist_ok=True)
    os.environ.setdefault("PEAKCUT_DATA", str(data_dir))
    os.environ.setdefault("PEAKCUT_HOST", "127.0.0.1")
    port = _pick_port(int(os.environ.get("PEAKCUT_PORT") or "8765"))
    os.environ["PEAKCUT_PORT"] = str(port)
    os.environ["PEAKCUT_PUBLIC_URL"] = f"http://127.0.0.1:{port}"

    import uvicorn
    import webview
    from studio.server import app as fastapi_app

    server = uvicorn.Server(
        uvicorn.Config(
            fastapi_app,
            host="127.0.0.1",
            port=port,
            log_level="warning",
            access_log=False,
        )
    )
    threading.Thread(target=server.run, daemon=True).start()

    _wait_ready(f"http://127.0.0.1:{port}/healthz", timeout=30.0)

    if getattr(sys, "frozen", False):
        base = Path(getattr(sys, "_MEIPASS", Path(sys.executable).parent))
    else:
        base = Path(__file__).resolve().parent.parent

    ico = base / "desktop" / "klipcut.ico"
    if not ico.is_file():
        ico = base / "web" / "brand" / "logo-mark.png"

    window_kwargs = {
        "title": "Klipcut",
        "url": f"http://127.0.0.1:{port}/app",
        "width": 1280,
        "height": 820,
        "min_size": (960, 640),
        "background_color": "#050505",
    }
    try:
        webview.create_window(**window_kwargs)
        webview.start(icon=str(ico) if ico.is_file() else None)
    except TypeError:
        webview.start()
    finally:
        server.should_exit = True


if __name__ == "__main__":
    main()
