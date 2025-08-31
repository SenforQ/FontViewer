# GitHub Actions 使用说明

本项目配置了多个GitHub Actions工作流来自动化构建和发布过程。

## 工作流文件说明

### 1. build-windows-only.yml
**专门用于构建Windows exe文件的工作流**

- **触发条件**: 
  - 推送到 main/master 分支
  - 创建Pull Request
  - 手动触发

- **功能**: 
  - 在Windows环境下构建应用
  - 生成exe和msi安装包
  - 上传构建产物到GitHub Actions

- **输出文件**:
  - `font-viewer-windows-exe`: 包含exe安装包
  - `font-viewer-windows-msi`: 包含msi安装包
  - `font-viewer-windows-complete`: 包含所有构建文件

### 2. build-windows.yml
**Windows构建工作流（支持标签发布）**

- **触发条件**: 
  - 推送到 main/master 分支
  - 创建版本标签 (v*)
  - 创建Pull Request
  - 手动触发

- **功能**: 
  - Windows环境构建
  - 自动创建GitHub Release（当推送标签时）
  - 上传构建产物

### 3. release.yml
**多平台发布工作流**

- **触发条件**: 
  - 创建版本标签 (v*)
  - 手动触发

- **功能**: 
  - 同时构建Windows、Linux、macOS版本
  - 自动创建GitHub Release
  - 上传所有平台的构建产物

## 使用方法

### 自动构建
1. 推送代码到main分支会自动触发构建
2. 创建Pull Request会触发构建测试

### 手动构建
1. 在GitHub仓库页面点击 "Actions" 标签
2. 选择对应的工作流
3. 点击 "Run workflow" 按钮
4. 选择分支并运行

### 发布新版本
1. 更新版本号（package.json和Cargo.toml）
2. 创建并推送版本标签：
   ```bash
   git tag v1.0.3
   git push origin v1.0.3
   ```
3. GitHub Actions会自动构建并创建Release

## 构建产物

### Windows
- **exe文件**: `src-tauri/target/release/bundle/nsis/*.exe`
- **msi文件**: `src-tauri/target/release/bundle/msi/*.msi`

### Linux
- **AppImage**: `src-tauri/target/release/bundle/appimage/*.AppImage`
- **deb包**: `src-tauri/target/release/bundle/deb/*.deb`

### macOS
- **dmg文件**: `src-tauri/target/release/bundle/dmg/*.dmg`

## 注意事项

1. **缓存**: 工作流使用Rust和npm缓存加速构建
2. **依赖**: 确保package.json和Cargo.toml中的依赖版本正确
3. **权限**: 发布Release需要仓库的写入权限
4. **标签**: 版本标签格式必须是 `v*` (如 v1.0.3)

## 故障排除

### 构建失败
1. 检查Rust和Node.js版本兼容性
2. 验证所有依赖是否正确安装
3. 查看构建日志中的具体错误信息

### 发布失败
1. 确认版本标签格式正确
2. 检查GitHub Token权限
3. 验证Release配置是否正确

## 自定义配置

如需修改构建配置，可以编辑以下文件：
- `.github/workflows/*.yml`: 工作流配置
- `src-tauri/tauri.conf.json`: Tauri应用配置
- `package.json`: 前端依赖和脚本
- `src-tauri/Cargo.toml`: Rust依赖配置
