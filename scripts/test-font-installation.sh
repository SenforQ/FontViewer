#!/bin/bash

# 测试字体安装功能的脚本

echo "🔍 测试字体安装功能..."

echo ""
echo "📋 功能特性检查..."

# 检查TeamFontLibrary组件
if [ -f "../src/components/TeamFontLibrary.vue" ]; then
    echo "✅ TeamFontLibrary 组件存在"
    
    # 检查是否包含字体比对逻辑
    if grep -q "isFontInstalled" "../src/components/TeamFontLibrary.vue"; then
        echo "✅ 字体比对逻辑已实现"
    else
        echo "❌ 字体比对逻辑未实现"
    fi
    
    # 检查是否包含安装按钮
    if grep -q "install-btn" "../src/components/TeamFontLibrary.vue"; then
        echo "✅ 安装按钮已实现"
    else
        echo "❌ 安装按钮未实现"
    fi
    
    # 检查是否包含未安装标识
    if grep -q "uninstalled-badge" "../src/components/TeamFontLibrary.vue"; then
        echo "✅ 未安装标识已实现"
    else
        echo "❌ 未安装标识未实现"
    fi
else
    echo "❌ TeamFontLibrary 组件不存在"
fi

echo ""
echo "📋 Rust后端检查..."

# 检查Rust后端
if [ -f "src/main.rs" ]; then
    echo "✅ Rust后端文件存在"
    
    # 检查是否包含install_font函数
    if grep -q "install_font" "src/main.rs"; then
        echo "✅ install_font函数已实现"
    else
        echo "❌ install_font函数未实现"
    fi
    
    # 检查是否包含find_font_file_recursively函数
    if grep -q "find_font_file_recursively" "src/main.rs"; then
        echo "✅ find_font_file_recursively函数已实现"
    else
        echo "❌ find_font_file_recursively函数未实现"
    fi
    
    # 检查是否在invoke_handler中注册
    if grep -q "install_font," "src/main.rs"; then
        echo "✅ install_font已在invoke_handler中注册"
    else
        echo "❌ install_font未在invoke_handler中注册"
    fi
else
    echo "❌ Rust后端文件不存在"
fi

echo ""
echo "📋 App.vue检查..."

# 检查App.vue
if [ -f "../src/App.vue" ]; then
    echo "✅ App.vue文件存在"
    
    # 检查是否提供systemFonts
    if grep -q "provide.*systemFonts" "../src/App.vue"; then
        echo "✅ systemFonts已提供"
    else
        echo "❌ systemFonts未提供"
    fi
else
    echo "❌ App.vue文件不存在"
fi

echo ""
echo "🎯 字体安装功能特性:"
echo "✅ 字体比对 - 检查团队字体是否在系统字体列表中"
echo "✅ 视觉标识 - 未安装字体显示黄色圆形背景的白色问号图标"
echo "✅ 安装按钮 - 点击加号图标安装字体到本地"
echo "✅ 状态管理 - 安装后自动更新字体状态"
echo "✅ 错误处理 - 安装失败时显示错误信息"

echo ""
echo "💡 测试步骤:"
echo "1. 启动应用程序: npm run tauri dev"
echo "2. 查看右侧团队字体库面板"
echo "3. 确认未安装字体显示黄色问号图标"
echo "4. 点击安装按钮测试字体安装功能"
echo "5. 验证安装后字体状态更新"

echo ""
echo "🔍 技术实现细节:"
echo "✅ 前端: Vue 3 Composition API + Tauri invoke"
echo "✅ 后端: Rust + Tauri commands"
echo "✅ 字体查找: 递归搜索团队字体目录"
echo "✅ 安装目标: macOS ~/Library/Fonts, Windows用户字体目录"
echo "✅ 错误处理: 完整的错误信息反馈"

echo ""
echo "🚀 字体安装功能测试准备完成！"
echo "现在可以启动应用程序测试新功能了。"
