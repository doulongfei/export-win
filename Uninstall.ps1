# Export 模块卸载脚本
# 作者: longf
# 描述: 卸载 Export PowerShell 环境变量管理工具

# 使用管理员权限检查
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")

# 显示欢迎信息
Write-Host @"

Export - PowerShell环境变量管理工具卸载程序
==========================================

"@ -ForegroundColor Cyan

# 确定可能的安装路径
$userModulePath = "$HOME\Documents\PowerShell\Modules\Export"
$systemModulePath = "$env:ProgramFiles\PowerShell\Modules\Export"

# 检查模块是否已安装
$userModuleExists = Test-Path $userModulePath
$systemModuleExists = Test-Path $systemModulePath

if (-not $userModuleExists -and -not $systemModuleExists) {
    Write-Host "未检测到已安装的Export模块。" -ForegroundColor Yellow
    $continue = Read-Host "是否继续卸载过程? [Y/N] (默认: N)"
    if ($continue -ne "Y" -and $continue -ne "y") {
        Write-Host "卸载已取消" -ForegroundColor Red
        exit
    }
}

# 显示已安装的模块位置
if ($userModuleExists) {
    Write-Host "检测到用户级模块安装: $userModulePath" -ForegroundColor Yellow
}

if ($systemModuleExists) {
    Write-Host "检测到系统级模块安装: $systemModulePath" -ForegroundColor Yellow
    if (-not $isAdmin) {
        Write-Host "警告: 需要管理员权限才能卸载系统级模块" -ForegroundColor Red
    }
}

# 询问卸载类型
$uninstallType = "all"
if ($userModuleExists -and $systemModuleExists -and $isAdmin) {
    Write-Host "检测到多个安装位置，请选择要卸载的内容:" -ForegroundColor Yellow
    Write-Host "1. 仅卸载用户级安装" -ForegroundColor White
    Write-Host "2. 仅卸载系统级安装" -ForegroundColor White
    Write-Host "3. 卸载所有安装" -ForegroundColor White
    
    $choice = Read-Host "请选择 [1/2/3] (默认: 3)"
    switch ($choice) {
        "1" { $uninstallType = "user" }
        "2" { $uninstallType = "system" }
        default { $uninstallType = "all" }
    }
} elseif ($userModuleExists) {
    $uninstallType = "user"
} elseif ($systemModuleExists -and $isAdmin) {
    $uninstallType = "system"
} elseif ($systemModuleExists) {
    Write-Host "警告: 只能卸载用户级模块，系统级模块需要管理员权限" -ForegroundColor Red
    $uninstallType = "user"
}

# 确认卸载
$confirm = Read-Host "确认卸载Export模块? [Y/N] (默认: N)"
if ($confirm -ne "Y" -and $confirm -ne "y") {
    Write-Host "卸载已取消" -ForegroundColor Red
    exit
}

# 执行卸载
$uninstallSuccess = $true

# 卸载用户级模块
if (($uninstallType -eq "user" -or $uninstallType -eq "all") -and $userModuleExists) {
    try {
        # 尝试先移除模块（如果已加载）
        if (Get-Module -Name "Export" -ErrorAction SilentlyContinue) {
            Remove-Module -Name "Export" -Force -ErrorAction SilentlyContinue
        }
        
        # 删除模块文件
        Remove-Item -Path $userModulePath -Recurse -Force -ErrorAction Stop
        Write-Host "已成功卸载用户级模块" -ForegroundColor Green
    } catch {
        Write-Host "错误: 无法卸载用户级模块 - $($_.Exception.Message)" -ForegroundColor Red
        $uninstallSuccess = $false
    }
}

# 卸载系统级模块
if (($uninstallType -eq "system" -or $uninstallType -eq "all") -and $systemModuleExists -and $isAdmin) {
    try {
        # 尝试先移除模块（如果已加载）
        if (Get-Module -Name "Export" -ErrorAction SilentlyContinue) {
            Remove-Module -Name "Export" -Force -ErrorAction SilentlyContinue
        }
        
        # 删除模块文件
        Remove-Item -Path $systemModulePath -Recurse -Force -ErrorAction Stop
        Write-Host "已成功卸载系统级模块" -ForegroundColor Green
    } catch {
        Write-Host "错误: 无法卸载系统级模块 - $($_.Exception.Message)" -ForegroundColor Red
        $uninstallSuccess = $false
    }
}

# 从配置文件中移除模块导入命令
$profilePath = $PROFILE
if (Test-Path $profilePath) {
    try {
        $profileContent = Get-Content $profilePath -Raw
        
        # 检查是否包含模块导入命令
        if ($profileContent -like "*Import-Module Export*") {
            $newContent = $profileContent -replace "(?m)^\s*#?\s*Import-Module Export.*\r?\n?", ""
            Set-Content -Path $profilePath -Value $newContent -Force
            Write-Host "已从PowerShell配置文件中移除模块导入命令" -ForegroundColor Green
        }
    } catch {
        Write-Host "警告: 无法更新PowerShell配置文件 - $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

# 清理别名（如果存在）
try {
    # 检查别名是否存在
    if (Get-Alias -Name "export" -ErrorAction SilentlyContinue | Where-Object { $_.Definition -eq "Export-EnvVar" }) {
        Remove-Alias -Name "export" -Force -ErrorAction SilentlyContinue
    }
    if (Get-Alias -Name "exp" -ErrorAction SilentlyContinue | Where-Object { $_.Definition -eq "Export-EnvVar" }) {
        Remove-Alias -Name "exp" -Force -ErrorAction SilentlyContinue
    }
} catch {
    # 忽略别名移除错误，因为它们可能在新会话中不存在
}

# 验证卸载
$moduleStillInstalled = $false
try {
    $moduleStillInstalled = Get-Module -ListAvailable -Name "Export" -ErrorAction SilentlyContinue
} catch {
    # 忽略错误
}

if (-not $moduleStillInstalled -and $uninstallSuccess) {
    Write-Host @"

✓ 卸载成功!
===========

Export模块已从您的系统中移除。

"@ -ForegroundColor Green
} elseif ($uninstallSuccess) {
    Write-Host @"

! 卸载可能未完成
===============

模块文件已删除，但系统仍然检测到模块。
请重启PowerShell以确保所有更改生效。

"@ -ForegroundColor Yellow
} else {
    Write-Host @"

! 卸载过程中出现错误
=================

卸载过程未能完全成功。请查看上面的错误信息。
您可能需要手动删除以下目录（如果它们存在）:
- $userModulePath
- $systemModulePath

"@ -ForegroundColor Red
}

# 提示重启PowerShell
Write-Host "提示: 请重启PowerShell以确保所有更改生效" -ForegroundColor Cyan
