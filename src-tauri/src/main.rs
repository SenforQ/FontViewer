#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

#[cfg(debug_assertions)]
use tauri::Manager;
use std::fs;
use std::sync::{Arc, Mutex};
use serde::{Serialize, Deserialize};
use chrono;
use std::path::Path;
use std::io::Read;
use ttf_parser::{Face, fonts_in_collection};

// 解析字体文件名，提取家族和样式信息
fn parse_font_name(file_name: &str) -> (String, String) {
    // 移除文件扩展名
    let name_without_ext = file_name.split('.').next().unwrap_or(file_name);
    
    // 常见的字体样式关键词
    let style_keywords = [
        "Regular", "Bold", "Italic", "BoldItalic", "Light", "Medium", "SemiBold", "ExtraBold",
        "Thin", "UltraLight", "Heavy", "Black", "ExtraLight", "DemiBold", "Condensed", "Expanded",
        "Narrow", "Wide", "Oblique", "Ultra", "Semi", "Demi", "Extra", "UltraBold", "UltraLight",
        "Book", "Display", "Text", "Caption", "Small", "Large", "Tiny", "Huge"
    ];
    
    // 尝试从文件名中提取样式信息
    let mut family = name_without_ext.to_string();
    let mut style = "Regular".to_string();
    
    // 检查是否包含样式关键词
    for keyword in &style_keywords {
        if name_without_ext.contains(keyword) {
            // 提取样式
            style = keyword.to_string();
            
            // 提取家族名称（移除样式部分）
            family = name_without_ext
                .replace(keyword, "")
                .trim_matches(|c| c == '-' || c == '_' || c == ' ')
                .to_string();
            
            // 如果家族名称为空，使用原始名称
            if family.is_empty() {
                family = name_without_ext.to_string();
            }
            
            break;
        }
    }
    
    // 如果没有找到明确的样式关键词，尝试基于文件名模式推断
    if style == "Regular" {
        if name_without_ext.contains("Bold") || name_without_ext.contains("Heavy") || name_without_ext.contains("Black") {
            style = "Bold".to_string();
        } else if name_without_ext.contains("Light") || name_without_ext.contains("Thin") || name_without_ext.contains("UltraLight") {
            style = "Light".to_string();
        } else if name_without_ext.contains("Medium") || name_without_ext.contains("SemiBold") || name_without_ext.contains("DemiBold") {
            style = "Medium".to_string();
        }
        
        // 更新家族名称
        if style != "Regular" {
            family = name_without_ext
                .replace(&style, "")
                .trim_matches(|c| c == '-' || c == '_' || c == ' ')
                .to_string();
            
            if family.is_empty() {
                family = name_without_ext.to_string();
            }
        }
    }
    
    // 处理斜体
    if name_without_ext.contains("Italic") || name_without_ext.contains("Oblique") {
        if style != "Regular" {
            style = format!("{}Italic", style);
        } else {
            style = "Italic".to_string();
        }
    }
    
    // 确保家族名称不为空
    if family.is_empty() {
        family = name_without_ext.to_string();
    }
    
    (family, style)
}

// 解析字体文件，提取字体信息
fn parse_font_file(file_path: &str) -> Result<Vec<FontInfo>, String> {
    let mut font_infos = Vec::new();
    
    // 读取字体文件
    let mut file = fs::File::open(file_path)
        .map_err(|e| format!("无法打开字体文件 {}: {}", file_path, e))?;
    
    let mut buffer = Vec::new();
    file.read_to_end(&mut buffer)
        .map_err(|e| format!("无法读取字体文件 {}: {}", file_path, e))?;
    
    // 首先检查是否为字体集合文件（.ttc, .otc 文件）
    if let Some(num_fonts) = fonts_in_collection(&buffer) {
        println!("检测到字体集合文件: {} (包含 {} 个字体)", file_path, num_fonts);
        
        // 解析集合中的每个字体
        for i in 0..num_fonts {
            if let Ok(face) = Face::parse(&buffer, i) {
                let font_infos_from_face = extract_font_info_from_face(&face, file_path, i);
                font_infos.extend(font_infos_from_face);
            } else {
                println!("  无法解析字体集合中的字体 {}: {}", i, file_path);
            }
        }
    } else {
        // 如果不是字体集合，尝试解析为单个字体
        if let Ok(face) = Face::parse(&buffer, 0) {
            let font_infos_from_face = extract_font_info_from_face(&face, file_path, 0);
            font_infos.extend(font_infos_from_face);
        } else {
            println!("  无法解析字体文件: {}", file_path);
        }
    }
    
    Ok(font_infos)
}

// 从字体面中提取字体信息，包括可变字体的样式变体
fn extract_font_info_from_face(face: &Face, file_path: &str, index: u32) -> Vec<FontInfo> {
    let mut font_infos = Vec::new();
    
    // 获取基本字体信息
    let family_name = face.names()
        .into_iter()
        .find(|name| name.name_id == ttf_parser::name_id::FAMILY)
        .and_then(|name| name.to_string())
        .unwrap_or_else(|| format!("Font-{}", index));
    
    let base_style_name = face.names()
        .into_iter()
        .find(|name| name.name_id == ttf_parser::name_id::SUBFAMILY)
        .and_then(|name| name.to_string())
        .unwrap_or_else(|| "Regular".to_string());
    
    let full_name = face.names()
        .into_iter()
        .find(|name| name.name_id == ttf_parser::name_id::FULL_NAME)
        .and_then(|name| name.to_string())
        .unwrap_or_else(|| format!("{} {}", family_name, base_style_name));
    
    let postscript_name = face.names()
        .into_iter()
        .find(|name| name.name_id == ttf_parser::name_id::POST_SCRIPT_NAME)
        .and_then(|name| name.to_string())
        .unwrap_or_else(|| format!("{}-{}", family_name, base_style_name).replace(" ", ""));
    
    // 检查是否为可变字体
    let variations = face.variation_axes();
    if variations.len() > 0 {
        println!("  检测到可变字体: {} ({} 个可变轴)", family_name, variations.len());
        
        // 为可变字体生成常见的样式变体
        let common_styles = generate_variable_font_styles(&family_name, &variations);
        
        for (style_name, style_display_name) in common_styles {
            let font_info = FontInfo {
                name: format!("{} {}", family_name, style_display_name),
                path: file_path.to_string(),
                family: family_name.clone(),
                style: style_name.clone(),
                full_name: format!("{} {}", family_name, style_display_name),
                postscript_name: format!("{}-{}", family_name, style_name).replace(" ", ""),
            };
            
            font_infos.push(font_info);
            println!("    样式变体: {} {}", family_name, style_display_name);
        }
    } else {
        // 普通字体，只添加一个条目
        let font_info = FontInfo {
            name: full_name.clone(),
            path: file_path.to_string(),
            family: family_name.clone(),
            style: base_style_name.clone(),
            full_name: full_name.clone(),
            postscript_name: postscript_name.clone(),
        };
        
        font_infos.push(font_info);
        println!("  普通字体: {} {} ({})", family_name, base_style_name, full_name);
    }
    
    font_infos
}

// 为可变字体生成常见的样式变体
fn generate_variable_font_styles(family_name: &str, variations: &ttf_parser::LazyArray16<ttf_parser::VariationAxis>) -> Vec<(String, String)> {
    let mut styles = Vec::new();
    
    // 查找重量轴和倾斜轴
    let mut weight_axis = None;
    let mut italic_axis = None;
    
    for i in 0..variations.len() {
        if let Some(axis) = variations.get(i) {
            match axis.tag.to_string().as_str() {
                "wght" => weight_axis = Some(axis),
                "ital" => italic_axis = Some(axis),
                _ => {}
            }
        }
    }
    
    // 如果找到重量轴，根据实际范围生成样式
    if let Some(weight_axis) = weight_axis {
        println!("    重量轴范围: {} - {}", weight_axis.min_value, weight_axis.max_value);
        
        // 根据重量值范围生成合适的样式
        let weight_styles = generate_weight_styles(weight_axis.min_value, weight_axis.max_value);
        styles.extend(weight_styles);
    }
    
    // 如果找到倾斜轴，为每个重量生成斜体版本
    if let Some(italic_axis) = italic_axis {
        println!("    倾斜轴范围: {} - {}", italic_axis.min_value, italic_axis.max_value);
        
        // 为现有的重量样式生成斜体版本
        let italic_styles: Vec<(String, String)> = styles.iter()
            .map(|(style_name, display_name)| {
                (format!("{}Italic", style_name), format!("{} Italic", display_name))
            })
            .collect();
        
        styles.extend(italic_styles);
    }
    
    // 如果没有检测到可变轴，至少添加一个基本样式
    if styles.is_empty() {
        styles.push(("Regular".to_string(), "Regular".to_string()));
    }
    
    styles
}

// 根据重量值范围生成合适的样式名称
fn generate_weight_styles(min_weight: f32, max_weight: f32) -> Vec<(String, String)> {
    let mut styles = Vec::new();
    
    // 标准重量值映射
    let weight_mappings = [
        (100.0, "Thin"),
        (200.0, "ExtraLight"),
        (300.0, "Light"),
        (400.0, "Regular"),
        (500.0, "Medium"),
        (600.0, "SemiBold"),
        (700.0, "Bold"),
        (800.0, "ExtraBold"),
        (900.0, "Black"),
    ];
    
    // 只添加在范围内的重量样式
    for (weight_value, style_name) in weight_mappings {
        if weight_value >= min_weight && weight_value <= max_weight {
            styles.push((style_name.to_string(), style_name.to_string()));
        }
    }
    
    // 如果没有找到任何标准重量，添加一个基本样式
    if styles.is_empty() {
        styles.push(("Regular".to_string(), "Regular".to_string()));
    }
    
    styles
}

// 字体信息结构
#[derive(Debug, Serialize, Deserialize, Clone)]
struct FontInfo {
    name: String,
    path: String,
    family: String,
    style: String,
    full_name: String,  // 完整字体名称（包含样式）
    postscript_name: String,  // PostScript名称
}

// 字体样式信息
#[derive(Debug, Serialize, Deserialize, Clone)]
struct FontStyleInfo {
    family: String,
    style: String,
    full_name: String,
    postscript_name: String,
    file_path: String,
}

// 字体缓存管理
struct FontCache {
    fonts: Vec<FontInfo>,
    loaded: bool,
}

impl FontCache {
    fn new() -> Self {
        FontCache {
            fonts: Vec::new(),
            loaded: false,
        }
    }
    
    fn load_fonts(&mut self) -> Result<(), String> {
        if self.loaded {
            return Ok(());
        }
        
        // 不同操作系统的字体目录
        let font_dirs = if cfg!(target_os = "windows") {
            vec![
                "C:\\Windows\\Fonts".to_string(),
                "C:\\Users\\Public\\AppData\\Local\\Microsoft\\Windows\\Fonts".to_string(),
            ]
        } else if cfg!(target_os = "macos") {
            // 只查询用户字体目录
            let home_dir = std::env::var("HOME").unwrap_or_default();
            let home_fonts = format!("{}/Library/Fonts", home_dir);
            vec![home_fonts]
        } else {
            vec![] // 其他系统（包括Linux）不再支持
        };

        for dir in &font_dirs {
            println!("正在扫描字体目录: {}", dir);
            match fs::read_dir(dir) {
                Ok(entries) => {
                    let mut font_count = 0;
                    for entry in entries {
                        if let Ok(entry) = entry {
                            let path = entry.path();
                                                        if path.extension().map_or(false, |ext| {
                                ext == "ttf" || ext == "otf" || ext == "ttc" || ext == "woff" || ext == "woff2"
                            }) {
                                let file_path = path.to_string_lossy().to_string();
                                
                                // 使用新的字体文件解析功能
                                match parse_font_file(&file_path) {
                                    Ok(font_infos) => {
                                        // 将解析出的所有字体信息添加到字体列表
                                        for font_info in &font_infos {
                                            self.fonts.push(font_info.clone());
                                        }
                                        font_count += font_infos.len();
                                        println!("  成功解析字体文件: {} (包含 {} 个字体)", file_path, font_infos.len());
                                    }
                                    Err(e) => {
                                        println!("  解析字体文件失败: {} - {}", file_path, e);
                                        // 如果解析失败，回退到文件名解析
                                        let file_name = path.file_name()
                                            .unwrap_or_default()
                                            .to_string_lossy()
                                            .to_string();
                                        
                                        let (family, style) = parse_font_name(&file_name);
                                        
                                        self.fonts.push(FontInfo {
                                            name: file_name.clone(),
                                            path: file_path.clone(),
                                            family: family.clone(),
                                            style: style.clone(),
                                            full_name: file_name.clone(),
                                            postscript_name: file_name.replace(" ", ""),
                                        });
                                        font_count += 1;
                                    }
                                }
                            }
                        }
                    }
                    println!("在目录 {} 中找到 {} 个字体文件", dir, font_count);
                }
                Err(e) => {
                    println!("无法读取目录 {}: {}", dir, e);
                }
            }
        }
        
        self.loaded = true;
        Ok(())
    }
    
    fn get_all_fonts(&mut self) -> Result<Vec<FontInfo>, String> {
        self.load_fonts()?;
        Ok(self.fonts.clone())
    }
    
    fn get_paginated_fonts(&mut self, page: usize, page_size: usize) -> Result<Vec<FontInfo>, String> {
        self.load_fonts()?;
        
        let start = page * page_size;
        let end = (start + page_size).min(self.fonts.len());
        
        if start >= self.fonts.len() {
            return Ok(Vec::new());
        }
        
        Ok(self.fonts[start..end].to_vec())
    }
    
    fn get_font_count(&mut self) -> Result<usize, String> {
        self.load_fonts()?;
        Ok(self.fonts.len())
    }
    
    // 强制重新加载字体（清除缓存并重新扫描）
    fn force_reload_fonts(&mut self) -> Result<(), String> {
        println!("强制重新扫描系统字体目录...");
        // 清除缓存状态
        self.loaded = false;
        self.fonts.clear();
        // 重新加载字体
        self.load_fonts()
    }
}

// 获取所有系统字体（仍然保留以向后兼容）
#[tauri::command]
fn get_system_fonts(font_cache: tauri::State<Arc<Mutex<FontCache>>>) -> Result<Vec<FontInfo>, String> {
    let mut cache = font_cache.lock().unwrap();
    cache.get_all_fonts()
}

// 强制重新扫描系统字体（用于刷新功能）
#[tauri::command]
fn refresh_system_fonts(font_cache: tauri::State<Arc<Mutex<FontCache>>>) -> Result<Vec<FontInfo>, String> {
    let mut cache = font_cache.lock().unwrap();
    // 强制重新加载字体
    cache.force_reload_fonts()?;
    Ok(cache.fonts.clone())
}

// 分页获取系统字体
#[tauri::command]
fn get_paginated_fonts(page: usize, page_size: usize, font_cache: tauri::State<Arc<Mutex<FontCache>>>) -> Result<Vec<FontInfo>, String> {
    let mut cache = font_cache.lock().unwrap();
    cache.get_paginated_fonts(page, page_size)
}

// 获取字体总数
#[tauri::command]
fn get_font_count(font_cache: tauri::State<Arc<Mutex<FontCache>>>) -> Result<usize, String> {
    let mut cache = font_cache.lock().unwrap();
    cache.get_font_count()
}

// 获取团队字体列表
#[tauri::command]
fn get_team_fonts() -> Result<Vec<FontInfo>, String> {
    let mut team_fonts = Vec::new();
    
    // 查询团队字体目录 - 使用项目根目录
    let current_dir = std::env::current_dir().unwrap_or_default();
    let team_fonts_dir = format!("{}/teamfonts", current_dir.to_string_lossy());
    
    println!("正在扫描团队字体目录: {}", team_fonts_dir);
    
    // 递归扫描团队字体目录
    scan_team_fonts_recursively(&team_fonts_dir, &mut team_fonts);
    
    println!("在团队字体目录 {} 中找到 {} 个字体文件", team_fonts_dir, team_fonts.len());
    
    Ok(team_fonts)
}

// 安装字体到本地
#[tauri::command]
fn install_font(font_path: String, style: Option<String>) -> Result<(), String> {
    println!("开始安装字体包: {} (样式: {:?})", font_path, style);
    
    // 获取当前目录
    let current_dir = std::env::current_dir().map_err(|e| e.to_string())?;
    println!("当前目录: {}", current_dir.display());
    
    // 构建完整的字体包路径
    let full_font_path = if font_path.starts_with("teamfonts/") {
        current_dir.join(&font_path)
    } else {
        current_dir.join("teamfonts").join(&font_path)
    };
    println!("字体包完整路径: {}", full_font_path.display());
    
    // 检查字体包文件是否存在
    if !full_font_path.exists() || !full_font_path.is_file() {
        return Err(format!("字体包文件不存在: {}", full_font_path.display()));
    }
    
    // 使用新的字体文件解析功能，解析字体包中的所有样式
    println!("正在解析字体包...");
    let font_infos = parse_font_file(&full_font_path.to_string_lossy())
        .map_err(|e| format!("解析字体包失败: {}", e))?;
    println!("成功解析字体包，包含 {} 个样式", font_infos.len());
    
    // 如果指定了样式，查找匹配的样式
    let target_font_info = if let Some(requested_style) = &style {
        println!("查找指定样式: {}", requested_style);
        font_infos.iter()
            .find(|f| f.style.to_lowercase() == requested_style.to_lowercase())
            .ok_or_else(|| format!("未找到样式: {}", requested_style))?
    } else {
        // 如果没有指定样式，使用第一个可用样式
        println!("使用第一个可用样式");
        font_infos.first()
            .ok_or_else(|| "无法解析字体样式".to_string())?
    };
    
    println!("目标字体信息: 家族={}, 样式={}, 完整名称={}", 
        target_font_info.family, 
        target_font_info.style, 
        target_font_info.full_name
    );
    
    // 获取用户字体目录
    let user_fonts_dir = if cfg!(target_os = "macos") {
        let home_dir = std::env::var("HOME").unwrap_or_default();
        format!("{}/Library/Fonts", home_dir)
    } else if cfg!(target_os = "windows") {
        "C:\\Users\\Public\\AppData\\Local\\Microsoft\\Windows\\Fonts".to_string()
    } else {
        return Err("不支持的操作系统".to_string());
    };
    println!("用户字体目录: {}", user_fonts_dir);
    
    // 生成目标文件名（使用字体包文件名，保持字体包完整性）
    let font_package_name = full_font_path.file_name()
        .unwrap_or_default()
        .to_string_lossy()
        .to_string();
    println!("字体包文件名: {}", font_package_name);
    
    let target_path = std::path::Path::new(&user_fonts_dir).join(&font_package_name);
    println!("目标路径: {}", target_path.display());
    
    // 复制整个字体包文件到用户字体目录
    println!("正在复制字体包文件...");
    match fs::copy(&full_font_path, &target_path) {
        Ok(_) => {
            println!("字体包 {} 安装成功到: {}", 
                font_package_name, 
                target_path.display()
            );
            println!("包含样式: {} {} (共 {} 个样式)", 
                target_font_info.family, 
                target_font_info.style, 
                font_infos.len()
            );
            Ok(())
        }
        Err(e) => {
            let error_msg = format!("安装字体包失败: {}", e);
            println!("错误: {}", error_msg);
            Err(error_msg)
        }
    }
}

// 获取字体样式信息
#[tauri::command]
fn get_font_styles(font_name: String) -> Result<Vec<FontStyleInfo>, String> {
    // 查找团队字体文件
    let current_dir = std::env::current_dir().map_err(|e| e.to_string())?;
    let team_fonts_dir = current_dir.join("teamfonts");
    
    if !team_fonts_dir.exists() || !team_fonts_dir.is_dir() {
        return Err("团队字体目录不存在".to_string());
    }
    
    // 递归查找字体文件
    let font_path = find_font_file_recursively(&team_fonts_dir, &font_name)
        .ok_or_else(|| format!("未找到字体文件: {}", font_name))?;
    
    // 解析字体样式信息
    parse_font_styles(&font_path)
}

// 检查字体是否已安装在系统中
#[tauri::command]
fn check_font_installed(font_name: String) -> Result<bool, String> {
    // 获取用户字体目录
    let user_fonts_dir = if cfg!(target_os = "macos") {
        let home_dir = std::env::var("HOME").unwrap_or_default();
        format!("{}/Library/Fonts", home_dir)
    } else if cfg!(target_os = "windows") {
        "C:\\Users\\Public\\AppData\\Local\\Microsoft\\Windows\\Fonts".to_string()
    } else {
        return Err("不支持的操作系统".to_string());
    };
    
    let user_fonts_path = std::path::Path::new(&user_fonts_dir);
    
    if !user_fonts_path.exists() || !user_fonts_path.is_dir() {
        return Ok(false);
    }
    
    // 检查字体文件是否存在
    let font_extensions = ["ttf", "otf", "ttc", "woff", "woff2"];
    
    for ext in &font_extensions {
        let font_file = user_fonts_path.join(format!("{}.{}", font_name, ext));
        if font_file.exists() {
            return Ok(true);
        }
        
        // 检查带样式的文件名
        let style_variants = ["Regular", "Bold", "Italic", "Light", "Medium", "Heavy", "Black", "Thin"];
        for style in &style_variants {
            let styled_font_file = user_fonts_path.join(format!("{}-{}.{}", font_name, style, ext));
            if styled_font_file.exists() {
                return Ok(true);
            }
        }
    }
    
    Ok(false)
}

// 递归扫描团队字体目录
fn scan_team_fonts_recursively(dir_path: &str, team_fonts: &mut Vec<FontInfo>) {
    if let Ok(entries) = fs::read_dir(dir_path) {
        for entry in entries {
            if let Ok(entry) = entry {
                let path = entry.path();
                
                if path.is_dir() {
                    // 如果是目录，递归扫描
                    if let Some(dir_name) = path.file_name() {
                        let dir_name_str = dir_name.to_string_lossy();
                        // 跳过隐藏目录和系统目录
                        if !dir_name_str.starts_with('.') && 
                           dir_name_str != "node_modules" && 
                           dir_name_str != "target" &&
                           dir_name_str != "dist" {
                            scan_team_fonts_recursively(&path.to_string_lossy(), team_fonts);
                        }
                    }
                } else if path.is_file() {
                    // 如果是文件，检查是否为字体文件
                    if path.extension().map_or(false, |ext| {
                        ext == "ttf" || ext == "otf" || ext == "ttc" || ext == "woff" || ext == "woff2"
                    }) {
                        let file_path = path.to_string_lossy().to_string();
                        
                        // 获取相对路径，显示字体在团队字体库中的位置
                        let relative_path = if let Ok(current_dir) = std::env::current_dir() {
                            if let Ok(team_fonts_dir) = current_dir.join("teamfonts").canonicalize() {
                                if let Ok(canonical_path) = path.canonicalize() {
                                    if let Ok(relative) = canonical_path.strip_prefix(&team_fonts_dir) {
                                        format!("teamfonts/{}", relative.to_string_lossy())
                                    } else {
                                        path.to_string_lossy().to_string()
                                    }
                                } else {
                                    path.to_string_lossy().to_string()
                                }
                            } else {
                                path.to_string_lossy().to_string()
                            }
                        } else {
                            path.to_string_lossy().to_string()
                        };
                        
                        // 使用新的字体文件解析功能，解析字体包中的所有样式
                        match parse_font_file(&file_path) {
                            Ok(font_infos) => {
                                // 为每个解析出的字体样式创建团队字体条目
                                for font_info in &font_infos {
                                    let mut team_font_info = font_info.clone();
                                    // 路径指向字体包文件，用于安装
                                    team_font_info.path = relative_path.clone();
                                    team_fonts.push(team_font_info);
                                }
                                println!("  成功解析团队字体文件: {} (包含 {} 个样式，路径: {})", 
                                    path.file_name().unwrap_or_default().to_string_lossy(), 
                                    font_infos.len(), 
                                    relative_path
                                );
                            }
                            Err(e) => {
                                println!("  解析团队字体文件失败: {} - {}", relative_path, e);
                                // 如果解析失败，回退到文件名解析
                                let file_name = path.file_name()
                                    .unwrap_or_default()
                                    .to_string_lossy()
                                    .to_string();
                                
                                let name = file_name.split('.').next().unwrap_or(&file_name).to_string();
                                
                                team_fonts.push(FontInfo {
                                    name: name.clone(),
                                    path: relative_path,
                                    family: name.clone(),
                                    style: "Regular".to_string(),
                                    full_name: name.clone(),
                                    postscript_name: name.replace(" ", ""),
                                });
                            }
                        }
                    }
                }
            }
        }
    }
}

// 解析字体样式信息
fn parse_font_styles(font_path: &Path) -> Result<Vec<FontStyleInfo>, String> {
    let mut styles = Vec::new();
    
    // 这里我们使用文件名来推断字体样式
    // 在实际应用中，可以使用专门的字体解析库来获取更准确的信息
    if let Some(file_name) = font_path.file_name() {
        let file_name_str = file_name.to_string_lossy();
        let name_without_ext = file_name_str.split('.').next().unwrap_or(&file_name_str);
        
        // 常见的字体样式标识符
        let style_keywords = [
            ("Regular", "Regular"),
            ("Normal", "Regular"),
            ("Bold", "Bold"),
            ("B", "Bold"),
            ("Italic", "Italic"),
            ("I", "Italic"),
            ("BoldItalic", "Bold Italic"),
            ("BI", "Bold Italic"),
            ("Light", "Light"),
            ("L", "Light"),
            ("Medium", "Medium"),
            ("M", "Medium"),
            ("Heavy", "Heavy"),
            ("H", "Heavy"),
            ("Black", "Black"),
            ("Blk", "Black"),
            ("Thin", "Thin"),
            ("T", "Thin"),
            ("UltraLight", "Ultra Light"),
            ("UL", "Ultra Light"),
        ];
        
        // 尝试从文件名中提取样式信息
        let mut detected_style = "Regular".to_string();
        let mut detected_family = name_without_ext.to_string();
        
        for (keyword, style_name) in style_keywords.iter() {
            if name_without_ext.contains(keyword) {
                detected_style = style_name.to_string();
                // 从文件名中移除样式关键词，得到家族名
                detected_family = name_without_ext.replace(keyword, "").trim_matches('-').trim_matches('_').to_string();
                break;
            }
        }
        
        // 如果文件名中没有样式信息，尝试从路径推断
        if detected_style == "Regular" {
            if let Some(parent) = font_path.parent() {
                if let Some(parent_name) = parent.file_name() {
                    let parent_str = parent_name.to_string_lossy();
                    for (keyword, style_name) in style_keywords.iter() {
                        if parent_str.contains(keyword) {
                            detected_style = style_name.to_string();
                            break;
                        }
                    }
                }
            }
        }
        
        let full_name = if detected_style == "Regular" {
            detected_family.clone()
        } else {
            format!("{} {}", detected_family, detected_style)
        };
        
        let postscript_name = format!("{}-{}", 
            detected_family.replace(" ", ""), 
            detected_style.replace(" ", "")
        );
        
        styles.push(FontStyleInfo {
            family: detected_family,
            style: detected_style,
            full_name,
            postscript_name,
            file_path: font_path.to_string_lossy().to_string(),
        });
    }
    
    Ok(styles)
}

// 递归查找字体文件
fn find_font_file_recursively(dir_path: &std::path::Path, font_name: &str) -> Option<std::path::PathBuf> {
    println!("  在目录中查找字体: {} (查找名称: {})", dir_path.display(), font_name);
    
    if let Ok(entries) = fs::read_dir(dir_path) {
        for entry in entries {
            if let Ok(entry) = entry {
                let path = entry.path();
                
                if path.is_dir() {
                    // 如果是目录，递归查找
                    if let Some(dir_name) = path.file_name() {
                        let dir_name_str = dir_name.to_string_lossy();
                        // 跳过隐藏目录和系统目录
                        if !dir_name_str.starts_with('.') && 
                           dir_name_str != "node_modules" && 
                           dir_name_str != "target" &&
                           dir_name_str != "dist" {
                            if let Some(found) = find_font_file_recursively(&path, font_name) {
                                return Some(found);
                            }
                        }
                    }
                } else if path.is_file() {
                    // 如果是文件，检查是否为字体文件且名称匹配
                    if path.extension().map_or(false, |ext| {
                        ext == "ttf" || ext == "otf" || ext == "ttc" || ext == "woff" || ext == "woff2"
                    }) {
                        let file_name = path.file_name()
                            .unwrap_or_default()
                            .to_string_lossy();
                        
                        println!("    检查字体文件: {}", file_name);
                        
                        // 智能匹配策略：
                        // 1. 精确匹配文件名（不包含扩展名）
                        let name_without_ext = file_name.split('.').next().unwrap_or(&file_name);
                        if name_without_ext == font_name {
                            println!("    找到精确匹配: {}", file_name);
                            return Some(path);
                        }
                        
                        // 2. 匹配字体家族名称（提取第一个空格前的部分）
                        let font_family = font_name.split(' ').next().unwrap_or(font_name);
                        if name_without_ext.contains(font_family) {
                            println!("    找到家族匹配: {} (家族: {})", file_name, font_family);
                            return Some(path);
                        }
                        
                        // 3. 模糊匹配（文件名包含字体名称的主要部分）
                        if name_without_ext.to_lowercase().contains(&font_family.to_lowercase()) {
                            println!("    找到模糊匹配: {} (包含: {})", file_name, font_family);
                            return Some(path);
                        }
                    }
                }
            }
        }
    }
    
    println!("  在目录 {} 中未找到匹配的字体文件", dir_path.display());
    None
}

/// 从资源或本地文件获取更新日志内容
#[tauri::command]
fn get_changelog_text() -> Result<String, String> {
    // 在生产环境中尝试从应用资源目录读取CHANGELOG.md
    let changelog_path = std::path::PathBuf::from("CHANGELOG.md");
    
    if changelog_path.exists() {
        match fs::read_to_string(&changelog_path) {
            Ok(content) => {
                println!("成功从本地文件读取更新日志");
                return Ok(content);
            }
            Err(e) => {
                eprintln!("读取更新日志文件失败: {}", e);
            }
        }
    }
    
    // 如果本地文件不存在或读取失败，返回一个基本的更新日志
    let basic_changelog = format!(r#"
## v1.0.2 ({})

- [优化] 优化版本比较算法
- [修复] 修复版本检查相关问题

## v1.0.1 (2023-11-15)

- [新功能] 添加更新日志查看功能
- [优化] 优化右键菜单显示位置计算
- [修复] 修复主题菜单在设置侧边栏中的显示问题

## v1.0.0 (2023-10-01)

- [新功能] 首次发布
- [新功能] 支持系统字体浏览和预览
- [新功能] 支持收藏字体功能
- [新功能] 支持字体搜索功能
"#, chrono::Local::now().format("%Y-%m-%d"));

    println!("使用默认更新日志");
    Ok(basic_changelog)
}

fn main() {
    // 创建字体缓存
    let font_cache = Arc::new(Mutex::new(FontCache::new()));

    tauri::Builder::default()
        .setup(|_app| {
            #[cfg(debug_assertions)]
            {
                // 在调试模式下，打开开发者工具
                let window = _app.get_window("main").unwrap();
                window.open_devtools();
            }
            
            Ok(())
        })
        .manage(font_cache)
        .invoke_handler(tauri::generate_handler![
            get_system_fonts, 
            get_paginated_fonts,
            get_font_count,
            get_team_fonts,
            install_font,
            get_font_styles,
            check_font_installed,
            refresh_system_fonts,
            get_changelog_text
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
} 