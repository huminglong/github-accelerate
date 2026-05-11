#!/usr/bin/env bash
# ================================================
# GitHub 国内 VPS 丝滑访问一键优化脚本（2026最新版）
# 适用于阿里云/腾讯云等大陆机房
# 功能：hosts 多IP + git 镜像 + 自动更新
# ================================================

set -euo pipefail

echo "🚀 开始为国内 VPS 设置 GitHub 丝滑访问..."

# 备份 hosts
cp /etc/hosts /etc/hosts.bak.$(date +%Y%m%d-%H%M%S) 2>/dev/null || true

# 清理旧条目
echo "🧹 清理旧 GitHub hosts..."
sed -i '/#Github Hosts Start/,/#Github Hosts End/d' /etc/hosts 2>/dev/null || true
sed -i '/# GitHub520 Host Start/,/# GitHub520 Host End/d' /etc/hosts 2>/dev/null || true
sed -i '/github.com/d; /raw.githubusercontent.com/d; /avatars/d; /gist.github.com/d; /codeload.github.com/d' /etc/hosts 2>/dev/null || true

# 下载最新 GitHub520 hosts
echo "📥 下载最新 hosts（多IP优化）..."
curl -fsSL https://ghfast.top/https://raw.githubusercontent.com/521xueweihan/GitHub520/master/hosts >> /etc/hosts

# 追加 raw 多IP（你这台阿里云实测最稳）
echo "🔄 添加 raw.githubusercontent.com 多IP..."
cat >> /etc/hosts << 'EOF'
# Multi-IP Raw Fix for Aliyun (2026-05-11)
185.199.108.133 raw.githubusercontent.com
185.199.109.133 raw.githubusercontent.com
185.199.110.133 raw.githubusercontent.com
185.199.111.133 raw.githubusercontent.com
EOF

# 刷新 DNS
echo "🔄 刷新 DNS 缓存..."
systemctl restart nscd 2>/dev/null || true
systemd-resolve --flush-caches 2>/dev/null || true
nscd -K 2>/dev/null || true

# git 全局加速
echo "⚡ 设置 git 镜像加速..."
git config --global url."https://mirror.ghproxy.com/https://github.com/".insteadOf "https://github.com/" || true
git config --global protocol.https.allow always || true

# 设置自动更新 cron
echo "⏰ 设置每周自动更新..."
cat > /etc/cron.d/github-accelerate << 'EOF'
0 3 * * 0 root curl -fsSL https://ghfast.top/https://raw.githubusercontent.com/521xueweihan/GitHub520/master/hosts > /tmp/hosts.tmp 2>/dev/null && \
sed -i '/#Github Hosts Start/,/#Github Hosts End/d' /etc/hosts 2>/dev/null || true && \
sed -i '/# GitHub520 Host Start/,/# GitHub520 Host End/d' /etc/hosts 2>/dev/null || true && \
cat /tmp/hosts.tmp >> /etc/hosts && \
cat >> /etc/hosts << 'EOL'
# Multi-IP Raw Fix for Aliyun (2026-05-11)
185.199.108.133 raw.githubusercontent.com
185.199.109.133 raw.githubusercontent.com
185.199.110.133 raw.githubusercontent.com
185.199.111.133 raw.githubusercontent.com
EOL
systemctl restart nscd 2>/dev/null || true && rm -f /tmp/hosts.tmp
EOF
chmod 644 /etc/cron.d/github-accelerate

# 测试
echo "🧪 测试速度..."
time wget -qO- https://raw.githubusercontent.com/komari-monitor/komari-agent/refs/heads/main/install.sh | wc -c

echo ""
echo "🎉 GitHub 丝滑访问永久配置完成！"
echo "以后直接用原地址即可，无需加任何 proxy！"