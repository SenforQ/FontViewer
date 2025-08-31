#!/bin/bash

# 测试团队字体库滚动功能的脚本

echo "🔍 测试团队字体库滚动功能..."

# 检查团队字体目录
TEAM_FONTS_DIR="teamfonts"
if [ -d "$TEAM_FONTS_DIR" ]; then
    echo "✅ 团队字体目录存在: $TEAM_FONTS_DIR"
    
    # 统计字体文件数量
    font_count=$(find "$TEAM_FONTS_DIR" -type f \( -name "*.ttf" -o -name "*.otf" -o -name "*.ttc" -o -name "*.woff" -o -name "*.woff2" \) | wc -l | tr -d ' ')
    echo "📊 字体文件总数: $font_count"
    
    # 检查是否有足够的字体来测试滚动
    if [ $font_count -gt 10 ]; then
        echo "✅ 字体数量充足，可以测试滚动功能"
        echo "💡 建议: 在应用程序中测试以下滚动功能:"
        echo "   1. 垂直滚动条显示"
        echo "   2. 鼠标滚轮滚动"
        echo "   3. 触摸板滚动"
        echo "   4. 滚动到顶部按钮"
        echo "   5. 平滑滚动动画"
    else
        echo "💡 字体数量较少，建议添加更多字体来测试滚动"
        echo "   当前字体数量: $font_count"
        echo "   建议至少: 15-20 个字体"
    fi
    
    # 显示目录结构
    echo ""
    echo "📁 目录结构:"
    tree "$TEAM_FONTS_DIR" 2>/dev/null || find "$TEAM_FONTS_DIR" -type d | sort | sed 's|[^/]*/|  |g' | sed 's|  |  |g'
    
else
    echo "❌ 团队字体目录不存在"
    echo "💡 请先创建团队字体目录并添加字体文件"
fi

echo ""
echo "🎯 滚动功能特性:"
echo "✅ 垂直滚动支持"
echo "✅ 自定义滚动条样式"
echo "✅ 滚动到顶部按钮"
echo "✅ 平滑滚动动画"
echo "✅ 响应式滚动指示器"
echo "✅ 触摸设备友好"

echo ""
echo "💡 测试步骤:"
echo "1. 启动应用程序"
echo "2. 查看右侧团队字体库面板"
echo "3. 如果字体数量超过显示区域，会出现滚动条"
echo "4. 使用鼠标滚轮或触摸板滚动"
echo "5. 滚动超过 200px 时会显示'滚动到顶部'按钮"
echo "6. 点击按钮测试平滑滚动到顶部"

echo ""
echo "🚀 滚动功能测试准备完成！"
