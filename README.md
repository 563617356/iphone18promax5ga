# iphone18promax5ga（运营商 5GA 助手）

美版 iPhone 18 Pro Max 运营商 5G / 5GA 参数配置工具。

- **已实测**：中国移动（46000，n41 频段跑出 5GA）、中国广电（46015）5GA 正常激活与驻留。
- **适配备用（未经真机插卡实测）**：中国联通、中国电信按相同原理完成官方参数适配，不保证所有环境可用。
- **适用前提**：美版**有锁**机器仍需配合原有可用的卡贴/解锁环境，**本工具不破解运营商网络锁**。

## 未签名安装包下载（最新版 v1.3.5 · 构建 16）
请使用爱思助手 Apple ID 签名、AltStore / SideStore 等方式**使用你自己的账号自签**后安装（纯未签名包，不包含任何开发者证书/描述文件）。请勿使用他人证书代签的安装包。
- **Release 直接下载（推荐）**：[Operator5GA_1.3.5_unsigned.ipa](https://github.com/biglod/iphone18promax5ga/releases/download/v1.3.5/Operator5GA_1.3.5_unsigned.ipa)
- 仓库内文件下载：[packages/Operator5GA_1.3.5_unsigned.ipa](https://github.com/biglod/iphone18promax5ga/raw/refs/heads/main/packages/Operator5GA_1.3.5_unsigned.ipa)
- 最新 Release 页面：[Releases · biglod/iphone18promax5ga](https://github.com/biglod/iphone18promax5ga/releases/latest)

## 当前版本 v1.3.5 更新说明

> **重要更新说明**：本次为 `v1.3.5` 原地修复更新（版本号保持 `1.3.5` 不变，构建号升至 `16` 方便覆盖安装，GitHub 仅保留 `v1.3.5` 这一个 Release 与安装包）。修复了此前构建（15）在移动/双卡场景下出现的「独立 5G 开关消失」与「打电话空信号」问题，请所有移动卡及双卡用户重新下载覆盖安装。

- **Bundle ID**：`com.cbn5g.helper.orbitb7636514`（与旧版一致，可直接覆盖安装）
- **安装包**：`Operator5GA_1.3.5_unsigned.ipa`（未签名版，供爱思助手自签）
- **SHA256**：`ec5f46e6312ee1bbb0f29524aea64ed8b21a8a76e0df04f93af88933a15ab7aa`
- **文件大小**：423,293 字节

## 本次紧急修复内容（源码与日志严格如实）

1. **修复「独立 5G（SA）开关消失」**
   - 根因：官方 74.0.2 底稿中 `Show5GStandaloneSwitch` 原值为 `False`（隐藏开关），旧构建原样照抄未覆写为 `YES`，且日志误写为固定字符串 `SA开关显示=YES`。
   - 修复：显式写入 `Show5GStandaloneSwitch = YES` 与 `Enable5GStandaloneByDefault = YES`（保留完整官方 IMS 信令参数，不强开 `ShowVoNRSwitch` 以免双卡下 VoNR 呼叫异常）。写入后逐项读回并**硬性断言**真实值为 YES，断言不通过立即中止并自动回滚，日志打印真实读回值，杜绝假成功。

2. **修复「移动双卡打电话空信号」**
   - **取消系统目录不可变锁（核心诱因）**：旧构建写入后会对 `Carrier Bundles` 下的 `Library`、`QPE`、`BundleLinks`、`Library/Preferences`、`Overlay` 共 5 个目录统一加 `0555`（不可写）+ `uchg`（`UF_IMMUT`）目录锁，导致打电话触发 IMS/回落时系统无法正常写入动态状态文件而掉信号。现改为按快照恢复各目录原始可写权限并清除目录 `uchg` 锁。
   - **双卡槽位防串号**：修正 `CTTelephonyNetworkInfo.serviceSubscriberCellularProviders` 在 `"0"/"1"` 与 `"1"/"2"` 两套键索引下的槽位映射，杜绝卡 1 误读卡 2 号码导致跨运营商误判。
   - **防跨卡文件覆盖与双软链乱改**：Overlay 写入范围严格按本运营商官方号段过滤（软链若指向另一张卡/其他运营商文件则安全跳过，找不到本运营商文件时零改动中止）；不再凭空新建其他号段文件；不再把 `carrier` 与 `operator` 两根软链强行合并指向同一文件（已指向本运营商本次写入文件的原生软链一律保留各自指向不动）。
   - **修正手动 PLMN 归属域拼写错误**：移除按所选 PLMN 直拼 `ims.mnc007.mcc460...` 等错误域名的逻辑，IMS 归属域保持运营商官方原生（移动统一为 `ims.mnc000.mcc460.3gppnetwork.org`），手动 PLMN 仅写入 `SupportedSIMs` 并绑定对应号段文件。`SupportedSIMs` 不再混入非本运营商号段。

3. **保留此前 v1.3.5 已上线的修复**
   - 三家卡 Bundle 软链若指向 `CarrierLab.bundle` 或别家官方包时自动纠偏回官方运营商包；状态栏「未检测到 SIM / 待读取」文案区分；广电（`cbn`）已验证分支保持原样零改动。

## 更新后操作步骤（重要）
1. 用爱思助手覆盖安装新的未签名 IPA 并自签。
2. **推荐先点一次「恢复原配置」**（彻底清掉旧构建留下的目录锁与软链改动），**再点一次「开启 5G/5GA」**。
3. 完成后优先在卡贴菜单点 **「SIM 卡应用程序 → 重启 SIM 卡」**，或**手动关机再开机**（普通重启若未生效，重启 SIM 卡通常即可触发配置重读）。
4. 到「设置 → 蜂窝网络 → 对应卡 → 语音与数据」确认「独立 5G」开关显示并已打开，然后**实际拨打一通电话验证通话与信号稳定性**。也可在 App 日志/体检页查看真实 `Show5GStandaloneSwitch=1`。


### 保留的 v1.3.5 其他基础修复
- 三家卡 Bundle 软链若指向 `CarrierLab.bundle` 或别家官方包时自动纠偏回官方运营商包（移动 `CMCC_cn`、联通 `Unicom_cn`、电信 `ChinaTelecom_USIM_cn`），改善 App 显示已开启但状态栏只有 LTE、恢复后误显示其他运营商的问题。
- 卡 2 未插卡时直接显示灰色「未检测到 SIM 卡或软链未就绪」，已识别但需授权时提示「配置待读取」，不再一直刷黄字「状态读取中」。

## 原理简述
美版 iPhone 18 Pro Max 采用与 iPhone 17 系列相同的 X80 基带。
本工具利用 hotd0g / worse_query 获取系统运营商配置目录的临时访问权限，在**不修改基带固件、不破坏系统签名**的前提下：
1. 写入匹配基带的官方 **PRI** 文件（6.2.162）及配套官方签名；
2. 以官方 74.0.2 底稿完整保留 `IMSConfig.Signaling` 官方 IMS 信令参数，显式开启 `Show5GStandaloneSwitch` 并写后读回硬校验；
3. 严格按本运营商号段写入已存在的 Overlay 文件并保留各卡原生软链分工指向，不对 `Library`、`QPE` 等系统运行目录施加 `uchg` 不可变锁，避免干扰通话状态切换与配置重载。

## 使用方法
1. 用你自己的 Apple ID 自签 `packages/Operator5GA_1.3.5_unsigned.ipa` 并安装（证书 7 天有效足够完成写入）。
2. 打开 App（纯本地运行，无任何联网上报），主页自动识别卡 1 / 卡 2 运营商。
3. 点击对应卡片 **「开启 5G/5GA」**，工具会在写入前自动备份原配置并显示进度。PLMN 归属域默认建议选「自动」（移动 IMS 归属域统一为 `mnc000`，IMSI 号段不等于语音归属域，切勿照号段直填）。
4. 写入成功后 **手动关机再开机**（滑动关机，等屏幕全黑约 10 秒后再按电源键开机），或进卡贴菜单点「SIM 卡应用程序 → 重启 SIM 卡」。
5. 开机后等待 1～2 分钟信号稳定，进入「设置 → 蜂窝网络 → 对应 SIM → 蜂窝数据选项（语音与数据）」确认「启用 5G」与「独立 5G」开关已打开。
6. 如需还原：点击对应卡片的「恢复配置」（单卡独立恢复，不回滚另一张卡的配置），再手动关机重启。

## 调试与日志
App 内置数据线 USB 日志通道（保持 App 在前台运行）：
- 沙盒 `Documents/engine_log.txt`：工具执行日志（如实打印写后读回的真实 `Show5GStandaloneSwitch` 值）。
- 沙盒 `Documents/deep_diag_latest.txt`：详细配置体检报告（可在 App「日志 → 体检 → 生成体检」生成）。
- 可使用 `pymobiledevice3 apps pull <bundle_id> Documents/engine_log.txt ./engine_log.txt`（house_arrest 方式）或 Xcode / 爱思文件管理读取。

## 风险声明
- 修改系统运营商配置存在导致短暂无服务、配置回滚等风险；工具虽提供自动备份与失败回滚，但**刷机风险自负**。
- iOS 系统大版本升级、抹除设备后配置可能被还原或失效，请勿在配置异常时强行升级系统。

## 开源协议与第三方致谢
本项目包含并修改了 GPL-3.0-or-later 开源组件，整体以 **GPL-3.0-or-later** 协议发布（详见 `LICENSE` 与 `NOTICE.txt`）：

- **hotd0g** — by Simon Münch ([@lostfnm](https://github.com/lostfnm)), GPL-3.0-or-later  
  来源：https://github.com/lostfnm/hotd0g
- **worse_query / WQ Files (WQAccess)** — by Taj C ([@forcequitOS](https://github.com/forcequitOS)), GPL-3.0-or-later  
  来源：https://github.com/forcequitOS/worse_query
- 运营商 Bundle / Overlay 软链与配置适配思路参考自 **CarrierLab**、**LockIPCC** 等社区开源项目。

作者未授权任何第三方收费代刷或倒卖本工具。二次使用与分发请遵循 GPL-3.0 协议并保留上述原作者署名与许可证。
