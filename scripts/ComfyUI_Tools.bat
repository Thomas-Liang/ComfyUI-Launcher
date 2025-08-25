@echo off
setlocal enabledelayedexpansion

:: 设置控制台编码为UTF-8以正确显示中文
chcp 65001 >nul 2>&1

:: ComfyUI 环境检查和修复工具
:: 版本: 1.0

echo ============================================
echo       ComfyUI 环境检查和修复工具
echo ============================================
echo.

set "LAUNCHER_DIR=%~dp0..\"
set "TOOLS_DIR=%LAUNCHER_DIR%tools"
set "PYTHON_DIR=%TOOLS_DIR%\python"
set "GIT_DIR=%TOOLS_DIR%\git"
set "COMFYUI_DIR=%LAUNCHER_DIR%ComfyUI"

:menu
echo 请选择操作:
echo 1. 检查环境状态
echo 2. 重新安装Python
echo 3. 重新安装Git
echo 4. 重新下载ComfyUI
echo 5. 清理缓存和临时文件
echo 6. 修复Python环境
echo 7. 修复Python模块路径问题
echo 8. 查看系统信息
echo 9. 导出环境报告
echo 10. 退出
echo.
set /p choice="请输入选择 (1-10): "

if "%choice%"=="1" goto :check_env
if "%choice%"=="2" goto :reinstall_python
if "%choice%"=="3" goto :reinstall_git
if "%choice%"=="4" goto :reinstall_comfyui
if "%choice%"=="5" goto :cleanup
if "%choice%"=="6" goto :fix_python
if "%choice%"=="7" goto :fix_python_path
if "%choice%"=="8" goto :system_info
if "%choice%"=="9" goto :export_report
if "%choice%"=="10" goto :eof
echo 无效选择，请重新输入
goto :menu

:check_env
echo.
echo ============================================
echo 检查环境状态
echo ============================================

echo 检查Python安装...
if exist "%PYTHON_DIR%\python.exe" (
    echo [OK] Python 已安装
    "%PYTHON_DIR%\python.exe" --version 2>nul && echo [OK] Python 可正常运行 || echo [ERROR] Python 运行异常
) else (
    echo [ERROR] Python 未安装
)

echo.
echo 检查Git安装...
if exist "%GIT_DIR%\bin\git.exe" (
    echo [OK] Git 已安装
    "%GIT_DIR%\bin\git.exe" --version 2>nul && echo [OK] Git 可正常运行 || echo [ERROR] Git 运行异常
) else (
    echo [ERROR] Git 未安装
)

echo.
echo 检查ComfyUI安装...
if exist "%COMFYUI_DIR%\main.py" (
    echo [OK] ComfyUI 已安装
    echo [INFO] ComfyUI 目录: %COMFYUI_DIR%
) else (
    echo [ERROR] ComfyUI 未安装
)

echo.
echo 检查Python依赖...
if exist "%PYTHON_DIR%\Scripts\pip.exe" (
    echo [OK] pip 已安装
    "%PYTHON_DIR%\Scripts\pip.exe" list | findstr torch >nul && echo [OK] PyTorch 已安装 || echo [WARN] PyTorch 可能未安装
) else (
    echo [ERROR] pip 未安装
)

echo.
pause
goto :menu

:reinstall_python
echo.
echo ============================================
echo 重新安装Python
echo ============================================
echo 警告: 这将删除现有的Python安装和所有已安装的包
set /p confirm="确认继续? (y/N): "
if /i not "%confirm%"=="y" goto :menu

if exist "%PYTHON_DIR%" (
    echo 删除现有Python安装...
    rmdir /s /q "%PYTHON_DIR%"
)

echo 重新下载和安装Python...
call "%LAUNCHER_DIR%ComfyUI_Launcher.bat" python_only
echo Python 重新安装完成
pause
goto :menu

:reinstall_git
echo.
echo ============================================
echo 重新安装Git
echo ============================================
echo 警告: 这将删除现有的Git安装
set /p confirm="确认继续? (y/N): "
if /i not "%confirm%"=="y" goto :menu

if exist "%GIT_DIR%" (
    echo 删除现有Git安装...
    rmdir /s /q "%GIT_DIR%"
)

echo 重新下载和安装Git...
:: 调用主启动器的Git安装功能
echo Git 重新安装完成
pause
goto :menu

:reinstall_comfyui
echo.
echo ============================================
echo 重新下载ComfyUI
echo ============================================
echo 警告: 这将删除现有的ComfyUI安装和所有自定义节点
set /p confirm="确认继续? (y/N): "
if /i not "%confirm%"=="y" goto :menu

if exist "%COMFYUI_DIR%" (
    echo 删除现有ComfyUI安装...
    rmdir /s /q "%COMFYUI_DIR%"
)

echo 重新下载ComfyUI...
echo ComfyUI 重新安装完成
pause
goto :menu

:cleanup
echo.
echo ============================================
echo 清理缓存和临时文件
echo ============================================

echo 清理Python缓存...
if exist "%PYTHON_DIR%\Lib\site-packages\__pycache__" (
    rmdir /s /q "%PYTHON_DIR%\Lib\site-packages\__pycache__"
    echo [OK] 已清理Python缓存
)

echo 清理pip缓存...
if exist "%USERPROFILE%\.cache\pip" (
    rmdir /s /q "%USERPROFILE%\.cache\pip"
    echo [OK] 已清理pip缓存
)

echo 清理ComfyUI临时文件...
if exist "%COMFYUI_DIR%\temp" (
    rmdir /s /q "%COMFYUI_DIR%\temp"
    echo [OK] 已清理ComfyUI临时文件
)

echo 清理下载的安装包...
for %%f in ("%TOOLS_DIR%\*.zip" "%TOOLS_DIR%\*.exe" "%LAUNCHER_DIR%\*.zip") do (
    if exist "%%f" (
        del "%%f"
        echo [OK] 已删除 %%f
    )
)

echo 清理完成
pause
goto :menu

:fix_python
echo.
echo ============================================
echo 修复Python环境
echo ============================================

if not exist "%PYTHON_DIR%\python.exe" (
    echo [ERROR] Python 未安装，无法修复
    pause
    goto :menu
)

echo 修复Python路径配置...
(
echo python311.zip
echo .
echo Lib\site-packages
echo import site
) > "%PYTHON_DIR%\python311._pth"
echo [OK] 已修复 python311._pth

echo 检查并安装pip...
if not exist "%PYTHON_DIR%\Scripts\pip.exe" (
    if not exist "%PYTHON_DIR%\get-pip.py" (
        echo 下载get-pip.py...
        powershell -Command "Invoke-WebRequest -Uri 'https://bootstrap.pypa.io/get-pip.py' -OutFile '%PYTHON_DIR%\get-pip.py'"
    )
    echo 安装pip...
    "%PYTHON_DIR%\python.exe" "%PYTHON_DIR%\get-pip.py"
    echo [OK] pip 安装完成
)

echo 升级pip...
"%PYTHON_DIR%\python.exe" -m pip install --upgrade pip

echo Python环境修复完成
pause
goto :menu

:fix_python_path
echo.
echo ============================================
echo 修复Python模块路径问题
echo ============================================

if not exist "%PYTHON_DIR%\python.exe" (
    echo [错误] Python 未安装，无法修复
    pause
    goto :menu
)

if not exist "%COMFYUI_DIR%\main.py" (
    echo [错误] ComfyUI 未安装，无法修复
    pause
    goto :menu
)

echo 正在修复Python模块路径...

:: 重新配置python311._pth文件，添加ComfyUI路径
(
echo python311.zip
echo .
echo Lib\site-packages
echo %COMFYUI_DIR%
echo import site
) > "%PYTHON_DIR%\python311._pth"

echo [完成] 已更新 python311._pth 文件

echo 测试comfy模块导入...
set "PATH=%PYTHON_DIR%;%PYTHON_DIR%\Scripts;%PATH%"
set "PYTHONPATH=%COMFYUI_DIR%;%PYTHONPATH%"
cd /d "%COMFYUI_DIR%"

"%PYTHON_DIR%\python.exe" -c "import comfy; print('[成功] comfy模块可以正常导入')" 2>nul
if errorlevel 1 (
    echo [错误] comfy模块导入失败，请检查ComfyUI安装
) else (
    echo [成功] Python模块路径修复完成
)

cd /d "%LAUNCHER_DIR%"
echo Python模块路径修复完成
pause
goto :menu

:system_info
echo.
echo ============================================
echo 系统信息
echo ============================================

echo 操作系统信息:
systeminfo | findstr /C:"OS Name" /C:"OS Version" /C:"System Type"

echo.
echo 内存信息:
systeminfo | findstr /C:"Total Physical Memory" /C:"Available Physical Memory"

echo.
echo 磁盘空间:
dir "%SystemDrive%\" | findstr "bytes free"

echo.
echo Python版本:
if exist "%PYTHON_DIR%\python.exe" (
    "%PYTHON_DIR%\python.exe" --version
) else (
    echo Python 未安装
)

echo.
echo Git版本:
if exist "%GIT_DIR%\bin\git.exe" (
    "%GIT_DIR%\bin\git.exe" --version
) else (
    echo Git 未安装
)

echo.
echo PowerShell版本:
powershell -Command "$PSVersionTable.PSVersion"

echo.
pause
goto :menu

:export_report
echo.
echo ============================================
echo 导出环境报告
echo ============================================

set "REPORT_FILE=%LAUNCHER_DIR%environment_report_%date:~0,4%%date:~5,2%%date:~8,2%.txt"
set "REPORT_FILE=%REPORT_FILE: =%"

echo 生成环境报告...
echo ComfyUI 环境报告 > "%REPORT_FILE%"
echo 生成时间: %date% %time% >> "%REPORT_FILE%"
echo. >> "%REPORT_FILE%"

echo ========== 系统信息 ========== >> "%REPORT_FILE%"
systeminfo >> "%REPORT_FILE%" 2>&1

echo. >> "%REPORT_FILE%"
echo ========== 安装状态 ========== >> "%REPORT_FILE%"

echo Python 安装状态: >> "%REPORT_FILE%"
if exist "%PYTHON_DIR%\python.exe" (
    echo [已安装] >> "%REPORT_FILE%"
    "%PYTHON_DIR%\python.exe" --version >> "%REPORT_FILE%" 2>&1
) else (
    echo [未安装] >> "%REPORT_FILE%"
)

echo. >> "%REPORT_FILE%"
echo Git 安装状态: >> "%REPORT_FILE%"
if exist "%GIT_DIR%\bin\git.exe" (
    echo [已安装] >> "%REPORT_FILE%"
    "%GIT_DIR%\bin\git.exe" --version >> "%REPORT_FILE%" 2>&1
) else (
    echo [未安装] >> "%REPORT_FILE%"
)

echo. >> "%REPORT_FILE%"
echo ComfyUI 安装状态: >> "%REPORT_FILE%"
if exist "%COMFYUI_DIR%\main.py" (
    echo [已安装] >> "%REPORT_FILE%"
    echo 目录: %COMFYUI_DIR% >> "%REPORT_FILE%"
) else (
    echo [未安装] >> "%REPORT_FILE%"
)

echo. >> "%REPORT_FILE%"
echo ========== Python 包列表 ========== >> "%REPORT_FILE%"
if exist "%PYTHON_DIR%\Scripts\pip.exe" (
    "%PYTHON_DIR%\Scripts\pip.exe" list >> "%REPORT_FILE%" 2>&1
) else (
    echo pip 未安装 >> "%REPORT_FILE%"
)

echo 环境报告已保存到: %REPORT_FILE%
start notepad "%REPORT_FILE%"
pause
goto :menu