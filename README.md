# Slidev Demo

疫情后保险行业趋势分析的 Slidev 演示稿。

## 本地预览

- `npm install`
- `npm run dev`

## 导出可分享静态站点

- `npm run build:share`
- 输出目录是 `dist-relative/`

说明：
- 不要直接双击 `dist-relative/index.html`
- 需要通过本地 HTTP 服务打开，Windows 可双击 `serve-dist.bat`

## 发布到 GitHub Pages

项目已包含 GitHub Pages 自动部署工作流：[.github/workflows/deploy.yml](./.github/workflows/deploy.yml)

你需要做的事：

1. 把仓库推到 GitHub，默认分支使用 `main`
2. 在 GitHub 仓库页面进入 `Settings > Pages`
3. 在 `Build and deployment` 中把 `Source` 设为 `GitHub Actions`
4. 推送代码到 `main` 后，GitHub 会自动构建并发布

说明：
- 普通仓库会发布到 `https://<用户名>.github.io/<仓库名>/`
- 如果仓库名正好是 `<用户名>.github.io`，则会发布到根路径

更多信息见 [Slidev 文档](https://sli.dev/)。
