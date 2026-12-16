# 修改记录（相对上游 shibig666/QMYZ）

依 GPL-3.0 §5(a) 声明：**本程序修改过**，修改内容如下。

## v1.0.0

### 新增
- `app/gui.py`：tkinter 图形界面
  - 粘贴登录 URL → 抓取 `JSESSIONID`，在线获取课程列表（失败时回退到本地题库课程）
  - 课程下拉框、答题量、准确度设置
  - 日志框：把 `sys.stdout` 重定向到 UI 队列，上游所有 `print` 直接进入界面
  - 可停止的答题循环（上游 `qm_auto.auto_do()` 在 `num<=0` 时是 `while True`，无法外部停止）
  - 题库查找顺序：exe 同级 `qmyz\` → `_internal\qmyz\` → `_MEIPASS\qmyz\` → 开发态 `app\qmyz\`
  - `--selftest <file>`：无人工干预的自检模式（验证 tkinter、题库、依赖是否在冻结环境中可用）
- `qmyz.spec`：PyInstaller onedir 打包描述（无控制台、排除 numpy/pandas/PIL 等无用依赖）
- `pack.py`：组装回发布目录并打 zip
- `docs/`：使用说明、构建方案、源码获取说明
- `LICENSE.txt`：GPL-3.0 全文（同时保留在 `app/` 内）

### 未改动
- `app/fight.py`、`app/qm_cli.py`、`app/qm_auto.py`、`app/qm_utils/*`、`app/qmyz/*.csv` 与上游完全一致。

### 分发说明
- 仓库只包含源码；二进制（`QMYZ.exe` 与 `_internal`）以 Release 附件形式提供，构建脚本可完整复现。
- 按 GPL-3.0，分发二进制时必须同时提供对应完整源码。

## macOS 支持（2026-12-16）

### 新增
- `qmyz-macos.spec`：PyInstaller 打包 macOS `.app`（BUNDLE + Info.plist，ad-hoc 签名）
- `build_mac.sh`：macOS 本机构建脚本（python.org 带 Tk 的 Python 3.13 + PyInstaller 6.18.0）
- `.github/workflows/build-macos.yml`：GitHub Actions 在 `macos-15-intel` 上构建 universal2 通用二进制（`target_arch='universal2'`，PyCryptodome 用 universal2 wheel），并把 `QMYZ-macOS-universal2.zip` 发布到 Release `macos-build`
- `docs/macos-release-notes.md`：macOS 版使用说明与首次打开放行步骤

### 修改
- `app/gui.py`
  - 打开题库目录按钮改为跨平台：Windows `os.startfile`，macOS `open`，其他 `xdg-open`
  - macOS 下题库目录优先 `~/Library/Application Support/QMYZ/qmyz`，首次启动从内置题库复制过去（不在 `.app` 包内写文件，避免破坏签名）
  - `main()` 启动时调用 `seed_mac_banks()`；Windows 行为不变

### 未改动
- `app/fight.py`、`app/qm_cli.py`、`app/qm_auto.py`、`app/qm_utils/*`、`app/qmyz/*.csv` 与上游完全一致。
