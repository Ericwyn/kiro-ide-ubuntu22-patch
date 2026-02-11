#!/bin/bash

# Kiro IDE Ubuntu 22.04 Patch Script
#
# 下载 Universal 版本的 Kiro IDE，解压 .tar.gz 文件后，进入到程序目录内运行此脚本
# Download the Universal version of Kiro IDE, extract the .tar.gz file, and run this script inside the directory
# 本地安装 spdlog 和 sqlite3 两个 vscode 的依赖
# Install spdlog and sqlite3 dependencies locally
# (kiro 基于 vscode 进行定制，但是打包的时候使用的 spdlog 和 sqlite3 版本与 ubuntu 22.04 不兼容)
# (kiro is based on vscode, but the spdlog and sqlite3 versions used during packaging are incompatible with ubuntu 22.04)

set -e  # Exit on error

echo "========================================"
echo "  Kiro IDE Ubuntu 22.04 Patch Tool"
echo "========================================"
echo ""

# Check dependencies / 检查依赖
if ! command -v npm &> /dev/null; then
    echo "错误: 未找到 npm，请先安装 Node.js 和 npm"
    echo "Error: npm not found, please install Node.js and npm first"
    exit 1
fi

# Check directory structure / 检查目录结构
if [ ! -d "resources/app/node_modules/@vscode" ]; then
    echo "错误: 当前目录不是有效的 Kiro IDE 安装目录"
    echo "Error: Current directory is not a valid Kiro IDE installation directory"
    echo "请确保您在 Kiro IDE 解压后的目录中运行此脚本"
    echo "Please ensure you are running this script in the extracted Kiro IDE directory"
    exit 1
fi

# Check if backup directory exists / 检查备份目录是否存在
BACKUP_DIR="app_node_backup"
if [ -d "$BACKUP_DIR" ]; then
    echo "警告: 备份目录 $BACKUP_DIR 已存在"
    echo "Warning: Backup directory $BACKUP_DIR already exists"
    read -p "继续吗？原有备份将被覆盖 / Continue? Existing backup will be overwritten (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "操作已取消 / Operation cancelled"
        exit 0
    fi
    rm -rf "$BACKUP_DIR"
fi

# Install dependencies / 安装依赖
echo "[1/3] 正在安装 @vscode/spdlog 和 @vscode/sqlite3..."
echo "[1/3] Installing @vscode/spdlog and @vscode/sqlite3..."
npm install @vscode/spdlog @vscode/sqlite3

# Check if installation was successful / 检查安装是否成功
if [ ! -d "node_modules/@vscode" ]; then
    echo "错误: 依赖安装失败 / Error: Dependency installation failed"
    exit 1
fi

# Backup old dependencies / 备份旧的依赖
echo "[2/3] 正在备份原有依赖..."
echo "[2/3] Backing up original dependencies..."
mkdir -p "$BACKUP_DIR"
mv resources/app/node_modules/@vscode/spdlog resources/app/node_modules/@vscode/sqlite3 "$BACKUP_DIR/" 2>/dev/null || true

# Replace dependencies / 替换依赖
echo "[3/3] 正在替换依赖包..."
echo "[3/3] Replacing dependency packages..."
cp -r node_modules/@vscode/spdlog node_modules/@vscode/sqlite3 resources/app/node_modules/@vscode/

# Verify replacement result / 验证替换结果
echo ""
echo "========================================"
echo "  补丁应用完成！ / Patch Applied Successfully!"
echo "========================================"
echo ""
echo "替换的依赖包 / Replaced packages:"
ls -lh resources/app/node_modules/@vscode/spdlog resources/app/node_modules/@vscode/sqlite3 2>/dev/null || echo "无法显示文件信息 / Unable to display file information"
echo ""
echo "原有依赖已备份到 / Original dependencies backed up to: $BACKUP_DIR"
echo ""
echo "您现在可以运行 ./kiro 来启动 Kiro IDE"
echo "You can now run ./kiro to start Kiro IDE"