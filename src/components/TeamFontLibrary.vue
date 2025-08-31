<template>
  <div class="team-font-library">
    <div class="team-font-header">
      <div class="header-title-section">
        <h2>团队字体库</h2>
        <div class="font-counts">
          <span class="count-item total-count">
            <span class="count-number">{{ teamFonts.length }}</span>
            <span class="count-label">团队总数</span>
          </span>
          <span class="count-item installed-count">
            <span class="count-number">{{ installedTeamFonts.length }}</span>
            <span class="count-label">团队已安装</span>
          </span>
          <span class="count-item uninstalled-count">
            <span class="count-number">{{ uninstalledTeamFonts.length }}</span>
            <span class="count-label">团队未安装</span>
          </span>
          <span class="count-item system-count">
            <span class="count-number">{{ allInstalledFonts.length }}</span>
            <span class="count-label">系统总数</span>
          </span>
        </div>
      </div>
      <!-- 删除统计、批量操作和强制刷新按钮 -->
    </div>

    <!-- 删除信息面板 -->

    <!-- 字体列表 -->
    <div class="team-font-list">
      <div v-if="isLoading" class="loading-container">
        <div class="loading-spinner"></div>
        <p>正在加载团队字体...</p>
      </div>

      <div v-else-if="teamFonts.length === 0" class="empty-state">
        <svg viewBox="0 0 24 24" width="48" height="48" class="empty-icon">
          <path fill="currentColor" d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/>
        </svg>
        <h3>暂无团队字体</h3>
        <p>团队字体库中还没有添加任何字体</p>
      </div>

      <div v-else class="font-cards-container" ref="scrollContainer" @scroll="handleScroll">
        <div class="font-cards">
          <div
            v-for="font in sortedTeamFonts"
            :key="font.name"
            class="font-card"
            :class="{ 
              'selected': selectedFont === font.name,
              'favorite': teamFavorites.includes(font.name),
              'commercial': teamCommercialFonts.has(font.name),
              'uninstalled': !isFontInstalled(font.name)
            }"
            @click="selectFont(font.name)"
          >
            <div class="font-card-header">
              <div class="font-name-section">
                <h3 class="font-name">{{ font.name }}</h3>

              </div>

            </div>

            <div class="font-preview" :style="{ fontFamily: font.name }">
              AaBbCc 123 你好世界
            </div>
            
            <!-- 右侧安装按钮区域 -->
            <div class="font-status-buttons" v-if="!isFontInstalled(font.name)">
                              <button class="status-btn install-status-btn" @click="installFont(font.path)">
                  点击安装
                </button>
            </div>

            <div class="font-info">
              <span class="font-path">{{ font.path }}</span>
            </div>
          </div>
        </div>
        
        <!-- 滚动到顶部按钮 -->
        <button 
          v-if="showScrollToTop" 
          class="scroll-to-top-btn" 
          @click="scrollToTop"
          title="滚动到顶部"
        >
          <svg viewBox="0 0 24 24" width="16" height="16">
            <path fill="currentColor" d="M7.41 15.41L12 10.83l4.59 4.58L18 14l-6-6-6 6z"/>
          </svg>
        </button>
      </div>
    </div>

    <!-- 批量操作栏 -->
    <div v-if="isBatchMode" class="batch-operation-bar">
      <div class="batch-info">
        <span>已选择 {{ selectedFonts.size }} 个字体</span>
      </div>
      <div class="batch-actions">
        <button class="batch-action-btn" @click="batchAddToFavorites">
          批量收藏
        </button>
        <button class="batch-action-btn" @click="batchAddToCommercial">
          批量标记商用
        </button>
        <button class="batch-action-btn danger" @click="clearSelection">
          清除选择
        </button>
      </div>
    </div>
    

  </div>
</template>

<script setup>
import { ref, computed, inject, onMounted, onUnmounted } from 'vue';
import { invoke } from '@tauri-apps/api/tauri';

const props = defineProps({
  selectedFont: {
    type: String,
    default: ""
  }
});

const emit = defineEmits(['select-font', 'toggle-favorite', 'toggle-commercial']);

// 状态管理
const isLoading = ref(false);
const showScrollToTop = ref(false);
const scrollContainer = ref(null);


// 从父组件注入数据
const teamFonts = inject('teamFonts', ref([]));
const teamFavorites = inject('teamFavorites', ref([]));
const teamCommercialFonts = inject('teamCommercialFonts', ref(new Set()));

// 注入系统字体数据 - 使用与系统字体列表相同的数据源
const systemFonts = inject('systemFonts', ref([])); // 注入系统字体列表
const fonts = inject('fonts', ref([])); // 直接注入fonts数据源

// 注入刷新方法
const refreshSystemFonts = inject('refreshSystemFonts');
const refreshTeamFonts = inject('refreshTeamFonts');

// 检查数据源同步状态
console.log('数据源检查:', {
  systemFonts: systemFonts.value.length,
  fonts: fonts.value.length,
  isSameSource: systemFonts.value === fonts.value
});

// 检查注入的方法是否可用
console.log('注入的刷新方法状态:', {
  refreshSystemFonts: !!refreshSystemFonts,
  refreshTeamFonts: !!refreshTeamFonts
});

// 检查字体是否已安装在系统中
const isFontInstalled = (fontName) => {
  // 优先使用fonts数据源，如果为空则使用systemFonts
  const dataSource = fonts.value.length > 0 ? fonts.value : systemFonts.value;
  
  if (!dataSource || dataSource.length === 0) {
    console.log("系统字体列表未加载，无法检查字体状态");
    console.log("fonts数量:", fonts.value.length, "systemFonts数量:", systemFonts.value.length);
    return false;
  }
  
  console.log(`检查字体 ${fontName} 是否已安装...`);
  console.log(`使用数据源: ${fonts.value.length > 0 ? 'fonts' : 'systemFonts'}`);
  console.log(`当前系统字体数量: ${dataSource.length}`);
  
  // 进行多种匹配尝试
  const found = dataSource.some(systemFont => {
    // 1. 完全匹配字体名称
    if (systemFont.name === fontName) {
      console.log(`完全匹配: ${fontName} === ${systemFont.name}`);
      return true;
    }
    
    // 2. 匹配字体家族名称
    if (systemFont.family === fontName) {
      console.log(`家族匹配: ${fontName} === ${systemFont.family}`);
      return true;
    }
    
    // 3. 处理带样式的字体名称（如 "Nunito-Extra Bold"）
    const normalizedFontName = fontName.replace(/\s+/g, '');
    const normalizedSystemName = systemFont.name.replace(/\s+/g, '');
    if (normalizedSystemName === normalizedFontName) {
      console.log(`样式匹配: ${normalizedFontName} === ${normalizedSystemName}`);
      return true;
    }
    
    // 4. 检查是否包含在系统字体名称中
    if (systemFont.name.includes(fontName) || fontName.includes(systemFont.name)) {
      console.log(`包含匹配: ${fontName} 包含在 ${systemFont.name} 中，或反之`);
      return true;
    }
    
    // 5. 检查字体家族是否包含在名称中
    if (systemFont.family && (systemFont.family.includes(fontName) || fontName.includes(systemFont.family))) {
      console.log(`家族包含匹配: ${fontName} 包含在 ${systemFont.family} 中，或反之`);
      return true;
    }
    
    // 6. 处理常见的字体名称变体
    const commonVariants = [
      fontName.replace(/\s+/g, ''),
      fontName.replace(/\s+/g, '-'),
      fontName.replace(/\s+/g, '_'),
      fontName.toLowerCase(),
      fontName.toUpperCase()
    ];
    
    for (const variant of commonVariants) {
      if (systemFont.name === variant || systemFont.family === variant) {
        console.log(`变体匹配: ${variant} === ${systemFont.name} 或 ${systemFont.family}`);
        return true;
      }
    }
    
    return false;
  });
  
  if (found) {
    console.log(`✅ 团队字体 ${fontName} 在系统字体列表中找到`);
  } else {
    console.log(`❌ 团队字体 ${fontName} 在系统字体列表中未找到`);
    // 显示一些系统字体名称用于调试
    console.log(`系统字体前10个名称:`, dataSource.slice(0, 10).map(f => f.name));
  }
  
  return found;
};

// 实时检测字体安装状态
const checkFontInstallationStatus = async (fontName) => {
  try {
    // 调用Tauri API检查字体是否已安装
    const isInstalled = await invoke("check_font_installed", { fontName });
    console.log(`API检查字体 ${fontName} 安装状态: ${isInstalled}`);
    return isInstalled;
  } catch (error) {
    console.error(`检查字体安装状态失败: ${fontName}`, error);
    // 降级到本地检查
    const localCheck = isFontInstalled(fontName);
    console.log(`本地检查字体 ${fontName} 安装状态: ${localCheck}`);
    return localCheck;
  }
};

// 获取未安装的字体列表
const uninstalledFonts = computed(() => {
  return teamFonts.value.filter(font => !isFontInstalled(font.name));
});

// 获取已安装的字体列表
const installedFonts = computed(() => {
  return teamFonts.value.filter(font => isFontInstalled(font.name));
});

// 获取所有已安装的字体（包括团队字体库之外的）
const allInstalledFonts = computed(() => {
  // 优先使用fonts数据源，如果为空则使用systemFonts
  const dataSource = fonts.value.length > 0 ? fonts.value : systemFonts.value;
  
  if (!dataSource || dataSource.length === 0) {
    return [];
  }
  
  // 返回所有系统字体
  return dataSource;
});

// 获取团队字体库中未安装的字体
const uninstalledTeamFonts = computed(() => {
  return teamFonts.value.filter(font => !isFontInstalled(font.name));
});

// 获取团队字体库中已安装的字体
const installedTeamFonts = computed(() => {
  return teamFonts.value.filter(font => isFontInstalled(font.name));
});

// 排序后的字体列表 - 未安装的优先在前面
const sortedTeamFonts = computed(() => {
  return [...uninstalledTeamFonts.value, ...installedTeamFonts.value];
});

// 方法

const selectFont = (fontName) => {
  emit('select-font', fontName);
};

const toggleFavorite = (fontName) => {
  emit('toggle-favorite', fontName);
};

const toggleCommercial = (fontName) => {
  emit('toggle-commercial', fontName);
};

const batchAddToFavorites = () => {
  selectedFonts.value.forEach(fontName => {
    if (!teamFavorites.value.includes(fontName)) {
      emit('toggle-favorite', fontName);
    }
  });
  selectedFonts.value.clear();
  isBatchMode.value = false;
};

const batchAddToCommercial = () => {
  selectedFonts.value.forEach(fontName => {
    if (!teamCommercialFonts.value.has(fontName)) {
      emit('toggle-commercial', fontName);
    }
  });
  selectedFonts.value.clear();
  isBatchMode.value = false;
};

const clearSelection = () => {
  selectedFonts.value.clear();
  isBatchMode.value = false;
};

// 滚动相关方法
const handleScroll = () => {
  if (scrollContainer.value) {
    showScrollToTop.value = scrollContainer.value.scrollTop > 200;
  }
};

const scrollToTop = () => {
  if (scrollContainer.value) {
    scrollContainer.value.scrollTo({
      top: 0,
      behavior: 'smooth'
    });
  }
};



// 安装字体到本地
const installFont = async (fontPath) => {
  try {
    // 显示安装中状态
    showToast(`正在安装字体包...`, 1000, "info");
    
    // 调用Tauri API安装字体包（使用默认样式）
    await invoke("install_font", { fontPath, style: null });
    console.log(`字体包 ${fontPath} 安装成功`);
    
    // 显示成功提示
    showToast(`字体包安装成功！`, 2000, "success");
    
    // 完全重新加载数据 - 就像重新进入软件一样
    await reloadAllData();
    
  } catch (error) {
    console.error(`字体包 ${fontPath} 安装失败:`, error);
    showToast(`字体包安装失败: ${error}`, 3000, "error");
  }
};



// 完全重新加载数据 - 就像重新进入软件一样
const reloadAllData = async () => {
  try {
    showToast("正在重新加载数据...", 1000, "info");
    
    console.log("开始完全重新加载数据...");
    
    console.log("使用注入的刷新方法:", { refreshSystemFonts: !!refreshSystemFonts, refreshTeamFonts: !!refreshTeamFonts });
    
    // 1. 完全重新加载系统字体列表
    if (refreshSystemFonts) {
      console.log("开始刷新系统字体列表...");
      await refreshSystemFonts();
      console.log("系统字体列表完全重新加载完成");
    } else {
      console.error("refreshSystemFonts 方法未找到");
    }
    
    // 2. 完全重新加载团队字体库
    if (refreshTeamFonts) {
      console.log("开始刷新团队字体库...");
      await refreshTeamFonts();
      console.log("团队字体库完全重新加载完成");
    } else {
      console.error("refreshTeamFonts 方法未找到");
    }
    
    // 3. 等待足够时间确保所有数据更新完成
    console.log("等待数据更新完成...");
    await new Promise(resolve => setTimeout(resolve, 1000));
    
    // 4. 强制重新计算所有computed属性
    console.log("触发响应式更新...");
    if (teamFonts.value.length > 0) {
      // 触发响应式更新
      const temp = teamFonts.value[0];
      teamFonts.value[0] = temp;
      console.log("响应式更新已触发");
    }
    
    // 5. 显示重新加载完成提示
    showToast("数据重新加载完成，字体状态已更新", 2000, "success");
    
    console.log("所有数据完全重新加载完成");
    
    // 6. 无论注入方法是否成功，都尝试直接更新数据以确保准确性
    console.log("为确保数据准确性，执行直接数据更新...");
    await fallbackRefresh();
    
    // 7. 调试：检查最终数据状态
    console.log("重新加载完成后的数据状态:");
    debugDataStatus();
    
  } catch (error) {
    console.error("完全重新加载数据失败:", error);
    showToast("数据重新加载失败，请手动刷新页面", 3000, "error");
    
    // 尝试备用刷新方案
    try {
      console.log("尝试备用刷新方案...");
      await fallbackRefresh();
    } catch (fallbackError) {
      console.error("备用刷新方案也失败了:", fallbackError);
    }
  }
};

// 备用刷新方案 - 直接调用Tauri API重新获取数据
const fallbackRefresh = async () => {
  try {
    console.log("开始备用刷新方案...");
    
    // 直接调用Tauri API重新获取系统字体
    console.log("重新获取系统字体...");
    const systemFontsResult = await invoke("get_system_fonts");
    console.log("系统字体获取结果:", systemFontsResult);
    
    // 直接调用Tauri API重新获取团队字体
    console.log("重新获取团队字体...");
    const teamFontsResult = await invoke("get_team_fonts");
    console.log("团队字体获取结果:", teamFontsResult);
    
    // 重要：直接更新组件的响应式数据
    if (systemFontsResult && Array.isArray(systemFontsResult)) {
      console.log("更新系统字体数据...");
      systemFonts.value = systemFontsResult.map((font) => ({
        name: font.name,
        family: font.family,
        style: font.style,
        path: font.path,
      }));
      console.log("系统字体数据已更新，当前长度:", systemFonts.value.length);
    }
    
    if (teamFontsResult && Array.isArray(teamFontsResult)) {
      console.log("更新团队字体数据...");
      teamFonts.value = teamFontsResult.map((font) => ({
        name: font.name,
        family: font.family,
        style: font.style,
        path: font.path,
      }));
      console.log("团队字体数据已更新，当前长度:", teamFonts.value.length);
    }
    
    // 等待数据更新
    await new Promise(resolve => setTimeout(resolve, 500));
    
    // 强制触发响应式更新
    console.log("强制触发响应式更新...");
    if (teamFonts.value.length > 0) {
      const temp = teamFonts.value[0];
      teamFonts.value[0] = temp;
      console.log("响应式更新已触发");
    }
    
    console.log("备用刷新方案完成");
    
    // 调试：检查备用刷新后的数据状态
    console.log("备用刷新后的数据状态:");
    debugDataStatus();
    
  } catch (error) {
    console.error("备用刷新方案失败:", error);
    throw error;
  }
};

// 自动刷新字体列表（保留原有方法，用于其他场景）
const refreshFontLists = async () => {
  try {
    // 注入刷新方法
    const refreshSystemFonts = inject("refreshSystemFonts");
    const refreshTeamFonts = inject("refreshTeamFonts");
    
    // 刷新系统字体列表
    if (refreshSystemFonts) {
      await refreshSystemFonts();
      console.log("系统字体列表已刷新");
    }
    
    // 刷新团队字体列表
    if (refreshTeamFonts) {
      await refreshTeamFonts();
      console.log("团队字体库已刷新");
    }
    
    // 等待一下确保数据更新完成
    await new Promise(resolve => setTimeout(resolve, 100));
    
    // 显示刷新成功提示
    showToast("字体列表已自动刷新", 1500, "success");
    
  } catch (error) {
    console.error("自动刷新字体列表失败:", error);
    showToast("自动刷新失败，请手动刷新页面", 3000, "warning");
  }
};

// 显示提示信息
const showToast = (message, duration = 2000, type = "info") => {
  // 简单的提示实现，可以后续优化为更美观的Toast组件
  console.log(`[${type.toUpperCase()}] ${message}`);
  
  // 根据类型添加不同的样式标识
  const emoji = {
    success: "✅",
    error: "❌",
    warning: "⚠️",
    info: "ℹ️"
  }[type] || "ℹ️";
  
  console.log(`${emoji} ${message}`);
  
  // 这里可以集成一个Toast组件库
  // 例如：toast.success(message, { duration })
};

// 调试用：检查当前数据状态
const debugDataStatus = () => {
  console.log("=== 当前数据状态 ===");
  console.log("数据源对比:");
  console.log("  - fonts (系统字体列表使用):", fonts.value.length);
  console.log("  - systemFonts (团队字体库使用):", systemFonts.value.length);
  console.log("  - 数据源是否同步:", fonts.value === systemFonts.value ? "✅ 是" : "❌ 否");
  
  console.log("团队字体数量:", teamFonts.value.length);
  console.log("团队已安装字体数量:", installedTeamFonts.value.length);
  console.log("团队未安装字体数量:", uninstalledTeamFonts.value.length);
  console.log("系统字体总数:", allInstalledFonts.value.length);
  
  // 显示两个数据源的字体名称对比
  console.log("=== 数据源字体名称对比 ===");
  console.log("fonts前10个:", fonts.value.slice(0, 10).map(f => ({ name: f.name, family: f.family })));
  console.log("systemFonts前10个:", systemFonts.value.slice(0, 10).map(f => ({ name: f.name, family: f.family })));
  
  console.log("团队字体前10个:", teamFonts.value.slice(0, 10).map(f => ({ name: f.name, family: f.family })));
  
  console.log("已安装字体:", installedFonts.value.map(f => f.name));
  console.log("未安装字体:", uninstalledFonts.value.map(f => f.name));
  
  // 检查每个团队字体的安装状态
  console.log("=== 字体安装状态检查 ===");
  teamFonts.value.forEach(font => {
    const isInstalled = isFontInstalled(font.name);
    console.log(`${font.name}: ${isInstalled ? '✅ 已安装' : '❌ 未安装'}`);
    
    // 如果未安装，进行详细的匹配测试
    if (!isInstalled) {
      testFontMatching(font.name);
    }
  });
  
  // 数据源同步检查
  if (fonts.value.length !== systemFonts.value.length) {
    console.log("⚠️  数据源不同步！");
    console.log("差异:", Math.abs(fonts.value.length - systemFonts.value.length));
    
    // 显示前几个字体名称对比
    console.log("fonts前5个:", fonts.value.slice(0, 5).map(f => f.name));
    console.log("systemFonts前5个:", systemFonts.value.slice(0, 5).map(f => f.name));
    
    // 检查是否有重复或缺失的字体
    const fontsNames = fonts.value.map(f => f.name).sort();
    const systemFontNames = systemFonts.value.map(f => f.name).sort();
    
    const missingInSystem = fontsNames.filter(name => !systemFontNames.includes(name));
    const missingInFonts = systemFontNames.filter(name => !fontsNames.includes(name));
    
    if (missingInSystem.length > 0) {
      console.log("在systemFonts中缺失的字体:", missingInSystem);
    }
    if (missingInFonts.length > 0) {
      console.log("在fonts中缺失的字体:", missingInFonts);
    }
  } else {
    console.log("✅ 数据源同步正常");
  }
  
  // 分析字体来源
  console.log("\n");
  analyzeFontSources();
  
  // 专门检测团队字体库状态
  console.log("\n");
  checkTeamFontStatus();
  
  console.log("==================");
};

// 专门的字体匹配测试方法
const testFontMatching = (fontName) => {
  console.log(`=== 测试字体匹配: ${fontName} ===`);
  
  // 优先使用fonts数据源
  const dataSource = fonts.value.length > 0 ? fonts.value : systemFonts.value;
  
  if (!dataSource || dataSource.length === 0) {
    console.log("❌ 系统字体列表为空");
    console.log("fonts数量:", fonts.value.length, "systemFonts数量:", systemFonts.value.length);
    return;
  }
  
  console.log(`使用数据源: ${fonts.value.length > 0 ? 'fonts' : 'systemFonts'}`);
  console.log(`数据源字体数量: ${dataSource.length}`);
  
  // 显示所有可能的匹配
  const possibleMatches = dataSource.filter(systemFont => {
    return systemFont.name.includes(fontName) || 
           fontName.includes(systemFont.name) ||
           (systemFont.family && (systemFont.family.includes(fontName) || fontName.includes(systemFont.family)));
  });
  
  if (possibleMatches.length > 0) {
    console.log(`找到 ${possibleMatches.length} 个可能的匹配:`);
    possibleMatches.forEach(font => {
      console.log(`  - ${font.name} (家族: ${font.family})`);
    });
  } else {
    console.log("❌ 没有找到可能的匹配");
  }
  
  // 测试各种匹配方式
  const testResults = {
    exactName: dataSource.some(f => f.name === fontName),
    exactFamily: dataSource.some(f => f.family === fontName),
    normalized: dataSource.some(f => f.name.replace(/\s+/g, '') === fontName.replace(/\s+/g, '')),
    contains: dataSource.some(f => f.name.includes(fontName) || fontName.includes(f.name)),
    familyContains: dataSource.some(f => f.family && (f.family.includes(fontName) || fontName.includes(f.name)))
  };
  
  console.log("匹配测试结果:", testResults);
  
  // 显示所有系统字体名称，帮助调试
  console.log("所有系统字体名称:", dataSource.map(f => f.name));
  console.log("==================");
};

// 专门检测团队字体库中的字体状态
const checkTeamFontStatus = () => {
  console.log("=== 团队字体库状态检测 ===");
  
  if (!teamFonts.value || teamFonts.value.length === 0) {
    console.log("❌ 团队字体库为空");
    return;
  }
  
  console.log(`团队字体库总数: ${teamFonts.value.length}`);
  console.log(`系统字体总数: ${allInstalledFonts.value.length}`);
  
  // 检查每个团队字体的状态
  teamFonts.value.forEach((teamFont, index) => {
    console.log(`\n--- 团队字体 ${index + 1}: ${teamFont.name} ---`);
    
    // 检查是否在系统字体列表中存在
    const isInstalled = isFontInstalled(teamFont.name);
    
    if (isInstalled) {
      console.log(`✅ ${teamFont.name} 在系统字体列表中存在`);
    } else {
      console.log(`❌ ${teamFont.name} 在系统字体列表中存在`);
      
      // 显示系统字体名称，帮助调试
      const dataSource = fonts.value.length > 0 ? fonts.value : systemFonts.value;
      if (dataSource && dataSource.length > 0) {
        console.log(`系统字体名称:`, dataSource.map(f => f.name));
      }
    }
  });
  
  // 统计结果
  const installedCount = teamFonts.value.filter(font => isFontInstalled(font.name)).length;
  const uninstalledCount = teamFonts.value.length - installedCount;
  
  console.log(`\n=== 统计结果 ===`);
  console.log(`团队字体库总数: ${teamFonts.value.length}`);
  console.log(`已安装: ${installedCount}`);
  console.log(`未安装: ${uninstalledCount}`);
  console.log(`系统字体总数: ${allInstalledFonts.value.length}`);
  
  console.log("==================");
};

// 分析字体来源
const analyzeFontSources = () => {
  console.log("=== 字体来源分析 ===");
  
  const dataSource = fonts.value.length > 0 ? fonts.value : systemFonts.value;
  
  if (!dataSource || dataSource.length === 0) {
    console.log("❌ 系统字体列表为空");
    return;
  }
  
  console.log(`系统字体总数: ${dataSource.length}`);
  console.log(`团队字体总数: ${teamFonts.value.length}`);
  
  // 分析每个系统字体的来源
  dataSource.forEach(systemFont => {
    const isFromTeam = teamFonts.value.some(teamFont => 
      teamFont.name === systemFont.name || 
      teamFont.family === systemFont.name ||
      systemFont.name.includes(teamFont.name) ||
      teamFont.name.includes(systemFont.name)
    );
    
    const source = isFromTeam ? "团队字体库" : "其他来源";
    console.log(`${systemFont.name}: ${source}`);
  });
  
  // 分析团队字体的安装状态
  console.log("\n=== 团队字体安装状态 ===");
  teamFonts.value.forEach(teamFont => {
    const isInstalled = isFontInstalled(teamFont.name);
    console.log(`${teamFont.name}: ${isInstalled ? '✅ 已安装' : '❌ 未安装'}`);
  });
  
  console.log("==================");
};

// 删除定时自动刷新相关代码
</script>

<style scoped>
.team-font-library {
  height: 100%;
  display: flex;
  flex-direction: column;
  background: var(--background-primary);
  overflow: hidden; /* 防止整体溢出 */
}

.team-font-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: var(--spacing-md);
  border-bottom: 1px solid var(--border-color);
}

.team-font-header h2 {
  margin: 0;
  color: var(--primary-color);
  font-size: 1.25rem;
  font-weight: 600;
}

.header-title-section {
  display: flex;
  align-items: center;
  gap: var(--spacing-lg);
}

.font-counts {
  display: flex;
  gap: var(--spacing-md);
  align-items: center;
}

.count-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: var(--spacing-xs);
  padding: var(--spacing-sm);
  border-radius: var(--radius-md);
  background: var(--background-primary);
  border: 1px solid var(--border-color);
  min-width: 60px;
  transition: all 0.2s ease;
}

.count-item:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.count-number {
  font-size: 1.25rem;
  font-weight: 700;
  line-height: 1;
}

.count-label {
  font-size: 0.75rem;
  color: var(--text-secondary);
  font-weight: 500;
}

.total-count .count-number {
  color: var(--primary-color);
}

.installed-count .count-number {
  color: var(--success-color, #10b981);
}

.uninstalled-count .count-number {
  color: var(--warning-color, #ffc107);
}

.system-count .count-number {
  color: var(--info-color, #17a2b8);
}

/* 删除统计、批量操作和强制刷新按钮的样式 */

/* 删除信息面板相关的样式 */

.team-font-list {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  min-height: 0; /* 关键：允许flex子元素收缩 */
}

.font-cards-container {
  flex: 1;
  overflow-y: auto;
  padding: var(--spacing-md);
  scrollbar-width: auto;
  scrollbar-color: var(--background-tertiary) var(--background-secondary);
  min-height: 0; /* 关键：允许容器收缩 */
  max-height: 100%; /* 确保不超过父容器高度 */
  height: 0; /* 强制flex收缩 */
}

.font-cards-container::-webkit-scrollbar {
  width: 12px;
  height: 12px;
  display: block;
}

.font-cards-container::-webkit-scrollbar-track {
  background: var(--background-secondary);
  border-radius: 6px;
}

.font-cards-container::-webkit-scrollbar-thumb {
  background: var(--background-tertiary);
  border-radius: 6px;
  transition: var(--transition-fast);
  border: 3px solid var(--background-secondary);
}

.font-cards-container::-webkit-scrollbar-thumb:hover {
  background: var(--text-tertiary);
}

.loading-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  height: 200px;
  color: var(--text-secondary);
}

.loading-spinner {
  width: 32px;
  height: 32px;
  border: 3px solid var(--border-color);
  border-top: 3px solid var(--primary-color);
  border-radius: 50%;
  animation: spin 1s linear infinite;
  margin-bottom: var(--spacing-md);
}

.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  height: 200px;
  color: var(--text-secondary);
  text-align: center;
}

.empty-icon {
  margin-bottom: var(--spacing-md);
  opacity: 0.5;
}

.empty-state h3 {
  margin: 0 0 var(--spacing-sm) 0;
  color: var(--text-primary);
}

.empty-state p {
  margin: 0;
  font-size: 0.875rem;
}

.font-cards {
  display: flex;
  flex-direction: column;
  gap: var(--spacing-md);
  min-height: min-content; /* 确保内容可以撑开容器 */
}

.font-card {
  background: var(--background-secondary);
  border: 1px solid var(--border-color);
  border-radius: var(--radius-md);
  padding: var(--spacing-md);
  cursor: pointer;
  transition: all 0.2s ease;
  position: relative;
}

.font-card:hover {
  border-color: var(--primary-color);
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.font-card.selected {
  border-color: var(--primary-color);
  background: rgba(var(--primary-rgb), 0.1);
}

.font-card.favorite {
  border-color: var(--warning-color, #ffc107);
}

.font-card.commercial {
  border-color: var(--info-color, #17a2b8);
}

.font-card.uninstalled {
  border-color: var(--warning-color, #f59e0b);
  background: rgba(var(--warning-rgb), 0.05);
}

.font-card.uninstalled .font-name {
  color: var(--warning-color, #f59e0b);
}

.font-card-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: var(--spacing-sm);
}

.font-name-section {
  display: flex;
  align-items: center;
  gap: var(--spacing-xs);
  flex: 1;
}



.font-name {
  margin: 0;
  font-size: 1rem;
  font-weight: 600;
  color: var(--text-primary);
  flex: 1;
}

.font-actions {
  display: flex;
  gap: var(--spacing-xs);
}

.action-btn {
  background: none;
  border: none;
  padding: var(--spacing-xs);
  border-radius: var(--radius-sm);
  cursor: pointer;
  transition: all 0.2s ease;
  color: var(--text-secondary);
}

.action-btn:hover {
  background: var(--background-tertiary);
  color: var(--text-primary);
}

.action-btn.active {
  color: var(--primary-color);
}

.favorite-btn.active {
  color: var(--warning-color, #ffc107);
}

.commercial-btn.active {
  color: var(--info-color, #17a2b8);
}



.font-preview {
  font-size: 1.25rem;
  line-height: 1.4;
  color: var(--text-primary);
  margin-bottom: var(--spacing-sm);
  min-height: 2.5rem;
  display: flex;
  align-items: center;
}

.font-info {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 0.75rem;
  color: var(--text-secondary);
}

.font-path {
  font-family: monospace;
  word-break: break-all;
}

.batch-operation-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: var(--spacing-md);
  background: var(--background-secondary);
  border-top: 1px solid var(--border-color);
}

.batch-info {
  color: var(--text-secondary);
  font-size: 0.875rem;
}

.batch-actions {
  display: flex;
  gap: var(--spacing-sm);
}

.batch-action-btn {
  padding: var(--spacing-xs) var(--spacing-sm);
  border: 1px solid var(--border-color);
  border-radius: var(--radius-md);
  background: var(--background-tertiary);
  color: var(--text-secondary);
  cursor: pointer;
  transition: all 0.2s ease;
  font-size: 0.875rem;
}

.batch-action-btn:hover {
  background: var(--primary-color);
  color: white;
  border-color: var(--primary-color);
}

.batch-action-btn.danger:hover {
  background: var(--danger-color, #dc3545);
  border-color: var(--danger-color, #dc3545);
}

/* 滚动到顶部按钮 */
.scroll-to-top-btn {
  position: fixed;
  bottom: 20px;
  right: 20px;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  background: var(--primary-color);
  color: white;
  border: none;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.2);
  transition: all 0.3s ease;
  z-index: 1000;
  opacity: 0.9;
}

.scroll-to-top-btn:hover {
  background: var(--primary-color);
  opacity: 1;
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.3);
}

.scroll-to-top-btn:active {
  transform: translateY(0);
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}

@keyframes slideIn {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* 样式选择器模态框 */
.style-selector-modal {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
}

.style-selector-content {
  background: var(--background-primary);
  border-radius: var(--radius-lg);
  box-shadow: var(--shadow-lg);
  width: 90%;
  max-width: 500px;
  max-height: 80vh;
  overflow: hidden;
  display: flex;
  flex-direction: column;
}

.style-selector-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: var(--spacing-md);
  border-bottom: 1px solid var(--border-color);
}

.style-selector-header h3 {
  margin: 0;
  color: var(--text-primary);
}

.close-btn {
  background: none;
  border: none;
  color: var(--text-secondary);
  cursor: pointer;
  padding: var(--spacing-xs);
  border-radius: var(--radius-sm);
  transition: all 0.2s ease;
}

.close-btn:hover {
  background: var(--background-secondary);
  color: var(--text-primary);
}

.style-selector-body {
  padding: var(--spacing-md);
  flex: 1;
  overflow-y: auto;
}

.font-name-display {
  text-align: center;
  font-size: 1.25rem;
  font-weight: 600;
  color: var(--primary-color);
  margin-bottom: var(--spacing-md);
}

.style-list {
  display: flex;
  flex-direction: column;
  gap: var(--spacing-sm);
}

.style-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: var(--spacing-sm);
  border: 1px solid var(--border-color);
  border-radius: var(--radius-md);
  cursor: pointer;
  transition: all 0.2s ease;
}

.style-item:hover {
  border-color: var(--primary-color);
  background: var(--background-secondary);
}

.style-item.selected {
  border-color: var(--primary-color);
  background: rgba(var(--primary-rgb), 0.1);
}

.style-info {
  display: flex;
  flex-direction: column;
  gap: var(--spacing-xs);
}

.style-name {
  font-weight: 600;
  color: var(--text-primary);
}

.style-family {
  font-size: 0.875rem;
  color: var(--text-secondary);
}

.style-preview {
  font-size: 1.125rem;
  color: var(--text-primary);
  min-width: 80px;
  text-align: center;
}

.style-selector-footer {
  display: flex;
  gap: var(--spacing-sm);
  padding: var(--spacing-md);
  border-top: 1px solid var(--border-color);
  justify-content: flex-end;
}

.btn {
  padding: var(--spacing-sm) var(--spacing-md);
  border-radius: var(--radius-md);
  border: 1px solid var(--border-color);
  cursor: pointer;
  transition: all 0.2s ease;
  font-size: 0.875rem;
}

.btn-secondary {
  background: var(--background-secondary);
  color: var(--text-secondary);
}

.btn-secondary:hover {
  background: var(--background-tertiary);
  color: var(--text-primary);
}

.btn-primary {
  background: var(--primary-color);
  color: white;
  border-color: var(--primary-color);
}

.btn-primary:hover {
  background: var(--primary-hover);
  border-color: var(--primary-hover);
}

.btn-primary:disabled {
  background: var(--text-tertiary);
  border-color: var(--text-tertiary);
  cursor: not-allowed;
}

/* 右侧安装按钮样式 */
.font-status-buttons {
  position: absolute;
  right: 12px;
  top: 50%;
  transform: translateY(-50%);
  z-index: 5;
}

.status-btn {
  border: none;
  border-radius: var(--radius-md);
  font-size: 0.75rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease;
  white-space: nowrap;
  min-width: 50px;
  padding: var(--spacing-xs) var(--spacing-sm);
}

.install-status-btn {
  background: var(--primary-color);
  color: white;
  border: 1px solid var(--primary-color);
}

.install-status-btn:hover {
  background: var(--primary-hover);
  border-color: var(--primary-hover);
  transform: translateY(-1px);
  box-shadow: 0 2px 8px rgba(var(--primary-rgb), 0.3);
}

.install-status-btn:active {
  transform: translateY(0);
}



/* 确保字体卡片有相对定位 */
.font-card {
  position: relative;
}
</style>
