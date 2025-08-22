# Export 模块安装脚本
# 作者: longf
# 描述: 安装 Export PowerShell 环境变量管理工具

# 使用管理员权限检查
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

# 显示欢迎信息
Write-Host @"

Export - PowerShell环境变量管理工具安装程序
==========================================

"@ -ForegroundColor Cyan

# 确定安装路径
$userModulePath = "$HOME\Documents\PowerShell\Modules\Export"
$systemModulePath = "$env:ProgramFiles\PowerShell\Modules\Export"

# 询问安装类型
$installType = "user"
if ($isAdmin) {
    Write-Host "检测到管理员权限，您可以选择安装类型:" -ForegroundColor Yellow
    Write-Host "1. 用户级安装 (仅当前用户可用)" -ForegroundColor White
    Write-Host "2. 系统级安装 (所有用户可用)" -ForegroundColor White
    
    $choice = Read-Host "请选择 [1/2] (默认: 1)"
    if ($choice -eq "2") {
        $installType = "system"
    }
} else {
    Write-Host "将执行用户级安装 (未检测到管理员权限)" -ForegroundColor Yellow
}

# 确定最终安装路径
$installPath = if ($installType -eq "user") { $userModulePath } else { $systemModulePath }

# 检查模块是否已安装
$moduleExists = Test-Path $installPath
if ($moduleExists) {
    Write-Host "检测到模块已安装在: $installPath" -ForegroundColor Yellow
    $overwrite = Read-Host "是否覆盖安装? [Y/N] (默认: Y)"
    if ($overwrite -eq "N" -or $overwrite -eq "n") {
        Write-Host "安装已取消" -ForegroundColor Red
        exit
    }
    
    # 删除现有模块
    try {
        Remove-Item -Path $installPath -Recurse -Force -ErrorAction Stop
        Write-Host "已删除现有模块" -ForegroundColor Green
    } catch {
        Write-Host "错误: 无法删除现有模块 - $($_.Exception.Message)" -ForegroundColor Red
        exit
    }
}

# 创建模块目录
try {
    New-Item -Path $installPath -ItemType Directory -Force -ErrorAction Stop | Out-Null
    Write-Host "已创建模块目录: $installPath" -ForegroundColor Green
} catch {
    Write-Host "错误: 无法创建模块目录 - $($_.Exception.Message)" -ForegroundColor Red
    exit
}

# 复制模块文件
try {
    $sourceDir = Join-Path $PSScriptRoot "Export"
    Copy-Item -Path "$sourceDir\*" -Destination $installPath -Recurse -Force -ErrorAction Stop
    Write-Host "已复制模块文件到: $installPath" -ForegroundColor Green
} catch {
    Write-Host "错误: 无法复制模块文件 - $($_.Exception.Message)" -ForegroundColor Red
    exit
}

# 导入模块
try {
    Import-Module -Name "Export" -Force -ErrorAction Stop
    Write-Host "已成功导入模块" -ForegroundColor Green
} catch {
    Write-Host "警告: 无法导入模块 - $($_.Exception.Message)" -ForegroundColor Yellow
    Write-Host "模块已安装，但需要手动导入" -ForegroundColor Yellow
}

# 检查是否已添加到配置文件
$profilePath = $PROFILE
$profileExists = Test-Path $profilePath
$addToProfile = $false

if ($profileExists) {
    $profileContent = Get-Content $profilePath -Raw
    if ($profileContent -notlike "*Import-Module Export*") {
        $addToProfile = $true
    }
} else {
    # 创建配置文件
    try {
        New-Item -Path $profilePath -ItemType File -Force -ErrorAction Stop | Out-Null
        $addToProfile = $true
    } catch {
        Write-Host "警告: 无法创建PowerShell配置文件 - $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

# 询问是否添加到配置文件
if ($addToProfile) {
    $confirm = Read-Host "是否将模块导入命令添加到PowerShell配置文件? [Y/N] (默认: Y)"
    if ($confirm -ne "N" -and $confirm -ne "n") {
        try {
            Add-Content -Path $profilePath -Value "`n# 导入Export模块`nImport-Module Export" -ErrorAction Stop
            Write-Host "已将模块导入命令添加到PowerShell配置文件" -ForegroundColor Green
        } catch {
            Write-Host "警告: 无法更新PowerShell配置文件 - $($_.Exception.Message)" -ForegroundColor Yellow
            Write-Host "请手动将以下行添加到您的配置文件 ($profilePath):" -ForegroundColor Yellow
            Write-Host "Import-Module Export" -ForegroundColor White
        }
    }
}

# 验证安装
$moduleInstalled = Get-Module -ListAvailable -Name "Export"
if ($moduleInstalled) {
    Write-Host @"

✓ 安装成功!
===========

您现在可以使用 'export' 命令来管理环境变量。
示例:
  - export                      # 显示所有环境变量
  - export PATH                 # 显示PATH变量
  - export MY_VAR=hello         # 设置临时变量
  - export -h                   # 显示帮助

"@ -ForegroundColor Green
} else {
    Write-Host @"

! 安装可能未完成
===============

模块文件已复制，但未能在系统中检测到模块。
请尝试手动导入模块:
  Import-Module $installPath

"@ -ForegroundColor Yellow
}

# 提示重启PowerShell
Write-Host "提示: 请重启PowerShell以确保所有更改生效" -ForegroundColor Cyan
