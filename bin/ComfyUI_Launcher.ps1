# ComfyUI 全自动启动器 PowerShell 版本
# 版本: 1.0
# 功能: 自动下载并配置 Python、Git、ComfyUI，安装依赖并启动

param(
    [switch]$SkipDependencies,
    [switch]$DebugMode,
    [string]$TorchVariant = "cpu"
)

# 设置控制台编码为UTF-8以正确显示中文
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::InputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

# 设置错误处理
$ErrorActionPreference = "Stop"

# 启用 TLS 1.2
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# 全局变量
$script:LauncherDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$script:ToolsDir = Join-Path $LauncherDir "tools"
$script:PythonDir = Join-Path $ToolsDir "python"
$script:GitDir = Join-Path $ToolsDir "git"
$script:ComfyUIDir = Join-Path $LauncherDir "ComfyUI"
$script:LogsDir = Join-Path $LauncherDir "logs"
$script:ConfigFile = Join-Path $LauncherDir "config\config.json"

# 颜色定义
$Colors = @{
    Info = "Cyan"
    Success = "Green"
    Warning = "Yellow"
    Error = "Red"
    Progress = "Magenta"
}

function Write-ColoredOutput {
    param(
        [string]$Message,
        [string]$Color = "White",
        [switch]$NoNewLine
    )
    
    $params = @{
        Object = $Message
        ForegroundColor = $Color
    }
    if ($NoNewLine) { $params.NoNewLine = $true }
    
    Write-Host @params
}

function Write-Header {
    param([string]$Title)
    
    Write-Host "`n" -NoNewline
    Write-ColoredOutput "=" * 60 -Color $Colors.Info
    Write-ColoredOutput " $Title " -Color $Colors.Info
    Write-ColoredOutput "=" * 60 -Color $Colors.Info
    Write-Host ""
}

function Write-Progress {
    param(
        [string]$Activity,
        [string]$Status,
        [int]$PercentComplete = -1
    )
    
    Write-ColoredOutput "[$Activity] $Status" -Color $Colors.Progress
    
    if ($PercentComplete -ge 0) {
        Write-Progress -Activity $Activity -Status $Status -PercentComplete $PercentComplete
    }
}

function Initialize-Environment {
    Write-Header "初始化环境"
    
    # 创建必要目录
    $dirs = @($ToolsDir, $LogsDir)
    foreach ($dir in $dirs) {
        if (-not (Test-Path $dir)) {
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
            Write-ColoredOutput "创建目录: $dir" -Color $Colors.Success
        }
    }
    
    # 设置日志文件
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $script:LogFile = Join-Path $LogsDir "launcher_$timestamp.log"
    
    # 写入初始日志
    Add-Content -Path $LogFile -Value "$(Get-Date): ComfyUI启动器开始运行"
    
    # 加载配置
    Load-Configuration
}

function Load-Configuration {
    $defaultConfig = @{
        urls = @{
            python = "https://www.python.org/ftp/python/3.11.9/python-3.11.9-embed-amd64.zip"
            git = "https://github.com/git-for-windows/git/releases/download/v2.42.0.windows.2/PortableGit-2.42.0.2-64-bit.7z.exe"
            comfyui = "https://github.com/comfyanonymous/ComfyUI/archive/refs/heads/master.zip"
        }
        settings = @{
            auto_install_torch = $true
            torch_variant = $TorchVariant
            host = "127.0.0.1"
            port = 8188
            auto_open_browser = $true
        }
    }
    
    if (Test-Path $ConfigFile) {
        try {
            $script:Config = Get-Content $ConfigFile | ConvertFrom-Json
            Write-ColoredOutput "配置文件加载成功" -Color $Colors.Success
        }
        catch {
            Write-ColoredOutput "配置文件损坏，使用默认配置" -Color $Colors.Warning
            $script:Config = $defaultConfig
        }
    }
    else {
        $script:Config = $defaultConfig
        $defaultConfig | ConvertTo-Json -Depth 3 | Set-Content $ConfigFile
        Write-ColoredOutput "创建默认配置文件" -Color $Colors.Success
    }
}

function Test-InternetConnection {
    try {
        $response = Invoke-WebRequest -Uri "https://www.google.com" -Method Head -TimeoutSec 10
        return $true
    }
    catch {
        Write-ColoredOutput "网络连接检查失败，请检查网络设置" -Color $Colors.Warning
        return $false
    }
}

function Download-WithProgress {
    param(
        [string]$Url,
        [string]$OutputPath,
        [string]$Description
    )
    
    try {
        Write-Progress -Activity "下载" -Status "正在下载 $Description..."
        
        $webClient = New-Object System.Net.WebClient
        $webClient.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36")
        
        # 注册进度事件
        Register-ObjectEvent -InputObject $webClient -EventName DownloadProgressChanged -Action {
            $Global:DownloadProgress = $Event.SourceEventArgs.ProgressPercentage
            Write-Progress -Activity "下载" -Status "正在下载 $using:Description... $($Event.SourceEventArgs.ProgressPercentage)%" -PercentComplete $Event.SourceEventArgs.ProgressPercentage
        } | Out-Null
        
        $webClient.DownloadFile($Url, $OutputPath)
        $webClient.Dispose()
        
        # 清理事件
        Get-EventSubscriber | Unregister-Event
        Write-Progress -Activity "下载" -Completed
        
        Write-ColoredOutput "下载完成: $Description" -Color $Colors.Success
        return $true
    }
    catch {
        Write-ColoredOutput "下载失败: $Description - $($_.Exception.Message)" -Color $Colors.Error
        Add-Content -Path $LogFile -Value "$(Get-Date): 下载失败 - $Url - $($_.Exception.Message)"
        return $false
    }
}

function Install-Python {
    Write-Header "检查和安装 Python"
    
    $pythonExe = Join-Path $PythonDir "python.exe"
    if (Test-Path $pythonExe) {
        Write-ColoredOutput "Python 已安装，跳过下载" -Color $Colors.Success
        return $true
    }
    
    Write-Progress -Activity "Python安装" -Status "下载Python便携版..."
    
    $pythonZip = Join-Path $ToolsDir "python.zip"
    
    if (-not (Download-WithProgress -Url $Config.urls.python -OutputPath $pythonZip -Description "Python 3.11.9 便携版")) {
        return $false
    }
    
    Write-Progress -Activity "Python安装" -Status "解压Python..."
    try {
        Expand-Archive -Path $pythonZip -DestinationPath $PythonDir -Force
        Remove-Item $pythonZip -Force
        
        # 配置Python环境
        $pthFile = Join-Path $PythonDir "python311._pth"
        $pthContent = @'
python311.zip
.
Lib\site-packages
import site
'@
        Set-Content -Path $pthFile -Value $pthContent
        
        # 下载和安装pip
        $getPipPath = Join-Path $PythonDir "get-pip.py"
        if (-not (Download-WithProgress -Url "https://bootstrap.pypa.io/get-pip.py" -OutputPath $getPipPath -Description "get-pip.py")) {
            Write-ColoredOutput "警告: pip安装文件下载失败，可能影响依赖安装" -Color $Colors.Warning
        }
        else {
            Write-Progress -Activity "Python安装" -Status "安装pip..."
            & $pythonExe $getPipPath 2>&1 | Add-Content -Path $LogFile
        }
        
        Write-ColoredOutput "Python 安装完成" -Color $Colors.Success
        return $true
    }
    catch {
        Write-ColoredOutput "Python 安装失败: $($_.Exception.Message)" -Color $Colors.Error
        Add-Content -Path $LogFile -Value "$(Get-Date): Python安装失败 - $($_.Exception.Message)"
        return $false
    }
}

function Install-Git {
    Write-Header "检查和安装 Git"
    
    $gitExe = Join-Path $GitDir "bin\git.exe"
    if (Test-Path $gitExe) {
        Write-ColoredOutput "Git 已安装，跳过下载" -Color $Colors.Success
        return $true
    }
    
    Write-Progress -Activity "Git安装" -Status "下载Git便携版..."
    
    $gitInstaller = Join-Path $ToolsDir "portablegit.exe"
    
    if (-not (Download-WithProgress -Url $Config.urls.git -OutputPath $gitInstaller -Description "Git 便携版")) {
        return $false
    }
    
    Write-Progress -Activity "Git安装" -Status "安装Git..."
    try {
        # 自解压Git
        $process = Start-Process -FilePath $gitInstaller -ArgumentList "-o`"$GitDir`"", "-y" -Wait -PassThru -WindowStyle Hidden
        
        if ($process.ExitCode -eq 0 -and (Test-Path $gitExe)) {
            Remove-Item $gitInstaller -Force
            Write-ColoredOutput "Git 安装完成" -Color $Colors.Success
            return $true
        }
        else {
            Write-ColoredOutput "Git 安装失败" -Color $Colors.Error
            return $false
        }
    }
    catch {
        Write-ColoredOutput "Git 安装失败: $($_.Exception.Message)" -Color $Colors.Error
        Add-Content -Path $LogFile -Value "$(Get-Date): Git安装失败 - $($_.Exception.Message)"
        return $false
    }
}

function Install-ComfyUI {
    Write-Header "检查和安装 ComfyUI"
    
    $comfyUIMain = Join-Path $ComfyUIDir "main.py"
    if (Test-Path $comfyUIMain) {
        Write-ColoredOutput "ComfyUI 已安装，检查更新..." -Color $Colors.Success
        # TODO: 添加更新检查逻辑
        return $true
    }
    
    Write-Progress -Activity "ComfyUI安装" -Status "下载ComfyUI..."
    
    $comfyUIZip = Join-Path $LauncherDir "ComfyUI-master.zip"
    
    if (-not (Download-WithProgress -Url $Config.urls.comfyui -OutputPath $comfyUIZip -Description "ComfyUI")) {
        return $false
    }
    
    Write-Progress -Activity "ComfyUI安装" -Status "解压ComfyUI..."
    try {
        Expand-Archive -Path $comfyUIZip -DestinationPath $LauncherDir -Force
        
        # 重命名文件夹
        $extractedDir = Join-Path $LauncherDir "ComfyUI-master"
        if (Test-Path $extractedDir) {
            if (Test-Path $ComfyUIDir) {
                Remove-Item $ComfyUIDir -Recurse -Force
            }
            Move-Item $extractedDir $ComfyUIDir
        }
        
        Remove-Item $comfyUIZip -Force
        
        if (Test-Path $comfyUIMain) {
            Write-ColoredOutput "ComfyUI 安装完成" -Color $Colors.Success
            return $true
        }
        else {
            Write-ColoredOutput "ComfyUI 安装验证失败" -Color $Colors.Error
            return $false
        }
    }
    catch {
        Write-ColoredOutput "ComfyUI 安装失败: $($_.Exception.Message)" -Color $Colors.Error
        Add-Content -Path $LogFile -Value "$(Get-Date): ComfyUI安装失败 - $($_.Exception.Message)"
        return $false
    }
}

function Install-Dependencies {
    if ($SkipDependencies) {
        Write-ColoredOutput "跳过依赖安装" -Color $Colors.Warning
        return $true
    }
    
    Write-Header "安装 Python 依赖"
    
    $pythonExe = Join-Path $PythonDir "python.exe"
    $pipExe = Join-Path $PythonDir "Scripts\pip.exe"
    
    # 设置环境变量
    $env:PATH = "$PythonDir;$PythonDir\Scripts;$GitDir\bin;$env:PATH"
    
    try {
        Set-Location $ComfyUIDir
        
        Write-Progress -Activity "依赖安装" -Status "升级 pip..."
        & $pythonExe -m pip install --upgrade pip 2>&1 | Add-Content -Path $LogFile
        
        $requirementsFile = Join-Path $ComfyUIDir "requirements.txt"
        if (Test-Path $requirementsFile) {
            Write-Progress -Activity "依赖安装" -Status "安装requirements.txt中的依赖..."
            & $pythonExe -m pip install -r $requirementsFile 2>&1 | Add-Content -Path $LogFile
        }
        else {
            Write-Progress -Activity "依赖安装" -Status "安装PyTorch..."
            $torchUrl = "https://download.pytorch.org/whl/$($Config.settings.torch_variant)"
            & $pythonExe -m pip install torch torchvision torchaudio --index-url $torchUrl 2>&1 | Add-Content -Path $LogFile
            
            Write-Progress -Activity "依赖安装" -Status "安装其他依赖..."
            $packages = @(
                "pillow", "numpy", "opencv-python", "psutil", "kornia", 
                "spandrel", "soundfile", "tqdm", "safetensors", "aiohttp", 
                "pyyaml", "Pillow"
            )
            & $pythonExe -m pip install $packages 2>&1 | Add-Content -Path $LogFile
        }
        
        Write-ColoredOutput "依赖安装完成" -Color $Colors.Success
        return $true
    }
    catch {
        Write-ColoredOutput "依赖安装失败: $($_.Exception.Message)" -Color $Colors.Error
        Add-Content -Path $LogFile -Value "$(Get-Date): 依赖安装失败 - $($_.Exception.Message)"
        return $false
    }
    finally {
        Set-Location $LauncherDir
    }
}

function Start-ComfyUI {
    Write-Header "启动 ComfyUI"
    
    $pythonExe = Join-Path $PythonDir "python.exe"
    $comfyUIMain = Join-Path $ComfyUIDir "main.py"
    
    # 设置环境变量
    $env:PATH = "$PythonDir;$PythonDir\Scripts;$GitDir\bin;$env:PATH"
    $env:PYTHONPATH = "$ComfyUIDir;$env:PYTHONPATH"
    
    try {
        Set-Location $ComfyUIDir
        
        $arguments = @(
            "main.py",
            "--listen", $Config.settings.host,
            "--port", $Config.settings.port
        )
        
        Write-ColoredOutput "启动参数: $($arguments -join ' ')" -Color $Colors.Info
        Write-ColoredOutput "ComfyUI 正在启动..." -Color $Colors.Progress
        Write-ColoredOutput "Web界面地址: http://$($Config.settings.host):$($Config.settings.port)" -Color $Colors.Success
        
        # 自动打开浏览器
        if ($Config.settings.auto_open_browser) {
            Start-Sleep -Seconds 5
            Start-Process "http://$($Config.settings.host):$($Config.settings.port)"
        }
        
        # 启动ComfyUI
        & $pythonExe @arguments
    }
    catch {
        Write-ColoredOutput "ComfyUI 启动失败: $($_.Exception.Message)" -Color $Colors.Error
        Add-Content -Path $LogFile -Value "$(Get-Date): ComfyUI启动失败 - $($_.Exception.Message)"
        return $false
    }
    finally {
        Set-Location $LauncherDir
    }
}

function Main {
    try {
        Write-Header "ComfyUI 全自动启动器 v1.0"
        
        # 检查网络连接
        if (-not (Test-InternetConnection)) {
            Write-ColoredOutput "请检查网络连接后重试" -Color $Colors.Error
            return
        }
        
        # 初始化环境
        Initialize-Environment
        
        # 安装组件
        if (-not (Install-Python)) { throw "Python安装失败" }
        if (-not (Install-Git)) { throw "Git安装失败" }
        if (-not (Install-ComfyUI)) { throw "ComfyUI安装失败" }
        if (-not (Install-Dependencies)) { throw "依赖安装失败" }
        
        # 启动ComfyUI
        Start-ComfyUI
        
        Write-Header "启动完成"
        Write-ColoredOutput "ComfyUI 已成功启动！" -Color $Colors.Success
    }
    catch {
        Write-ColoredOutput "启动器执行失败: $($_.Exception.Message)" -Color $Colors.Error
        Add-Content -Path $LogFile -Value "$(Get-Date): 启动器执行失败 - $($_.Exception.Message)"
        Write-ColoredOutput "详细日志请查看: $LogFile" -Color $Colors.Info
    }
    finally {
        if (-not $DebugMode) {
            Write-Host "`n按任意键退出..." -NoNewline
            $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
        }
    }
}

# 执行主函数
Main