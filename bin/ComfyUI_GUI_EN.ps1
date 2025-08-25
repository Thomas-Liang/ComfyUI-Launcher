# ComfyUI GUI Launcher - English Version
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Main Form
$form = New-Object System.Windows.Forms.Form
$form.Text = "ComfyUI GPU Launcher"
$form.Size = New-Object System.Drawing.Size(650, 550)
$form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
$form.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedSingle
$form.MaximizeBox = $false

# Font
$font = New-Object System.Drawing.Font("Arial", 9)
$titleFont = New-Object System.Drawing.Font("Arial", 14, [System.Drawing.FontStyle]::Bold)

# Title
$titleLabel = New-Object System.Windows.Forms.Label
$titleLabel.Text = "ComfyUI GPU Launcher v2.7"
$titleLabel.Font = $titleFont
$titleLabel.Location = New-Object System.Drawing.Point(20, 20)
$titleLabel.Size = New-Object System.Drawing.Size(600, 30)
$titleLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleCenter
$titleLabel.ForeColor = [System.Drawing.Color]::Blue
$form.Controls.Add($titleLabel)

# Status TextBox
$statusTextBox = New-Object System.Windows.Forms.TextBox
$statusTextBox.Location = New-Object System.Drawing.Point(20, 60)
$statusTextBox.Size = New-Object System.Drawing.Size(600, 300)
$statusTextBox.Multiline = $true
$statusTextBox.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
$statusTextBox.ReadOnly = $true
$statusTextBox.Font = $font
$statusTextBox.BackColor = [System.Drawing.Color]::Black
$statusTextBox.ForeColor = [System.Drawing.Color]::Lime
$form.Controls.Add($statusTextBox)

# Progress Bar
$progressBar = New-Object System.Windows.Forms.ProgressBar
$progressBar.Location = New-Object System.Drawing.Point(20, 370)
$progressBar.Size = New-Object System.Drawing.Size(600, 25)
$form.Controls.Add($progressBar)

# Button Panel
$buttonPanel = New-Object System.Windows.Forms.Panel
$buttonPanel.Location = New-Object System.Drawing.Point(20, 410)
$buttonPanel.Size = New-Object System.Drawing.Size(600, 90)
$form.Controls.Add($buttonPanel)

# Start Button
$startButton = New-Object System.Windows.Forms.Button
$startButton.Text = "Start ComfyUI"
$startButton.Location = New-Object System.Drawing.Point(10, 10)
$startButton.Size = New-Object System.Drawing.Size(100, 30)
$startButton.Font = $font
$buttonPanel.Controls.Add($startButton)

# Stop Button
$stopButton = New-Object System.Windows.Forms.Button
$stopButton.Text = "Stop ComfyUI"
$stopButton.Location = New-Object System.Drawing.Point(120, 10)
$stopButton.Size = New-Object System.Drawing.Size(100, 30)
$stopButton.Font = $font
$stopButton.Enabled = $false
$buttonPanel.Controls.Add($stopButton)

# Open WebUI Button
$openButton = New-Object System.Windows.Forms.Button
$openButton.Text = "Open WebUI"
$openButton.Location = New-Object System.Drawing.Point(230, 10)
$openButton.Size = New-Object System.Drawing.Size(100, 30)
$openButton.Font = $font
$buttonPanel.Controls.Add($openButton)

# Exit Button
$exitButton = New-Object System.Windows.Forms.Button
$exitButton.Text = "Exit"
$exitButton.Location = New-Object System.Drawing.Point(500, 10)
$exitButton.Size = New-Object System.Drawing.Size(80, 30)
$exitButton.Font = $font
$buttonPanel.Controls.Add($exitButton)

# Second Row Buttons
$infoButton = New-Object System.Windows.Forms.Button
$infoButton.Text = "System Info"
$infoButton.Location = New-Object System.Drawing.Point(10, 50)
$infoButton.Size = New-Object System.Drawing.Size(100, 25)
$infoButton.Font = $font
$buttonPanel.Controls.Add($infoButton)

$torchButton = New-Object System.Windows.Forms.Button
$torchButton.Text = "PyTorch Info"
$torchButton.Location = New-Object System.Drawing.Point(120, 50)
$torchButton.Size = New-Object System.Drawing.Size(100, 25)
$torchButton.Font = $font
$buttonPanel.Controls.Add($torchButton)

$gpuButton = New-Object System.Windows.Forms.Button
$gpuButton.Text = "GPU Status"
$gpuButton.Location = New-Object System.Drawing.Point(230, 50)
$gpuButton.Size = New-Object System.Drawing.Size(100, 25)
$gpuButton.Font = $font
$buttonPanel.Controls.Add($gpuButton)

# Global Variables
$script:comfyUIProcess = $null
$script:launcherDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)

# Helper Functions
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

# Event Handlers
$startButton.Add_Click({
    if ($script:comfyUIProcess -and -not $script:comfyUIProcess.HasExited) {
        Write-Status "ComfyUI is already running..."
        return
    }
    
    Write-Status "Starting ComfyUI GPU version..."
    Update-Progress 20
    
    try {
        $comfyUIDir = Join-Path $script:launcherDir "ComfyUI"
        $pythonExe = Join-Path $script:launcherDir "tools\python\python.exe"
        
        Write-Status "ComfyUI Directory: $comfyUIDir"
        Write-Status "Python Executable: $pythonExe"
        
        Update-Progress 50
        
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
            Write-Status "ComfyUI started successfully! Process ID: $($script:comfyUIProcess.Id)"
            Write-Status "Access URL: http://127.0.0.1:8189"
            $startButton.Enabled = $false
            $stopButton.Enabled = $true
            Update-Progress 100
        } else {
            Write-Status "Failed to start ComfyUI"
            Update-Progress 0
        }
    } catch {
        Write-Status "Error starting ComfyUI: $($_.Exception.Message)"
        Update-Progress 0
    }
})

$stopButton.Add_Click({
    if ($script:comfyUIProcess -and -not $script:comfyUIProcess.HasExited) {
        Write-Status "Stopping ComfyUI..."
        $script:comfyUIProcess.Kill()
        $script:comfyUIProcess = $null
        Write-Status "ComfyUI stopped"
        $startButton.Enabled = $true
        $stopButton.Enabled = $false
        Update-Progress 0
    } else {
        Write-Status "ComfyUI is not running"
    }
})

$openButton.Add_Click({
    Write-Status "Opening ComfyUI WebUI..."
    Start-Process "http://127.0.0.1:8189"
})

$infoButton.Add_Click({
    Write-Status "=== System Information ==="
    Write-Status "OS: $([System.Environment]::OSVersion.VersionString)"
    Write-Status "CPU Cores: $([System.Environment]::ProcessorCount)"
    $totalRAM = [math]::Round((Get-WmiObject -Class Win32_ComputerSystem).TotalPhysicalMemory/1GB, 2)
    Write-Status "RAM: $totalRAM GB"
    $pythonVersion = & "$script:launcherDir\tools\python\python.exe" --version 2>&1
    Write-Status "Python: $pythonVersion"
})

$torchButton.Add_Click({
    Write-Status "=== PyTorch Information ==="
    try {
        $pythonCmd = "$script:launcherDir\tools\python\python.exe"
        $torchScript = "import torch; print(f'PyTorch: {torch.__version__}'); print(f'CUDA Available: {torch.cuda.is_available()}'); print(f'CUDA Version: {torch.version.cuda}'); print(f'GPU Count: {torch.cuda.device_count()}')"
        $result = & $pythonCmd -c $torchScript 2>&1
        Write-Status $result
    } catch {
        Write-Status "Error getting PyTorch info: $($_.Exception.Message)"
    }
})

$gpuButton.Add_Click({
    Write-Status "=== GPU Status ==="
    try {
        $gpuInfo = nvidia-smi --query-gpu=name,memory.total,memory.used,temperature.gpu --format=csv,noheader,nounits 2>&1
        if ($gpuInfo -and $gpuInfo -notlike "*not found*") {
            Write-Status $gpuInfo
        } else {
            Write-Status "nvidia-smi not available or no NVIDIA GPU found"
        }
    } catch {
        Write-Status "Error getting GPU info: $($_.Exception.Message)"
    }
})

$exitButton.Add_Click({
    if ($script:comfyUIProcess -and -not $script:comfyUIProcess.HasExited) {
        $result = [System.Windows.Forms.MessageBox]::Show("ComfyUI is running. Close it?", "Confirm", [System.Windows.Forms.MessageBoxButtons]::YesNo)
        if ($result -eq [System.Windows.Forms.DialogResult]::Yes) {
            $script:comfyUIProcess.Kill()
        } else {
            return
        }
    }
    $form.Close()
})

$form.Add_FormClosing({
    if ($script:comfyUIProcess -and -not $script:comfyUIProcess.HasExited) {
        $script:comfyUIProcess.Kill()
    }
})

# Initialize
Write-Status "ComfyUI GPU Launcher Ready"
Write-Status "PyTorch 2.7.0 + CUDA 12.8 RTX 4090 Support"
Write-Status "Click 'Start ComfyUI' to launch GPU-accelerated version"

# Show Form
[System.Windows.Forms.Application]::Run($form)