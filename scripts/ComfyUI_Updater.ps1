# ComfyUI 更新管理器
# 版本: 1.0

param(
    [switch]$CheckOnly,
    [switch]$Force,
    [switch]$Backup
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# 全局变量
$script:LauncherDir = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$script:ComfyUIDir = Join-Path $LauncherDir "ComfyUI"
$script:BackupDir = Join-Path $LauncherDir "backups"
$script:GitDir = Join-Path $LauncherDir "tools\git"

function Write-ColoredOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

function Write-Header {
    param([string]$Title)
    Write-Host "`n" + "=" * 60 -ForegroundColor Cyan
    Write-Host " $Title " -ForegroundColor Cyan
    Write-Host "=" * 60 -ForegroundColor Cyan
}

function Test-GitRepository {
    param([string]$Path)
    
    if (-not (Test-Path $Path)) {
        return $false
    }
    
    $gitDir = Join-Path $Path ".git"
    return (Test-Path $gitDir)
}

function Get-CurrentCommit {
    param([string]$RepoPath)
    
    try {
        Push-Location $RepoPath
        $gitExe = Join-Path $GitDir "bin\git.exe"
        
        if (-not (Test-Path $gitExe)) {
            throw "Git 未安装"
        }
        
        $env:PATH = "$($GitDir)\bin;$env:PATH"
        $commit = & git rev-parse HEAD 2>$null
        return $commit
    }
    catch {
        return $null
    }
    finally {
        Pop-Location
    }
}

function Get-RemoteCommit {
    param([string]$RepoPath)
    
    try {
        Push-Location $RepoPath
        $gitExe = Join-Path $GitDir "bin\git.exe"
        $env:PATH = "$($GitDir)\bin;$env:PATH"
        
        # 获取远程更新
        & git fetch origin master 2>$null
        $commit = & git rev-parse origin/master 2>$null
        return $commit
    }
    catch {
        return $null
    }
    finally {
        Pop-Location
    }
}

function Backup-ComfyUI {
    param([string]$BackupName)
    
    if (-not (Test-Path $BackupDir)) {
        New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
    }
    
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $backupPath = Join-Path $BackupDir "$BackupName`_$timestamp"
    
    Write-ColoredOutput "正在备份 ComfyUI 到: $backupPath" -Color "Yellow"
    
    try {
        # 复制整个ComfyUI目录，排除一些大文件夹
        $excludeDirs = @("models", "output", "temp", "__pycache__")
        
        robocopy $ComfyUIDir $backupPath /E /XD $excludeDirs /XF "*.pyc" /NFL /NDL /NJH /NC
        
        # 创建备份信息文件
        $backupInfo = @{
            timestamp = Get-Date
            original_path = $ComfyUIDir
            commit_hash = Get-CurrentCommit $ComfyUIDir
            backup_type = $BackupName
        }
        
        $backupInfo | ConvertTo-Json | Set-Content (Join-Path $backupPath "backup_info.json")
        
        Write-ColoredOutput "备份完成: $backupPath" -Color "Green"
        return $backupPath
    }
    catch {
        Write-ColoredOutput "备份失败: $($_.Exception.Message)" -Color "Red"
        return $null
    }
}

function Update-ComfyUI {
    param([switch]$Force)
    
    Write-Header "更新 ComfyUI"
    
    if (-not (Test-Path $ComfyUIDir)) {
        Write-ColoredOutput "ComfyUI 未安装，无法更新" -Color "Red"
        return $false
    }
    
    # 检查是否为Git仓库
    if (-not (Test-GitRepository $ComfyUIDir)) {
        Write-ColoredOutput "ComfyUI 不是Git仓库，需要重新安装" -Color "Yellow"
        
        if ($Force) {
            Write-ColoredOutput "强制更新：重新下载 ComfyUI..." -Color "Yellow"
            return Update-ComfyUIFromZip
        }
        else {
            Write-ColoredOutput "使用 -Force 参数强制重新下载" -Color "Yellow"
            return $false
        }
    }
    
    # Git 更新
    try {
        $currentCommit = Get-CurrentCommit $ComfyUIDir
        $remoteCommit = Get-RemoteCommit $ComfyUIDir
        
        if (-not $currentCommit -or -not $remoteCommit) {
            Write-ColoredOutput "无法获取版本信息，尝试重新下载" -Color "Yellow"
            return Update-ComfyUIFromZip
        }
        
        if ($currentCommit -eq $remoteCommit -and -not $Force) {
            Write-ColoredOutput "ComfyUI 已是最新版本" -Color "Green"
            return $true
        }
        
        # 备份当前版本
        if ($Backup) {
            $backupPath = Backup-ComfyUI "pre_update"
            if (-not $backupPath) {
                Write-ColoredOutput "备份失败，更新中止" -Color "Red"
                return $false
            }
        }
        
        # 执行更新
        Write-ColoredOutput "正在更新 ComfyUI..." -Color "Yellow"
        
        Push-Location $ComfyUIDir
        $env:PATH = "$($GitDir)\bin;$env:PATH"
        
        # 检查本地更改
        $status = & git status --porcelain 2>$null
        if ($status -and -not $Force) {
            Write-ColoredOutput "检测到本地更改，使用 -Force 参数强制更新" -Color "Yellow"
            return $false
        }
        
        # 强制拉取更新
        & git reset --hard HEAD 2>$null
        & git pull origin master 2>$null
        
        $newCommit = Get-CurrentCommit $ComfyUIDir
        
        if ($newCommit -ne $currentCommit) {
            Write-ColoredOutput "ComfyUI 更新成功！" -Color "Green"
            Write-ColoredOutput "从 $($currentCommit.Substring(0,7)) 更新到 $($newCommit.Substring(0,7))" -Color "Green"
        }
        else {
            Write-ColoredOutput "ComfyUI 已是最新版本" -Color "Green"
        }
        
        return $true
    }
    catch {
        Write-ColoredOutput "Git 更新失败: $($_.Exception.Message)" -Color "Red"
        Write-ColoredOutput "尝试重新下载..." -Color "Yellow"
        return Update-ComfyUIFromZip
    }
    finally {
        Pop-Location
    }
}

function Update-ComfyUIFromZip {
    Write-ColoredOutput "从 ZIP 文件重新安装 ComfyUI..." -Color "Yellow"
    
    # 备份当前版本
    if ($Backup -and (Test-Path $ComfyUIDir)) {
        $backupPath = Backup-ComfyUI "pre_reinstall"
        if (-not $backupPath) {
            Write-ColoredOutput "备份失败，继续安装..." -Color "Yellow"
        }
    }
    
    try {
        $comfyUIUrl = "https://github.com/comfyanonymous/ComfyUI/archive/refs/heads/master.zip"
        $comfyUIZip = Join-Path $LauncherDir "ComfyUI-master.zip"
        
        # 下载
        Write-ColoredOutput "下载 ComfyUI..." -Color "Yellow"
        Invoke-WebRequest -Uri $comfyUIUrl -OutFile $comfyUIZip -UserAgent "Mozilla/5.0"
        
        # 删除旧版本
        if (Test-Path $ComfyUIDir) {
            Remove-Item $ComfyUIDir -Recurse -Force
        }
        
        # 解压
        Write-ColoredOutput "解压 ComfyUI..." -Color "Yellow"
        Expand-Archive -Path $comfyUIZip -DestinationPath $LauncherDir -Force
        
        # 重命名
        $extractedDir = Join-Path $LauncherDir "ComfyUI-master"
        if (Test-Path $extractedDir) {
            Move-Item $extractedDir $ComfyUIDir
        }
        
        # 清理
        Remove-Item $comfyUIZip -Force
        
        Write-ColoredOutput "ComfyUI 重新安装完成！" -Color "Green"
        return $true
    }
    catch {
        Write-ColoredOutput "重新安装失败: $($_.Exception.Message)" -Color "Red"
        return $false
    }
}

function Check-Updates {
    Write-Header "检查更新"
    
    if (-not (Test-Path $ComfyUIDir)) {
        Write-ColoredOutput "ComfyUI 未安装" -Color "Red"
        return
    }
    
    Write-ColoredOutput "检查 ComfyUI 更新..." -Color "Yellow"
    
    if (Test-GitRepository $ComfyUIDir) {
        $currentCommit = Get-CurrentCommit $ComfyUIDir
        $remoteCommit = Get-RemoteCommit $ComfyUIDir
        
        if ($currentCommit -and $remoteCommit) {
            Write-ColoredOutput "当前版本: $($currentCommit.Substring(0,7))" -Color "Cyan"
            Write-ColoredOutput "远程版本: $($remoteCommit.Substring(0,7))" -Color "Cyan"
            
            if ($currentCommit -eq $remoteCommit) {
                Write-ColoredOutput "ComfyUI 已是最新版本" -Color "Green"
            }
            else {
                Write-ColoredOutput "发现新版本，可以更新" -Color "Yellow"
            }
        }
        else {
            Write-ColoredOutput "无法获取版本信息" -Color "Yellow"
        }
    }
    else {
        Write-ColoredOutput "ComfyUI 不是Git仓库，建议重新安装获取自动更新功能" -Color "Yellow"
    }
}

function Show-Menu {
    Write-Header "ComfyUI 更新管理器"
    
    Write-Host "1. 检查更新"
    Write-Host "2. 更新 ComfyUI"
    Write-Host "3. 强制更新 ComfyUI"
    Write-Host "4. 备份 ComfyUI"
    Write-Host "5. 查看备份列表"
    Write-Host "6. 恢复备份"
    Write-Host "7. 退出"
    Write-Host ""
    
    $choice = Read-Host "请选择操作 (1-7)"
    
    switch ($choice) {
        "1" { Check-Updates }
        "2" { Update-ComfyUI }
        "3" { Update-ComfyUI -Force }
        "4" { 
            $backupName = Read-Host "输入备份名称 (可选)"
            if ([string]::IsNullOrEmpty($backupName)) { $backupName = "manual" }
            Backup-ComfyUI $backupName
        }
        "5" { Show-BackupList }
        "6" { Restore-Backup }
        "7" { return }
        default { 
            Write-ColoredOutput "无效选择" -Color "Red"
            Show-Menu
        }
    }
    
    Write-Host "`n按任意键继续..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    Show-Menu
}

function Show-BackupList {
    Write-Header "备份列表"
    
    if (-not (Test-Path $BackupDir)) {
        Write-ColoredOutput "没有找到备份" -Color "Yellow"
        return
    }
    
    $backups = Get-ChildItem $BackupDir -Directory | Sort-Object Name -Descending
    
    if ($backups.Count -eq 0) {
        Write-ColoredOutput "没有找到备份" -Color "Yellow"
        return
    }
    
    for ($i = 0; $i -lt $backups.Count; $i++) {
        $backup = $backups[$i]
        $infoFile = Join-Path $backup.FullName "backup_info.json"
        
        if (Test-Path $infoFile) {
            try {
                $info = Get-Content $infoFile | ConvertFrom-Json
                Write-Host "$($i + 1). $($backup.Name)" -ForegroundColor Cyan
                Write-Host "   时间: $($info.timestamp)" -ForegroundColor Gray
                Write-Host "   类型: $($info.backup_type)" -ForegroundColor Gray
                if ($info.commit_hash) {
                    Write-Host "   版本: $($info.commit_hash.Substring(0,7))" -ForegroundColor Gray
                }
            }
            catch {
                Write-Host "$($i + 1). $($backup.Name)" -ForegroundColor Cyan
                Write-Host "   时间: $($backup.CreationTime)" -ForegroundColor Gray
            }
        }
        else {
            Write-Host "$($i + 1). $($backup.Name)" -ForegroundColor Cyan
            Write-Host "   时间: $($backup.CreationTime)" -ForegroundColor Gray
        }
        Write-Host ""
    }
}

function Restore-Backup {
    Show-BackupList
    
    if (-not (Test-Path $BackupDir)) {
        return
    }
    
    $backups = Get-ChildItem $BackupDir -Directory | Sort-Object Name -Descending
    
    if ($backups.Count -eq 0) {
        return
    }
    
    $choice = Read-Host "选择要恢复的备份编号 (1-$($backups.Count))，或按回车取消"
    
    if ([string]::IsNullOrEmpty($choice)) {
        return
    }
    
    try {
        $index = [int]$choice - 1
        if ($index -lt 0 -or $index -ge $backups.Count) {
            Write-ColoredOutput "无效选择" -Color "Red"
            return
        }
        
        $selectedBackup = $backups[$index]
        
        Write-ColoredOutput "警告: 这将替换当前的 ComfyUI 安装" -Color "Yellow"
        $confirm = Read-Host "确认恢复备份 '$($selectedBackup.Name)'? (y/N)"
        
        if ($confirm -ne "y" -and $confirm -ne "Y") {
            Write-ColoredOutput "恢复取消" -Color "Yellow"
            return
        }
        
        # 备份当前版本
        if (Test-Path $ComfyUIDir) {
            $currentBackup = Backup-ComfyUI "pre_restore"
            if ($currentBackup) {
                Write-ColoredOutput "当前版本已备份到: $currentBackup" -Color "Green"
            }
        }
        
        # 删除当前安装
        if (Test-Path $ComfyUIDir) {
            Remove-Item $ComfyUIDir -Recurse -Force
        }
        
        # 恢复备份
        Write-ColoredOutput "正在恢复备份..." -Color "Yellow"
        robocopy $selectedBackup.FullName $ComfyUIDir /E /NFL /NDL /NJH /NC
        
        Write-ColoredOutput "备份恢复完成！" -Color "Green"
    }
    catch {
        Write-ColoredOutput "恢复失败: $($_.Exception.Message)" -Color "Red"
    }
}

# 主程序
function Main {
    if ($CheckOnly) {
        Check-Updates
    }
    elseif ($PSBoundParameters.Count -gt 0) {
        # 有命令行参数，直接执行更新
        Update-ComfyUI -Force:$Force
    }
    else {
        # 交互式菜单
        Show-Menu
    }
}

Main