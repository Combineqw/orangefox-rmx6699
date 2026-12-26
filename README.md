# OrangeFox Recovery Device Tree — realme GT8 (`RMX6699` / `RE6400L1`)

面向 **realme GT8 国行版 (`RMX6699` / `RE6400L1` / `OP64E1L1` / `prjname=25600`，骁龙 8 至尊版 `SM8750` / `sun`)** 的 OrangeFox Recovery 移植设备树与 GitHub Actions 云构建仓库。

> [!WARNING]
> **当前状态**：这是基于真机实测参数与 SM87xx/GT8Pro 参考树构建的 **初版移植树**，本地已完成配置审查、脚本语法检查与 `override-spl.sh` 离线模拟测试；**尚未完成首次 GitHub Actions 全量云编译与真机刷入验收**。请勿在未验证前锁回 Bootloader，也**绝对不要**将产物刷入 `boot`、`init_boot` 或 `vendor_boot` 分区。

## 当前验证状态

| 项目 | 状态 |
| --- | --- |
| 参考树整合 (`kmiit/twrp_device_oplus_sm87xx` + `koaaN/android_device_realme_lafa-orangefox` + 官方 `OrangeFox/Manifest` `fox_16.0`) | ✅ 已完成 |
| `override-spl.sh` `my_manifest/build.prop` 优先级修复（解决 `RMX6699_17.0.2.301` 解密 SPL 过期） | ✅ 离线单测通过（待真机确认） |
| `vendorsetup.sh` / `touch-service-launcher.sh` / `.github/workflows/build-orangefox.yml` 语法检查 | ✅ 本地已验证 |
| GitHub Actions `fox_16.0` 全量云编译 | ⏳ 待推送仓库后触发首次构建 |
| 真机刷入 `recovery_a`（触控、显示比例、振动、MTP、`/data` 解密） | ⏳ 待首次云构建产物实测 |

## 针对 `RMX6699` 的关键适配

1. **`/my_manifest/build.prop` 覆盖 `ro.vendor.build.security_patch`**：
   真机 `RMX6699_17.0.2.301(CN01)` 上 `/vendor/build.prop` 保留旧值 `2026-11-01`，真实值 `2026-12-01` 位于 `/my_manifest/build.prop`（分区根目录，非 `etc/build.prop`）。
   上游 `twrp_device_oplus_sm87xx` 的 `override-spl.sh` 只读 `vendor` 和 `system`，导致 KeyMint 解密可能失败。本仓库的 [override-spl.sh](recovery/root/vendor/bin/override-spl.sh) 按 `system -> vendor -> odm -> my_product -> my_manifest`（最后）只读挂载读取，并关闭 `prepdecrypt.setpatch` 防止被覆盖。
2. **AVB 2.0 回滚保护 (`rollback_index=1`)**：
   实测原厂 `17.0.1.200` `recovery.img` 携带 `rollback_index=1`、`loc=0`、`flags=0`。`BoardConfig.mk` 已设置对应变量，且 Actions workflow 会用 `avbtool info_image` 检查产物，必要时自动补齐 `rollback_index=1` hash footer。
3. **显示与布局比例**：
   物理面板为 `1264 x 2780` @ `480 dpi`；按 `portrait_hdpi`（1080 基准宽度）换算 `OF_SCREEN_H := 2376`（`2780 * 1080 / 1264 ≈ 2375.3`）。
4. **硬件与 `OrangeFox/vendor/recovery` (`main`) 校验**：
   - 保留 `stm_st54se_gpio.ko`、`nxp-nci.ko`、`adsp_loader_dlkm.ko`、`oplus_chg_v2.ko` 与 NXP StrongBox eSE / OMAPI / Weaver（`twrp.se.no_sb=false`）。
   - `libinit_realme_rmx6699.cpp` 改用 `android::base::ParseInt` 安全解析 `oplus_region` / `ro.boot.prjname`，避免异常值导致 abort。
   - `/metadata` 在 `twrp.flags` 中修正为 `f2fs`，与 `recovery.fstab` 保持一致。
   - 启用 `FOX_USE_MISANS_FONTS=1`（中文字体）与 `TW_DEFAULT_LANGUAGE := zh_CN`。
   - 修正 `BoardConfig.mk` 中 `TARGET_RECOVERY_DEVICE_MODULES` 使用 `+=`（避免覆盖 `debuggerd strace`）。
   - 所有 `OF_*` 变量按官方 `fox_16.0` 参考树（`mondrian`）置于 `BoardConfig.mk`，确保 `orangefox_soong_config.mk` 与 Make 均可读取。

## 已移植的 Skyward 实用功能（1–4，无需 fork 橙狐 C++ 源码）

所有功能同时提供 **CLI 命令（`/system/bin/rmx6699-*`）** 与 **一键可刷入式附加包（`/FFiles/RMX6699/*.zip`、`/sdcard/Fox/FoxFiles/RMX6699/*.zip` 及 CI Artifact `addons/`）**，直接在橙狐界面点选刷入即可看到输出，无需输入命令：

| 功能 | 终端命令 | 一键可刷入 ZIP | 说明 |
| --- | --- | --- | --- |
| **交互菜单总入口** | `rmx6699-toolbox` | — | 终端内数字菜单串联全部 4 项功能 |
| **AVB 2.0 禁用/还原** | `rmx6699-avb status\|disable\|restore` | `RMX6699-AVB20-Disable.zip` / `Restore.zip` | 针对 A/B `SM8750` 直接读写 256B `AVB0` 大端头（`vbmeta*` 双槽，偏移 120 `flags \|= 0x03`），修改前强制备份并 SHA-256 校验（弥补橙狐自带 `OF_avb20.sh` 不支持 A/B 的限制） |
| **Root 工具箱与模块救砖** | `rmx6699-root status\|safe-mode\|disable\|enable\|backup-init-boot\|restore-init-boot\|inspect-boot` | `RMX6699-Modules-SafeMode.zip` | 管理 Magisk/KernelSU/SukiSU/BakaSU(Resukisu)/APatch 模块、原子标记开关、一键全部禁用+清理 `modules_update`、`init_boot` 电量门禁与 SHA-256 校验备份/还原 |
| **防丢基带/校准备份** | `rmx6699-backup create\|verify\|list` | `RMX6699-EFS-Persist-Backup.zip` | 一键打包 `persist`、`modemst1/2`、`fsg/fsc`、`dtbo_*`、`vbmeta*`、`init_boot_*` 并生成核验 `SHA256SUMS.txt` |
| **解密与分区诊断看板** | `rmx6699-diag [--save]` | `RMX6699-Decrypt-Diag.zip` | 对比 `vendor` 与 `my_manifest` SPL、KeyMint/StrongBox/Weaver/Touch/Vibrator 服务状态、驱动节点、`vbmeta*` flags、A/B 槽位与 `super` 分区摘要 |

> 另：橙狐官方 ramdisk 已内置 `Magisk`、`KernelSU`、`KernelSU-Next` 与 `SukiSU` 安装包（位于 `/FFiles/`）。

## 注意事项（首次真机测试重点）

- **触控 HAL**：`recovery/root/vendor/odm/bin/hw/` 沿用 `kmiit/twrp_device_oplus_sm87xx`（其 README 标记 Realme GT8 CN 触控可用，走 `touch-service-launcher.sh` 默认分支 `vendor-oplus-hardware-touch-V2-hbp5-service`）。如果真机进入 OrangeFox 后触控异常，需要从 `RMX6699` 原厂 `recovery.img` 中提取 `/odm/bin/hw/vendor-oplus-hardware-touch-V2-service` 及项目 `25600` 的 `tp` 固件配置替换。
- **MTP USB VID/PID**：沿用参考树实测配置（`0x2717` / `0x18D1` + `MSFT100`）；若 Windows 识别需调整可改为 OPlus/realme `0x22D9`。
- **Wi-Fi**：官方 `OrangeFox/Manifest` `fox_16.0` 已移除 WLAN 依赖，因此 `BoardConfig.mk` 保持 `TW_NO_NETWORK := true`。

## 如何使用 GitHub Actions 云编译

本地磁盘空间无需完整同步数十 GB 的 AOSP/OrangeFox 源码，直接推送到你的 GitHub 仓库后触发云构建即可：

```powershell
# 1. 登录 GitHub CLI（本机当前未登录）
gh auth login

# 2. 在本仓库目录下创建远端仓库并推送
cd C:\Users\Administrator\.gemini\antigravity\scratch\orangefox-rmx6699
gh repo create orangefox-rmx6699 --public --source=. --remote=origin --push

# 3. 触发 fox_16.0 云编译（默认上传 Artifact）
gh workflow run build-orangefox.yml -f ORANGEFOX_BRANCH=16.0 -f LUNCH_SUFFIX=bp2a-eng -f PATCH_AVB_ROLLBACK=true -f SHOULD_RELEASE=false

# 若想尝试 14.1 分支：
gh workflow run build-orangefox.yml -f ORANGEFOX_BRANCH=14.1 -f LUNCH_SUFFIX=eng -f PATCH_AVB_ROLLBACK=true -f SHOULD_RELEASE=false
```

> 也可以在 GitHub 网页的 **Actions → OrangeFox RMX6699 Builder → Run workflow** 手动触发。如果 `fox_16.0` 首次构建遇到与 `twrp_device_oplus_sm87xx` 预编译二进制的兼容问题，再切换到 `14.1` 选项或根据编译日志调整。

## 刷入命令（仅限云构建成功并核对 SHA-256 后）

```powershell
adb reboot bootloader
fastboot flash recovery_a OrangeFox-rmx6699-fox_16.0-<DATE>.img
# 或同时刷入双槽（建议先仅刷 recovery_a 或用 fastboot boot 测试）：
fastboot reboot recovery
```

## 致谢与许可

- 参考设备树：[kmiit/twrp_device_oplus_sm87xx](https://github.com/kmiit/twrp_device_oplus_sm87xx) (`twrp-16.0`, Apache-2.0 标头；包含 SM87xx recovery vendor prebuilts 与基础 init 配置)。
- OrangeFox 适配参考：[koaaN/android_device_realme_lafa-orangefox](https://github.com/koaaN/android_device_realme_lafa-orangefox) (`R12`, Apache-2.0 / GPL-3.0-or-later)。
- 官方构建体系：[OrangeFox Recovery Project](https://gitlab.com/OrangeFox) (`Manifest` `fox_16.0`, `vendor/recovery` `main`, `sync`)。
- 本仓库构建与配置文件分别保留原始 `Apache-2.0` 与 `GPL-3.0-or-later` SPDX 声明；**不包含任何原厂 `.img` 固件镜像或密钥文件**。
