function Export-EnvVar {
    param(
        [Parameter(Position=0, ValueFromRemainingArguments=$true)]
        [string[]]$Arguments,
        
        [switch]$Permanent,  # 永久设置
        [switch]$Append,     # 追加到现有值
        [switch]$User,       # 用户级别
        [switch]$Machine,    # 系统级别
        [Alias("h")]
        [switch]$Help        # 显示帮助信息
    )
    
    # 显示帮助信息
    if ($Help -or ($Arguments.Count -eq 1 -and ($Arguments[0] -eq "-h" -or $Arguments[0] -eq "--help"))) {
        Write-Host @"

EXPORT - PowerShell环境变量管理工具
====================================

语法:
    export                              # 显示所有环境变量
    export VARIABLE                     # 显示指定变量的值
    export VARIABLE=value               # 设置环境变量
    export VARIABLE value               # 设置环境变量（空格分隔）
    export -h                          # 显示此帮助信息

参数:
    -Permanent     永久保存环境变量（默认只在当前会话有效）
    -User         永久保存到用户级别（配合 -Permanent 使用）
    -Machine      永久保存到系统级别（需要管理员权限，配合 -Permanent 使用）
    -Append       追加值到现有变量（主要用于 PATH）
    -Help, -h     显示此帮助信息

使用示例:
    export MY_VAR=hello                # 临时设置变量
    export MY_VAR hello                # 临时设置变量（另一种语法）
    export MY_VAR                      # 查看变量值
    export                             # 查看所有变量
    
    # 永久设置（用户级别）
    export MY_VAR=hello -Permanent -User
    
    # 永久设置（系统级别，需要管理员权限）
    export MY_VAR=hello -Permanent -Machine
    
    # 添加路径到 PATH
    export PATH="C:\MyTools" -Append -Permanent -User

注意:
    - 不带 -Permanent 参数时，变量只在当前 PowerShell 会话中有效
    - -Machine 参数需要管理员权限
    - 使用 -Append 时建议同时使用 -Permanent 以永久保存

"@ -ForegroundColor Cyan
        return
    }
    
    # 显示所有环境变量
    if ($Arguments.Count -eq 0) {
        Write-Host "当前环境变量:" -ForegroundColor Yellow
        Get-ChildItem env: | Sort-Object Name | Format-Table Name, Value -AutoSize
        Write-Host "提示: 使用 'export -h' 查看帮助信息" -ForegroundColor Gray
        return
    }
    
    $input = $Arguments -join ' '
    $name = $null
    $value = $null
    
    # 解析输入
    if ($input -match '^(.+?)=(.*)$') {
        $name = $Matches[1].Trim()
        $value = $Matches[2].Trim()
    } elseif ($Arguments.Count -eq 2) {
        $name = $Arguments[0].Trim()
        $value = $Arguments[1].Trim()
    } else {
        # 显示特定变量
        $name = $Arguments[0].Trim()
        $envValue = [Environment]::GetEnvironmentVariable($name)
        if ($envValue) {
            Write-Host "$name=" -NoNewline -ForegroundColor Green
            Write-Host $envValue -ForegroundColor White
        } else {
            Write-Host "Environment variable '$name' not found" -ForegroundColor Red
            Write-Host "提示: 使用 'export' 查看所有变量，或 'export -h' 查看帮助" -ForegroundColor Gray
        }
        return
    }
    
    # 验证变量名
    if ($name -match '[^\w_]') {
        Write-Host "错误: 变量名只能包含字母、数字和下划线" -ForegroundColor Red
        return
    }
    
    # 处理追加模式
    if ($Append) {
        $currentValue = [Environment]::GetEnvironmentVariable($name)
        if ($currentValue) {
            # 检查是否已经存在（避免重复）
            $separator = if ($name -eq "PATH") { ";" } else { ";" }
            if ($currentValue -notlike "*$value*") {
                $value = "$currentValue$separator$value"
                Write-Host "追加到现有值: $name" -ForegroundColor Blue
            } else {
                Write-Host "值已存在于 $name 中，跳过追加" -ForegroundColor Yellow
                return
            }
        } else {
            Write-Host "变量 $name 不存在，创建新变量" -ForegroundColor Blue
        }
    }
    
    # 设置环境变量
    try {
        if ($Permanent) {
            if ($Machine -and $User) {
                Write-Host "错误: 不能同时指定 -Machine 和 -User" -ForegroundColor Red
                return
            }
            
            $scope = if ($Machine) { 'Machine' } elseif ($User) { 'User' } else { 'User' }
            
            # 检查管理员权限（当使用 -Machine 时）
            if ($Machine) {
                $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
                if (-not $isAdmin) {
                    Write-Host "错误: 设置系统级环境变量需要管理员权限" -ForegroundColor Red
                    Write-Host "请以管理员身份运行 PowerShell 或使用 -User 参数" -ForegroundColor Yellow
                    return
                }
            }
            
            [Environment]::SetEnvironmentVariable($name, $value, $scope)
            # 同时设置当前会话
            [Environment]::SetEnvironmentVariable($name, $value, 'Process')
            
            $scopeText = switch ($scope) {
                'User' { '用户级别' }
                'Machine' { '系统级别' }
            }
            Write-Host "✓ 永久设置成功 ($scopeText): " -NoNewline -ForegroundColor Green
            Write-Host "$name=" -NoNewline -ForegroundColor Cyan
            Write-Host $value -ForegroundColor White
        } else {
            [Environment]::SetEnvironmentVariable($name, $value, 'Process')
            Write-Host "✓ 临时设置成功: " -NoNewline -ForegroundColor Green
            Write-Host "$name=" -NoNewline -ForegroundColor Cyan
            Write-Host $value -ForegroundColor White
            Write-Host "  (仅在当前会话有效，使用 -Permanent 参数可永久保存)" -ForegroundColor Gray
        }
    } catch {
        Write-Host "错误: 设置环境变量失败 - $($_.Exception.Message)" -ForegroundColor Red
    }
}

# 创建别名
New-Alias -Name export -Value Export-EnvVar
New-Alias -Name exp -Value Export-EnvVar

# 导出函数和别名
Export-ModuleMember -Function Export-EnvVar -Alias @('export', 'exp')
