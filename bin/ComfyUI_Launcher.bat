@echo off
setlocal enabledelayedexpansion

:: 设置控制台编码为UTF-8以正确显示中文
chcp 65001 >nul 2>&1

:: ComfyUI 全自动启动器
:: 版本: 1.0
:: 功能: 自动下载并配置 Python、Git、ComfyUI，安装依赖并启动

echo ============================================
echo       ComfyUI 全自动启动器 v1.0
echo ============================================
echo.

:: 设置基本变量
set "LAUNCHER_DIR=%~dp0.."
set "TOOLS_DIR=%LAUNCHER_DIR%\tools"
set "PYTHON_DIR=%TOOLS_DIR%\python"
set "GIT_DIR=%TOOLS_DIR%\git"
set "COMFYUI_DIR=%LAUNCHER_DIR%\ComfyUI"
set "LOGS_DIR=%LAUNCHER_DIR%\logs"
set "CONFIG_FILE=%LAUNCHER_DIR%\config\config.ini"

:: 创建必要目录
if not exist "%TOOLS_DIR%" mkdir "%TOOLS_DIR%"
if not exist "%LOGS_DIR%" mkdir "%LOGS_DIR%"

:: 设置日志文件
set "LOG_FILE=%LOGS_DIR%\launcher_%date:~0,4%%date:~5,2%%date:~8,2%_%time:~0,2%%time:~3,2%%time:~6,2%.log"
set "LOG_FILE=%LOG_FILE: =0%"

:: 初始化日志
echo [%date% %time%] ComfyUI启动器开始运行 > "%LOG_FILE%"

:: 检查配置文件
call :load_config

:: 步骤 1: 检查和下载 Python
echo [1/5] 检查 Python 环境...
call :check_python
if errorlevel 1 goto :error

:: 步骤 2: 检查和下载 Git
echo [2/5] 检查 Git 环境...
call :check_git
if errorlevel 1 goto :error

:: 步骤 3: 下载 ComfyUI
echo [3/5] 检查 ComfyUI...
call :check_comfyui
if errorlevel 1 goto :error

:: 步骤 4: 安装依赖
echo [4/5] 安装 Python 依赖...
call :install_dependencies
if errorlevel 1 goto :error

:: 步骤 5: 启动 ComfyUI
echo [5/5] 启动 ComfyUI...
call :start_comfyui
if errorlevel 1 goto :error

echo.
echo ============================================
echo ComfyUI 已成功启动！
echo 请在浏览器中访问: http://127.0.0.1:8188
echo ============================================
pause
goto :eof

:: ================== 函数定义 ==================

:load_config
if not exist "%CONFIG_FILE%" (
    echo 创建默认配置文件...
    call :create_default_config
)
:: 这里可以添加配置文件读取逻辑
goto :eof

:create_default_config
echo # ComfyUI启动器配置文件 > "%CONFIG_FILE%"
echo. >> "%CONFIG_FILE%"
echo [URLS] >> "%CONFIG_FILE%"
echo python_url=https://www.python.org/ftp/python/3.11.9/python-3.11.9-embed-amd64.zip >> "%CONFIG_FILE%"
echo git_url=https://github.com/git-for-windows/git/releases/download/v2.42.0.windows.2/PortableGit-2.42.0.2-64-bit.7z.exe >> "%CONFIG_FILE%"
echo comfyui_url=https://github.com/comfyanonymous/ComfyUI/archive/refs/heads/master.zip >> "%CONFIG_FILE%"
echo. >> "%CONFIG_FILE%"
echo [SETTINGS] >> "%CONFIG_FILE%"
echo auto_install_torch=true >> "%CONFIG_FILE%"
echo torch_variant=cpu >> "%CONFIG_FILE%"
echo host=127.0.0.1 >> "%CONFIG_FILE%"
echo port=8188 >> "%CONFIG_FILE%"
goto :eof

:check_python
echo 检查 Python 安装...
echo [%date% %time%] 检查Python环境 >> "%LOG_FILE%"

if exist "%PYTHON_DIR%\python.exe" (
    echo Python 已存在，跳过下载
    echo [%date% %time%] Python已存在 >> "%LOG_FILE%"
    goto :setup_python_path
)

echo 下载 Python 便携版...
echo [%date% %time%] 开始下载Python >> "%LOG_FILE%"

:: 下载 Python 3.11.9 便携版
set "PYTHON_URL=https://www.python.org/ftp/python/3.11.9/python-3.11.9-embed-amd64.zip"
set "PYTHON_ZIP=%TOOLS_DIR%\python.zip"

echo 正在下载: %PYTHON_URL%
powershell -Command "& {[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%PYTHON_URL%' -OutFile '%PYTHON_ZIP%' -UserAgent 'Mozilla/5.0'}"

if not exist "%PYTHON_ZIP%" (
    echo 错误: Python 下载失败
    echo [%date% %time%] 错误: Python下载失败 >> "%LOG_FILE%"
    exit /b 1
)

echo 解压 Python...
powershell -Command "Expand-Archive -Path '%PYTHON_ZIP%' -DestinationPath '%PYTHON_DIR%' -Force"

if not exist "%PYTHON_DIR%\python.exe" (
    echo 错误: Python 解压失败
    echo [%date% %time%] 错误: Python解压失败 >> "%LOG_FILE%"
    exit /b 1
)

:: 删除下载的压缩包
del "%PYTHON_ZIP%"

echo Python 安装完成

:setup_python_path
:: 配置 Python 环境
echo 配置 Python 环境...

:: 创建 get-pip.py 如果不存在
if not exist "%PYTHON_DIR%\get-pip.py" (
    echo 下载 get-pip.py...
    powershell -Command "Invoke-WebRequest -Uri 'https://bootstrap.pypa.io/get-pip.py' -OutFile '%PYTHON_DIR%\get-pip.py'"
)

:: 安装 pip
if not exist "%PYTHON_DIR%\Scripts\pip.exe" (
    echo 安装 pip...
    "%PYTHON_DIR%\python.exe" "%PYTHON_DIR%\get-pip.py"
)

:: 修改 python311._pth 文件以支持 site-packages
echo 配置 Python 路径...
(
echo python311.zip
echo .
echo Lib\site-packages
echo import site
) > "%PYTHON_DIR%\python311._pth"

echo [%date% %time%] Python配置完成 >> "%LOG_FILE%"
goto :eof

:check_git
echo 检查 Git 安装...
echo [%date% %time%] 检查Git环境 >> "%LOG_FILE%"

if exist "%GIT_DIR%\bin\git.exe" (
    echo Git 已存在，跳过下载
    echo [%date% %time%] Git已存在 >> "%LOG_FILE%"
    goto :eof
)

echo 下载 Git 便携版...
echo [%date% %time%] 开始下载Git >> "%LOG_FILE%"

:: 下载 PortableGit
set "GIT_URL=https://github.com/git-for-windows/git/releases/download/v2.42.0.windows.2/PortableGit-2.42.0.2-64-bit.7z.exe"
set "GIT_EXE=%TOOLS_DIR%\portablegit.exe"

echo 正在下载: %GIT_URL%
powershell -Command "& {[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%GIT_URL%' -OutFile '%GIT_EXE%' -UserAgent 'Mozilla/5.0'}"

if not exist "%GIT_EXE%" (
    echo 错误: Git 下载失败
    echo [%date% %time%] 错误: Git下载失败 >> "%LOG_FILE%"
    exit /b 1
)

echo 解压 Git...
:: 自解压到指定目录
"%GIT_EXE%" -o"%GIT_DIR%" -y

if not exist "%GIT_DIR%\bin\git.exe" (
    echo 错误: Git 解压失败
    echo [%date% %time%] 错误: Git解压失败 >> "%LOG_FILE%"
    exit /b 1
)

:: 删除安装包
del "%GIT_EXE%"

echo Git 安装完成
echo [%date% %time%] Git安装完成 >> "%LOG_FILE%"
goto :eof

:check_comfyui
echo 检查 ComfyUI...
echo [%date% %time%] 检查ComfyUI >> "%LOG_FILE%"

if exist "%COMFYUI_DIR%\main.py" (
    echo ComfyUI 已存在，检查更新...
    echo [%date% %time%] ComfyUI已存在 >> "%LOG_FILE%"
    goto :eof
)

echo 下载 ComfyUI...
echo [%date% %time%] 开始下载ComfyUI >> "%LOG_FILE%"

set "COMFYUI_URL=https://github.com/comfyanonymous/ComfyUI/archive/refs/heads/master.zip"
set "COMFYUI_ZIP=%LAUNCHER_DIR%ComfyUI-master.zip"

echo 正在下载: %COMFYUI_URL%
powershell -Command "& {[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%COMFYUI_URL%' -OutFile '%COMFYUI_ZIP%' -UserAgent 'Mozilla/5.0'}"

if not exist "%COMFYUI_ZIP%" (
    echo 错误: ComfyUI 下载失败
    echo [%date% %time%] 错误: ComfyUI下载失败 >> "%LOG_FILE%"
    exit /b 1
)

echo 解压 ComfyUI...
powershell -Command "Expand-Archive -Path '%COMFYUI_ZIP%' -DestinationPath '%LAUNCHER_DIR%' -Force"

:: 重命名解压出的文件夹
if exist "%LAUNCHER_DIR%ComfyUI-master" (
    if exist "%COMFYUI_DIR%" rmdir /s /q "%COMFYUI_DIR%"
    move "%LAUNCHER_DIR%ComfyUI-master" "%COMFYUI_DIR%"
)

if not exist "%COMFYUI_DIR%\main.py" (
    echo 错误: ComfyUI 安装失败
    echo [%date% %time%] 错误: ComfyUI安装失败 >> "%LOG_FILE%"
    exit /b 1
)

:: 删除下载的压缩包
del "%COMFYUI_ZIP%"

echo ComfyUI 下载完成
echo [%date% %time%] ComfyUI下载完成 >> "%LOG_FILE%"
goto :eof

:install_dependencies
echo 安装 Python 依赖包...
echo [%date% %time%] 开始安装依赖 >> "%LOG_FILE%"

:: 设置环境变量
set "PATH=%PYTHON_DIR%;%PYTHON_DIR%\Scripts;%GIT_DIR%\bin;%PATH%"

:: 切换到 ComfyUI 目录
cd /d "%COMFYUI_DIR%"

:: 升级 pip
echo 升级 pip...
"%PYTHON_DIR%\python.exe" -m pip install --upgrade pip

:: 安装基础依赖
echo 安装基础依赖...
if exist "requirements.txt" (
    "%PYTHON_DIR%\python.exe" -m pip install -r requirements.txt
) else (
    echo 安装核心依赖包...
    "%PYTHON_DIR%\python.exe" -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
    "%PYTHON_DIR%\python.exe" -m pip install pillow numpy opencv-python psutil kornia spandrel soundfile tqdm safetensors aiohttp pyyaml Pillow
)

if errorlevel 1 (
    echo 错误: 依赖安装失败
    echo [%date% %time%] 错误: 依赖安装失败 >> "%LOG_FILE%"
    exit /b 1
)

echo 依赖安装完成
echo [%date% %time%] 依赖安装完成 >> "%LOG_FILE%"
goto :eof

:start_comfyui
echo 启动 ComfyUI...
echo [%date% %time%] 启动ComfyUI >> "%LOG_FILE%"

:: 设置环境变量
set "PATH=%PYTHON_DIR%;%PYTHON_DIR%\Scripts;%GIT_DIR%\bin;%PATH%"

:: 切换到 ComfyUI 目录
cd /d "%COMFYUI_DIR%"

:: 设置 PYTHONPATH以确保可以找到comfy模块
set "PYTHONPATH=%COMFYUI_DIR%;%PYTHONPATH%"

:: 启动 ComfyUI
echo 正在启动 ComfyUI 服务器...
echo [%date% %time%] ComfyUI服务器启动 >> "%LOG_FILE%"

"%PYTHON_DIR%\python.exe" main.py --listen 127.0.0.1 --port 8188

goto :eof

:error
echo.
echo ============================================
echo 发生错误，请检查日志文件: %LOG_FILE%
echo ============================================
echo [%date% %time%] 启动器执行失败 >> "%LOG_FILE%"
pause
exit /b 1