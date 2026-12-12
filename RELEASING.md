# 发布流程

所有发布都在本地完成，不再依赖 GitHub Actions。

## 发布

```bash
scripts/release --check
scripts/release 1.18.0 --dry-run
scripts/release 1.18.0
```

版本来源：`frontend/package.json` 与 `frontend/package-lock.json`。版本不一致时：

```bash
scripts/release 1.18.0 --bump
```

## 脚本步骤

1. 预检工作区、分支、远端同步、tag 和工具链。
2. 构建前端并写入 `backend/cmd/server/web`。
3. 执行 gofmt、后端 build/vet/test、前端单测和浏览器回归测试。
4. 提交版本和嵌入资源变化（`chore(release): vX.Y.Z`）。
5. 交叉编译 7 个平台，生成归档和每个资产的 `.sha256`。
6. 推送 Docker 镜像 `chenbin3625/opensync`（amd64/arm64/armv7）。
7. 生成 `SHA256SUMS`、`release-manifest.json`、`RELEASE_NOTES.md`。
8. 打 tag、推送、创建 draft release、校验资产后正式发布。

浏览器回归测试需要先执行一次：

```bash
npx --prefix frontend playwright install chromium
```

## 产物

- `opensync_<version>_linux-{amd64,arm64,armv7}.tar.gz`
- `opensync_<version>_darwin-{amd64,arm64}.tar.gz`
- `opensync_<version>_windows-{amd64,arm64}.zip`
- 每个归档的 `.sha256`
- `SHA256SUMS`、`release-manifest.json`、`RELEASE_NOTES.md`

镜像标签：`vX.Y.Z`、`X.Y`、`latest`（仅稳定版）、`sha-<短提交>`。

## 常用选项

```bash
scripts/release 1.18.0 --build-only --skip-tests --skip-docker
scripts/release 1.18.0 --skip-docker
scripts/release 1.18.0 --resume
```

已发布版本不可覆盖或删除；失败时发新的补丁版本。
