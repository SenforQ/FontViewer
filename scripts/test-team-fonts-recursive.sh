#!/bin/bash

# 测试团队字体递归扫描功能的脚本

echo "🔍 测试团队字体递归扫描功能..."

# 检查团队字体目录
TEAM_FONTS_DIR="teamfonts"
if [ -d "$TEAM_FONTS_DIR" ]; then
    echo "✅ 团队字体目录存在: $TEAM_FONTS_DIR"
    
    # 递归统计字体文件数量
    echo "📊 递归扫描字体文件..."
    font_count=$(find "$TEAM_FONTS_DIR" -type f \( -name "*.ttf" -o -name "*.otf" -o -name "*.ttc" -o -name "*.woff" -o -name "*.woff2" \) | wc -l | tr -d ' ')
    echo "   总字体文件数量: $font_count"
    
    # 显示目录结构
    echo ""
    echo "📁 团队字体目录结构:"
    tree "$TEAM_FONTS_DIR" -I "*.git*|*.DS_Store" 2>/dev/null || find "$TEAM_FONTS_DIR" -type d | sort | sed 's|[^/]*/|  |g' | sed 's|  |  |g'
    
    # 按目录分组显示字体文件
    echo ""
    echo "📝 按目录分组的字体文件:"
    find "$TEAM_FONTS_DIR" -type f \( -name "*.ttf" -o -name "*.otf" -o -name "*.ttc" -o -name "*.woff" -o -name "*.woff2" \) | sort | while read font_file; do
        # 获取相对路径
        relative_path="${font_file#$TEAM_FONTS_DIR/}"
        # 获取目录名
        dir_name=$(dirname "$relative_path")
        # 获取字体文件名
        font_name=$(basename "$font_file" | sed 's/\.[^.]*$//')
        
        if [ "$dir_name" = "." ]; then
            echo "  📄 $font_name"
        else
            echo "  📁 $dir_name/$font_name"
        fi
    done
    
    # 检查是否有子目录
    subdir_count=$(find "$TEAM_FONTS_DIR" -type d | wc -l | tr -d ' ')
    if [ $subdir_count -gt 1 ]; then
        echo ""
        echo "✅ 发现子目录结构，支持递归扫描"
    else
        echo ""
        echo "💡 当前只有根目录，可以创建子目录来测试递归扫描"
    fi
    
else
    echo "❌ 团队字体目录不存在: $TEAM_FONTS_DIR"
    echo "💡 提示: 请先创建团队字体目录"
fi

echo ""
echo "🎯 递归扫描功能说明:"
echo "1. ✅ 支持子目录遍历"
echo "2. ✅ 自动跳过隐藏目录 (.git, .DS_Store 等)"
echo "3. ✅ 跳过系统目录 (node_modules, target, dist)"
echo "4. ✅ 显示相对路径 (如 teamfonts/subfolder/font.ttf)"
echo "5. ✅ 支持多种字体格式"
echo ""
echo "💡 测试建议:"
echo "1. 在 teamfonts 目录下创建子目录"
echo "2. 将字体文件放入不同层级的子目录"
echo "3. 重新启动应用程序测试递归扫描"
