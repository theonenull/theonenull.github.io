# SQT 的博客

基于 **Hexo 8** + **NexT 8** 主题的个人博客，发布在 GitHub Pages：<https://theonenull.github.io/>

## 目录说明

| 路径 | 作用 |
| --- | --- |
| `source/_posts/` | 文章（Markdown），**你主要改这里** |
| `source/about/index.md` | 关于页 |
| `source/tags/`、`source/categories/` | 标签页、分类页（自动汇总） |
| `_config.yml` | 站点配置：标题、作者、网址、部署 |
| `_config.next.yml` | 主题配置：菜单、配色、搜索、代码块 |
| `scaffolds/post.md` | 新建文章的模板 |
| `deploy.ps1` | 一键发布脚本 |
| `themes/` | 空（主题装在 node_modules 里） |

## 写一篇新文章

```powershell
npx hexo new "文章标题"
```

会在 `source/_posts/` 生成 `文章标题.md`，编辑它：

```markdown
---
title: 文章标题
date: 2026-12-07 17:00:00
categories:
  - 随笔
tags:
  - 标签1
  - 标签2
---

正文……
```

## 本地预览

```powershell
npx hexo server
```

打开 <http://localhost:4000>，改文件会自动刷新。

## 发布上线

```powershell
.\deploy.ps1
```

脚本做三件事：清理构建 → 生成 → 推到 GitHub Pages（`master` 分支），最后把源码备份到 `source` 分支。

> 如果你习惯 Git Bash，等价命令是：
> ```bash
> export HOME=$USERPROFILE
> npx hexo clean && npx hexo generate && npx hexo deploy
> git add -A && git commit -m "update" && git push origin master:source
> ```

## 仓库结构

- `master` 分支 = 编译后的网站（GitHub Pages 从这里发布）
- `source` 分支 = 博客源码（备份用，换电脑时 clone 这个分支）

## 想改的外观

- 站点标题/副标题/描述/作者：`_config.yml` 顶部的 `title`、`subtitle`、`description`、`author`
- 主题风格（mist / muse / pisces / gemini）：`_config.next.yml` 的 `scheme`
- 菜单、深色模式、代码高亮、目录：`_config.next.yml`
- 头像：把图片放到 `source/images/`，在 `_config.next.yml` 加 `avatar: /images/xxx.png`

## 已知信息

- Node 版本：v25.2.1，包管理器用的 pnpm
- 主题和部署插件在 `package.json` 的 dependencies 里，换机器后先 `pnpm install`
- 依赖已改为本地加载（font-awesome、animate.css、search.js），不依赖 cdnjs，国内访问更快
