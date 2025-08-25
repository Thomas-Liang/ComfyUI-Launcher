# ComfyUI 启动器项目总览 🚀

## 📁 项目目录结构

```
📁 ComfyUI launcher/
├── 🚀 ComfyUI_Launcher.bat          # 主启动器入口
├── ⚡ Start_ComfyUI.bat             # 快速启动入口  
├── 🛠️ ComfyUI_Tools.bat             # 工具管理器入口
├── 📋 PROJECT.md                    # 项目总览（本文件）
├── 📦 bin/                          # 核心启动器
│   ├── ComfyUI_Launcher.bat        # 主启动器（批处理版）
│   ├── ComfyUI_Launcher.ps1        # 主启动器（PowerShell版）
│   ├── ComfyUI_GUI.ps1             # 图形界面启动器（中文版，有编码问题）
│   ├── ComfyUI_GUI_EN.ps1          # 图形界面启动器（英文版，推荐）
│   └── Start_ComfyUI.bat           # 快速启动脚本
├── 🔧 scripts/                     # 工具和管理脚本
│   ├── ComfyUI_Tools.bat           # 环境检查修复工具
│   └── ComfyUI_Updater.ps1         # 版本更新管理器
├── 📚 docs/                        # 文档和说明
│   ├── README.md                   # 详细使用说明
│   ├── 使用说明.txt               # 快速入门指南
│   └── 目录结构说明.md             # 目录结构详细说明
├── ⚙️ config/                      # 配置文件目录
│   └── config.json.template        # 配置模板
├── 📁 logs/                        # 日志文件目录
│   └── (运行时生成的日志文件)
├── 🎨 ComfyUI/                     # ComfyUI 主程序
│   ├── main.py                     # ComfyUI 主入口
│   ├── comfy/                      # ComfyUI 核心模块
│   ├── custom_nodes/               # 自定义节点
│   ├── models/                     # 模型文件目录
│   └── ...                        # 其他 ComfyUI 文件
└── 🔨 tools/                       # Python 和 Git 工具
    ├── python/                     # Python 便携版
    │   ├── python.exe              # Python 解释器
    │   ├── python311._pth          # Python 路径配置
    │   ├── Lib/                    # Python 标准库
    │   └── Scripts/                # Python 脚本
    └── git/                        # Git 便携版
        ├── bin/                    # Git 可执行文件
        └── ...                     # 其他 Git 文件
```

## 🎯 项目概述

### 📝 项目简介
ComfyUI 全自动启动器是一个专为 Windows 用户设计的一键式 ComfyUI 部署解决方案。它集成了完整的环境配置、依赖管理、GPU 加速支持和用户友好的图形界面。

### 🌟 核心特性
- **🚀 一键部署**：自动下载和配置所有必要组件
- **🎮 GPU 加速**：支持 NVIDIA CUDA 12.8 + PyTorch 2.7
- **🖥️ 多界面**：批处理、PowerShell、图形界面
- **🔧 智能管理**：环境检查、自动修复、版本更新
- **📦 便携式**：无需系统级安装，可随时部署

### 🛠️ 技术栈
- **运行环境**：Windows 10/11 (64位)
- **Python 版本**：3.11.9 便携版
- **深度学习框架**：PyTorch 2.7.0 + CUDA 12.8
- **GPU 支持**：NVIDIA RTX 系列（推荐 RTX 4090）
- **脚本语言**：Batch、PowerShell、Python

## 🚀 快速启动指南

### 📋 系统要求
- **最低要求**：Windows 10/11 (64位), 4GB RAM, 4GB 磁盘空间
- **推荐配置**：RTX 4090, 16GB+ RAM, 20GB+ 磁盘空间
- **网络要求**：首次安装需要稳定的互联网连接

### 🎯 启动方式

#### 1️⃣ 主启动器（推荐新手）
```batch
# 双击运行，自动完成所有配置
ComfyUI_Launcher.bat
```

#### 2️⃣ 图形界面（推荐日常使用）
```powershell
# 启动英文版GUI界面（推荐）
powershell.exe -ExecutionPolicy Bypass -File bin\ComfyUI_GUI_EN.ps1
```

#### 3️⃣ 快速启动（已安装环境）
```batch
# 快速启动已配置的环境
Start_ComfyUI.bat
```

#### 4️⃣ PowerShell 版本（高级用户）
```powershell
# 支持参数配置的 PowerShell 版本
bin\ComfyUI_Launcher.ps1 -TorchVariant "cu128" -DebugMode
```

## 📁 目录功能详解

### 🏠 根目录文件
| 文件名 | 功能描述 | 使用场景 |
|-------|---------|----------|
| `ComfyUI_Launcher.bat` | 主启动器入口 | 新手用户一键安装 |
| `Start_ComfyUI.bat` | 快速启动入口 | 日常快速启动 |
| `ComfyUI_Tools.bat` | 工具管理器入口 | 环境检查和修复 |
| `PROJECT.md` | 项目总览文档 | 了解项目结构 |

### 📦 bin/ 目录（核心启动器）
| 文件名 | 功能描述 | 推荐程度 |
|-------|---------|----------|
| `ComfyUI_Launcher.bat` | 批处理版主启动器 | ⭐⭐⭐⭐⭐ |
| `ComfyUI_Launcher.ps1` | PowerShell版主启动器 | ⭐⭐⭐⭐ |
| `ComfyUI_GUI_EN.ps1` | 英文图形界面 | ⭐⭐⭐⭐⭐ |
| `ComfyUI_GUI.ps1` | 中文图形界面（有编码问题） | ⭐⭐ |
| `Start_ComfyUI.bat` | 快速启动脚本 | ⭐⭐⭐⭐ |

### 🔧 scripts/ 目录（工具脚本）
| 文件名 | 功能描述 | 使用场景 |
|-------|---------|----------|
| `ComfyUI_Tools.bat` | 环境检查修复工具 | 环境问题诊断 |
| `ComfyUI_Updater.ps1` | 版本更新管理器 | 更新 ComfyUI 版本 |

### 📚 docs/ 目录（文档说明）
| 文件名 | 功能描述 | 内容概要 |
|-------|---------|----------|
| `README.md` | 详细使用说明 | 完整的安装和使用指南 |
| `使用说明.txt` | 快速入门指南 | 简化的使用步骤 |
| `目录结构说明.md` | 目录结构详细说明 | 各文件和目录的作用 |

### ⚙️ config/ 目录（配置文件）
| 文件名 | 功能描述 | 配置内容 |
|-------|---------|----------|
| `config.json.template` | 配置模板 | 下载地址、启动参数等 |

### 🔨 tools/ 目录（工具组件）
| 目录名 | 功能描述 | 内容 |
|-------|---------|------|
| `python/` | Python 便携版 | Python 3.11.9 解释器和库 |
| `git/` | Git 便携版 | Git 版本控制工具 |

### 🎨 ComfyUI/ 目录（主程序）
ComfyUI 的完整安装目录，包含所有必要的运行文件。

## 🔥 GPU 加速支持

### 🎮 支持的 GPU
- **NVIDIA RTX 40 系列**：RTX 4090, 4080, 4070 等
- **NVIDIA RTX 30 系列**：RTX 3090, 3080, 3070 等
- **NVIDIA RTX 20 系列**：RTX 2080, 2070 等

### ⚡ 性能配置
- **PyTorch 版本**：2.7.0+cu128
- **CUDA 版本**：12.8
- **显存要求**：建议 8GB+ （RTX 4090 有 24GB）
- **性能提升**：相比 CPU 版本提升 10-50 倍

## 🛡️ 故障排除

### ❌ 常见问题
1. **模块导入失败**：检查 `python311._pth` 文件配置
2. **CUDA 不可用**：确认 GPU 驱动版本和 CUDA 兼容性
3. **端口占用**：修改配置文件中的端口设置
4. **网络下载失败**：检查防火墙和网络连接

### 🔧 解决方案
```batch
# 运行环境检查工具
ComfyUI_Tools.bat

# 重新安装 PyTorch
tools\python\python.exe -m pip install torch==2.7.0 torchvision torchaudio --index-url https://download.pytorch.org/whl/cu128

# 检查 GPU 状态
nvidia-smi
```

## 📈 版本信息

### 🏷️ 当前版本
- **项目版本**：v2.7 GPU Enhanced
- **ComfyUI 版本**：v0.3.52
- **PyTorch 版本**：2.7.0+cu128
- **Python 版本**：3.11.9

### 🔄 更新历史
- **v2.7**：添加 GPU 加速支持、图形界面优化
- **v2.6**：项目结构重组、多启动方式支持
- **v2.5**：添加环境检查和修复工具
- **v2.0**：基础自动化安装功能

## 📞 技术支持

### 🔗 相关链接
- **ComfyUI 官方**：https://github.com/comfyanonymous/ComfyUI
- **PyTorch 官方**：https://pytorch.org/
- **NVIDIA CUDA**：https://developer.nvidia.com/cuda-toolkit

### 📧 问题反馈
如遇到问题，请提供以下信息：
- 操作系统版本
- GPU 型号和驱动版本
- 错误日志内容
- 重现步骤

---

🎉 **祝您使用愉快！享受 GPU 加速的 AI 图像生成体验！** 🎨✨