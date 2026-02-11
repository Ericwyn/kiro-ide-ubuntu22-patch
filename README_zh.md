# Kiro IDE Patch for Ubuntu 22

这是 Kiro IDE 的补丁，使其能够在 Ubuntu 22.04 上正常运行。

## 问题背景

Kiro IDE 基于 VSCode 进行打包，但由于打包过程中 glibc 的兼容性问题，导致无法在 Ubuntu 22 上运行。

我们通过手动替换与 glibc 相关的依赖包（主要是 `@vscode/spdlog` 与 `@vscode/sqlite3`）来解决这个问题。

## 手动修复步骤

### 1. 下载并解压 Kiro IDE

从发布页面下载 Kiro IDE：

```
https://prod.download.desktop.kiro.dev/releases/stable/linux-x64/signed/0.9.2/tar/kiro-ide-0.9.2-stable-linux-x64.tar.gz
```

解压后进入 Kiro IDE 安装目录：

```shell
ericwyn@ericwyn-ser:/opt/Kiro/0.9.2$ tree -L 1
.
├── bin
├── chrome_100_percent.pak
├── chrome_200_percent.pak
├── chrome_crashpad_handler
├── chrome-sandbox
├── icudtl.dat
├── kiro
├── libEGL.so
├── libffmpeg.so
├── libGLESv2.so
├── libvk_swiftshader.so
├── libvulkan.so.1
├── LICENSES.chromium.html
├── locales
├── node_modules
├── package.json
├── package-lock.json
├── resources
├── resources.pak
├── snapshot_blob.bin
├── v8_context_snapshot.bin
└── vk_swiftshader_icd.json
```

### 2. 安装依赖

确保已安装 `npm`，然后在 Kiro IDE 安装目录下安装所需的依赖：

```shell
ericwyn@ericwyn-ser:/opt/Kiro/0.9.2$ npm install @vscode/spdlog @vscode/sqlite3

added 13 packages in 44s
```

安装完成后，可以看到 `node_modules` 目录中新增了相关依赖：

```shell
ericwyn@ericwyn-ser:/opt/Kiro/0.9.2$ ls node_modules/
bindings  file-uri-to-path  minipass  mkdirp          tar      yallist
chownr    @isaacs           minizlib  node-addon-api  @vscode
ericwyn@ericwyn-ser:/opt/Kiro/0.9.2$ ls node_modules/@vscode/
node-addon-api  spdlog  sqlite3
```

### 3. 替换依赖包

将新安装的依赖包复制到 Kiro IDE 的实际加载路径：

```shell
cp node_modules/@vscode/spdlog node_modules/@vscode/sqlite3 resources/app/node_modules/@vscode/
```

### 4. 验证修复

运行 Kiro IDE，确认是否能够正常启动：

```shell
ericwyn@ericwyn-ser:/opt/Kiro/0.9.2$ ./kiro
```

日志中可能会显示一些警告信息，但核心功能应该可以正常使用。

## 快捷脚本

或者直接使用提供的补丁脚本自动完成上述步骤：

```shell
bash ./kiro_ide_ubuntu_22_patch.sh
```

## 已验证版本

以下版本已经过验证，可以通过此方法修复：

- 0.9.2
- 0.7.45