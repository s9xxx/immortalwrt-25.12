# ImmortalWrt 25.12 定制固件

> 开箱即用的 OpenWrt / ImmortalWrt 25.12 中文定制固件：**Argon 主题 + 自定义登录背景**、**Quickstart 首页 + 网络向导**、**iStore 软件中心**、全中文 LuCI、IPK/opkg，覆盖官方平台与私有机型，由 GitHub Actions 自动构建并发布 Release。

![ImmortalWrt 登录图标](devices/common/ui/glowrt-router.svg)

| 项目 | 说明 |
| --- | --- |
| 默认后台 | `http://10.0.0.1`，账号 `root`，密码 `root` |
| 默认主题 | Argon + 自定义登录背景（`devices/common/background/glowrt-login.png`） |
| 默认语言 | 简体中文 `zh_cn` / `CONFIG_LUCI_LANG_zh_Hans` |
| 默认首页 | Quickstart（内置网络向导与 iStore 入口） |
| 软件中心 | ≥128M 闪存机型注入 `luci-app-store` + `taskd` + `luci-lib-taskd` + `luci-lib-xterm` + `xz-utils` |
| 包格式 | IPK / opkg，强制关闭 APK（`CONFIG_USE_APK=n`） |
| 无线 | MT798x 强制校验 mt76 驱动、wpad 与无线固件，杜绝「编译绿但没无线」 |
| 构建加速 | 8G ccache，按机型/分组隔离缓存键，多机型并行编译 |
| 发布规则 | 一个 yml 一个 Release；文件名 `immortalwrt-25.12-<设备名>-YYYYMMDD.<ext>` |

## 🖼️ 界面缩略图

点击缩略图查看完整预览：

| 登录界面 | Quickstart 首页 | 侧栏菜单与无线概况 |
| :---: | :---: | :---: |
| [![登录界面](docs/images/glowrt-login-ui.png)](docs/images/glowrt-login-ui.png) | [![后台首页](docs/images/glowrt-dashboard-ui.png)](docs/images/glowrt-dashboard-ui.png) | [![侧栏菜单](docs/images/glowrt-menu-ui.png)](docs/images/glowrt-menu-ui.png) |

[![构建与发布流程](docs/images/glowrt-build-pipeline.png)](docs/images/glowrt-build-pipeline.png)

## ✨ 核心特性

| 类别 | 说明 |
| --- | --- |
| 🎨 Argon + 登录背景 | 默认 LuCI 主题为 Argon，内置专属登录背景图与路由器图标 |
| 🏠 Quickstart 首页 | 首次登录直达 Quickstart，内置网络向导与 iStore 入口 |
| 🈶 全中文界面 | 语言固定 `zh-cn`，argon-config、软件中心、首页全量中文化 |
| 🛒 iStore 软件中心 | 按闪存容量分层注入，≥128M 机型自动带上软件中心与 nginx 入口 |
| 📦 IPK / opkg | 全局关闭 APK，统一使用 ipk 包 |
| 📶 MT798x WiFi 保障 | 强制校验 mt76 驱动、wpad 与无线固件 |
| 🧩 私有机型支持 | `selef/<slug>/` 管理厂商驱动、DTS、patch 与 `config.fragment` |
| ⚡ ccache 加速 | 8G ccache，按 `cache_key` 隔离缓存，多个机型并行构建不争抢缓存 |
| 🤖 自动 Release | 每周五依次错峰触发；一个 yml 汇总一个 Release，同日重跑用 `-r<run_number>` 隔离 |

## 📂 仓库结构

| 路径 | 用途 |
| --- | --- |
| `devices/common/ui-profile.conf` | 品牌、主题、语言、首页、iStore、后台地址等单一事实来源 |
| `devices/common/zero-common.sh` | 统一注入 argon / 背景 / 中文 / quickstart / IPK / iStore，并执行 WiFi、后台地址与产物校验 |
| `devices/common/background/glowrt-login.png` | LuCI 登录页背景图 |
| `devices/common/ui/glowrt-router.svg` | 路由器登录图标 |
| `devices/common/vendor-pack.sh`、`scripts/apply-pack.py` | 私有设备包注入与配置片段应用 |
| `devices/<target>/` | 官方平台机型配方：`.config`、`diy.sh`、patch、DTS 覆盖 |
| `devices/vendor_*/` | 从 kwrt / lede 移植的私有机型配方 |
| `selef/<slug>/` | 私有厂商资产：驱动、DTS、patch、`config.fragment` |
| `.github/workflows/glowrt-build.yml` | 通用 `workflow_call` 构建入口，含 ccache、校验、artifact、Release |
| `.github/workflows/glowrt-*.yml` | 按平台/机型拆分的定时与手动触发入口（含多机型分组并行矩阵） |
| `docs/images/` | 本页配图资源 |

## 📡 已适配平台与机型

- **MediaTek Filogic / MT798x**：MT7981、MT7986、MT7988/7987，含 CMCC RAX3000M / XR30 各容量版本、HY3000、TR3000-512、RAX3000Me、iKuai、BT-R320、MT798x Other 等
- **MediaTek**：MT7622、MT7623、MT7629、RAMIPS MT762x / MT76x8 / MT7620
- **Qualcomm**：IPQ50xx、IPQ53xx、IPQ60xx、IPQ807x、IPQ806x、IPQ40xx
- **其它平台**：Airoha AN7581、Rockchip RK35xx、Amlogic Meson / Meson8B、Allwinner sunxi、x86-64、ARMv8、MVEBU
- **私有机型**（`selef/`）：BE72 Pro、BT-R320、EW6000GX Pro、RG-X30E、S20、SL3000、RG-X30E Pro、RG-X60 新版

## 🚀 构建与发布

### GitHub Actions

- **定时**：每周五按 20 分钟间隔依次顺延（UTC `00:00`～`14:00`，北京时间 `08:00`～`22:00`），避免并发抢占 runner。
- **手动**：在 **Actions** 页面选择对应机型 workflow，点击 `Run workflow`。
- **并行**：多机型分组通过 `matrix` 新建多个 job 并行编译，每组独立 `cache_key` 与 artifact，最终汇总到同一个 Release。
- **命名**：主固件统一为 `immortalwrt-25.12-<设备名>-YYYYMMDD.<ext>`，同机型的附加镜像（initramfs / uboot / factory 等）追加 `-<类型>`；Release tag 为 `immortalwrt-25.12-<分组>-YYYYMMDD-r<run_number>`。

复用构建入口的最小示例：

```yaml
jobs:
  build:
    uses: ./.github/workflows/glowrt-build.yml
    with:
      target: mediatek_filogic_cmcc_mt7981
      device: cmcc_rax3000m-emmc
      release_tag: cmcc_trio
      tag_prefix: immortalwrt-25.12
      cache_key: cmcc-rax3000m-emmc
      make_release: true
    secrets: inherit
```

### 本地构建

```bash
git clone https://github.com/s9xxx/immortalwrt-25.12.git
cd immortalwrt-25.12 && git checkout openwrt-25.12

./scripts/feeds update -a && ./scripts/feeds install -a
cat devices/common/.config devices/<target>/.config > .config
bash devices/common/zero-common.sh prepare
bash devices/common/zero-common.sh config .config
bash devices/common/zero-common.sh force .config
bash devices/common/zero-common.sh verify .config
make -j$(nproc)
```

## 📥 下载与校验

固件请到本仓库 [Releases](../../releases) 页面获取，文件名格式为 `immortalwrt-25.12-<设备名>-YYYYMMDD.<ext>`。每个 Release 均附带 `sha256sums.txt`，下载后请先行校验。

## 📜 许可

本项目基于 OpenWrt / ImmortalWrt（GPL-2.0）定制，源码遵循各上游组件相应许可证。
