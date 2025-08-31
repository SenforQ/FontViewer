#!/bin/bash

# GitHub Actions 设置脚本
# 用于快速配置和测试GitHub Actions工作流

echo "🚀 设置GitHub Actions工作流..."

# 检查是否在Git仓库中
if [ ! -d ".git" ]; then
    echo "❌ 错误: 当前目录不是Git仓库"
    echo "请先初始化Git仓库: git init"
    exit 1
fi

# 检查GitHub远程仓库
if ! git remote get-url origin | grep -q "github.com"; then
    echo "❌ 错误: 未找到GitHub远程仓库"
    echo "请先添加GitHub远程仓库: git remote add origin <your-github-repo-url>"
    exit 1
fi

echo "✅ 检测到GitHub仓库"

# 创建.github目录结构
echo "📁 创建GitHub Actions目录结构..."
mkdir -p .github/workflows

# 检查工作流文件是否存在
if [ ! -f ".github/workflows/build-windows-only.yml" ]; then
    echo "❌ 错误: 未找到GitHub Actions工作流文件"
    echo "请确保以下文件存在:"
    echo "  - .github/workflows/build-windows-only.yml"
    echo "  - .github/workflows/build-windows.yml"
    echo "  - .github/workflows/release.yml"
    exit 1
fi

echo "✅ GitHub Actions工作流文件已就绪"

# 检查版本配置
echo "🔍 检查版本配置..."
PACKAGE_VERSION=$(node -p "require('./package.json').version")
CARGO_VERSION=$(grep '^version = ' src-tauri/Cargo.toml | cut -d'"' -f2)

if [ "$PACKAGE_VERSION" != "$CARGO_VERSION" ]; then
    echo "⚠️  警告: 版本号不一致"
    echo "  package.json: $PACKAGE_VERSION"
    echo "  Cargo.toml: $CARGO_VERSION"
    echo "建议同步版本号"
else
    echo "✅ 版本号一致: $PACKAGE_VERSION"
fi

# 检查Tauri配置
echo "🔍 检查Tauri配置..."
if [ ! -f "src-tauri/tauri.conf.json" ]; then
    echo "❌ 错误: 未找到Tauri配置文件"
    exit 1
fi

echo "✅ Tauri配置正常"

# 显示使用说明
echo ""
echo "🎉 GitHub Actions设置完成！"
echo ""
echo "📋 下一步操作:"
echo "1. 推送代码到GitHub:"
echo "   git add ."
echo "   git commit -m 'Add GitHub Actions workflows'"
echo "   git push origin main"
echo ""
echo "2. 在GitHub仓库页面查看Actions标签"
echo "3. 手动触发构建测试"
echo ""
echo "🚀 发布新版本:"
echo "1. 更新版本号:"
echo "   npm run version:patch  # 或 minor, major"
echo "2. 推送版本标签:"
echo "   git push origin --tags"
echo ""
echo "📚 详细说明请查看: .github/README.md"
echo ""

# 检查是否有未提交的更改
if [ -n "$(git status --porcelain)" ]; then
    echo "⚠️  检测到未提交的更改:"
    git status --short
    echo ""
    echo "建议提交这些更改:"
    echo "git add ."
    echo "git commit -m 'Add GitHub Actions workflows'"
fi
