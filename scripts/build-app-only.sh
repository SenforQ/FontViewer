#!/bin/bash

# 只构建应用程序包的脚本
# 避免 DMG 构建问题

set -e

echo "🚀 开始构建 font-viewer 应用程序..."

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
    
    # 测试字体访问
    echo ""
    echo "🔍 测试字体访问功能..."
    echo "请运行应用程序来测试字体列表功能"
    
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
echo "💡 提示: 运行应用程序后，如果仍然提示不支持字体API，请检查:"
echo "   1. 应用程序是否有足够的文件系统权限"
echo "   2. 是否在 macOS 安全设置中允许了应用程序访问文件"
echo "   3. 控制台日志中是否有字体扫描的错误信息"
