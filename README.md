# Kiro IDE Patch for Ubuntu 22

[中文README](README_zh.md)

This patch enables Kiro IDE to run properly on Ubuntu 22.04.

## Background

Kiro IDE is packaged based on VSCode, but due to glibc compatibility issues during the packaging process, it cannot run on Ubuntu 22.

We resolve this issue by manually replacing glibc-related dependencies (primarily `@vscode/spdlog` and `@vscode/sqlite3`).

## Manual Fix Steps

### 1. Download and Extract Kiro IDE

Download Kiro IDE from the releases page:

```
https://prod.download.desktop.kiro.dev/releases/stable/linux-x64/signed/0.9.2/tar/kiro-ide-0.9.2-stable-linux-x64.tar.gz
```

Extract the archive and navigate to the Kiro IDE installation directory:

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

### 2. Install Dependencies

Ensure `npm` is installed, then install the required dependencies in the Kiro IDE installation directory:

```shell
ericwyn@ericwyn-ser:/opt/Kiro/0.9.2$ npm install @vscode/spdlog @vscode/sqlite3

added 13 packages in 44s
```

After installation, you can see the newly added dependencies in the `node_modules` directory:

```shell
ericwyn@ericwyn-ser:/opt/Kiro/0.9.2$ ls node_modules/
bindings  file-uri-to-path  minipass  mkdirp          tar      yallist
chownr    @isaacs           minizlib  node-addon-api  @vscode
ericwyn@ericwyn-ser:/opt/Kiro/0.9.2$ ls node_modules/@vscode/
node-addon-api  spdlog  sqlite3
```

### 3. Replace Dependencies

Copy the newly installed dependencies to the actual loading path of Kiro IDE:

```shell
cp node_modules/@vscode/spdlog node_modules/@vscode/sqlite3 resources/app/node_modules/@vscode/
```

### 4. Verify the Fix

Run Kiro IDE to verify that it starts correctly:

```shell
ericwyn@ericwyn-ser:/opt/Kiro/0.9.2$ ./kiro
```

Some warning messages may appear in the logs, but the core functionality should work properly.

## Quick Script

Alternatively, use the provided patch script to automatically complete the above steps:

```shell
bash ./kiro_ide_ubuntu_22_patch.sh
```

## Verified Versions

The following versions have been tested and can be fixed using this method:

- 0.9.2
- 0.7.45