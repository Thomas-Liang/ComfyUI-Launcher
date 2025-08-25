@echo off
:: ComfyUI 启动器 - 主入口
:: 自动跳转到bin目录执行主启动器

cd /d "%~dp0bin"
call ComfyUI_Launcher.bat
