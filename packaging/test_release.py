"""Run from the repository root with the Neptune development interpreter."""
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

spec = Path("packaging/neptune.iss").read_text(encoding="utf-8")
sources = re.findall(r'^Source: "([^"]+)"', spec, re.M)
expected = {
    "src/__init__.py", "src/main.py", "src/ui/main_window.py",
    "src/ui/neptune_banner.py", "src/utils/audio_utils.py",
    "src/tts_engine/tts_model.py", "LICENCES.md", "launch.pyw",
}
with tempfile.TemporaryDirectory() as temp:
    root = Path(temp)
    for source in sources:
        if source == "{#Payload}\\*":
            continue
        path = (Path("packaging") / source).resolve()
        name = path.relative_to(Path.cwd()).as_posix()
        if name == "packaging/launch.pyw":
            name = "launch.pyw"
        expected.remove(name)
        (root / name).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, root / name)
    assert not expected, expected
    env = dict(os.environ, QT_QPA_PLATFORM="offscreen", LOCALAPPDATA=temp, PYTHONPATH="")
    subprocess.run([sys.executable, "-c", """
from PyQt6.QtCore import QTimer
from PyQt6.QtWidgets import QApplication
import runpy
import qasync
from pathlib import Path
original = qasync.QEventLoop.run_forever
def smoke(loop):
    def check():
        app = QApplication.instance()
        from src.tts_engine.tts_model import AUDIO_DIR
        ok = (any(w.isVisible() for w in app.topLevelWidgets())
              and AUDIO_DIR == Path.cwd() / 'Neptune' / 'audio')
        Path('result').write_text(app.applicationVersion() if ok else 'failed')
        app.quit()
    QTimer.singleShot(300, check)
    return original(loop)
qasync.QEventLoop.run_forever = smoke
runpy.run_path('launch.pyw')
"""], cwd=root, env=env, check=True, timeout=40)
    version = (root / "result").read_text()
    assert re.fullmatch(r"\d+\.\d+\.\d+", version)
exe = Path(f"dist/Neptune-{version}-Windows-x64-Setup.exe")
assert hashlib.sha256(exe.read_bytes()).hexdigest() == exe.with_suffix(".sha256").read_text().split()[0]
for item in ("src/audio/test.mp3", "audio/ref.wav", ".env", "model.safetensors"):
    subprocess.run(["git", "check-ignore", "-q", "--", item], check=True)
print("OK", version, "manifest, startup, audio path, SHA-256, Git exclusions")
