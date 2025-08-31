#!/bin/bash

# 构建用户字体版本的脚本

set -e

echo "🚀 开始构建用户字体版本..."

# 1. 前端构建
echo "📦 构建前端..."
npm run build

# 2. Rust 编译（只构建应用程序包）
echo "🔧 编译 Rust 代码..."
cd src-tauri
cargo build --release
cd ..

# 3. 检查构建结果
APP_PATH="src-tauri/target/release/bundle/macos/font-viewer Viewer.app"
if [ -d "$APP_PATH" ]; then
    echo "✅ 应用程序包构建成功: $APP_PATH"
    
    # 显示应用程序包信息
    echo "📱 应用程序包信息:"
    ls -la "$APP_PATH"
    
    # 测试字体目录配置
    echo ""
    echo "🔍 验证字体目录配置..."
    ./scripts/test-font-access.sh
    
    echo ""
    echo "💡 配置说明:"
    echo "✅ 只扫描用户字体目录: ~/Library/Fonts"
    echo "✅ 显示字体文件名而不是家族样式"
    echo "✅ 动态获取用户名，无需硬编码"
    echo "✅ 支持 TTF、OTF、TTC、WOFF、WOFF2 格式"
    
else
    echo "❌ 应用程序包构建失败"
    echo "请检查构建日志"
    exit 1
fi

echo ""
echo "🎉 构建完成！"
echo "📁 输出文件:"
echo "   - 应用程序包: $APP_PATH"
echo ""
echo "🎯 现在应用程序将:"
echo "   1. 只显示用户字体目录中的字体"
echo "   2. 显示字体的文件名（如 Roboto-Medium）"
echo "   3. 不再显示系统字体"
echo "   4. 自动适配不同的用户名"
