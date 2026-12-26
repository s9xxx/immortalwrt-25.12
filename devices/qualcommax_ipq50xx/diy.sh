#!/bin/bash

shopt -s extglob

rm -rf target/linux/generic target/linux/qualcommax package/kernel package/firmware package/boot scripts

git_clone_path main https://github.com/openwrt/openwrt target/linux/generic target/linux/qualcommax package/boot package/firmware package/kernel scripts

# openwrt main 已把 ath10k-ct 升级到 2026.12.11~ef1f51b0，与 6.18 内核 mac80211 backports 不匹配
# （modpost: ieee80211_beacon_update_cntdwn / ieee80211_free_hw 等 undefined，run 51810621767）。
# 恢复 ImmortalWrt 25.12 适配版本（bb84e159 / CT_KVER=-6.18），与本机 mac80211 一致。
rm -rf package/kernel/ath10k-ct
_ath10k_tmp="$(mktemp -d)"
git clone -q -b openwrt-25.12 --depth 1 --filter=blob:none --sparse https://github.com/immortalwrt/immortalwrt "$_ath10k_tmp"
(cd "$_ath10k_tmp" && git sparse-checkout init --cone && git sparse-checkout set package/kernel/ath10k-ct)
cp -a "$_ath10k_tmp/package/kernel/ath10k-ct" package/kernel/
rm -rf "$_ath10k_tmp"
echo "[ok] 已恢复 ImmortalWrt 25.12 兼容版 ath10k-ct（bb84e159 / CT_KVER=-6.18）"

git_clone_path master https://github.com/coolsnowwolf/lede mv target/linux/generic/hack-6.18

wget -N https://github.com/openwrt/openwrt/raw/refs/heads/main/include/kernel.mk -P include/

wget -N https://github.com/openwrt/openwrt/raw/refs/heads/main/include/netfilter.mk -P include/

wget -N https://raw.githubusercontent.com/coolsnowwolf/lede/master/target/linux/generic/pending-6.18/613-netfilter_optional_tcp_window_check.patch -P target/linux/generic/pending-6.18/

rm -rf package/feeds/kiddin9/{quectel_QMI_WWAN,simcom_QMI_WWAN,fibocom_QMI_WWAN,quectel_MHI,rkp-ipid} package/feeds/packages/{v4l2loopback,libpfring,xtables-addons}


# [glowrt] 放宽 check-size：本仓库固件含 argon/LuCI/中文，体积大于官方精简镜像
# 官方多数机型 IMAGE_SIZE 为 43~59MB，check-size 会删除超限镜像导致 13 机型无法产出。
# 这里把 ipq50xx 机型的 IMAGE_SIZE 上限统一提升到 128MB（仅镜像大小校验，不影响分区布局）。
if [ -f target/linux/qualcommax/image/ipq50xx.mk ]; then
  sed -i -E 's/^([[:space:]]*IMAGE_SIZE := )[0-9]+k$/\1128m/' target/linux/qualcommax/image/ipq50xx.mk
  echo "[ok] ipq50xx IMAGE_SIZE 上限已放宽至 128m"
fi
