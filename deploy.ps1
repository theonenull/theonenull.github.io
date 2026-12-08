# 一键发布博客到 GitHub Pages
# 用法：在 PowerShell 里执行  .\deploy.ps1
# 如果报 SSH 权限错误，检查第 8 行的 HOME 设置

$ErrorActionPreference = "Stop"
# 关键：让 git 找到 C:\Users\<你>\.ssh 下的密钥
$env:HOME = $env:USERPROFILE

Set-Location $PSScriptRoot

Write-Host "==> 清理旧构建" -ForegroundColor Cyan
npx hexo clean

Write-Host "==> 生成静态文件" -ForegroundColor Cyan
npx hexo generate

Write-Host "==> 推送到 GitHub Pages (master 分支)" -ForegroundColor Cyan
npx hexo deploy

Write-Host "==> 备份源码到 source 分支" -ForegroundColor Cyan
git add -A
if (git diff --cached --quiet) {
    Write-Host "（源码无变化，跳过 commit）"
} else {
    $msg = "update: " + (Get-Date -Format "yyyy-MM-dd HH:mm")
    git commit -m $msg
}
git push origin master:source

Write-Host "`n完成！约 1 分钟后访问 https://theonenull.github.io/" -ForegroundColor Green
