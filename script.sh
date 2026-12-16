#!/bin/bash
set -e

export GIT_TERMINAL_PROMPT=0

# 安全克隆：单个第三方仓库失效时仅警告并跳过，不中断整次构建
safe_clone() {
  local target="$1"
  shift
  if ! git clone --depth=1 "$@" "$target"; then
    echo "[WARN] 克隆失败，已自动跳过: $target ($*)"
    rm -rf "$target"
  fi
}

# 1. 添加可用第三方源（已移除无法匿名拉取的 kwrt）
cat >> feeds.conf.default <<'EOF'
src-git small8 https://github.com/kenzok8/small-package.git
src-git nikki https://github.com/nikkinikki-org/OpenWrt-nikki.git;main
src-git istore https://github.com/linkease/istore.git;main
EOF

./scripts/feeds update -a
[ -f feeds/packages/net/mosquitto/Makefile ] && sed -i "s/47d66fc98d9f8714bdc700dfe690dbe80c9fbe93c00a21b04dc61d00e1667b34/dc815cbd9f27db2fa7fcb06390f7ec1d65b5300827f4c1c7402e62ce9cfd5660/g" feeds/packages/net/mosquitto/Makefile

# 2. 安全升级 Golang（拉取成功再替换，失败则保留默认版本）
if git clone --depth=1 -b 27.x https://github.com/sbwml/packages_lang_golang /tmp/golang_new \
   || git clone --depth=1 -b 25.x https://github.com/sbwml/packages_lang_golang /tmp/golang_new; then
  rm -rf feeds/packages/lang/golang
  mv /tmp/golang_new feeds/packages/lang/golang
else
  echo "[WARN] 第三方 Golang 拉取失败，保留 ImmortalWrt 默认 Golang"
  rm -rf /tmp/golang_new
fi

# 3. 克隆独立插件与主题仓库
mkdir -p package/custom
safe_clone package/custom/luci-theme-vantage https://github.com/anothaDev/luci-theme-vantage.git
safe_clone package/custom/luci-app-openlist2 https://github.com/sbwml/luci-app-openlist2.git
safe_clone package/custom/luci-app-mosdns https://github.com/sbwml/luci-app-mosdns.git
safe_clone package/custom/luci-app-lucky https://github.com/gdy666/luci-app-lucky.git
safe_clone package/custom/luci-app-easytier https://github.com/EasyTier/luci-app-easytier.git
safe_clone package/custom/luci-app-run https://github.com/wukongdaily/luci-app-run.git
safe_clone package/custom/luci-app-tailscale-community https://github.com/Tokisaki-Galaxy/luci-app-tailscale-community.git
safe_clone package/custom/luci-app-taskplan https://github.com/sirpdboy/luci-app-taskplan.git
safe_clone package/custom/luci-app-parentcontrol https://github.com/sirpdboy/luci-app-parentcontrol.git
safe_clone package/custom/luci-app-natmapt https://github.com/muink/luci-app-natmapt.git

safe_clone package/custom/luci-theme-maofan https://github.com/huladabang/luci-theme-maofan.git
safe_clone package/custom/luci-theme-footstrap https://github.com/VizzleTF/luci-theme-footstrap.git
safe_clone package/custom/luci-theme-carbon https://github.com/mrjoechen/luci-theme-carbon.git
safe_clone package/custom/luci-theme-7dollar https://github.com/itsmaiGe/luci-theme-7dollar.git
safe_clone package/custom/luci-theme-shadcn https://github.com/eamonxg/luci-theme-shadcn.git
safe_clone package/custom/luci-theme-aurora https://github.com/eamonxg/luci-theme-aurora.git
safe_clone package/custom/luci-theme-liquid https://github.com/zzsj0928/luci-theme-liquid.git
safe_clone package/custom/luci-theme-luxe https://github.com/de-quenx/luci-theme-luxe.git
safe_clone package/custom/luci-theme-fluent -b package https://github.com/LazuliKao/luci-theme-fluent.git
safe_clone package/custom/luci-theme-material3 https://github.com/KawaiiHachimi/luci-theme-material3.git
safe_clone package/custom/luci-theme-kucat https://github.com/sirpdboy/luci-theme-kucat.git

# 4. 清理 small8 中的损坏包与已拉取成功的重名包，并刷新本地索引
rm -rf feeds/small8/sunpanel
rm -rf feeds/small8/luci-app-nikki feeds/small8/nikki feeds/small8/mihomo*
[ -d package/custom/luci-app-openlist2 ] && rm -rf feeds/small8/luci-app-openlist2 feeds/small8/openlist2
[ -d package/custom/luci-app-lucky ] && rm -rf feeds/small8/luci-app-lucky feeds/small8/lucky
[ -d package/custom/luci-app-easytier ] && rm -rf feeds/small8/luci-app-easytier feeds/small8/easytier
[ -d package/custom/luci-app-run ] && rm -rf feeds/small8/luci-app-run
[ -d package/custom/luci-theme-vantage ] && rm -rf feeds/small8/luci-theme-vantage
[ -d package/custom/luci-app-mosdns ] && rm -rf feeds/small8/luci-app-mosdns feeds/small8/mosdns

./scripts/feeds update -i

# 5. 安装 feeds（主源优先，强制覆盖 nikki，再用 small8 和 istore 补缺）
./scripts/feeds install -a
./scripts/feeds install -a -p nikki -f
./scripts/feeds install -a -p small8
./scripts/feeds install -a -p istore
