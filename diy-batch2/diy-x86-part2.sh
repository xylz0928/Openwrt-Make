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

# BEGIN TEMP FIX: nginx-extra-depends (2026-12-26)
# 上游 nginx 1.21.3 的 EXTRA_DEPENDS 将两个版本条件附在同一个包名后，
# APK 会收到 nginx-ssl-util>=1.5-1<2 并拒绝打包。拆成两个独立依赖，
# 保留 >=1.5、<2 的兼容范围；最低版本不带 opkg 的 -1 修订后缀，兼容 APK。
# 仅改已知旧声明（含 nopcre 变体），不删除依赖，也不覆盖上游的新声明。
# 上游修正 nginx EXTRA_DEPENDS 且 APK 打包通过后，可整体注释本 BEGIN/END 块；
# 应在干净的 feeds 上验证，停用本段不会还原已修改的构建树。
python3 - <<'PY_NGINX_DEPENDS' || exit 1
from pathlib import Path

path = Path('feeds/packages/net/nginx/Makefile')
text = path.read_text()
for package in ('nginx-ssl-util$(if $(CONFIG_NGINX_PCRE),,-nopcre)', 'nginx-ssl-util'):
    old = f'EXTRA_DEPENDS:={package} (>=1.5-1) (<2)'
    new = f'EXTRA_DEPENDS:={package} (>=1.5), {package} (<2)'
    text = text.replace(old, new)
if text != path.read_text():
    path.write_text(text)
    print('==> nginx: split legacy EXTRA_DEPENDS version range')
else:
    print('==> nginx: legacy EXTRA_DEPENDS absent; no changes')
PY_NGINX_DEPENDS
# END TEMP FIX: nginx-extra-depends

# Change uwsgi
mkdir package/uwsgi
cd package/uwsgi

git init
git remote add origin https://github.com/immortalwrt/packages.git
git config core.sparsecheckout true
echo "net/uwsgi/*" >> .git/info/sparse-checkout
git pull origin master

rm -rf net/uwsgi/files-luci-support
cd ../..
cp -r feeds/packages/net/uwsgi/files-luci-support package/uwsgi/net/uwsgi/
rm -rf feeds/packages/net/uwsgi/*
mv package/uwsgi/net/uwsgi/* feeds/packages/net/uwsgi/
rm -rf package/uwsgi

# 切换ramips内核为 5.10
# sed -i 's/5.4/5.10/g' ./target/linux/ramips/Makefile

# 切换x86内核为 5.10
# sed -i 's/5.4/5.10/g' ./target/linux/x86/Makefile

# 修复核心及添加温度显示
# sed -i 's|pcdata(boardinfo.system or "?")|luci.sys.exec("uname -m") or "?"|g' feeds/luci/modules/luci-mod-admin-full/luasrc/view/admin_status/index.htm
# sed -i 's/or "1"%>/or "1"%> ( <%=luci.sys.exec("expr `cat \/sys\/class\/thermal\/thermal_zone0\/temp` \/ 1000") or "?"%> \&#8451; ) /g' feeds/luci/modules/luci-mod-admin-full/luasrc/view/admin_status/index.htm

sed -i 's/invalid/# invalid/g' package/network/services/samba36/files/smb.conf.template

# 注释默认防火墙规则
sed -i "s/echo 'iptables/echo '# iptables/g" ./package/lean/default-settings/files/zzz-default-settings
sed -i "s/echo '\[ -n/echo '# \[ -n/g" ./package/lean/default-settings/files/zzz-default-settings

# 修改版本号-webui

modelmark_os=R$(TZ=Asia/Shanghai date +%Y-%m-%d -d +"5"hours)_by_Zed-7nian
modelmark_os_lower=r$(TZ=Asia/Shanghai date +%Y-%m-%d -d +"5"hours)_by_zed-7nian
modelmark=R`TZ=Asia/Shanghai date +%Y-%m-%d -d +"5"hours`' by Zed-7nian'

echo "sed -i \"s/VERSION=\\\".*\\\"/VERSION=\\\"$modelmark_os\\\"/g\" /etc/os-release" >> /tmp/release
echo "sed -i \"s/PRETTY_NAME=\\\".*\\\"/PRETTY_NAME=\\\"Openwrt-LEDE $modelmark_os\\\"/g\" /etc/os-release" >> /tmp/release
echo "sed -i \"s/VERSION_ID=\\\".*\\\"/VERSION_ID=\\\"$modelmark_os_lower\\\"/g\" /etc/os-release" >> /tmp/release
## Change Links
echo "sed -i 's|https://openwrt.org/|https://7nian.top/|g' /etc/os-release" >> /tmp/release
echo "sed -i 's|https://forum.openwrt.org|https://github.com/xylz0928/Openwrt-Make/actions|g' /etc/os-release" >> /tmp/release
echo "sed -i 's|https://bugs.openwrt.org|https://github.com/xylz0928/Openwrt-Make/issues|g' /etc/os-release" >> /tmp/release
echo "exit 0" >> /tmp/release

sed -i '/exit 0/d' ./package/lean/default-settings/files/zzz-default-settings
cat /tmp/release >> ./package/lean/default-settings/files/zzz-default-settings

sed -i "s/DISTRIB_REVISION='R[0-9]*\.[0-9]*\.[0-9]*/DISTRIB_REVISION='$modelmark/g" ./package/lean/default-settings/files/zzz-default-settings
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
echo "     _________       _    ___ ___  ___                " >> /tmp/mark
echo "    /        /\     | |  | __|   \| __|               " >> /tmp/mark
echo "   /  LE    /  \    | |__| _|| |) | _|                " >> /tmp/mark
echo "  /    DE  /    \   |____|___|___/|___|               " >> /tmp/mark
echo " /________/  LE  \                                    " >> /tmp/mark
echo " \        \   DE / -----------------------------------" >> /tmp/mark
echo "  \    LE  \    /  %D %V, %C                          " >> /tmp/mark
echo "   \  DE    \  /   timestamp                          " >> /tmp/mark
echo "    \________\/    -----------------------------------" >> /tmp/mark

# echo "      █      █  ▚           ▟               █         " >> /tmp/mark
# echo "     █████   █      █████████     █        █████████  " >> /tmp/mark
# echo "    █ ▃ ██ ██████   ██            █        █   ██     " >> /tmp/mark
# echo "  ██ ▃ ██   █ █     █████████     ██████ ██ ████████  " >> /tmp/mark
# echo "     ██    █   █    █ ██████  ███▟          █  ██     " >> /tmp/mark
# echo "   ██     █     ██  █ █    █      █         █  ██     " >> /tmp/mark
# echo "    ▞  ▚   ▚   ▚    █ █    █      █   █  ████████████ " >> /tmp/mark
# echo "  ▞▞▞  ▚▚▚ ▚▚▚ ▚▚▚ ▟  ██████      █████        ██     " >> /tmp/mark
# echo "                                               ██     " >> /tmp/mark
# echo " -----------------------------------------------------" >> /tmp/mark

# echo "    @:     @L                                 @          " >> /tmp/mark
# echo "    @@,,L. @0@@.     @@@@@@@@t     @L        @@;;;;;;f1  " >> /tmp/mark
# echo "  ;@@8 @@  @t :.     @;            @f        @@   @@     " >> /tmp/mark
# echo ",@@G G@@  @@@        @@00000@@,    @L8@@C  @0 CCC@@CC01  " >> /tmp/mark
# echo "    @@@  @@ @@       @ L1;;fi   @@@f          8@  @@     " >> /tmp/mark
# echo "  @@@  G@@   0@@@   @@ @@   @,     @f         8@  @@     " >> /tmp/mark
# echo "   @@ L@ @@  @@    ,@8 @@   @.     @f   @t :Liiiii@@iiiG " >> /tmp/mark
# echo "  @@, 0@, @@  @@G @@@  @@@@@@;     @@@@@1         @@     " >> /tmp/mark
# echo " ;                                                tt     " >> /tmp/mark
# echo " -----------------------------------------------------" >> /tmp/mark

# sed -i '1,5d' ./package/base-files/files/etc/banner
# sed -i '1r /tmp/mark' ./package/base-files/files/etc/banner

> ./package/base-files/files/etc/banner
cat /tmp/mark >> ./package/base-files/files/etc/banner

# 修改版本号-tty
sed -i "s/timestamp/Built on '$(TZ=Asia/Shanghai date +%Y-%m-%d -d +"5"hours)' by Zed_7nian/g" ./package/base-files/files/etc/banner
# echo ' Built on '$(TZ=UTC-8 date +%Y-%m-%d)' by Zed_7nian' >> ./package/base-files/files/etc/banner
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
#    （luci-light / luci-layer2 同样依赖）—— 从各 collection 依赖中移除该 token，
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
# git pull origin main
git pull origin immortalwrt-24.10
cd ../../

mv package/lucimod/feeds/luci/modules/luci-base/htdocs/luci-static/resources/icons/* feeds/luci/modules/luci-base/htdocs/luci-static/resources/icons/

# Modify default Hostname
# sed -i 's/OpenWrt/Openwrtx86/g' package/base-files/files/bin/config_generate

# Remove the default apps
sed -i 's/luci-app-arpbind //g' include/target.mk >/dev/null 2>&1
sed -i 's/luci-app-filetransfer //g' include/target.mk >/dev/null 2>&1
sed -i 's/luci-app-vsftpd //g' include/target.mk >/dev/null 2>&1
sed -i 's/luci-app-ssr-plus //g' include/target.mk >/dev/null 2>&1
sed -i 's/luci-app-vlmcsd //g' include/target.mk >/dev/null 2>&1
sed -i 's/luci-app-accesscontrol //g' include/target.mk >/dev/null 2>&1
sed -i 's/luci-app-nlbwmon //g' include/target.mk >/dev/null 2>&1
sed -i 's/luci-app-turboacc //g' include/target.mk >/dev/null 2>&1
# sed -i 's/luci-app-sfe //g' target/linux/x86/Makefile
sed -i 's/luci-app-wol //g' include/target.mk >/dev/null 2>&1
# sed -i 's/-luci-app-flowoffload//g' target/linux/x86/Makefile
# sed -i 's/kmod-drm-amdgpu \\/kmod-drm-amdgpu/g' target/linux/x86/Makefile
sed -e '/luci-app-filetransfer/d' include/target.mk >/dev/null 2>&1
sed -e '/luci-app-vlmcsd/d' include/target.mk >/dev/null 2>&1
sed -e '/luci-app-flowoffload/d' include/target.mk >/dev/null 2>&1
# Re-enable SFE for 5.10
# sed -i 's/@!LINUX_5_10 //g' package/lean/luci-app-sfe/Makefile

# Add ServerChan
# git clone https://github.com/tty228/luci-app-serverchan.git feeds/luci/applications/luci-app-serverchan
# git clone https://github.com/tty228/luci-app-serverchan.git package/luci-app-serverchan
git clone https://github.com/tty228/luci-app-wechatpush.git package/luci-app-wechatpush
# Dependencies
git clone https://github.com/brvphoenix/wrtbwmon package/wrtbwmon
git clone https://github.com/brvphoenix/luci-app-wrtbwmon package/luci-app-wrtbwmon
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

# Add ADGuardHome
git clone https://github.com/xiaoxiao29/luci-app-adguardhome package/luci-app-adguardhome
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

#svn co https://github.com/sirpdboy/sirpdboy-package/trunk/adguardhome ./package/adguardhome
# sed -i 's/        /	/g' ./package/adguardhome/Makefile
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

# Add luci-app-netspeedtest
git clone https://github.com/sirpdboy/netspeedtest package/netspeedtest
# 剔除 python3-pkg-resources 依赖：上游 python feed 已删该包（setuptools 拆分产物），
# 依赖悬空导致镜像组装期 cannot find dependency（run #711）；仓库内无任何 pkg_resources 引用，剔除零风险
sed -i 's/ +python3-pkg-resources//g' package/netspeedtest/luci-app-netspeedtest/Makefile

# Add Bandix
git clone https://github.com/timsaya/luci-app-bandix package/luci-app-bandix
git clone https://github.com/timsaya/openwrt-bandix package/openwrt-bandix
# git clone https://github.com/timsaya/luci-app-bandix-plus package/luci-app-bandix-plus
# git clone https://github.com/timsaya/openwrt-bandix-plus package/openwrt-bandix-plus

# Add SmartDNS
# rm -rf ./feeds/packages/net/smartdns
# svn co https://github.com/sirpdboy/sirpdboy-package/trunk/luci-app-smartdns ./package/luci-app-smartdns
# svn co https://github.com/sirpdboy/sirpdboy-package/trunk/smartdns ./package/smartdns
# chmod -R 755 ./package/smartdns
# chmod -R 755 ./package/luci-app-smartdns

# Add Poweroff
# git clone https://github.com/xylz0928/luci-app-shutdown package/luci-app-shutdown
git clone https://github.com/esirplayground/luci-app-poweroff package/luci-app-poweroff
# curl -fsSL  https://raw.githubusercontent.com/siropboy/other/master/patch/poweroff/poweroff.htm > ./feeds/luci/modules/luci-mod-admin-full/luasrc/view/admin_system/poweroff.htm 
# curl -fsSL  https://raw.githubusercontent.com/siropboy/other/master/patch/poweroff/system.lua > ./feeds/luci/modules/luci-mod-admin-full/luasrc/controller/admin/system.lua
# chmod -R 755 ./feeds/luci/modules/luci-mod-admin-full/luasrc/controller/admin/system.lua
# chmod -R 755 ./feeds/luci/modules/luci-mod-admin-full/luasrc/view/admin_system/poweroff.htm



# Add EasyTier
rm -rf feeds/packages/net/easytier
git clone https://github.com/EasyTier/luci-app-easytier package/luci-app-easytier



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



#----------------------------------------------#
#----------------------------------------------#
#----------------------------------------------#
### Old Apps
#----------------------------------------------#
## Add GodProxy
# git clone https://github.com/godros/luci-app-godproxy.git package/luci-app-godproxy
#----------------------------------------------#
#----------------------------------------------#
#----------------------------------------------#
### Old Proxy
#----------------------------------------------#
## Add Nikki
# git clone https://github.com/nikkinikki-org/OpenWrt-nikki.git package/OpenWrt-nikki
#----------------------------------------------#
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
#----------------------------------------------#
## Add Passwall
## Dependencies
# rm -rf feeds/packages/net/{xray-core,v2ray-geodata,sing-box,chinadns-ng,dns2socks,hysteria,ipt2socks,microsocks,naiveproxy,shadowsocks-libev,shadowsocks-rust,shadowsocksr-libev,simple-obfs,tcping,trojan-plus,tuic-client,v2ray-plugin,xray-plugin,geoview,shadow-tls}
# git clone https://github.com/Openwrt-Passwall/openwrt-passwall-packages package/passwall-packages
## git clone https://github.com/xiaorouji/openwrt-passwall-packages package/openwrt-passwall-packages
## Passwall
# rm -rf feeds/luci/applications/luci-app-passwall
# git clone https://github.com/Openwrt-Passwall/openwrt-passwall package/passwall-luci
## git clone https://github.com/xiaorouji/openwrt-passwall package/openwrt-passwall
#----------------------------------------------#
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
# rm -rf ./feeds/helloworld/xray-plugin
# rm -rf ./package/helloworld/xray-plugin
#----------------------------------------------#
## Add Hello World VSSR
## svn co https://github.com/jerrykuku/luci-app-vssr/trunk/  package/diy/luci-app-vssr
## svn co https://github.com/siropboy/luci-app-vssr-plus/trunk/luci-app-vssr-plus package/new/luci-app-vssr-plus
## svn co https://github.com/ysx88/openwrt-packages/trunk/luci-app-vssr package/luci-app-vssr
## git clone https://github.com/jerrykuku/luci-app-vssr.git package/lean/luci-app-vssr
# git clone https://github.com/OpenWrt-Actions/luci-app-vssr.git package/luci-app-vssr
#----------------------------------------------#
## Add Hello World SSR Plus+
# git clone -b master https://github.com/fw876/helloworld.git package/helloworld
## rm -rf ./package/helloworld/shadowsocksr-libev
## mkdir package/tmp_helloworld
## mkdir package/tmp_helloworld/shadowsocksr-libev
## cd package/tmp_helloworld/shadowsocksr-libev
## git init
## git remote add -f origin https://github.com/sbwml/openwrt_helloworld
## git config core.sparseCheckout true
## echo "shadowsocksr-libev" >> .git/info/sparse-checkout
## git pull origin v5
## cd ../../../
## mv ./package/tmp_helloworld/shadowsocksr-libev/shadowsocksr-libev ./package/helloworld/shadowsocksr-libev
## rm -rf ./package/tmp_helloworld
## git lua-maxminddb 依赖
# git clone https://github.com/jerrykuku/lua-maxminddb.git package/lean/lua-maxminddb


# Fix Multi-use on one physical port 
# 修复 5.4.68-5.4.69内核 于 MIPS 架构 单线复用BUG
# 取自 @AmadeusGhost， 原更新内容为 generic: limit commit "ramips/mediatek: improve GRO performance, fix PPE packet parsing" to mediatek target only
# wget https://github.com/AmadeusGhost/lede/commit/7a49d2cf99bd59506bbd9239e0bde81a61f93c40.patch
# git apply 7a49d2cf99bd59506bbd9239e0bde81a61f93c40.patch

# ===== OTA 插件挂载（2026-11-22 补齐 LEDE 产线，复刻 mt7981/官方已验证方案）=====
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
# 确保 .config 启用（MakeMenu.x86.config 已含此行时幂等）
grep -q '^CONFIG_PACKAGE_luci-app-zed-opota=y' .config 2>/dev/null ||
	echo 'CONFIG_PACKAGE_luci-app-zed-opota=y' >> .config
echo "==> $OTA_PKG 已就位"
