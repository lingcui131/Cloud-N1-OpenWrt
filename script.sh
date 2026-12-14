#!/bin/bash
set -e

cat >> feeds.conf.default <<'EOF'
src-git kwrt https://github.com/kiddin9/kwrt-packages.git
src-git small8 https://github.com/kenzok8/small-package.git
src-git nikki https://github.com/nikkinikki-org/OpenWrt-nikki.git;main
src-git istore https://github.com/linkease/istore.git;main
EOF

./scripts/feeds update -a

rm -rf feeds/packages/lang/golang
git clone --depth=1 -b 26.x https://github.com/sbwml/packages_lang_golang feeds/packages/lang/golang

rm -rf feeds/kwrt/luci-app-nikki feeds/kwrt/nikki feeds/kwrt/mihomo*
rm -rf feeds/small8/luci-app-nikki feeds/small8/nikki feeds/small8/mihomo*
rm -rf feeds/kwrt/luci-app-openlist2 feeds/kwrt/openlist2 feeds/small8/luci-app-openlist2 feeds/small8/openlist2
rm -rf feeds/kwrt/luci-app-lucky feeds/kwrt/lucky feeds/small8/luci-app-lucky feeds/small8/lucky
rm -rf feeds/kwrt/luci-app-easytier feeds/kwrt/easytier feeds/small8/luci-app-easytier feeds/small8/easytier
rm -rf feeds/kwrt/luci-app-run feeds/small8/luci-app-run
rm -rf feeds/kwrt/luci-theme-vantage feeds/small8/luci-theme-vantage
rm -rf feeds/small8/luci-app-mosdns feeds/small8/mosdns feeds/kwrt/luci-app-mosdns feeds/kwrt/mosdns

mkdir -p package/custom
git clone --depth=1 https://github.com/anothaDev/luci-theme-vantage.git package/custom/luci-theme-vantage
git clone --depth=1 https://github.com/sbwml/luci-app-openlist2.git package/custom/luci-app-openlist2
git clone --depth=1 https://github.com/sbwml/luci-app-mosdns.git package/custom/luci-app-mosdns
git clone --depth=1 https://github.com/gdy666/luci-app-lucky.git package/custom/luci-app-lucky
git clone --depth=1 https://github.com/EasyTier/luci-app-easytier.git package/custom/luci-app-easytier
git clone --depth=1 https://github.com/wukongdaily/luci-app-run.git package/custom/luci-app-run
git clone --depth=1 https://github.com/Tokisaki-Galaxy/luci-app-tailscale-community.git package/custom/luci-app-tailscale-community
git clone --depth=1 https://github.com/sirpdboy/luci-app-taskplan.git package/custom/luci-app-taskplan
git clone --depth=1 https://github.com/sirpdboy/luci-app-parentcontrol.git package/custom/luci-app-parentcontrol
git clone --depth=1 https://github.com/muink/luci-app-natmapt.git package/custom/luci-app-natmapt

git clone --depth=1 https://github.com/huladabang/luci-theme-maofan.git package/custom/luci-theme-maofan
git clone --depth=1 https://github.com/VizzleTF/luci-theme-footstrap.git package/custom/luci-theme-footstrap
git clone --depth=1 https://github.com/mrjoechen/luci-theme-carbon.git package/custom/luci-theme-carbon
git clone --depth=1 https://github.com/itsmaiGe/luci-theme-7dollar.git package/custom/luci-theme-7dollar
git clone --depth=1 https://github.com/eamonxg/luci-theme-shadcn.git package/custom/luci-theme-shadcn
git clone --depth=1 https://github.com/eamonxg/luci-theme-aurora.git package/custom/luci-theme-aurora
git clone --depth=1 https://github.com/zzsj0928/luci-theme-liquid.git package/custom/luci-theme-liquid
git clone --depth=1 https://github.com/de-quenx/luci-theme-luxe.git package/custom/luci-theme-luxe
git clone --depth=1 -b package https://github.com/LazuliKao/luci-theme-fluent.git package/custom/luci-theme-fluent
git clone --depth=1 https://github.com/KawaiiHachimi/luci-theme-material3.git package/custom/luci-theme-material3
git clone --depth=1 https://github.com/sirpdboy/luci-theme-kucat.git package/custom/luci-theme-kucat

./scripts/feeds install -a
./scripts/feeds install -a -p nikki -f
./scripts/feeds install -a -p kwrt
./scripts/feeds install -a -p small8
./scripts/feeds install -a -p istore
