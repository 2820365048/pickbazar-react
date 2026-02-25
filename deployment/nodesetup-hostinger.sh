#!/bin/sh
# Hostinger VPS 环境安装脚本
# 安装 Node.js 20、Yarn、PM2、zx，供 Pickbazar 部署使用
# 使用前请确保 deployment 已上传到服务器（如 /var/www/pickbazar-react/deployment）
set -e

echo "=========================================="
echo "  Pickbazar - Hostinger VPS 环境安装"
echo "=========================================="

echo ""
echo ">>> 安装 Node.js 20.x ..."
sudo apt-get update
curl -sL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

echo ""
echo ">>> 验证 Node 版本 ..."
node -v
npm -v

echo ""
echo ">>> 安装 Yarn ..."
sudo npm i -g yarn

echo ""
echo ">>> 安装 PM2（进程守护）..."
sudo npm install -g pm2

echo ""
echo ">>> 安装 zx（用于运行 .mjs 部署脚本）..."
sudo npm i -g zx

echo ""
echo "=========================================="
echo "  安装完成"
echo "=========================================="
echo ""
echo "请按顺序执行："
echo "  1. 设置 PM2 开机自启:  sudo pm2 startup systemd"
echo "  2. 配置 Nginx 与域名:  zx /var/www/pickbazar-react/deployment/setenv.mjs"
echo "  3. 启动后端 API:       zx /var/www/pickbazar-react/deployment/backendrun.mjs"
echo "  4. 上传前端并启动:     先在本机运行 frontendbuildscript.mjs，再在服务器运行 frontendrunscript.mjs"
echo ""
echo "若项目不在 /var/www/pickbazar-react，请将上述路径改为你的项目路径。"
echo ""
