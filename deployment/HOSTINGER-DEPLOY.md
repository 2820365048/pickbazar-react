# Pickbazar React 部署到 Hostinger 指南

本文说明如何将本项目在 **Hostinger** 上托管并运行。Hostinger 提供两种适合本项目的部署方式：**VPS** 与 **托管 Node.js（Business/Cloud 方案）**。

---

## 一、方案选择

| 方案 | 适用场景 | 需要 |
|------|----------|------|
| **Hostinger VPS** | 完整部署：商城 + 管理后台 + API 同机、同域名，与现有脚本最接近 | VPS 套餐、SSH、域名已解析到 VPS IP |
| **托管 Node.js** | 仅部署前端或单应用，或希望用 Hostinger 自动构建 | Business/Cloud 套餐，可接受多子域名或多次部署 |

本项目包含 **3 个需常驻进程**：
- **API**：REST（默认 5000）或 GraphQL（默认 4000）
- **Shop 前台**：Next.js（默认 3000）
- **Admin 后台**：Next.js（REST 3002 / GraphQL 3004）

因此**推荐使用 Hostinger VPS**，可以在一台机上用 Nginx + PM2 跑齐所有服务；托管 Node.js 适合只跑其中一个应用或拆成多个“网站”部署。

---

## 二、方案 A：Hostinger VPS 部署（推荐）

### 2.1 前提

- 已购买 **Hostinger VPS**（如 KVM1：4GB RAM、50GB 磁盘）。
- 已在 hPanel 中获取 **SSH 用户名、IP、root 密码**，并能用 SSH 登录。
- 域名已添加 **A 记录** 指向 VPS 的 IP（或暂时用 IP 访问测试）。

### 2.2 在 VPS 上安装环境（首次）

SSH 登录到 VPS 后执行。本项目提供了 Hostinger 适配脚本，使用 **Node 20**（Hostinger 常用且 LTS）：

```bash
# 上传并解压 deployment 后，在服务器上执行：
bash /var/www/pickbazar-react/deployment/nodesetup-hostinger.sh
```

若你未使用 `/var/www/pickbazar-react`，可先创建目录并放入 `deployment` 再执行上述脚本。脚本会安装：

- Node.js 20.x
- Yarn、PM2、zx

完成后按提示执行：

```bash
sudo pm2 startup systemd
```

### 2.3 部署流程概览

与 [README.md](./README.md) 一致，顺序为：

1. **本地上传 API + 部署包到 VPS**（使用 `deployment.sh` 或手动 SCP）。
2. **在 VPS 上**：运行 `nodesetup-hostinger.sh`（仅首次）→ `zx deployment/setenv.mjs`（Nginx + 域名 + SSL）→ `zx deployment/backendrun.mjs`（选 REST 或 GraphQL 并启动 API）→ `zx deployment/frontendrunscript.mjs`（启动 Shop + Admin）。

**注意**：前端需先在**本地**构建并上传，再在服务器上解压并运行 `frontendrunscript.mjs`（见 README 中的「Frontend build script」与「Frontend run script」）。

### 2.4 项目路径说明

当前脚本默认使用 **`/var/www/pickbazar-react`**。若 Hostinger VPS 你希望改用其他路径（例如 `/home/ubuntu/pickbazar-react`）：

1. 在 `deployment.sh`、`frontendbuildscript.mjs`、`frontendrunscript.mjs`、`backendrun.mjs` 中把 `/var/www/pickbazar-react` 全部替换为你的路径。
2. 在 `setenv.mjs` 中 Nginx 仅做反向代理，不依赖该路径；PM2 启动命令中的路径需与上面一致。

### 2.5 端口与 Nginx

- REST：API `5000`，Shop `3000`，Admin `3002`。
- GraphQL：API `4000`，Shop `3000`，Admin `3004`。

`setenv.mjs` 会生成 Nginx 配置：`/` → Shop，`/admin` → Admin，`/api` 或 `/graphql` → API，并引导配置 Let’s Encrypt HTTPS。

---

## 三、方案 B：Hostinger 托管 Node.js（Business/Cloud）

适用于 **Business 或 Cloud（Cloud Startup 等）** 套餐，且可接受**多个“网站”**（如主站、后台、API 分开）。

### 3.1 限制与思路

- 每个「Node.js Web App」一般对应**一个**应用、一个构建命令、一个启动命令。
- 本项目有 **Shop、Admin、API** 三个应用，可拆成 3 个 Node 应用部署，例如：
  - **网站 1**：Shop（Next.js）
  - **网站 2**：Admin（Next.js，可绑定子域名如 `admin.你的域名.com`）
  - **网站 3**：API（NestJS REST 或 GraphQL，可绑定 `api.你的域名.com`）

### 3.2 通过 GitHub 部署（推荐）

1. 将代码推送到 **GitHub** 仓库。
2. 在 **hPanel → Websites → Add Website → Node.js Apps**，选择 **Import Git Repository**，授权并选择该仓库。
3. 对 **每个应用** 新建一个「网站」，在构建设置中指定：
   - **Shop**
     - Root/工作目录：`shop`（若 hPanel 支持）
     - Build：`yarn install && yarn build`（REST 用 `yarn build:rest`，GraphQL 用 `yarn codegen && yarn build`，需在对应目录下或通过 monorepo 根命令）
     - 运行：`yarn start` 或 `npm start`（需在 `shop` 目录或根目录用 workspace 命令）
   - **Admin**：同理，目录选 `admin/rest` 或 `admin/graphql`，对应 build/start。
   - **API**：目录选 `api/rest` 或 `api/graphql`，Build：`yarn && yarn build`，Start：`yarn start:prod` 或 `node dist/main`。

具体选项以 hPanel 当前界面为准（如是否有 “Root directory”“Build command”“Start command”）。

### 3.3 环境变量

在 hPanel 每个 Node 应用的「环境变量」中配置：

- **Shop**：`FRAMEWORK_PROVIDER=rest` 或 `graphql`，`NEXT_PUBLIC_REST_API_ENDPOINT` 或 `NEXT_PUBLIC_GRAPHQL_API_ENDPOINT` 指向你的 **API 域名**（如 `https://api.你的域名.com` 或 `https://api.你的域名.com/graphql`）。
- **Admin**：同上，对应 REST 或 GraphQL 的 API 地址。
- **API**：如需 Stripe、PayPal 等，在 API 应用中配置相应变量。

### 3.4 域名与 HTTPS

- 部署完成后，每个应用会有一个临时域名。
- 在 hPanel 中可将主域名、`admin.xxx`、`api.xxx` 分别绑定到这三个 Node 应用，并启用 Hostinger 提供的 SSL。

---

## 四、简要对比与建议

| 项目 | VPS 方案 | 托管 Node.js 方案 |
|------|----------|-------------------|
| 成本 | 按 VPS 套餐 | Business/Cloud 套餐 |
| 运维 | 需自己装 Node/PM2/Nginx | 无需管进程与 Nginx |
| 架构 | 单机多进程、单域名多路径 | 多应用、多子域名更自然 |
| 脚本 | 可直接用本项目 `deployment/` 脚本 | 需按 hPanel 的 Build/Start 自行适配 |

若你希望**最少改动、一次跑满 Shop + Admin + API**，并交给 Hostinger 托管运行，**优先使用 Hostinger VPS + 本文「方案 A」**；若只有 Business 共享主机且不想管服务器，再考虑方案 B 拆成 3 个 Node 应用部署。

---

## 五、故障排查

- **502 Bad Gateway**：检查 PM2 中对应服务是否在运行（`pm2 list`），以及 Nginx 中 `proxy_pass` 的端口是否与 PM2 一致。
- **API 请求跨域或 404**：确认前端 `.env` 中 `NEXT_PUBLIC_*_API_ENDPOINT` 与 Nginx 中 `/api` 或 `/graphql` 的域名、路径一致。
- **Hostinger 托管构建失败**：查看 hPanel 中该应用的构建日志，确认 Root directory、Build/Start 命令与 Node 版本（18/20/22）正确。

如有具体报错或 Hostinger 界面截图，可据此进一步排查。
