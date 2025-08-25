@echo off
:: ComfyUI 工具管理器 - 主入口
:: 自动跳转到scripts目录执行工具脚本

cd /d "%~dp0scripts"
call ComfyUI_Tools.bat
