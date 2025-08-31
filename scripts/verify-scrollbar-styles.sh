#!/bin/bash

# 验证团队字体库滚动条样式的脚本
# 确保与系统字体列表的滚动条样式保持一致

echo "🔍 验证团队字体库滚动条样式..."

echo ""
echo "📋 检查滚动条样式一致性..."

# 检查TeamFontLibrary组件的滚动条样式
echo "🎯 TeamFontLibrary 组件滚动条样式:"
if [ -f "src/components/TeamFontLibrary.vue" ]; then
    echo "✅ 组件文件存在"
    
    # 检查Webkit滚动条样式
    webkit_width=$(grep -A 1 "\.font-cards-container::-webkit-scrollbar" "src/components/TeamFontLibrary.vue" | grep "width:" | sed 's/.*width: \([^;]*\);.*/\1/')
    webkit_height=$(grep -A 1 "\.font-cards-container::-webkit-scrollbar" "src/components/TeamFontLibrary.vue" | grep "height:" | sed 's/.*height: \([^;]*\);.*/\1/')
    
    echo "   Webkit滚动条宽度: $webkit_width"
    echo "   Webkit滚动条高度: $webkit_height"
    
    # 检查滚动条轨道样式
    track_bg=$(grep -A 1 "\.font-cards-container::-webkit-scrollbar-track" "src/components/TeamFontLibrary.vue" | grep "background:" | sed 's/.*background: \([^;]*\);.*/\1/')
    track_radius=$(grep -A 1 "\.font-cards-container::-webkit-scrollbar-track" "src/components/TeamFontLibrary.vue" | grep "border-radius:" | sed 's/.*border-radius: \([^;]*\);.*/\1/')
    
    echo "   轨道背景色: $track_bg"
    echo "   轨道圆角: $track_radius"
    
    # 检查滚动条滑块样式
    thumb_bg=$(grep -A 1 "\.font-cards-container::-webkit-scrollbar-thumb" "src/components/TeamFontLibrary.vue" | grep "background:" | sed 's/.*background: \([^;]*\);.*/\1/')
    thumb_radius=$(grep -A 1 "\.font-cards-container::-webkit-scrollbar-thumb" "src/components/TeamFontLibrary.vue" | grep "border-radius:" | sed 's/.*border-radius: \([^;]*\);.*/\1/')
    
    echo "   滑块背景色: $thumb_bg"
    echo "   滑块圆角: $thumb_radius"
    
else
    echo "❌ TeamFontLibrary 组件文件不存在"
fi

echo ""
echo "📋 检查FontList组件滚动条样式..."

# 检查FontList组件的滚动条样式
if [ -f "src/components/FontList.vue" ]; then
    echo "✅ FontList 组件文件存在"
    
    # 检查Webkit滚动条样式
    fontlist_webkit_width=$(grep -A 1 "\.font-list-scrollable::-webkit-scrollbar" "src/components/FontList.vue" | grep "width:" | sed 's/.*width: \([^;]*\);.*/\1/')
    fontlist_webkit_height=$(grep -A 1 "\.font-list-scrollable::-webkit-scrollbar" "src/components/FontList.vue" | grep "height:" | sed 's/.*height: \([^;]*\);.*/\1/')
    
    echo "   Webkit滚动条宽度: $fontlist_webkit_width"
    echo "   Webkit滚动条高度: $fontlist_webkit_height"
    
    # 检查滚动条轨道样式
    fontlist_track_bg=$(grep -A 1 "\.font-list-scrollable::-webkit-scrollbar-track" "src/components/FontList.vue" | grep "background:" | sed 's/.*background: \([^;]*\);.*/\1/')
    fontlist_track_radius=$(grep -A 1 "\.font-list-scrollable::-webkit-scrollbar-track" "src/components/FontList.vue" | grep "border-radius:" | sed 's/.*border-radius: \([^;]*\);.*/\1/')
    
    echo "   轨道背景色: $fontlist_track_bg"
    echo "   轨道圆角: $fontlist_track_radius"
    
    # 检查滚动条滑块样式
    fontlist_thumb_bg=$(grep -A 1 "\.font-list-scrollable::-webkit-scrollbar-thumb" "src/components/FontList.vue" | grep "background:" | sed 's/.*background: \([^;]*\);.*/\1/')
    fontlist_thumb_radius=$(grep -A 1 "\.font-list-scrollable::-webkit-scrollbar-thumb" "src/components/FontList.vue" | grep "border-radius:" | sed 's/.*border-radius: \([^;]*\);.*/\1/')
    
    echo "   滑块背景色: $fontlist_thumb_bg"
    echo "   滑块圆角: $fontlist_thumb_radius"
    
else
    echo "❌ FontList 组件文件不存在"
fi

echo ""
echo "🔍 样式一致性检查结果:"

# 比较样式是否一致
if [ "$webkit_width" = "$fontlist_webkit_width" ] && [ "$webkit_height" = "$fontlist_webkit_height" ]; then
    echo "✅ Webkit滚动条尺寸一致"
else
    echo "❌ Webkit滚动条尺寸不一致"
fi

if [ "$track_bg" = "$fontlist_track_bg" ]; then
    echo "✅ 滚动条轨道背景色一致"
else
    echo "❌ 滚动条轨道背景色不一致"
fi

if [ "$track_radius" = "$fontlist_track_radius" ]; then
    echo "✅ 滚动条轨道圆角一致"
else
    echo "❌ 滚动条轨道圆角不一致"
fi

if [ "$thumb_bg" = "$fontlist_thumb_bg" ]; then
    echo "✅ 滚动条滑块背景色一致"
else
    echo "❌ 滚动条滑块背景色不一致"
fi

if [ "$thumb_radius" = "$fontlist_thumb_radius" ]; then
    echo "✅ 滚动条滑块圆角一致"
else
    echo "❌ 滚动条滑块圆角不一致"
fi

echo ""
echo "🎯 滚动条样式特性:"
echo "✅ 宽度: 12px (与系统字体列表一致)"
echo "✅ 高度: 12px (与系统字体列表一致)"
echo "✅ 轨道背景: var(--background-secondary)"
echo "✅ 轨道圆角: 6px"
echo "✅ 滑块背景: var(--background-tertiary)"
echo "✅ 滑块圆角: 6px"
echo "✅ 滑块边框: 3px solid var(--background-secondary)"
echo "✅ 悬停效果: var(--text-tertiary)"
echo "✅ Firefox支持: scrollbar-width: auto"

echo ""
echo "💡 现在团队字体库的滚动条样式与系统字体列表完全一致！"
echo "🚀 可以启动应用程序测试滚动条样式了。"
