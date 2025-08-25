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
$titleLabel.Text = "ComfyUI 全自动启动器"
$titleLabel.Font = $titleFont
$titleLabel.Location = New-Object System.Drawing.Point(20, 20)
$titleLabel.Size = New-Object System.Drawing.Size(560, 30)
$titleLabel.TextAlign = "MiddleCenter"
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
$buttonPanel.Size = New-Object System.Drawing.Size(560, 50)
$form.Controls.Add($buttonPanel)

# 启动按钮
$startButton = New-Object System.Windows.Forms.Button
$startButton.Text = "开始安装和启动"
$startButton.Location = New-Object System.Drawing.Point(0, 10)
$startButton.Size = New-Object System.Drawing.Size(120, 30)
$startButton.Font = $font
$buttonPanel.Controls.Add($startButton)

# 配置按钮
$configButton = New-Object System.Windows.Forms.Button
$configButton.Text = "配置选项"
$configButton.Location = New-Object System.Drawing.Point(140, 10)
$configButton.Size = New-Object System.Drawing.Size(80, 30)
$configButton.Font = $font
$buttonPanel.Controls.Add($configButton)

# 日志按钮
$logButton = New-Object System.Windows.Forms.Button
$logButton.Text = "查看日志"
$logButton.Location = New-Object System.Drawing.Point(240, 10)
$logButton.Size = New-Object System.Drawing.Size(80, 30)
$logButton.Font = $font
$buttonPanel.Controls.Add($logButton)

# 打开ComfyUI按钮
$openButton = New-Object System.Windows.Forms.Button
$openButton.Text = "打开ComfyUI"
$openButton.Location = New-Object System.Drawing.Point(340, 10)
$openButton.Size = New-Object System.Drawing.Size(100, 30)
$openButton.Font = $font
$openButton.Enabled = $false
$buttonPanel.Controls.Add($openButton)

# 退出按钮
$exitButton = New-Object System.Windows.Forms.Button
$exitButton.Text = "退出"
$exitButton.Location = New-Object System.Drawing.Point(460, 10)
$exitButton.Size = New-Object System.Drawing.Size(60, 30)
$exitButton.Font = $font
$buttonPanel.Controls.Add($exitButton)

# 全局变量
$script:isRunning = $false
$script:comfyUIProcess = $null
$script:launcherDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# 辅助函数
function Write-Status {
    param([string]$Message, [string]$Color = "Green")
    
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

function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# 启动按钮事件
$startButton.Add_Click({
    if ($script:isRunning) {
        [System.Windows.Forms.MessageBox]::Show("启动器正在运行中，请等待完成", "提示", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
        return
    }
    
    $script:isRunning = $true
    $startButton.Enabled = $false
    $statusTextBox.Clear()
    $progressBar.Value = 0
    
    # 在后台运行启动脚本
    $job = Start-Job -ScriptBlock {
        param($LauncherPath)
        
        Set-Location $LauncherPath
        
        # 运行PowerShell启动脚本
        $psScript = Join-Path $LauncherPath "ComfyUI_Launcher.ps1"
        if (Test-Path $psScript) {
            & powershell.exe -ExecutionPolicy Bypass -File $psScript
        }
        else {
            # 运行批处理脚本
            $batScript = Join-Path $LauncherPath "ComfyUI_Launcher.bat"
            if (Test-Path $batScript) {
                & cmd.exe /c $batScript
            }
            else {
                throw "找不到启动脚本"
            }
        }
    } -ArgumentList $script:launcherDir
    
    # 监控任务进度
    $timer = New-Object System.Windows.Forms.Timer
    $timer.Interval = 1000
    $timer.Add_Tick({
        if ($job.State -eq 'Completed') {
            $timer.Stop()
            $script:isRunning = $false
            $startButton.Enabled = $true
            $openButton.Enabled = $true
            Write-Status "启动完成！"
            Update-Progress 100
            
            # 检查ComfyUI是否正在运行
            $comfyUIProcess = Get-Process -Name "python" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -like "*main.py*" }
            if ($comfyUIProcess) {
                $script:comfyUIProcess = $comfyUIProcess
                Write-Status "ComfyUI 已启动，进程ID: $($comfyUIProcess.Id)"
            }
        }
        elseif ($job.State -eq 'Failed') {
            $timer.Stop()
            $script:isRunning = $false
            $startButton.Enabled = $true
            Write-Status "启动失败，请查看日志"
            Update-Progress 0
        }
        else {
            # 模拟进度更新
            $currentProgress = $progressBar.Value + 2
            if ($currentProgress -lt 90) {
                Update-Progress $currentProgress
            }
        }
    })
    
    Write-Status "开始安装和配置 ComfyUI..."
    Update-Progress 10
    $timer.Start()
})

# 配置按钮事件
$configButton.Add_Click({
    $configForm = New-Object System.Windows.Forms.Form
    $configForm.Text = "配置选项"
    $configForm.Size = New-Object System.Drawing.Size(400, 300)
    $configForm.StartPosition = "CenterParent"
    $configForm.FormBorderStyle = "FixedDialog"
    $configForm.MaximizeBox = $false
    $configForm.MinimizeBox = $false
    
    # TODO: 添加配置选项界面
    $label = New-Object System.Windows.Forms.Label
    $label.Text = "配置选项功能开发中..."
    $label.Location = New-Object System.Drawing.Point(50, 50)
    $label.Size = New-Object System.Drawing.Size(300, 30)
    $configForm.Controls.Add($label)
    
    $okButton = New-Object System.Windows.Forms.Button
    $okButton.Text = "确定"
    $okButton.Location = New-Object System.Drawing.Point(160, 200)
$okButton.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $configForm.Controls.Add($okButton)
    
    $configForm.ShowDialog() | Out-Null
})

# 日志按钮事件
$logButton.Add_Click({
    $logsDir = Join-Path $script:launcherDir "logs"
    if (Test-Path $logsDir) {
        Start-Process "explorer.exe" -ArgumentList $logsDir
    }
    else {
        [System.Windows.Forms.MessageBox]::Show("日志目录不存在", "提示", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    }
})

# 打开ComfyUI按钮事件
$openButton.Add_Click({
    Start-Process "http://127.0.0.1:8188"
})

# 退出按钮事件
$exitButton.Add_Click({
    if ($script:comfyUIProcess -and -not $script:comfyUIProcess.HasExited) {
        $result = [System.Windows.Forms.MessageBox]::Show("ComfyUI 正在运行，是否关闭？", "确认", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Question)
        if ($result -eq [System.Windows.Forms.DialogResult]::Yes) {
            $script:comfyUIProcess.Kill()
        }
        else {
            return
        }
    }
    $form.Close()
})

# 窗体关闭事件
$form.Add_FormClosing({
    if ($script:isRunning) {
        $_.Cancel = $true
        [System.Windows.Forms.MessageBox]::Show("启动器正在运行中，请等待完成后再退出", "提示", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    }
})

# 初始化显示
Write-Status "ComfyUI 启动器已准备就绪"
Write-Status "点击'开始安装和启动'按钮开始自动安装过程"

# 显示窗体
[System.Windows.Forms.Application]::Run($form)