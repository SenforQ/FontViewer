#!/bin/bash

# 完整的构建脚本
# 包括前端构建、Rust 编译和 DMG 打包

set -e

echo "🚀 开始构建 font-viewer 项目..."

# 1. 前端构建
echo "📦 构建前端..."
npm run build

# 2. Rust 编译（只构建应用程序包）
echo "🔧 编译 Rust 代码..."
cd src-tauri
cargo build --release
cd ..

# 3. 创建 DMG 包
echo "📱 创建 DMG 安装包..."
APP_PATH="src-tauri/target/release/bundle/macos/font-viewer Viewer.app"
OUTPUT_DMG="font-viewer-viewer-$(date +%Y%m%d).dmg"
VOLUME_NAME="font-viewer Viewer"

if [ -d "$APP_PATH" ]; then
    ./scripts/create-dmg.sh "$APP_PATH" "$OUTPUT_DMG" "$VOLUME_NAME"
    echo "✅ DMG 创建成功: $OUTPUT_DMG"
else
    echo "❌ 应用程序包未找到，请先运行: npm run build:desktop"
    exit 1
fi

echo "🎉 构建完成！"
echo "📁 输出文件:"
echo "   - 应用程序包: $APP_PATH"
echo "   - DMG 安装包: $OUTPUT_DMG"
