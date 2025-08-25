@echo off
:: 设置控制台编码为UTF-8以正确显示中文
chcp 65001 >nul 2>&1

:: ComfyUI 一键启动脚本

set "LAUNCHER_DIR=%~dp0..\"
set "PYTHON_DIR=%LAUNCHER_DIR%tools\python"
set "COMFYUI_DIR=%LAUNCHER_DIR%ComfyUI"

:: 检查是否已安装
if not exist "%PYTHON_DIR%\python.exe" goto :install
if not exist "%COMFYUI_DIR%\main.py" goto :install

:: 直接启动
echo 启动 ComfyUI...
set "PATH=%PYTHON_DIR%;%PYTHON_DIR%\Scripts;%PATH%"
set "PYTHONPATH=%COMFYUI_DIR%;%PYTHONPATH%"
cd /d "%COMFYUI_DIR%"
"%PYTHON_DIR%\python.exe" main.py --listen 127.0.0.1 --port 8188

goto :eof

:install
echo ComfyUI 尚未安装，启动安装程序...
call "%~dp0ComfyUI_Launcher.bat"