#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#


# 切换ramips内核为 5.10
# sed -i 's/5.4/5.10/g' ./target/linux/ramips/Makefile

# 切换x86内核为 5.10
# sed -i 's/5.4/5.10/g' ./target/linux/x86/Makefile

# 修复核心及添加温度显示
# sed -i 's|pcdata(boardinfo.system or "?")|luci.sys.exec("uname -m") or "?"|g' feeds/luci/modules/luci-mod-admin-full/luasrc/view/admin_status/index.htm
# sed -i 's/or "1"%>/or "1"%> ( <%=luci.sys.exec("expr `cat \/sys\/class\/thermal\/thermal_zone0\/temp` \/ 1000") or "?"%> \&#8451; ) /g' feeds/luci/modules/luci-mod-admin-full/luasrc/view/admin_status/index.htm

sed -i 's/invalid/# invalid/g' package/network/services/samba36/files/smb.conf.template

modelmark_os=R$(TZ=Asia/Shanghai date +%Y-%m-%d -d +"5"hours)_by_Zed-7nian
modelmark_os_lower=r$(TZ=Asia/Shanghai date +%Y-%m-%d -d +"5"hours)_by_zed-7nian

# 修改版本号-webui
# Modify openwrt_release
echo "sed -i '/DISTRIB_RELEASE/d' /etc/openwrt_release" >> /tmp/release

echo "echo \"DISTRIB_RELEASE='R24.5.5'\" >> /etc/openwrt_release" >> /tmp/release
# echo "echo \"DISTRIB_REVISION='R24.5.5'\" >> /etc/openwrt_release" >> /tmp/release

echo "sed -i '/DISTRIB_DESCRIPTION/d' /etc/openwrt_release" >> /tmp/release
echo "echo \"DISTRIB_DESCRIPTION='OP-ImmortalWRT '\" >> /etc/openwrt_release" >> /tmp/release

# Modify os_release
# echo "sed -i '/OPENWRT_RELEASE/d' /etc/os-release" >> /tmp/release
# echo "echo \"OPENWRT_RELEASE='OP-ImmortalWRT '\" >> /etc/os-release" >> /tmp/release
echo "echo 'OPENWRT_RELEASE=\"OP-ImmortalWRT \"' >> /etc/os-release" >> /tmp/release
echo "sed -i \"s/VERSION=\\\".*\\\"/VERSION=\\\"$modelmark_os\\\"/g\" /etc/os-release" >> /tmp/release
echo "sed -i \"s/PRETTY_NAME=\\\".*\\\"/PRETTY_NAME=\\\"ImmortalWrt $modelmark_os\\\"/g\" /etc/os-release" >> /tmp/release
echo "sed -i \"s/VERSION_ID=\\\".*\\\"/VERSION_ID=\\\"$modelmark_os_lower\\\"/g\" /etc/os-release" >> /tmp/release
## Change Links
echo "sed -i 's|https://immortalwrt.org/|https://7nian.top/|g' /etc/os-release" >> /tmp/release
echo "sed -i 's|https://github.com/immortalwrt/immortalwrt|https://github.com/xylz0928/Openwrt-Make|g' /etc/os-release" >> /tmp/release
echo "sed -i 's|/discussions|/actions|g' /etc/os-release" >> /tmp/release
echo "exit 0" >> /tmp/release

sed -i '/exit 0/d' ./package/emortal/default-settings/files/99-default-settings
cat /tmp/release >> ./package/emortal/default-settings/files/99-default-settings


modelmark=R`TZ=Asia/Shanghai date +%Y-%m-%d -d +"5"hours`' by Zed-7nian'

sed -i "s/DISTRIB_RELEASE='R[0-9]*\.[0-9]*\.[0-9]*/DISTRIB_RELEASE='$modelmark/g" ./package/emortal/default-settings/files/99-default-settings
# sed -i "s/DISTRIB_RELEASE='R[0-9]*\.[0-9]*\.[0-9]*/DISTRIB_REVISION='$modelmark/g" ./package/emortal/default-settings/files/99-default-settings

sed -i "s/OP-ImmortalWRT /OP-ImmortalWRT $modelmark/g" ./package/emortal/default-settings/files/99-default-settings
# sed -i 's/$(VERSION_DIST_SANITIZED)/$(VERSION_DIST_SANITIZED)-${modelmark}/g' include/image.mk
# sed -i 's/$(VERSION_DIST_SANITIZED)/$(VERSION_DIST_SANITIZED)-$(shell TZ=UTC-8 date +%Y.%m.%d)_By_Zed-7nian/g' include/image.mk
# echo "DISTRIB_REVISION='${modelmark}'" > ./package/base-files/files/etc/openwrt_release
# sed -i "s/DISTRIB_REVISION='/DISTRIB_REVISION='$(TZ=UTC-8 date +%Y-%m-%d) by Zed-7nian /g" ./package/base-files/files/etc/openwrt_release

# 修改tty banner
echo " -----------------------------------------------------" >> /tmp/mark
echo "      █      █  ▚           ▟               █         " >> /tmp/mark
echo "     █████   █      █████████     █        █████████  " >> /tmp/mark
echo "    █ ▃ ██ ██████   ██            █        █   ██     " >> /tmp/mark
echo "  ██ ▃ ██   █ █     █████████     ██████ ██ ████████  " >> /tmp/mark
echo "     ██    █   █    █ ██████  ███▟          █  ██     " >> /tmp/mark
echo "   ██     █     ██  █ █    █      █         █  ██     " >> /tmp/mark
echo "    ▞  ▚   ▚   ▚    █ █    █      █   █  ████████████ " >> /tmp/mark
echo "  ▞▞▞  ▚▚▚ ▚▚▚ ▚▚▚ ▟  ██████      █████        ██     " >> /tmp/mark
echo "                                               ██     " >> /tmp/mark
echo " -----------------------------------------------------" >> /tmp/mark
echo "     ▪  • ▌ ▄ ·. • ▌ ▄ ·.       ▄▄▄  ▄▄▄▄▄ ▄▄▄· ▄▄▌   " >> /tmp/mark
echo "     ██ ·██ ▐███▪·██ ▐███▪▪     ▀▄ █·•██  ▐█ ▀█ ██•   " >> /tmp/mark
echo "     ▐█·▐█ ▌▐▌▐█·▐█ ▌▐▌▐█· ▄█▀▄ ▐▀▀▄  ▐█.▪▄█▀▀█ ██▪   " >> /tmp/mark
echo "     ▐█▌██ ██▌▐█▌██ ██▌▐█▌▐█▌.▐▌▐█•█▌ ▐█▌·▐█ ▪▐▌▐█▌▐▌ " >> /tmp/mark
echo "     ▀▀▀▀▀  █▪▀▀▀▀▀  █▪▀▀▀ ▀█▄▀▪.▀  ▀ ▀▀▀  ▀  ▀ .▀▀▀  " >> /tmp/mark
echo "              ImmortalWrt-798x-24.10 from PadavanOnly " >> /tmp/mark
echo " -----------------------------------------------------" >> /tmp/mark
# echo "  %D %V, %C                                           " >> /tmp/mark
echo "  timestamp                                           " >> /tmp/mark
echo " -----------------------------------------------------" >> /tmp/mark



# sed -i '1,5d' ./package/base-files/files/etc/banner
# sed -i '1r /tmp/mark' ./package/base-files/files/etc/banner

> ./files/etc/banner
cat /tmp/mark >> ./files/etc/banner

> ./package/base-files/files/etc/banner
cat /tmp/mark >> ./package/base-files/files/etc/banner

# 修改版本号-tty
sed -i "s/timestamp/Built on '$(TZ=Asia/Shanghai date +%Y-%m-%d -d +"5"hours)' by Zed-7nian/g" ./package/base-files/files/etc/banner
sed -i "s/timestamp/Built on '$(TZ=Asia/Shanghai date +%Y-%m-%d -d +"5"hours)' by Zed-7nian/g" ./files/etc/banner
# echo ' Built on '$(TZ=UTC-8 date +%Y-%m-%d)' by Zed-7nian' >> ./package/base-files/files/etc/banner
# echo ' -----------------------------------------------------' >> ./package/base-files/files/etc/banner

# Modify index 
#sed -i 's|https://github.com/sirpdboy/openwrt/actions|https://github.com/xylz0928/Openwrt-Make/actions|g' ./package/diy/autocore/files/x86/index.htm
#sed -i 's|https://github.com/sirpdboy/openwrt18.06/issues|https://github.com/xylz0928/Openwrt-Make/issues|g' ./package/diy/autocore/files/x86/index.htm
#sed -i 's|固件TG聊天群|作者网站首页|g' ./package/diy/autocore/files/x86/index.htm
#sed -i 's|https://t.me/joinchat/AAAAAEpRF88NfOK5vBXGBQ|https://7ze.top|g' ./package/diy/autocore/files/x86/index.htm

# Add Zargon Theme
# git clone --depth 1 https://github.com/zzsj0928/luci-theme-zargon package/luci-theme-zargon

# Add Liquid Theme（唯一内置主题）
git clone --depth 1 https://github.com/zzsj0928/luci-theme-liquid package/luci-theme-liquid

# 默认主题改为 liquid，且镜像不再内置任何其他主题：
# 1) 本配置的 LuCI 由 luci-nginx 集合引入，该集合依赖 luci-theme-bootstrap
#    （luci-light 同样依赖）—— 从各 collection 依赖中移除该 token，
#    主题依赖闭包里就只剩 liquid；
# 2) luci-base 出厂 /etc/config/luci 的 mediaurlbase 默认 /luci-static/bootstrap，
#    直接改写为 /luci-static/liquid，使首启默认即为 liquid
#    （主题包自带的 etc/uci-defaults/30_luci-theme-liquid 也会兜底设置同一值）。
#    原先的 sed 's/bootstrap/liquid/g' collections/luci/Makefile 已失效：
#    上游该集合改依赖 luci-light 后文件内不再出现 bootstrap 字样。
sed -i '/^[[:space:]]*+luci-theme-bootstrap[[:space:]]*\\$/d; s/[[:space:]]*+luci-theme-bootstrap//g' feeds/luci/collections/*/Makefile
sed -i 's|/luci-static/bootstrap|/luci-static/liquid|g' feeds/luci/modules/luci-base/root/etc/config/luci

# svn co https://github.com/xylz0928/luci-mod/trunk/feeds/luci/modules/luci-base/htdocs/luci-static/resources/icons ./package/lucimod
mkdir package/lucimod
cd package/lucimod
git init
git remote add -f origin https://github.com/xylz0928/luci-mod
git config core.sparseCheckout true
echo "feeds/luci/modules/luci-base/htdocs/luci-static/resources/icons" >> .git/info/sparse-checkout
git pull origin immortalwrt-24.10
cd ../../

mv package/lucimod/feeds/luci/modules/luci-base/htdocs/luci-static/resources/icons/* feeds/luci/modules/luci-base/htdocs/luci-static/resources/icons/

# Modify default Hostname
sed -i 's/ImmortalWrt/Z-ImmortalWrt/g' package/base-files/files/bin/config_generate

# Re-enable SFE for 5.10
# sed -i 's/@!LINUX_5_10 //g' package/lean/luci-app-sfe/Makefile

# BEGIN temporary tuic-client Rust compatibility
# 临时兼容上游 tuic-client 1.0.0：源码没有 Cargo.lock，cargo install --locked
# 仍会重新解析依赖，可能选中要求 Rust 1.95 的 lock_api/parking_lot 系列。
# 在 rust/host 就绪后的编译阶段，用 fallback 优先选择符合源码 rust-version（1.65.0）
# 的依赖并生成 workspace 锁文件，再锁定构建；不更改源码声明或全局 Rust 配置。
# 每次重新生成锁文件，避免沿用先前失败构建的不兼容依赖。fallback 不是强制版本上限，
# 若依赖范围内没有兼容版本，仍需由编译器检查；该选项要求 Cargo >= 1.84。
# 此处不是固定依赖版本；上游提供兼容 Cargo.lock 或等效解析修复后，可整体注释掉
# BEGIN/END 之间的兼容块停用，并重新更新 feeds 恢复原始包 Makefile。
python3 - <<'PY_TUIC_COMPAT' || exit 1
from pathlib import Path
import re

package = Path('feeds/packages/net/tuic-client')
makefile = package / 'Makefile'
text = makefile.read_text()
marker = '# tuic-client Rust compatibility (temporary)'
anchor = '$(eval $(call RustBinPackage,tuic-client))'
block = r'''# tuic-client Rust compatibility (temporary)
CARGO_PKG_ARGS := $(filter-out --locked,$(CARGO_PKG_ARGS)) --locked

define Build/Compile
	+cd "$(PKG_BUILD_DIR)/.." && $(CARGO_PKG_VARS) cargo generate-lockfile --config 'resolver.incompatible-rust-versions="fallback"'
	test -s "$(PKG_BUILD_DIR)/../Cargo.lock"
	$(call Build/Compile/Cargo)
endef

'''
if marker not in text:
    if (not re.search(r'^PKG_VERSION\s*:=\s*1\.0\.0\s*$', text, re.M)
            or text.count(anchor) != 1
            or re.search(r'^(?:define\s+Build/Compile|Build/Compile\s*[:+?]?=)', text, re.M)
            or 'include ../../lang/rust/rust-package.mk' not in text
            or 'PKG_BUILD_DIR:=$(BUILD_DIR)/$(PKG_NAME)-$(PKG_VERSION)/$(PKG_NAME)' not in text):
        raise SystemExit('tuic-client layout changed; review temporary Rust compatibility block')
    updated = text.replace(anchor, block + anchor)
elif block in text:
    updated = text
else:
    raise SystemExit('tuic-client compatibility block changed; review before replacing')

makefile.write_text(updated)
print('tuic-client: enabled Rust-compatible workspace lock generation')
PY_TUIC_COMPAT
# END temporary tuic-client Rust compatibility

# Add ServerChan
# git clone https://github.com/tty228/luci-app-serverchan.git feeds/luci/applications/luci-app-serverchan
# git clone https://github.com/tty228/luci-app-serverchan.git package/luci-app-serverchan

#### git clone https://github.com/tty228/luci-app-wechatpush.git package/luci-app-wechatpush

# Dependencies
# git clone https://github.com/brvphoenix/wrtbwmon package/wrtbwmon
git clone https://github.com/brvphoenix/luci-app-wrtbwmon package/luci-app-wrtbwmon

# Add DDNS-Aliyun
git clone https://github.com/sensec/ddns-scripts_aliyun package/ddns-scripts_aliyun

# Add Onliner
# git clone https://github.com/rufengsuixing/luci-app-onliner.git feeds/luci/applications/luci-app-onliner
git clone https://github.com/rufengsuixing/luci-app-onliner.git package/luci-app-onliner

# Add OpenAppFilter
# git clone https://github.com/destan19/OpenAppFilter.git package/OpenAppFilter

# Add Dockerman
# git clone https://github.com/lisaac/luci-app-dockerman package/luci-app-dockerman

# remove lede linked luci-app-pushbot
# rm -rf ./package/lean/luci-app-pushbot
rm -rf ./feeds/luci/applications/luci-app-pushbot
# Add PushBot
git clone https://github.com/zzsj0928/luci-app-pushbot package/luci-app-pushbot
# git clone https://github.com/zzsj0928/pushbot-bark-crypto package/pushbot-bark-crypto   # 可选：Bark 加密组件，需要加密编译时取消本行注释
git clone https://github.com/brvphoenix/wrtbwmon package/wrtbwmon

# Add Hello World VSSR
# svn co https://github.com/jerrykuku/luci-app-vssr/trunk/  package/diy/luci-app-vssr
# svn co https://github.com/siropboy/luci-app-vssr-plus/trunk/luci-app-vssr-plus package/new/luci-app-vssr-plus
# svn co https://github.com/ysx88/openwrt-packages/trunk/luci-app-vssr package/luci-app-vssr

# git clone https://github.com/OpenWrt-Actions/luci-app-vssr.git package/luci-app-vssr
# git clone https://github.com/op4packages/pdnsd-alt package/pdnsd-alt

# Add Hello World SSR Plus+
# git clone -b main https://github.com/fw876/helloworld.git package/helloworld

# git lua-maxminddb 依赖
# git clone https://github.com/jerrykuku/lua-maxminddb.git package/lean/lua-maxminddb

# git clone https://github.com/jerrykuku/luci-app-vssr.git package/lean/luci-app-vssr

## Add Passwall
## Dependencies
# rm -rf feeds/packages/net/{xray-core,v2ray-geodata,sing-box,chinadns-ng,dns2socks,hysteria,ipt2socks,microsocks,naiveproxy,shadowsocks-libev,shadowsocks-rust,shadowsocksr-libev,simple-obfs,tcping,trojan-plus,tuic-client,v2ray-plugin,xray-plugin,geoview,shadow-tls}
# git clone https://github.com/Openwrt-Passwall/openwrt-passwall-packages package/passwall-packages
## git clone https://github.com/xiaorouji/openwrt-passwall-packages package/openwrt-passwall-packages

## Passwall
# rm -rf feeds/luci/applications/luci-app-passwall
# git clone https://github.com/Openwrt-Passwall/openwrt-passwall package/passwall-luci
## git clone https://github.com/xiaorouji/openwrt-passwall package/openwrt-passwall
## Passwall2
## git clone https://github.com/xiaorouji/openwrt-passwall2 package/luci-app-passwall2
## svn co https://github.com/xiaorouji/openwrt-passwall2/trunk/luci-app-passwall2 ./package/luci-app-passwall2
## chmod -R 755 ./package/luci-app-passwall2/*
## rm -rf ./package/openwrt-passwall/v2ray-*
## rm -rf ./package/openwrt-passwall/xray-*
## https://github.com/xiaorouji/openwrt-passwall/tree/luci/luci-app-passwall
## rm -rf ./package/lean/dns2socks
## rm -rf ./package/lean/ipt2socks
## rm -rf ./package/lean/kcptun
## rm -rf ./package/lean/microsocks
## rm -rf ./package/lean/shadowsocksr-libev
## rm -rf ./package/lean/simple-obfs
## rm -rf ./package/lean/tcping
## rm -rf ./package/lean/trojan
## rm -rf ./package/lean/v2ray
## rm -rf ./package/lean/v2ray-plugin
## rm -rf ./package/openwrt-passwall/naiveproxy
## rm -rf ./package/openwrt-passwall/tcping
## rm -rf ./package/openwrt-passwall/xray-core
## rm -rf ./package/openwrt-passwall/v2ray
## rm -rf ./package/openwrt-passwall/v2ray-plugin
## rm -rf ./feeds/helloworld/naiveproxy
## rm -rf ./feeds/helloworld/tcping
## rm -rf ./feeds/helloworld/xray-core
## rm -rf ./package/feeds/packages/{xray-core,v2ray-geodata,sing-box,chinadns-ng,dns2socks,hysteria,ipt2socks,microsocks,naiveproxy,shadowsocks-libev,shadowsocks-rust,shadowsocksr-libev,simple-obfs,tcping,trojan-plus,tuic-client,v2ray-plugin,xray-plugin,geoview,shadow-tls}

# Add ADGuardHome
# git clone https://github.com/rufengsuixing/luci-app-adguardhome package/luci-app-adguardhome
# svn co https://github.com/sirpdboy/sirpdboy-package/trunk/luci-app-adguardhome ./package/luci-app-adguardhome
# chmod -R 755 ./package/luci-app-adguardhome/*
# mkdir package/luci-app-adguardhome
# cd package/luci-app-adguardhome
# git init
# git remote add -f origin https://github.com/sirpdboy/sirpdboy-package
# git config core.sparseCheckout true
# echo "luci-app-adguardhome" >> .git/info/sparse-checkout
# git pull origin main
# cd ../../
git clone https://github.com/xiaoxiao29/luci-app-adguardhome package/luci-app-adguardhome

#svn co https://github.com/sirpdboy/sirpdboy-package/trunk/adguardhome ./package/adguardhome
# sed -i 's/        /   /g' ./package/adguardhome/Makefile
#chmod -R 755 ./package/adguardhome/*
# mkdir package/adguardhome
# cd package/adguardhome
# git init
# git remote add -f origin https://github.com/sirpdboy/sirpdboy-package
# git config core.sparseCheckout true
# echo "adguardhome" >> .git/info/sparse-checkout
# git pull origin main
# cd ../../

# Add WOL Plus
# svn co https://github.com/sundaqiang/openwrt-packages/trunk/luci-app-wolplus ./package/luci-app-wolplus
# chmod -R 755 ./package/luci-app-wolplus/*
mkdir package/luci-app-wolplus
cd package/luci-app-wolplus
git init
git remote add -f origin https://github.com/sundaqiang/openwrt-packages
git config core.sparseCheckout true
echo "luci-app-wolplus" >> .git/info/sparse-checkout
git pull origin master
cd ../../

# Add KoolProxyR Plus+
# git clone https://github.com/jefferymvp/luci-app-koolproxyR package/luci-app-koolproxyR
# svn co https://github.com/sirpdboy/sirpdboy-package/trunk/luci-app-koolproxyR ./package/luci-app-koolproxyR
# chmod -R 755 ./package/luci-app-koolproxyR/*

# Add GodProxy
# git clone https://github.com/godros/luci-app-godproxy.git package/luci-app-godproxy

# Add luci-app-socat
# svn co https://github.com/Lienol/openwrt-package/trunk/luci-app-socat ./package/luci-app-socat
# svn co https://github.com/sirpdboy/sirpdboy-package/trunk/luci-app-socat ./package/luci-app-socat
# chmod -R 755 ./package/luci-app-socat/*
# mkdir package/luci-app-socat
# cd package/luci-app-socat
# git init
# git remote add -f origin https://github.com/sirpdboy/sirpdboy-package
# git config core.sparseCheckout true
# echo "luci-app-socat" >> .git/info/sparse-checkout
# git pull origin main
# cd ../../
git clone https://github.com/chenmozhijin/luci-app-socat package/luci-app-socat

# Add luci-app-advanced
# svn co https://github.com/sirpdboy/sirpdboy-package/trunk/luci-app-advanced ./package/luci-app-advanced
# chmod -R 755 ./package/luci-app-advanced/*
# mkdir package/luci-app-advanced
# cd package/luci-app-advanced
# git init
# git remote add -f origin https://github.com/sirpdboy/sirpdboy-package
# git config core.sparseCheckout true
# echo "luci-app-advanced" >> .git/info/sparse-checkout
# git pull origin main
# cd ../../
git clone https://github.com/sirpdboy/luci-app-advanced package/luci-app-advanced

# Add Lucky
# git clone https://github.com/gdy666/luci-app-lucky package/luci-app-lucky
git clone https://github.com/sirpdboy/luci-app-lucky package/luci-app-lucky

# Add SmartDNS
# rm -rf ./feeds/packages/net/smartdns
# svn co https://github.com/sirpdboy/sirpdboy-package/trunk/luci-app-smartdns ./package/luci-app-smartdns
# svn co https://github.com/sirpdboy/sirpdboy-package/trunk/smartdns ./package/smartdns
# chmod -R 755 ./package/smartdns
# chmod -R 755 ./package/luci-app-smartdns

# Add Poweroff
# git clone https://github.com/xylz0928/luci-app-shutdown package/luci-app-shutdown
# git clone https://github.com/esirplayground/luci-app-poweroff package/luci-app-poweroff
# curl -fsSL  https://raw.githubusercontent.com/siropboy/other/master/patch/poweroff/poweroff.htm > ./feeds/luci/modules/luci-mod-admin-full/luasrc/view/admin_system/poweroff.htm 
# curl -fsSL  https://raw.githubusercontent.com/siropboy/other/master/patch/poweroff/system.lua > ./feeds/luci/modules/luci-mod-admin-full/luasrc/controller/admin/system.lua
# chmod -R 755 ./feeds/luci/modules/luci-mod-admin-full/luasrc/controller/admin/system.lua
# chmod -R 755 ./feeds/luci/modules/luci-mod-admin-full/luasrc/view/admin_system/poweroff.htm

## Add ByPass
## svn co https://github.com/kiddin9/openwrt-packages/trunk/luci-app-bypass ./package/luci-app-bypass
## chmod -R 755 ./package/luci-app-bypass/*
# mkdir package/luci-app-bypass
# cd package/luci-app-bypass
# git init
# git remote add -f origin https://github.com/haiibo/openwrt-packages
## git remote add -f origin https://github.com/kiddin9/openwrt-packages
# git config core.sparseCheckout true
# echo "luci-app-bypass" >> .git/info/sparse-checkout
# git pull origin master
# cd ../../

# Add Nikki
# git clone https://github.com/nikkinikki-org/OpenWrt-nikki.git package/OpenWrt-nikki

# Add EasyTier：该仓库同时提供 easytier 核心包与 LuCI 应用。
# luci-app-easytier 本身不依赖 easytier 核心包，必须在 .config 中显式选择
# CONFIG_PACKAGE_easytier=y 才会编入 easytier-core / easytier-cli。
# 缺少核心时，首启的 easytier init 脚本会联网下载并阻塞 rcS，
# 排在后面的 frpc 等 S99 服务因此无法启动。
rm -rf feeds/packages/net/easytier
git clone https://github.com/EasyTier/luci-app-easytier package/luci-app-easytier
[ -f package/luci-app-easytier/easytier/Makefile ] || {
	echo '错误：easytier 核心包源码缺失，停止构建' >&2
	exit 1
}
grep -q '^CONFIG_PACKAGE_easytier=y' .config 2>/dev/null ||
	echo 'CONFIG_PACKAGE_easytier=y' >> .config
# 默认只编入 core/cli；需要 web 控制台时在配置中显式开启
grep -q 'CONFIG_EASYTIER_INCLUDE_WEBCONSOLE' .config 2>/dev/null ||
	echo '# CONFIG_EASYTIER_INCLUDE_WEBCONSOLE is not set' >> .config

## Add luci-app-netspeedtest
# git clone https://github.com/sirpdboy/luci-app-netspeedtest package/luci-app-netspeedtest

# Add 360 T7 108M
# 使用与 batch2 同一次检出的 DTS，不再重复下载浮动 main 分支。
# GitHub raw 曾返回 503，直接 wget -O 后继续执行会留下无效 DTS，直到镜像阶段才失败。
# 这是构建输入一致性修复，不是上游源码临时补丁；即使下载服务恢复也应保留。
(
    set -eu
    dts_rel='target/linux/mediatek/dts/mt7981b-qihoo-360t7-108M.dts'
    source_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)" || exit 1
    source_dts="$source_root/$dts_rel"
    if [ ! -s "$source_dts" ] ||
        ! grep -Eq '^[[:space:]]*/dts-v1/;' "$source_dts" ||
        ! grep -Fq '"qihoo,360t7,108M"' "$source_dts"; then
        echo '错误：仓库中的 360T7 108M DTS 缺失或内容无效，停止构建' >&2
        exit 1
    fi
    cp -- "$source_dts" "$dts_rel" || exit 1
    cmp -s -- "$source_dts" "$dts_rel" || exit 1
) || exit 1

# 注意：不要再整份覆盖上游 filogic.mk（旧快照会引用上游已删除的 dts，
# 例如 mt7986a-clx-s20p.dts，导致 target/linux/install 编译失败）。
# 改为把 108M 自定义设备追加到当次克隆的上游 filogic.mk 末尾。
cat >> "target/linux/mediatek/image/filogic.mk" <<'EOF'

define Device/qihoo_360t7_108M
  DEVICE_VENDOR := Qihoo
  DEVICE_MODEL := 360 T7 (with 108M ubi)
  DEVICE_DTS := mt7981b-qihoo-360t7-108M
  DEVICE_DTS_DIR := ../dts
  UBINIZE_OPTS := -E 5
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  IMAGE_SIZE := 110592k
  KERNEL_IN_UBI := 1
  SUPPORTED_DEVICES := qihoo,360t7,108M
  IMAGES += factory.bin
  IMAGE/factory.bin := append-ubi | check-size $$$$(IMAGE_SIZE)
  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata
endef
TARGET_DEVICES += qihoo_360t7_108M
EOF

# Add Zerotier
rm -rf feeds/luci/applications/luci-app-zerotier
git clone https://github.com/mwarning/zerotier-openwrt.git package/luci-app-zerotier


# Add OpenClash
# git clone -b master https://github.com/vernesong/OpenClash.git package/OpenClash
# svn co https://github.com/vernesong/OpenClash/trunk/luci-app-openclash ./package/luci-app-openclash
# chmod -R 755 ./package/luci-app-openclash/*
rm -rf feeds/luci/applications/luci-app-openclash
git clone --depth=1 https://github.com/vernesong/OpenClash.git package/luci-app-openclash
# mkdir package/luci-app-openclash
# cd package/luci-app-openclash
# git clone --depth=1 https://github.com/vernesong/OpenClash.git
# git init
# git remote add -f origin https://github.com/vernesong/OpenClash
# git config core.sparseCheckout true
# echo "luci-app-openclash" >> .git/info/sparse-checkout
# git pull origin master
# cd ../../

# Fix Multi-use on one physical port 
# 修复 5.4.68-5.4.69内核 于 MIPS 架构 单线复用BUG
# 取自 @AmadeusGhost， 原更新内容为 generic: limit commit "ramips/mediatek: improve GRO performance, fix PPE packet parsing" to mediatek target only
# wget https://github.com/AmadeusGhost/lede/commit/7a49d2cf99bd59506bbd9239e0bde81a61f93c40.patch
# git apply 7a49d2cf99bd59506bbd9239e0bde81a61f93c40.patch

# ===== OTA 插件挂载（2026-10-04，复刻 x86 已验证方案）=====
# 构建树内取 luci-app-zed-opota：本地仓库 → GITHUB_WORKSPACE → GitHub 归档，三级回退
OTA_PKG=luci-app-zed-opota
REPO_ROOT="$(cd "$(dirname "$0")/.." 2>/dev/null && pwd)"
mkdir -p package
if [ -d "$REPO_ROOT/package/$OTA_PKG" ]; then
	cp -r "$REPO_ROOT/package/$OTA_PKG" package/
elif [ -n "${GITHUB_WORKSPACE:-}" ] && [ -d "$GITHUB_WORKSPACE/package/$OTA_PKG" ]; then
	cp -r "$GITHUB_WORKSPACE/package/$OTA_PKG" package/
else
	echo "==> 本地未找到 $OTA_PKG，从 GitHub 归档获取"
	wget -qO /tmp/opota.tar.gz \
		"https://github.com/xylz0928/Openwrt-Make/archive/refs/heads/main.tar.gz" &&
		tar -xzf /tmp/opota.tar.gz -C /tmp "Openwrt-Make-main/package/$OTA_PKG" &&
		cp -r "/tmp/Openwrt-Make-main/package/$OTA_PKG" package/ &&
		rm -rf /tmp/Openwrt-Make-main /tmp/opota.tar.gz ||
		{ echo "错误：获取 $OTA_PKG 失败，OTA 将不可用"; exit 1; }
fi
# 复制结果校验：Makefile 缺失即失败（避免静默出无 OTA 的固件）
[ -f "package/$OTA_PKG/Makefile" ] ||
	{ echo "错误：$OTA_PKG 复制不完整（缺 Makefile），构建终止"; exit 1; }
# 确保 .config 启用（MakeMenu.mt7981.24.10.6.6.config 已含此行时幂等）
grep -q '^CONFIG_PACKAGE_luci-app-zed-opota=y' .config 2>/dev/null ||
	echo 'CONFIG_PACKAGE_luci-app-zed-opota=y' >> .config
echo "==> $OTA_PKG 已就位"
