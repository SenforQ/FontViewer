#!/bin/bash

# 调试团队字体库滚动功能的脚本

echo "🔍 调试团队字体库滚动功能..."

echo ""
echo "📋 检查项目结构..."
if [ -d "src/components" ]; then
    echo "✅ src/components 目录存在"
    if [ -f "src/components/TeamFontLibrary.vue" ]; then
        echo "✅ TeamFontLibrary.vue 组件存在"
    else
        echo "❌ TeamFontLibrary.vue 组件不存在"
    fi
else
    echo "❌ src/components 目录不存在"
fi

echo ""
echo "📋 检查团队字体目录..."
if [ -d "teamfonts" ]; then
    echo "✅ teamfonts 目录存在"
    font_count=$(find "teamfonts" -type f \( -name "*.ttf" -o -name "*.otf" -o -name "*.ttc" -o -name "*.woff" -o -name "*.woff2" \) | wc -l | tr -d ' ')
    echo "📊 字体文件数量: $font_count"
    
    if [ $font_count -gt 5 ]; then
        echo "✅ 字体数量充足，应该可以测试滚动"
    else
        echo "💡 字体数量较少，建议添加更多字体来测试滚动"
        echo "   当前: $font_count 个，建议: 15-20 个"
    fi
else
    echo "❌ teamfonts 目录不存在"
fi

echo ""
echo "🔧 检查CSS变量..."
echo "检查 src/styles/variables.css 中的CSS变量..."

if [ -f "src/styles/variables.css" ]; then
    echo "✅ CSS变量文件存在"
    echo "📝 关键CSS变量:"
    grep -E "(spacing|radius|background|border)" "src/styles/variables.css" | head -10
else
    echo "❌ CSS变量文件不存在"
fi

echo ""
echo "🎯 滚动功能调试要点:"
echo "1. 确保父容器有固定高度或flex布局"
echo "2. 滚动容器需要 overflow-y: auto"
echo "3. 内容高度需要超过容器高度才能滚动"
echo "4. flex布局中需要 min-height: 0 来允许收缩"

echo ""
echo "💡 建议测试步骤:"
echo "1. 在浏览器开发者工具中检查元素"
echo "2. 查看 .team-font-list 和 .font-cards-container 的样式"
echo "3. 确认容器高度和内容高度"
echo "4. 检查是否有CSS冲突"

echo ""
echo "🚀 调试信息收集完成！"
echo "如果问题仍然存在，请:"
echo "1. 在浏览器中打开开发者工具"
echo "2. 检查 .team-font-list 和 .font-cards-container 元素"
echo "3. 查看计算后的CSS样式"
echo "4. 确认内容高度是否超过容器高度"
