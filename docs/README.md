# ComfyUI 全自动启动器 🚀

## 📖 项目简介

这是一个专为 Windows 用户设计的 ComfyUI 全自动安装和启动解决方案。它能够：

- ✅ **完全自动化安装**：一键下载并配置所有必要组件
- ✅ **便携式部署**：无需系统级安装，可在任意目录运行
- ✅ **智能环境管理**：自动处理 Python、Git 环境配置
- ✅ **依赖自动安装**：自动安装 PyTorch 和所有依赖包
- ✅ **多种启动方式**：支持批处理、PowerShell、图形界面
- ✅ **完善的工具链**：包含更新、备份、修复等实用工具

## 🎯 适用场景

- 🔰 **新手用户**：想要快速体验 ComfyUI，但不想手动配置环境
- 💼 **企业部署**：需要在多台机器上快速部署 ComfyUI
- 🔧 **开发者**：需要干净的、可重复的 ComfyUI 安装环境
- 📦 **便携需求**：需要在不同电脑上使用 ComfyUI

## 📁 文件说明

### 🚀 启动器文件
- **`ComfyUI_Launcher.bat`** - 主启动器（批处理版本，兼容性最佳）
- **`ComfyUI_Launcher.ps1`** - 主启动器（PowerShell版本，功能更强大）
- **`ComfyUI_GUI.ps1`** - 图形界面启动器（最用户友好）
- **`Start_ComfyUI.bat`** - 快速启动脚本（仅启动已安装的 ComfyUI）

### 🛠️ 工具文件
- **`ComfyUI_Tools.bat`** - 环境检查和修复工具
- **`ComfyUI_Updater.ps1`** - 更新管理器
- **`Test_Launcher.bat`** - 环境测试脚本

### 📄 配置和文档
- **`config.json`** - 配置文件（首次运行时自动生成）
- **`README.md`** - 本文档

## 📊 系统要求

### ✅ 最低要求
- **操作系统**：Windows 10/11 (64位)
- **内存**：至少 4GB RAM
- **磁盘空间**：至少 4GB 可用空间
- **网络**：稳定的互联网连接（仅首次安装时需要）
- **PowerShell**：5.1+ （Windows 10/11 自带）

### 🔥 推荐配置
- **CPU**：Intel Core i5 或 AMD Ryzen 5 及以上
- **内存**：8GB RAM 或更多
- **显卡**：NVIDIA GTX 1060 / RTX 3060 或更高（支持 CUDA）
- **磁盘空间**：10GB+ 可用空间（包含模型文件）

### 🔌 网络要求
- **首次安装**：需要下载约 500MB-1GB 数据
- **后续使用**：可完全离线使用
- **更新检查**：仅在检查更新时需要网络

## 🚀 快速开始

### 🎯 推荐方式（新手用户）

1. **下载所有文件**到任意目录
2. **双击 `ComfyUI_Launcher.bat`**
3. **等待自动安装完成**（首次安装约 10-30 分钟）
4. **浏览器自动打开** http://127.0.0.1:8188
5. **开始使用 ComfyUI**！

> 💡 **提示**：首次安装需要下载约 500MB-1GB 的文件，请确保网络稳定。

### 🔍 其他启动方式

#### 方式 1：PowerShell 版本（推荐高级用户）
```powershell
# 右键 ComfyUI_Launcher.ps1 → "使用 PowerShell 运行"
# 或在 PowerShell 中运行：
.\ComfyUI_Launcher.ps1

# 支持参数：
.\ComfyUI_Launcher.ps1 -TorchVariant "cu118" -DebugMode
```

**可用参数说明：**
- `-TorchVariant`: 指定 PyTorch 版本 (`cpu`, `cu118`, `cu121`)
- `-SkipDependencies`: 跳过依赖安装
- `-DebugMode`: 启用调试模式

#### 方式 2：图形界面版本
```powershell
# 右键 ComfyUI_GUI.ps1 → "使用 PowerShell 运行"
.\ComfyUI_GUI.ps1
```

**图形界面功能：**
- 实时状态显示
- 进度条显示
- 一键打开 ComfyUI 界面
- 日志查看功能

#### 方式 3：快速启动（已安装用户）
```batch
# 双击 Start_ComfyUI.bat 即可快速启动
Start_ComfyUI.bat
```

> ⚠️ **注意**：此方式仅适用于已完成安装的情况。如果未安装，会自动调用主启动器。

## 🌟 功能特性

### 🤖 自动安装组件
- **Python 3.11.9 便携版**
  - 无需系统级安装
  - 自动配置环境变量
  - 自动安装 pip 包管理器

- **Git 便携版**
  - 用于版本控制和更新
  - 自动解压和配置

- **ComfyUI 最新版**
  - 从 GitHub 自动下载主分支
  - 支持自动更新

- **Python 依赖包**
  - PyTorch（CPU/CUDA 版本）
  - 所有必要的科学计算库
  - 图像处理库

### 🛡️ 智能检测和错误处理
- **组件检测**：避免重复下载已安装组件
- **网络检测**：自动检测网络连接状态
- **错误恢复**：自动处理常见安装错误
- **日志记录**：详细的安装和运行日志

### 🎨 用户体验优化
- **多种启动方式**：批处理、PowerShell、图形界面
- **进度显示**：实时显示安装进度和状态
- **彩色输出**：清晰的错误、警告和成功信息
- **自动打开浏览器**：启动后自动打开 ComfyUI 界面

## 🔧 详细配置指南

### 配置文件说明
首次运行后会在启动器目录生成 `config.json` 配置文件：

```json
{
  "urls": {
    "python": "https://www.python.org/ftp/python/3.11.9/python-3.11.9-embed-amd64.zip",
    "git": "https://github.com/git-for-windows/git/releases/download/v2.42.0.windows.2/PortableGit-2.42.0.2-64-bit.7z.exe",
    "comfyui": "https://github.com/comfyanonymous/ComfyUI/archive/refs/heads/master.zip"
  },
  "settings": {
    "auto_install_torch": true,
    "torch_variant": "cpu",
    "host": "127.0.0.1",
    "port": 8188,
    "auto_open_browser": true
  }
}
```

### 🔧 重要配置项说明

#### PyTorch 版本配置
- **`cpu`** - CPU版本（默认，兼容性最好）
  - 适用于所有电脑
  - 速度较慢但稳定性好
  
- **`cu118`** - CUDA 11.8 版本
  - 需要 NVIDIA GPU
  - 适用于 RTX 20/30 系列显卡
  
- **`cu121`** - CUDA 12.1 版本
  - 需要 NVIDIA GPU
  - 适用于 RTX 40 系列及更新显卡

#### 网络和端口配置
- **`host`**: ComfyUI 服务器绑定地址
  - `127.0.0.1` - 仅本机访问（推荐）
  - `0.0.0.0` - 允许网络访问（需注意安全性）
  
- **`port`**: ComfyUI 服务器端口
  - 默认 `8188`
  - 如端口被占用可修改为其他值

#### 自动化配置
- **`auto_install_torch`**: 是否自动安装 PyTorch
- **`auto_open_browser`**: 启动后是否自动打开浏览器

## 🛠️ 高级工具详解

### 环境检查和修复工具
运行 `ComfyUI_Tools.bat` 提供以下功能：

1. **环境状态检查**
   - 检查 Python、Git、ComfyUI 安装状态
   - 验证组件是否正常运行
   - 显示已安装的 Python 包列表

2. **组件重新安装**
   - 重新安装 Python 便携版
   - 重新安装 Git 便携版
   - 重新下载 ComfyUI

3. **环境清理**
   - 清理 Python 缓存
   - 清理 pip 缓存
   - 删除临时文件

4. **Python 环境修复**
   - 修复 Python 路径配置
   - 重新安装 pip
   - 升级核心包

5. **系统信息导出**
   - 生成详细的环境报告
   - 包含系统信息和安装状态
   - 便于问题诊断

### 更新管理器
运行 `ComfyUI_Updater.ps1` 提供以下功能：

1. **更新检查**
   - 检查 ComfyUI 最新版本
   - 比较当前版本与远程版本
   - 显示更新日志

2. **自动更新**
   - 一键更新到最新版本
   - 保留自定义设置和模型
   - 支持强制更新

3. **备份管理**
   - 更新前自动备份
   - 手动创建备份
   - 查看备份历史

4. **版本回滚**
   - 从备份恢复到指定版本
   - 支持多版本管理
   - 安全的回滚机制

## 📂 目录结构详解

安装完成后的完整目录结构：
```
ComfyUI launcher/
├── ComfyUI/                          # ComfyUI 主程序目录
│   ├── main.py                       # ComfyUI 启动文件
│   ├── models/                       # 模型文件目录
│   │   ├── checkpoints/              # 主模型文件
│   │   ├── vae/                      # VAE 模型
│   │   ├── loras/                    # LoRA 模型
│   │   ├── embeddings/               # 嵌入文件
│   │   └── ...                       # 其他模型类型
│   ├── custom_nodes/                 # 自定义节点
│   ├── output/                       # 输出图片
│   └── temp/                         # 临时文件
├── tools/                            # 工具目录
│   ├── python/                       # Python 便携版
│   │   ├── python.exe                # Python 解释器
│   │   ├── Scripts/                  # pip 等工具
│   │   └── Lib/                      # Python 库
│   └── git/                          # Git 便携版
│       ├── bin/                      # Git 可执行文件
│       └── ...                       # Git 其他文件
├── logs/                             # 日志文件目录
│   └── launcher_YYYYMMDD_HHMMSS.log  # 启动器日志
├── backups/                          # 备份目录
│   └── backup_YYYYMMDD_HHMMSS/       # 版本备份
├── config.json                       # 配置文件
├── ComfyUI_Launcher.bat             # 主启动器（批处理）
├── ComfyUI_Launcher.ps1             # 主启动器（PowerShell）
├── ComfyUI_GUI.ps1                  # 图形界面启动器
├── Start_ComfyUI.bat                # 快速启动脚本
├── ComfyUI_Tools.bat                # 环境工具
├── ComfyUI_Updater.ps1              # 更新管理器
├── Test_Launcher.bat                # 测试脚本
└── README.md                        # 说明文档
```

## 🌐 使用 ComfyUI

### 首次启动

1. **启动成功后**：
   - 浏览器会自动打开 http://127.0.0.1:8188
   - 如果没有自动打开，手动访问上述地址

2. **首次使用准备**：
   - 下载基础模型文件（必需）
   - 安装常用自定义节点（可选）
   - 导入工作流文件（可选）

### 模型文件管理

#### 📁 推荐模型下载位置
```
ComfyUI/models/
├── checkpoints/          # 主模型文件（必需）
│   └── [模型名称].safetensors
├── vae/                  # VAE 模型（推荐）
│   └── [VAE名称].safetensors
├── loras/                # LoRA 模型（可选）
│   └── [LoRA名称].safetensors
├── embeddings/           # 文本嵌入（可选）
│   └── [嵌入名称].pt
├── controlnet/           # ControlNet 模型（可选）
│   └── [ControlNet名称].safetensors
└── upscale_models/       # 放大模型（可选）
    └── [放大模型名称].pth
```

#### 🔗 常用模型推荐
- **基础模型**: Stable Diffusion 1.5 或 SDXL
- **VAE**: sd-vae-ft-mse-original 或 sdxl_vae
- **LoRA**: 根据需要下载特定风格或主题的 LoRA

### 自定义节点安装

1. **通过 ComfyUI Manager**（推荐）：
   - 安装 ComfyUI Manager 节点
   - 在 ComfyUI 界面中一键安装其他节点

2. **手动安装**：
   ```bash
   # 进入自定义节点目录
   cd "ComfyUI/custom_nodes"
   
   # 使用 Git 克隆节点
   tools/git/bin/git.exe clone [节点仓库地址]
   
   # 安装节点依赖
   tools/python/python.exe -m pip install -r [节点目录]/requirements.txt
   ```

## 🚨 故障排除指南

### 常见问题及解决方案

#### 1. 🌐 网络相关问题

**问题**: 下载失败或速度过慢
- **解决方案**：
  - 检查网络连接稳定性
  - 尝试使用VPN或代理
  - 等待网络较好时重试
  - 修改config.json中的下载链接为镜像源

**问题**: 防火墙阻止下载
- **解决方案**：
  - 临时关闭防火墙或杀毒软件
  - 将启动器目录添加到白名单
  - 允许PowerShell和Python联网

#### 2. 🐍 Python 相关问题

**问题**: Python 运行错误或找不到模块
- **解决方案**：
  ```batch
  # 方法1: 使用修复工具
  ComfyUI_Tools.bat → "修复Python环境"
  
  # 方法2: 重新安装Python
  删除 tools/python 文件夹 → 重新运行启动器
  
  # 方法3: 手动修复路径
  检查 tools/python/python311._pth 文件内容
  ```

**问题**: pip 安装包失败
- **解决方案**：
  ```bash
  # 更新pip
  tools/python/python.exe -m pip install --upgrade pip
  
  # 使用国内镜像源
  tools/python/python.exe -m pip install [包名] -i https://pypi.tuna.tsinghua.edu.cn/simple/
  
  # 清理pip缓存
  ComfyUI_Tools.bat → "清理缓存和临时文件"
  ```

#### 3. 🔧 ComfyUI 相关问题

**问题**: ComfyUI 启动失败
- **检查步骤**：
  1. 查看 `logs/` 目录中的错误日志
  2. 确认端口 8188 未被占用
  3. 检查模型文件是否正确放置
  4. 验证自定义节点兼容性

**问题**: 模型加载失败
- **解决方案**：
  - 确认模型文件完整且未损坏
  - 检查模型文件格式（推荐 .safetensors）
  - 确保模型放在正确的目录
  - 重启 ComfyUI 重新扫描模型

**问题**: 内存不足错误
- **解决方案**：
  - 使用较小的模型
  - 降低生成图片的分辨率
  - 关闭其他占用内存的程序
  - 启用模型分块加载功能

#### 4. 🔄 更新相关问题

**问题**: 更新失败或版本冲突
- **解决方案**：
  ```powershell
  # 强制更新
  .\ComfyUI_Updater.ps1 -Force
  
  # 备份后重新安装
  .\ComfyUI_Updater.ps1 → "备份当前版本"
  删除 ComfyUI 文件夹 → 重新运行启动器
  ```

### 🆘 重新安装指南

如果遇到严重问题，可以按以下步骤重新安装：

1. **保留用户数据**：
   ```
   备份文件夹：
   - ComfyUI/models/        # 模型文件
   - ComfyUI/custom_nodes/  # 自定义节点
   - ComfyUI/output/        # 输出图片
   - config.json            # 配置文件
   ```

2. **清理安装文件**：
   ```
   删除文件夹：
   - tools/           # 工具目录
   - ComfyUI/         # ComfyUI主程序（可保留models和output）
   - logs/            # 日志文件（可选）
   ```

3. **重新安装**：
   - 运行 `ComfyUI_Launcher.bat` 重新安装
   - 或使用 `ComfyUI_Tools.bat` 中的重新安装功能

## 🔄 更新指南

### 自动更新（推荐）
```powershell
# 检查更新
.\ComfyUI_Updater.ps1 -CheckOnly

# 自动更新（包含备份）
.\ComfyUI_Updater.ps1 -Backup

# 强制更新
.\ComfyUI_Updater.ps1 -Force
```

### 手动更新
1. **备份当前版本**（推荐）：
   ```
   ComfyUI_Updater.ps1 → "备份 ComfyUI"
   ```

2. **下载新版本**：
   ```
   删除 ComfyUI 文件夹（保留 models 和 output）
   重新运行 ComfyUI_Launcher.bat
   ```

3. **恢复自定义设置**：
   - 重新安装自定义节点
   - 恢复个人工作流文件

## 🎯 性能优化建议

### GPU 用户优化
1. **安装 CUDA 版本的 PyTorch**：
   ```json
   {
     "settings": {
       "torch_variant": "cu118"  // 或 "cu121"
     }
   }
   ```

2. **优化显存使用**：
   - 使用 `--lowvram` 参数（低显存）
   - 使用 `--novram` 参数（无显存）
   - 启用模型分块加载

### CPU 用户优化
1. **使用较小的模型**：
   - SD 1.5 而非 SDXL
   - 量化模型（如 fp16 版本）

2. **调整生成参数**：
   - 降低图片分辨率
   - 减少生成步数
   - 使用较少的批次

### 存储优化
1. **模型文件管理**：
   - 使用硬链接共享模型文件
   - 定期清理不用的模型
   - 使用压缩格式的模型

2. **输出文件管理**：
   - 定期备份和清理输出文件
   - 使用外部存储设备

## 💡 高级使用技巧

### 命令行参数
启动器支持多种命令行参数：

```powershell
# PowerShell 启动器参数
.\ComfyUI_Launcher.ps1 -TorchVariant "cu118" -SkipDependencies -DebugMode

# ComfyUI 启动参数（在config.json中配置）
--listen 0.0.0.0        # 允许网络访问
--port 8080              # 自定义端口
--auto-launch-browser    # 自动打开浏览器
--lowvram               # 低显存模式
--cpu                   # 强制使用CPU
```

### 多实例运行
可以创建多个 ComfyUI 实例：

1. **复制整个启动器目录**
2. **修改config.json中的端口**：
   ```json
   {
     "settings": {
       "port": 8189  // 使用不同端口
     }
   }
   ```
3. **分别启动各个实例**

### 网络部署
将 ComfyUI 部署到局域网：

1. **修改配置**：
   ```json
   {
     "settings": {
       "host": "0.0.0.0",  // 允许外部访问
       "port": 8188
     }
   }
   ```

2. **配置防火墙**：
   - 允许端口 8188 的入站连接
   - 确保网络安全

3. **访问地址**：
   - 局域网内其他设备可通过 `http://[电脑IP]:8188` 访问

## 🤝 社区和支持

### 官方资源
- **ComfyUI GitHub**: https://github.com/comfyanonymous/ComfyUI
- **ComfyUI 官方文档**: [官方Wiki]
- **ComfyUI 社区**: [Discord/Reddit社区]

### 学习资源
- **入门教程**: YouTube 上的 ComfyUI 教程
- **工作流分享**: ComfyUI 工作流网站
- **模型资源**: Civitai、HuggingFace

### 问题报告
如果遇到启动器相关问题：
1. **收集信息**：
   - 查看日志文件（`logs/` 目录）
   - 运行环境检查（`Test_Launcher.bat`）
   - 生成环境报告（`ComfyUI_Tools.bat`）

2. **尝试解决**：
   - 查看本文档的故障排除部分
   - 使用修复工具
   - 重新安装组件

## 📄 许可证和免责声明

### 许可证
- **启动器脚本**: 开源软件，遵循 MIT 许可证
- **ComfyUI**: 遵循其原始 GPL 许可证
- **Python**: 遵循 PSF 许可证
- **Git**: 遵循 GPL 许可证

### 免责声明
- 本启动器仅为便利工具，不对使用过程中的数据丢失负责
- 请确保定期备份重要数据
- 生成的内容应遵循当地法律法规和道德准则

### 版权说明
- 所有下载的第三方组件版权归原作者所有
- 生成的图像内容版权归用户所有
- 请尊重模型作者的使用条款

---

## 🎉 结语

感谢使用 ComfyUI 全自动启动器！

这个启动器旨在让每个人都能轻松体验 ComfyUI 的强大功能，无论你是初学者还是高级用户。如果你觉得这个工具有用，欢迎分享给其他需要的朋友。

**祝你使用愉快，创作精彩！** 🎨✨

---

*最后更新时间: 2024年8月*