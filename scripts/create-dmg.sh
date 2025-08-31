#!/bin/bash

# 简单的 DMG 创建脚本
# 使用系统自带的 hdiutil 工具

set -e

# 参数检查
if [ $# -ne 3 ]; then
    echo "Usage: $0 <app_path> <output_dmg> <volume_name>"
    exit 1
fi

APP_PATH="$1"
OUTPUT_DMG="$2"
VOLUME_NAME="$3"

# 检查应用是否存在
if [ ! -d "$APP_PATH" ]; then
    echo "Error: Application not found at $APP_PATH"
    exit 1
fi

# 创建临时目录
TEMP_DIR=$(mktemp -d)
echo "Created temporary directory: $TEMP_DIR"

# 复制应用到临时目录
cp -R "$APP_PATH" "$TEMP_DIR/"

# 创建 DMG
echo "Creating DMG: $OUTPUT_DMG"
hdiutil create -volname "$VOLUME_NAME" -srcfolder "$TEMP_DIR" -ov -format UDZO "$OUTPUT_DMG"

# 清理临时目录
rm -rf "$TEMP_DIR"
echo "Cleaned up temporary directory"

echo "DMG created successfully: $OUTPUT_DMG"
