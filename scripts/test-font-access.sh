#!/bin/bash

# 测试字体目录访问权限的脚本

echo "🔍 测试 macOS 用户字体目录访问权限..."

# 测试用户字体目录
echo "📁 测试用户字体目录:"
user_fonts="$HOME/Library/Fonts"
if [ -d "$user_fonts" ]; then
    echo "✅ $user_fonts - 存在"
    if [ -r "$user_fonts" ]; then
        echo "   ✅ 可读"
        font_count=$(find "$user_fonts" -name "*.ttf" -o -name "*.otf" -o -name "*.ttc" -o -name "*.woff" -o -name "*.woff2" | wc -l | tr -d ' ')
        echo "   📊 字体文件数量: $font_count"
        
        # 显示前几个字体文件名作为示例
        echo "   📝 字体文件示例:"
        find "$user_fonts" -name "*.ttf" -o -name "*.otf" -o -name "*.ttc" -o -name "*.woff" -o -name "*.woff2" | head -5 | while read font_file; do
            font_name=$(basename "$font_file" | sed 's/\.[^.]*$//')
            echo "      • $font_name"
        done
    else
        echo "   ❌ 不可读"
    fi
else
    echo "❌ $user_fonts - 不存在"
fi

echo ""
echo "🎯 权限测试完成！"
