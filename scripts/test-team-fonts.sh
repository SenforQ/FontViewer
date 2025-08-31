#!/bin/bash

# 测试团队字体功能的脚本

echo "🔍 测试团队字体功能..."

# 检查团队字体目录
TEAM_FONTS_DIR="teamfonts"
if [ -d "$TEAM_FONTS_DIR" ]; then
    echo "✅ 团队字体目录存在: $TEAM_FONTS_DIR"
    
    # 检查目录权限
    if [ -r "$TEAM_FONTS_DIR" ]; then
        echo "   ✅ 可读"
        if [ -w "$TEAM_FONTS_DIR" ]; then
            echo "   ✅ 可写"
        else
            echo "   ❌ 不可写"
        fi
    else
        echo "   ❌ 不可读"
    fi
    
    # 统计字体文件数量
    font_count=$(find "$TEAM_FONTS_DIR" -name "*.ttf" -o -name "*.otf" -o -name "*.ttc" -o -name "*.woff" -o -name "*.woff2" | wc -l | tr -d ' ')
    echo "   📊 字体文件数量: $font_count"
    
    if [ $font_count -gt 0 ]; then
        echo "   📝 字体文件列表:"
        find "$TEAM_FONTS_DIR" -name "*.ttf" -o -name "*.otf" -o -name "*.ttc" -o -name "*.woff" -o -name "*.woff2" | while read font_file; do
            font_name=$(basename "$font_file" | sed 's/\.[^.]*$//')
            echo "      • $font_name"
        done
    else
        echo "   💡 提示: 团队字体目录为空，可以添加一些字体文件进行测试"
        echo "      支持的格式: .ttf, .otf, .ttc, .woff, .woff2"
    fi
    
else
    echo "❌ 团队字体目录不存在: $TEAM_FONTS_DIR"
    echo "💡 提示: 请先创建团队字体目录"
fi

echo ""
echo "🎯 团队字体功能说明:"
echo "1. ✅ 左侧面板: 显示系统字体列表（用户字体目录）"
echo "2. ✅ 右侧面板: 显示团队字体库列表"
echo "3. ✅ 团队字体目录: $TEAM_FONTS_DIR"
echo "4. ✅ 支持多种字体格式"
echo "5. ✅ 独立的收藏和商用标记管理"
echo ""
echo "💡 使用方法:"
echo "1. 将团队字体文件放入 $TEAM_FONTS_DIR 目录"
echo "2. 重新启动应用程序"
echo "3. 右侧面板将显示团队字体列表"
