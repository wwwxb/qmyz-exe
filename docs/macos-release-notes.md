# QMYZ macOS 版（自动构建，随 main 分支更新）

由 GitHub Actions 在真正的 macOS 上打包：`QMYZ.app` 内置 Python 运行环境与题库，**不需要安装 Python**。

| 附件 | 适用机器 |
|---|---|
| `QMYZ-macOS-arm64.zip` | Apple Silicon（M1 / M2 / M3 / M4） |
| `QMYZ-macOS-x64.zip` | Intel 处理器 Mac |
| `*.sha256` | 校验和（`shasum -a 256 -c 文件名`） |

## 使用方法

1. 根据机型下载对应 zip，解压得到 `QMYZ.app`；
2. 把 `QMYZ.app` 拖进「应用程序」文件夹；
3. **首次打开**：包未经过 Apple 公证，系统会拦截。
   - macOS 15 及以上：打开「系统设置 → 隐私与安全性」，在底部点「仍要打开」；
   - 或者打开「终端」执行：`xattr -dr com.apple.quarantine /Applications/QMYZ.app`，然后再双击；
4. 粘贴登录 URL → 获取课程 → 选课程 → 设置答题量 / 准确度 → 开始刷题。

## 题库位置

首次启动会把内置题库复制到：

```
~/Library/Application Support/QMYZ/qmyz/
```

之后把新的 `<课程ID>.csv` 放进这个目录即可覆盖题库；界面里的「打开题库目录」会直接打开它。

## 说明

- 兼容 macOS 10.15 及以上（Apple Silicon 需 macOS 11+）；
- 由于没有 Apple Developer 证书，这个包是 **ad-hoc 签名、未公证** 的；若要做成双击即开、无任何提示，需要自己的 Apple Developer ID 证书做签名 + 公证（$99/年）。
