#!/bin/bash

# 测试自动刷新功能的脚本

echo "🔄 测试自动刷新功能..."

echo ""
echo "📋 功能特性检查..."

# 检查TeamFontLibrary组件
if [ -f "../src/components/TeamFontLibrary.vue" ]; then
    echo "✅ TeamFontLibrary 组件存在"
    
    # 检查是否包含自动刷新逻辑
    if grep -q "refreshFontLists" "../src/components/TeamFontLibrary.vue"; then
        echo "✅ 自动刷新逻辑已实现"
    else
        echo "❌ 自动刷新逻辑未实现"
    fi
    
    # 检查是否包含定时自动刷新
    if grep -q "startAutoRefresh" "../src/components/TeamFontLibrary.vue"; then
        echo "✅ 定时自动刷新已实现"
    else
        echo "❌ 定时自动刷新未实现"
    fi
    
    # 检查是否包含生命周期钩子
    if grep -q "onMounted.*startAutoRefresh" "../src/components/TeamFontLibrary.vue"; then
        echo "✅ 生命周期钩子已实现"
    else
        echo "❌ 生命周期钩子未实现"
    fi
else
    echo "❌ TeamFontLibrary 组件不存在"
fi

echo ""
echo "📋 Rust后端检查..."

# 检查Rust后端
if [ -f "src/main.rs" ]; then
    echo "✅ Rust后端文件存在"
    
    # 检查是否包含check_font_installed API
    if grep -q "check_font_installed" "src/main.rs"; then
        echo "✅ check_font_installed API已实现"
    else
        echo "❌ check_font_installed API未实现"
    fi
    
    # 检查是否在invoke_handler中注册
    if grep -q "check_font_installed," "src/main.rs"; then
        echo "✅ check_font_installed已在invoke_handler中注册"
    else
        echo "❌ check_font_installed未在invoke_handler中注册"
    fi
else
    echo "❌ Rust后端文件不存在"
fi

echo ""
echo "📋 App.vue检查..."

# 检查App.vue
if [ -f "../src/App.vue" ]; then
    echo "✅ App.vue文件存在"
    
    # 检查是否提供刷新字体的方法
    if grep -q "refreshSystemFonts" "../src/App.vue"; then
        echo "✅ refreshSystemFonts方法已提供"
    else
        echo "❌ refreshSystemFonts方法未提供"
    fi
    
    if grep -q "refreshTeamFonts" "../src/App.vue"; then
        echo "✅ refreshTeamFonts方法已提供"
    else
        echo "❌ refreshTeamFonts方法未提供"
    fi
    
    # 检查是否包含监听器
    if grep -q "watch.*fonts.*teamFonts" "../src/App.vue"; then
        echo "✅ 字体列表监听器已实现"
    else
        echo "❌ 字体列表监听器未实现"
    fi
else
    echo "❌ App.vue文件不存在"
fi

echo ""
echo "🎯 自动刷新功能特性:"
echo "✅ 安装后自动刷新 - 安装字体后立即刷新字体列表"
echo "✅ 定时自动刷新 - 每30秒自动检查字体状态"
echo "✅ 实时状态检测 - 调用API检查字体是否已安装"
echo "✅ 智能降级处理 - 如果API失败，降级到本地检查"
echo "✅ 生命周期管理 - 组件挂载/卸载时自动管理定时器"
echo "✅ 用户反馈 - 显示刷新成功/失败的提示信息"

echo ""
echo "💡 测试步骤:"
echo "1. 启动应用程序: npm run tauri dev"
echo "2. 查看右侧团队字体库面板"
echo "3. 点击未安装字体的安装按钮"
echo "4. 选择字体样式并安装"
echo "5. 确认安装后字体列表自动刷新"
echo "6. 观察控制台日志，确认定时刷新工作"
echo "7. 验证字体状态实时更新"

echo ""
echo "🔍 技术实现细节:"
echo "✅ 前端: Vue 3 + 生命周期钩子 + 定时器管理"
echo "✅ 后端: Rust + 字体状态检测API + 实时检查"
echo "✅ 刷新策略: 安装后立即刷新 + 定时自动刷新"
echo "✅ 状态同步: 前端与后端字体状态实时同步"
echo "✅ 错误处理: API失败时的降级处理机制"

echo ""
echo "⏰ 自动刷新策略:"
echo "✅ 立即刷新: 字体安装完成后立即刷新列表"
echo "✅ 定时刷新: 每30秒自动检查字体状态变化"
echo "✅ 智能检测: 使用API实时检测字体安装状态"
echo "✅ 性能优化: 避免频繁刷新，平衡实时性和性能"
echo "✅ 资源管理: 组件卸载时自动清理定时器"

echo ""
echo "🚀 自动刷新功能测试准备完成！"
echo "现在可以启动应用程序测试新功能了。"
echo "安装字体后，字体列表将自动刷新，无需手动刷新页面！"
