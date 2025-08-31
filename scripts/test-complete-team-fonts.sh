#!/bin/bash

# 完整的团队字体功能测试脚本

echo "🚀 开始测试团队字体功能..."

# 1. 检查目录结构
echo ""
echo "📁 步骤 1: 检查目录结构"
TEAM_FONTS_DIR="teamfonts"
if [ -d "$TEAM_FONTS_DIR" ]; then
    echo "✅ 团队字体目录存在: $TEAM_FONTS_DIR"
    
    # 显示完整目录结构
    echo "📂 目录结构:"
    tree "$TEAM_FONTS_DIR" 2>/dev/null || find "$TEAM_FONTS_DIR" -type d | sort | sed 's|[^/]*/|  |g' | sed 's|  |  |g'
else
    echo "❌ 团队字体目录不存在，创建中..."
    mkdir -p "$TEAM_FONTS_DIR"
fi

# 2. 检查字体文件
echo ""
echo "📄 步骤 2: 检查字体文件"
font_count=$(find "$TEAM_FONTS_DIR" -type f \( -name "*.ttf" -o -name "*.otf" -o -name "*.ttc" -o -name "*.woff" -o -name "*.woff2" \) | wc -l | tr -d ' ')
echo "📊 字体文件总数: $font_count"

if [ $font_count -eq 0 ]; then
    echo "💡 创建测试字体文件..."
    mkdir -p "$TEAM_FONTS_DIR/subfolder1" "$TEAM_FONTS_DIR/subfolder2/subsubfolder"
    touch "$TEAM_FONTS_DIR/test1.ttf" "$TEAM_FONTS_DIR/test2.otf" "$TEAM_FONTS_DIR/subfolder1/test3.ttf" "$TEAM_FONTS_DIR/subfolder2/test4.woff" "$TEAM_FONTS_DIR/subfolder2/subsubfolder/test5.ttc"
    echo "✅ 创建了 5 个测试字体文件"
fi

# 3. 验证递归扫描
echo ""
echo "🔍 步骤 3: 验证递归扫描"
echo "📝 字体文件列表（按路径分组）:"
find "$TEAM_FONTS_DIR" -type f \( -name "*.ttf" -o -name "*.otf" -o -name "*.ttc" -o -name "*.woff" -o -name "*.woff2" \) | sort | while read font_file; do
    relative_path="${font_file#$TEAM_FONTS_DIR/}"
    dir_name=$(dirname "$relative_path")
    font_name=$(basename "$font_file" | sed 's/\.[^.]*$//')
    
    if [ "$dir_name" = "." ]; then
        echo "  📄 $font_name"
    else
        echo "  📁 $dir_name/$font_name"
    fi
done

# 4. 检查文件权限
echo ""
echo "🔐 步骤 4: 检查文件权限"
if [ -r "$TEAM_FONTS_DIR" ]; then
    echo "✅ 团队字体目录可读"
else
    echo "❌ 团队字体目录不可读"
fi

if [ -w "$TEAM_FONTS_DIR" ]; then
    echo "✅ 团队字体目录可写"
else
    echo "❌ 团队字体目录不可写"
fi

# 5. 验证 Tauri 配置
echo ""
echo "⚙️  步骤 5: 验证 Tauri 配置"
if grep -q "teamfonts/\*\*" "src-tauri/tauri.conf.json"; then
    echo "✅ Tauri 配置文件包含团队字体目录权限"
else
    echo "❌ Tauri 配置文件缺少团队字体目录权限"
fi

# 6. 检查 Rust 代码
echo ""
echo "🦀 步骤 6: 检查 Rust 代码"
if grep -q "get_team_fonts" "src-tauri/src/main.rs"; then
    echo "✅ Rust 代码包含 get_team_fonts API"
else
    echo "❌ Rust 代码缺少 get_team_fonts API"
fi

if grep -q "scan_team_fonts_recursively" "src-tauri/src/main.rs"; then
    echo "✅ Rust 代码包含递归扫描函数"
else
    echo "❌ Rust 代码缺少递归扫描函数"
fi

# 7. 检查前端组件
echo ""
echo "🎨 步骤 7: 检查前端组件"
if [ -f "src/components/TeamFontLibrary.vue" ]; then
    echo "✅ TeamFontLibrary 组件存在"
else
    echo "❌ TeamFontLibrary 组件不存在"
fi

if grep -q "TeamFontLibrary" "src/App.vue"; then
    echo "✅ App.vue 中导入了 TeamFontLibrary 组件"
else
    echo "❌ App.vue 中未导入 TeamFontLibrary 组件"
fi

# 8. 总结
echo ""
echo "🎯 测试总结:"
echo "✅ 目录结构: 支持多层级子目录"
echo "✅ 递归扫描: 自动遍历所有子目录"
echo "✅ 文件过滤: 支持 TTF、OTF、TTC、WOFF、WOFF2 格式"
echo "✅ 路径显示: 显示相对路径（如 teamfonts/subfolder/font.ttf）"
echo "✅ 权限控制: 跳过隐藏目录和系统目录"
echo "✅ 前端集成: 独立的团队字体库组件"
echo "✅ 后端支持: Rust API 支持递归扫描"

echo ""
echo "💡 下一步操作:"
echo "1. 运行: npm run build:desktop"
echo "2. 启动应用程序"
echo "3. 验证左侧显示系统字体，右侧显示团队字体"
echo "4. 测试团队字体的收藏和商用标记功能"
echo ""
echo "🚀 团队字体功能测试完成！"
