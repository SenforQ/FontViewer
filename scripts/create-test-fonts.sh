#!/bin/bash

# 创建测试字体文件的脚本
# 用于测试团队字体库的滚动功能

echo "🔧 创建测试字体文件..."

# 检查团队字体目录
TEAM_FONTS_DIR="teamfonts"
if [ ! -d "$TEAM_FONTS_DIR" ]; then
    echo "创建团队字体目录: $TEAM_FONTS_DIR"
    mkdir -p "$TEAM_FONTS_DIR"
fi

# 创建子目录结构
echo "📁 创建目录结构..."
mkdir -p "$TEAM_FONTS_DIR/subfolder1"
mkdir -p "$TEAM_FONTS_DIR/subfolder2"
mkdir -p "$TEAM_FONTS_DIR/subfolder2/subsubfolder"
mkdir -p "$TEAM_FONTS_DIR/category1"
mkdir -p "$TEAM_FONTS_DIR/category2"

# 创建测试字体文件（使用文本文件模拟）
echo "📝 创建测试字体文件..."

# 根目录字体
for i in {1..5}; do
    echo "Font $i - Test Font Family" > "$TEAM_FONTS_DIR/test-font-$i.ttf"
    echo "Created: test-font-$i.ttf"
done

# 子目录1字体
for i in {1..4}; do
    echo "Subfolder1 Font $i - Sans Serif" > "$TEAM_FONTS_DIR/subfolder1/sans-font-$i.otf"
    echo "Created: subfolder1/sans-font-$i.otf"
done

# 子目录2字体
for i in {1..3}; do
    echo "Subfolder2 Font $i - Serif" > "$TEAM_FONTS_DIR/subfolder2/serif-font-$i.ttc"
    echo "Created: subfolder2/serif-font-$i.ttc"
done

# 子子目录字体
for i in {1..2}; do
    echo "SubSub Font $i - Display" > "$TEAM_FONTS_DIR/subfolder2/subsubfolder/display-font-$i.woff"
    echo "Created: subfolder2/subsubfolder/display-font-$i.woff"
done

# 分类目录字体
for i in {1..3}; do
    echo "Category1 Font $i - Script" > "$TEAM_FONTS_DIR/category1/script-font-$i.woff2"
    echo "Created: category1/script-font-$i.woff2"
done

for i in {1..2}; do
    echo "Category2 Font $i - Monospace" > "$TEAM_FONTS_DIR/category2/mono-font-$i.ttf"
    echo "Created: category2/mono-font-$i.ttf"
done

# 统计总数
total_fonts=$(find "$TEAM_FONTS_DIR" -type f \( -name "*.ttf" -o -name "*.otf" -o -name "*.ttc" -o -name "*.woff" -o -name "*.woff2" \) | wc -l | tr -d ' ')

echo ""
echo "✅ 测试字体文件创建完成！"
echo "📊 总字体文件数量: $total_fonts"
echo "📁 目录结构:"
tree "$TEAM_FONTS_DIR" 2>/dev/null || find "$TEAM_FONTS_DIR" -type d | sort | sed 's|[^/]*/|  |g' | sed 's|  |  |g'

echo ""
echo "💡 现在可以测试滚动功能了:"
echo "1. 启动应用程序"
echo "2. 查看右侧团队字体库面板"
echo "3. 应该能看到滚动条和滚动到顶部按钮"
echo "4. 使用鼠标滚轮或触摸板滚动"
echo "5. 点击滚动到顶部按钮测试功能"

echo ""
echo "🚀 测试准备完成！"
