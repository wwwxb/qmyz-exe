# -*- mode: python ; coding: utf-8 -*-
# PyInstaller spec：macOS .app（PyInstaller 6.x + python.org Python 3.13，含 Tk）
# 用法： pyinstaller qmyz-macos.spec --noconfirm --distpath dist-mac --workpath build-mac
import os

APP_NAME = "QMYZ"

a = Analysis(
    ["app/gui.py"],
    pathex=["app"],
    binaries=[],
    # 题库整目录随包分发；macOS 首次启动时 gui.py 会复制到 ~/Library/Application Support/QMYZ/qmyz
    datas=[("app/qmyz", "qmyz")],
    hiddenimports=[
        "Crypto.Cipher.AES",
        "Crypto.Util.Padding",
        "qm_utils",
        "qm_utils.qm",
        "qm_utils.qm_tools",
    ],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[
        "matplotlib", "numpy", "pandas", "scipy", "PIL", "IPython",
        "pytest", "setuptools", "pip", "pydoc_data", "test",
    ],
    noarchive=False,
)
pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name=APP_NAME,
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch='universal2',  # 通用二进制：同时包含 arm64 与 x86_64，Apple Silicon / Intel 均可运行
    codesign_identity=None,    # 未提供证书时 PyInstaller 做 ad-hoc 签名
    entitlements_file=None,
)

coll = COLLECT(
    exe,
    a.binaries,
    a.datas,
    strip=False,
    upx=False,
    upx_exclude=[],
    name=APP_NAME,
)

app = BUNDLE(
    coll,
    name=APP_NAME + ".app",
    icon=None,
    bundle_identifier="com.wwwxb.qmyz",
    info_plist={
        "CFBundleDisplayName": "QMYZ 青马易战刷题助手",
        "CFBundleName": "QMYZ",
        "CFBundleShortVersionString": "1.0.0",
        "CFBundleVersion": "1.0.0",
        "CFBundleDevelopmentRegion": "zh_CN",
        "LSMinimumSystemVersion": "10.15",
        "NSHighResolutionCapable": True,
        "LSApplicationCategoryType": "public.app-category.education",
        "NSHumanReadableCopyright": "GPL-3.0 · 基于 shibig666/QMYZ",
    },
)
