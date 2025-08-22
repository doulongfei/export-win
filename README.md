# Export - PowerShell环境变量管理工具

一个简单易用的PowerShell环境变量管理工具，让您像在Linux/Unix中一样使用`export`命令来管理Windows环境变量。

## 功能特点

- 查看所有环境变量或特定环境变量的值
- 设置临时（会话级）环境变量
- 设置永久（用户级或系统级）环境变量
- 追加值到现有环境变量（特别适用于PATH变量）
- 友好的彩色输出和错误处理
- 支持多种设置语法（等号或空格分隔）

## 安装方法

### 自动安装

运行以下命令自动安装：

```powershell
# 从GitHub克隆仓库
git clone https://github.com/doulongfei/export-win.git
cd export

# 运行安装脚本
.\Install.ps1
```

### 手动安装

1. 将`Export`文件夹复制到以下任一PowerShell模块路径：

```powershell
# 用户模块路径（推荐）
$HOME\Documents\PowerShell\Modules\Export

# 或系统模块路径（需要管理员权限）
$env:ProgramFiles\PowerShell\Modules\Export
```

2. 在PowerShell配置文件中添加以下行（如果需要）：

```powershell
# 导入模块
Import-Module Export
```

## 卸载方法

### 自动卸载

运行以下命令自动卸载：

```powershell
# 运行卸载脚本
.\Uninstall.ps1
```

卸载脚本将：
- 检测已安装的模块（用户级和系统级）
- 提供卸载选项（仅用户级、仅系统级或全部）
- 删除模块文件
- 从PowerShell配置文件中移除模块导入命令
- 清理相关别名

### 手动卸载

1. 删除模块文件夹：

```powershell
# 删除用户级模块
Remove-Item -Path "$HOME\Documents\PowerShell\Modules\Export" -Recurse -Force

# 删除系统级模块（需要管理员权限）
Remove-Item -Path "$env:ProgramFiles\PowerShell\Modules\Export" -Recurse -Force
```

2. 从PowerShell配置文件中移除导入命令：
   编辑`$PROFILE`文件，删除包含`Import-Module Export`的行。

3. 移除当前会话中的模块：

```powershell
# 移除模块
Remove-Module -Name Export -Force -ErrorAction SilentlyContinue
```

## 使用方法

### 基本用法

```powershell
# 显示所有环境变量
export

# 显示特定变量的值
export PATH

# 设置临时环境变量（当前会话）
export MY_VAR=hello
# 或
export MY_VAR hello

# 永久设置环境变量（用户级别）
export MY_VAR=hello -Permanent -User

# 永久设置环境变量（系统级别，需要管理员权限）
export MY_VAR=hello -Permanent -Machine

# 追加值到现有变量（如PATH）
export PATH="C:\MyTools" -Append -Permanent -User

# 显示帮助信息
export -h
```

### 参数说明

| 参数 | 描述 |
|------|------|
| `-Permanent` | 永久保存环境变量（默认只在当前会话有效） |
| `-User` | 永久保存到用户级别（配合 `-Permanent` 使用） |
| `-Machine` | 永久保存到系统级别（需要管理员权限，配合 `-Permanent` 使用） |
| `-Append` | 追加值到现有变量（主要用于 PATH） |
| `-Help`, `-h` | 显示帮助信息 |

## 别名

该模块提供了两个命令别名：

- `export` - 主命令
- `exp` - 简写别名

## 注意事项

- 不带 `-Permanent` 参数时，变量只在当前 PowerShell 会话中有效
- `-Machine` 参数需要管理员权限
- 使用 `-Append` 时建议同时使用 `-Permanent` 以永久保存

## 许可证

MIT
