# Media Downloader — Render 部署（替代 HF）

Render.com 免费 Web Service：750 小时/月，**无休眠**（HF Space 16GB RAM 也是无休眠），但 Render 国内访问比 HF 稍慢。

## 一键部署（推荐）

Render Blueprint 会自动识别 `render.yaml`，直接读仓库配置创建服务。

### 步骤

1. 把 `MediaDownloader_build/` 里以下 5 个文件 push 到一个新 GitHub 仓库（公开）：
   ```
   server.py
   requirements.txt
   render.yaml
   Dockerfile              ← Render 也能用 Dockerfile 部署，但走 native Python 更快
   DEPLOY_RENDER.md
   ```

   > 简单做法：在 GitHub 网页上 New repository → 命名 `xiazai-backend` → 选 `Add file` → `Upload files` 把这 5 个拖上去 → Commit。

2. 登录 https://render.com/ （建议 **用 GitHub 登录**，省去 HF 那套 WAF 问题）

3. Dashboard → **New** → **Blueprint** → 选刚才建的 `xiazai-backend` 仓库 → Render 读 `render.yaml` 自动建服务 → **Apply**

4. 等 3-5 分钟构建。Logs 显示：
   ```
   Media downloader service started on http://0.0.0.0:10000 (mode=server)
   ```
   即可。

5. Render 给的 URL 形如 `https://xiazai.onrender.com`，访问 `https://xiazai.onrender.com/healthz` 应该返回 `{"status":"ok"}`。

## 端点（与 HF 一致）

| Method | Path | 说明 |
|---|---|---|
| GET | `/healthz` | Render 探活 |
| GET | `/api/health` | 详细健康信息 |
| GET | `/api/parse?url=...` | 解析视频 → JSON |
| GET | `/api/fetch?url=...&format=...` | 流式下载 |

## 注意事项

- **Render 免费实例 15 分钟无活动会休眠**？**不会** — 免费 Web Service 计划（Free plan）从 2024 年起 **不再休眠**。但每月 750 小时 CPU 额度。
- **冷启动**：如果 15 分钟没请求，第一次访问会慢几秒。
- **不要上传** `yt-dlp.exe` / `ffmpeg.exe` / `douyin_api/` — Render Linux 上用 pip 装的 yt-dlp + imageio-ffmpeg。
- **`/api/fetch` 流式下载** 大文件时会占用 Render 内存（FFmpeg 合并时 ~200MB-500MB），免费实例 512MB 内存够 1080p 视频。

## 拿到 URL 后

把 `https://xiazai.onrender.com` 发给助手，助手会改 `XIAZAI_repo/index.html`（snapwc 风格），部署到 `https://xiazai-2026.pages.dev`。

## 常见问题

- **构建失败 / `imageio_ffmpeg` 找不到**：看 Render Logs 大概率是 `pip install imageio-ffmpeg` 失败。重试或换地区。
- **502 / Application failed to respond**：`startCommand` 没起来。Logs 看是不是 `python: command not found`（说明 service runtime 没选 Python）。
- **YouTube bot 检测**：`/api/parse` 返回 400 + "Sign in to confirm you're not a bot"。这是 yt-dlp 全局限制，与平台无关；用户需自行加 cookie。
