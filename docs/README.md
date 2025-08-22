# Export PowerShell模块 - GitHub Pages文档

这个目录包含Export PowerShell模块的GitHub Pages文档网站。

## 文档结构

- `index.html` - 主页
- `installation.html` - 安装指南
- `usage.html` - 使用方法
- `css/style.css` - 样式表
- `_config.yml` - GitHub Pages配置

## 本地预览

要在本地预览这些文档，您可以使用以下方法：

1. 使用Python的HTTP服务器（如果已安装Python）：

```powershell
cd docs
python -m http.server
```

然后在浏览器中访问 `http://localhost:8000`

2. 或者使用Visual Studio Code的Live Server扩展

## 部署

这些文档会自动部署到GitHub Pages。当更改推送到仓库后，GitHub会自动构建并发布网站。

## 贡献

如果您想改进这些文档，请随时提交Pull Request。

## 许可证

与主项目相同，这些文档基于MIT许可证开源。
