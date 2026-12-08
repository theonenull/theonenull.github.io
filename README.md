# SQT 的博客

基于 **Hexo 8** + **Butterfly 5** 主题的个人博客，发布在 GitHub Pages：<https://theonenull.github.io/>

## 目录说明

| 路径 | 作用 |
| --- | --- |
| `source/_posts/` | 文章（Markdown），**你主要改这里** |
| `source/about/index.md` | 关于页 |
| `source/tags/`、`source/categories/` | 标签页、分类页（自动汇总） |
| `source/img/` | 站内图片：`banner.svg` 首页大图、`avatar.svg` 头像 |
| `_config.yml` | 站点配置：标题、作者、网址、部署 |
| `_config.butterfly.yml` | 主题配置：菜单、配色、封面、侧栏、搜索、代码块 |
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
- 菜单：`_config.butterfly.yml` 的 `menu`
- 首页大图、头像：换成 `source/img/banner.svg`、`source/img/avatar.svg`（或改 `default_top_img` / `avatar` 的路径）
- 首屏打字机文字：`_config.butterfly.yml` 的 `subtitle`
- 侧栏卡片：`aside` 段（个人资料、公告、最近文章、分类、标签、归档）
- 深色模式、代码块、搜索：`_config.butterfly.yml` 对应段

## 已知信息

- Node 版本：v25.2.1，包管理器用的 pnpm
- 主题和部署插件在 `package.json` 的 dependencies 里，换机器后先 `pnpm install`
- 主题是 `hexo-theme-butterfly@5.7.3`，配 `hexo-renderer-pug`、`hexo-wordcount`、`hexo-butterfly-extjs`
- 所有静态资源本地加载（`CDN.third_party_provider: local`），不依赖 cdnjs，国内访问更快
- `package.json` 里还留着 `hexo-theme-next`，已不再使用，可随时 `pnpm remove hexo-theme-next`
