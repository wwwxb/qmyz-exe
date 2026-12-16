#!/usr/bin/env bash
# 在 macOS 上构建 QMYZ.app（需要带 tkinter 的 Python 3.10+，推荐 python.org 安装包）
# 可选环境变量：PYTHON=/path/to/python3 ; PIP_INDEX_URL=https://pypi.tuna.tsinghua.edu.cn/simple
set -euo pipefail
cd "$(dirname "$0")"

PY="${PYTHON:-}"
if [ -z "$PY" ]; then
  for cand in \
    /Library/Frameworks/Python.framework/Versions/3.13/bin/python3 \
    /opt/homebrew/bin/python3.13 \
    /usr/local/bin/python3.13 \
    python3; do
    if command -v "$cand" >/dev/null 2>&1 && "$cand" -c "import tkinter" >/dev/null 2>&1; then
      PY="$cand"; break
    fi
  done
fi
if [ -z "$PY" ]; then
  echo "ERROR: 找不到带 tkinter 的 Python。请先安装 python.org 的 Python 3.13（自带 Tk）。" >&2
  exit 1
fi
echo "== Python: $("$PY" --version) ($("$PY" -c 'import platform;print(platform.machine())'))"
echo "== Tk: $("$PY" -c 'import tkinter;print(tkinter.TkVersion)')"

"$PY" -m venv .venv-mac
# shellcheck disable=SC1091
source .venv-mac/bin/activate
python -m pip install --upgrade pip >/dev/null
pip install "pyinstaller==6.18.0" "requests>=2.32.3,<3"
# PyCryptodome 强制用 universal2 wheel：x64 构建机上 pip 默认会挑 x86_64-only 的 wheel，
# 那样 universal2 合并会失败（或产物只剩 x86_64）。
WHEELS="$(mktemp -d)"
pip download "pycryptodome>=3.20" --only-binary=:all: --no-deps \
  --platform macosx_10_9_universal2 --python-version 3.13 --implementation cp --abi abi3 \
  -d "$WHEELS"
pip install "$WHEELS"/pycryptodome-*universal2*.whl
python -c "import Crypto, sys; print('pycryptodome', Crypto.__version__)"

rm -rf build-mac dist-mac
python -m PyInstaller qmyz-macos.spec --noconfirm --distpath dist-mac --workpath build-mac

APP="dist-mac/QMYZ.app"
if [ ! -d "$APP" ]; then echo "ERROR: 没有产出 $APP" >&2; exit 1; fi

# 没有证书时确认 ad-hoc 签名完整（Apple Silicon 必须）
if ! codesign --verify --deep --strict "$APP" >/dev/null 2>&1; then
  echo "== ad-hoc signing"
  codesign --force --deep --sign - "$APP"
fi
codesign --verify --deep --strict "$APP"
file "$APP/Contents/MacOS/QMYZ"
du -sh "$APP"
echo "OK: $APP"
