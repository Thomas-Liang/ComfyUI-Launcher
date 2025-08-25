# ComfyUI GUI启动器
# 设置UTF-8编码
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# 创建主窗体
$form = New-Object System.Windows.Forms.Form
$form.Text = "ComfyUI 启动器"
$form.Size = New-Object System.Drawing.Size(600, 500)
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedSingle
$form.MaximizeBox = $false
$form.Icon = [System.Drawing.SystemIcons]::Application

# 设置字体
$font = New-Object System.Drawing.Font("Microsoft YaHei", 9)
$titleFont = New-Object System.Drawing.Font("Microsoft YaHei", 12, [System.Drawing.FontStyle]::Bold)

# 标题标签
$titleLabel = New-Object System.Windows.Forms.Label
$titleLabel.Text = "ComfyUI 全自动启动器 GPU版"
$titleLabel.Font = $titleFont
$titleLabel.Location = New-Object System.Drawing.Point(20, 20)
$titleLabel.Size = New-Object System.Drawing.Size(560, 30)
$titleLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
$titleLabel.ForeColor = [System.Drawing.Color]::Blue
$form.Controls.Add($titleLabel)

# 状态文本框
$statusTextBox = New-Object System.Windows.Forms.TextBox
$statusTextBox.Location = New-Object System.Drawing.Point(20, 60)
$statusTextBox.Size = New-Object System.Drawing.Size(560, 250)
$statusTextBox.Multiline = $true
$statusTextBox.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
$statusTextBox.ReadOnly = $true
$statusTextBox.Font = $font
$statusTextBox.BackColor = [System.Drawing.Color]::Black
$statusTextBox.ForeColor = [System.Drawing.Color]::Green
$form.Controls.Add($statusTextBox)

# 进度条
$progressBar = New-Object System.Windows.Forms.ProgressBar
$progressBar.Location = New-Object System.Drawing.Point(20, 320)
$progressBar.Size = New-Object System.Drawing.Size(560, 25)
$progressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Continuous
$form.Controls.Add($progressBar)

# 按钮面板
$buttonPanel = New-Object System.Windows.Forms.Panel
$buttonPanel.Location = New-Object System.Drawing.Point(20, 360)
$buttonPanel.Size = New-Object System.Drawing.Size(560, 80)
$form.Controls.Add($buttonPanel)

# 第一行按钮
$startButton = New-Object System.Windows.Forms.Button
$startButton.Text = "启动ComfyUI"
$startButton.Location = New-Object System.Drawing.Point(0, 10)
$startButton.Size = New-Object System.Drawing.Size(100, 30)
$startButton.Font = $font
$buttonPanel.Controls.Add($startButton)

$stopButton = New-Object System.Windows.Forms.Button
$stopButton.Text = "停止ComfyUI"
$stopButton.Location = New-Object System.Drawing.Point(120, 10)
$stopButton.Size = New-Object System.Drawing.Size(100, 30)
$stopButton.Font = $font
$stopButton.Enabled = $false
$buttonPanel.Controls.Add($stopButton)

$openButton = New-Object System.Windows.Forms.Button
$openButton.Text = "打开界面"
$openButton.Location = New-Object System.Drawing.Point(240, 10)
$openButton.Size = New-Object System.Drawing.Size(80, 30)
$openButton.Font = $font
$buttonPanel.Controls.Add($openButton)

$logButton = New-Object System.Windows.Forms.Button
$logButton.Text = "查看日志"
$logButton.Location = New-Object System.Drawing.Point(340, 10)
$logButton.Size = New-Object System.Drawing.Size(80, 30)
$logButton.Font = $font
$buttonPanel.Controls.Add($logButton)

$exitButton = New-Object System.Windows.Forms.Button
$exitButton.Text = "退出"
$exitButton.Location = New-Object System.Drawing.Point(440, 10)
$exitButton.Size = New-Object System.Drawing.Size(60, 30)
$exitButton.Font = $font
$buttonPanel.Controls.Add($exitButton)

# 第二行按钮 - 系统信息
$infoButton = New-Object System.Windows.Forms.Button
$infoButton.Text = "系统信息"
$infoButton.Location = New-Object System.Drawing.Point(0, 50)
$infoButton.Size = New-Object System.Drawing.Size(80, 25)
$infoButton.Font = $font
$buttonPanel.Controls.Add($infoButton)

$torchButton = New-Object System.Windows.Forms.Button
$torchButton.Text = "PyTorch信息"
$torchButton.Location = New-Object System.Drawing.Point(100, 50)
$torchButton.Size = New-Object System.Drawing.Size(100, 25)
$torchButton.Font = $font
$buttonPanel.Controls.Add($torchButton)

$gpuButton = New-Object System.Windows.Forms.Button
$gpuButton.Text = "GPU状态"
$gpuButton.Location = New-Object System.Drawing.Point(220, 50)
$gpuButton.Size = New-Object System.Drawing.Size(80, 25)
$gpuButton.Font = $font
$buttonPanel.Controls.Add($gpuButton)

# 全局变量
$script:comfyUIProcess = $null
$script:launcherDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

# 辅助函数
function Write-Status {
    param([string]$Message)
    
    $timestamp = Get-Date -Format "HH:mm:ss"
    $statusTextBox.AppendText("[$timestamp] $Message`r`n")
    $statusTextBox.SelectionStart = $statusTextBox.Text.Length
    $statusTextBox.ScrollToCaret()
    [System.Windows.Forms.Application]::DoEvents()
}

function Update-Progress {
    param([int]$Value)
    $progressBar.Value = [Math]::Min(100, [Math]::Max(0, $Value))
    [System.Windows.Forms.Application]::DoEvents()
}

# 启动ComfyUI按钮事件
$startButton.Add_Click({
    if ($script:comfyUIProcess -and -not $script:comfyUIProcess.HasExited) {
        Write-Status "ComfyUI已在运行中..."
        return
    }
    
    Write-Status "正在启动ComfyUI GPU版..."
    Update-Progress 20
    
    try {
        $comfyUIDir = Join-Path $script:launcherDir "ComfyUI"
        $pythonExe = Join-Path $script:launcherDir "tools\python\python.exe"
        
        Write-Status "ComfyUI目录: $comfyUIDir"
        Write-Status "Python路径: $pythonExe"
        
        Update-Progress 50
        
        # 启动ComfyUI
        $processInfo = New-Object System.Diagnostics.ProcessStartInfo
        $processInfo.FileName = $pythonExe
        $processInfo.Arguments = "main.py --listen 127.0.0.1 --port 8189"
        $processInfo.WorkingDirectory = $comfyUIDir
        $processInfo.UseShellExecute = $false
        $processInfo.CreateNoWindow = $false
        
        $script:comfyUIProcess = [System.Diagnostics.Process]::Start($processInfo)
        
        Update-Progress 80
        Start-Sleep -Seconds 3
        
        if ($script:comfyUIProcess -and -not $script:comfyUIProcess.HasExited) {
            Write-Status "ComfyUI启动成功! 进程ID: $($script:comfyUIProcess.Id)"
            Write-Status "访问地址: http://127.0.0.1:8189"
            $startButton.Enabled = $false
            $stopButton.Enabled = $true
            Update-Progress 100
        } else {
            Write-Status "ComfyUI启动失败"
            Update-Progress 0
        }
    }
    catch {
        Write-Status "启动异常: $($_.Exception.Message)"
        Update-Progress 0
    }
})

# 停止ComfyUI按钮事件
$stopButton.Add_Click({
    if ($script:comfyUIProcess -and -not $script:comfyUIProcess.HasExited) {
        Write-Status "正在停止ComfyUI..."
        $script:comfyUIProcess.Kill()
        $script:comfyUIProcess = $null
        Write-Status "ComfyUI已停止"
        $startButton.Enabled = $true
        $stopButton.Enabled = $false
        Update-Progress 0
    } else {
        Write-Status "ComfyUI未在运行"
    }
})

# 打开ComfyUI界面按钮事件
$openButton.Add_Click({
    Write-Status "正在打开ComfyUI界面..."
    Start-Process "http://127.0.0.1:8189"
})

# 查看日志按钮事件
$logButton.Add_Click({
    $logsDir = Join-Path $script:launcherDir "logs"
    if (Test-Path $logsDir) {
        Write-Status "打开日志目录: $logsDir"
        Start-Process "explorer.exe" -ArgumentList $logsDir
    } else {
        Write-Status "日志目录不存在: $logsDir"
    }
})

# 系统信息按钮事件
$infoButton.Add_Click({
    Write-Status "=== 系统信息 ==="
    Write-Status "操作系统: $([System.Environment]::OSVersion.VersionString)"
    Write-Status "处理器数量: $([System.Environment]::ProcessorCount)"
    Write-Status "内存: $([math]::Round((Get-WmiObject -Class Win32_ComputerSystem).TotalPhysicalMemory/1GB, 2)) GB"
    Write-Status "Python版本: $((& "$script:launcherDir\tools\python\python.exe" --version) 2>&1)"
})

# PyTorch信息按钮事件
$torchButton.Add_Click({
    Write-Status "=== PyTorch信息 ==="
    try {
        $torchInfo = & "$script:launcherDir\tools\python\python.exe" -c "import torch; print(f'PyTorch版本: {torch.__version__}'); print(f'CUDA可用: {torch.cuda.is_available()}'); print(f'CUDA版本: {torch.version.cuda}'); print(f'GPU数量: {torch.cuda.device_count()}')"
        Write-Status $torchInfo
    }
    catch {
        Write-Status "获取PyTorch信息失败: $($_.Exception.Message)"
    }
})

# GPU状态按钮事件
$gpuButton.Add_Click({
    Write-Status "=== GPU状态 ==="
    try {
        $gpuInfo = nvidia-smi --query-gpu=name,memory.total,memory.used,temperature.gpu --format=csv,noheader,nounits 2>&1
        if ($gpuInfo -like "*NVIDIA*") {
            Write-Status $gpuInfo
        } else {
            Write-Status "nvidia-smi命令不可用或未安装NVIDIA驱动"
        }
    }
    catch {
        Write-Status "获取GPU信息失败: $($_.Exception.Message)"
    }
})

# 退出按钮事件
$exitButton.Add_Click({
    if ($script:comfyUIProcess -and -not $script:comfyUIProcess.HasExited) {
        $result = [System.Windows.Forms.MessageBox]::Show("ComfyUI正在运行，是否关闭？", "确认", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
        if ($result -eq [System.Windows.Forms.DialogResult]::Yes) {
            $script:comfyUIProcess.Kill()
        } else {
            return
        }
    }
    $form.Close()
})

# 窗体关闭事件
$form.Add_FormClosing({
    if ($script:comfyUIProcess -and -not $script:comfyUIProcess.HasExited) {
        $script:comfyUIProcess.Kill()
    }
})

# 初始化显示
Write-Status "ComfyUI GPU启动器已就绪"
Write-Status "PyTorch 2.7.0 + CUDA 12.8支持RTX 4090"
Write-Status "点击'启动ComfyUI'开始使用GPU加速版本"

# 显示窗体
[System.Windows.Forms.Application]::Run($form)