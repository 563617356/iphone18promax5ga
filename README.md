# iphone18promax5ga（运营商 5GA 助手）

美版 iPhone 18 Pro Max 运营商 5G / 5GA 参数配置工具。

- **已实测**：中国移动（46000，n41 频段跑出 5GA）、中国广电（46015）5GA 正常激活与驻留。
- **适配备用（未经真机插卡实测）**：中国联通、中国电信按相同原理完成官方参数适配，不保证所有环境可用。
- **适用前提**：美版**有锁**机器仍需配合原有可用的卡贴/解锁环境，**本工具不破解运营商网络锁**。

## 未签名安装包下载（最新版 v1.3.7 · 构建 19 · 云编译）
请使用爱思助手 Apple ID 签名、AltStore / SideStore 等方式**使用你自己的账号自签**后安装（纯未签名包，不包含任何开发者证书/描述文件）。请勿使用他人证书代签的安装包。
- **Release 直接下载（推荐）**：[Operator5GA_1.3.7_unsigned.ipa](https://github.com/563617356/iphone18promax5ga/releases/download/v1.3.7/Operator5GA_1.3.7_unsigned.ipa)
- 最新 Release 页面：[Releases · 563617356/iphone18promax5ga](https://github.com/563617356/iphone18promax5ga/releases/latest)
- 云编译工作流页面（可手动触发/查看构建日志）：[Build & Release Unsigned IPA](https://github.com/563617356/iphone18promax5ga/actions/workflows/build-release.yml)

### 历史版本下载
| 版本 | 说明 | 下载 |
| :--- | :--- | :--- |
| v1.3.7（当前推荐 · 云编译） | 功能代码与 v1.3.6 完全一致；新增 GitHub Actions 云端构建发布流程，Intel macOS runner 交叉编译 arm64 | [Release](https://github.com/563617356/iphone18promax5ga/releases/tag/v1.3.7) / [IPA](https://github.com/563617356/iphone18promax5ga/releases/download/v1.3.7/Operator5GA_1.3.7_unsigned.ipa) |
| v1.3.6 | 回归 1.3.1 稳定基线，恢复目录防回写锁与原生软链保护，新增微信赞赏码（上游 [biglod/iphone18promax5ga](https://github.com/biglod/iphone18promax5ga) 发布） | [Release](https://github.com/biglod/iphone18promax5ga/releases/tag/v1.3.6) / [IPA](https://github.com/biglod/iphone18promax5ga/releases/download/v1.3.6/Operator5GA_1.3.6_unsigned.ipa) |
| v1.3.5 | 构建 16。注意：该版移除了目录防回写锁，部分环境下配置会被系统/卡贴回写导致联通过一阵掉回 LTE，建议升级到 v1.3.6 及以上 | [Release](https://github.com/biglod/iphone18promax5ga/releases/tag/v1.3.5) / [IPA](https://github.com/biglod/iphone18promax5ga/releases/download/v1.3.5/Operator5GA_1.3.5_unsigned.ipa) |

## 当前版本 v1.3.7 更新说明（云编译版）

- **Bundle ID**：`com.cbn5g.helper.orbitb7636514`（与旧版一致，可直接覆盖安装，原备份保留）
- **安装包**：`Operator5GA_1.3.7_unsigned.ipa`（未签名版，供爱思助手等自签）
- **更新内容**：
  - **功能代码与 v1.3.6 完全一致**（运营商配置引擎未做任何逻辑改动，请继续参考下方 v1.3.6 的说明与操作步骤）。
  - 新增 GitHub Actions 云端构建/发布工作流 `.github/workflows/build-release.yml`：在 **Intel macOS runner**（`macos-15-intel`，无 Apple Silicon 排队）上使用 Xcode 官方 iPhoneOS SDK / clang 交叉编译 arm64 未签名 IPA，推送 `v*` tag 或手动触发即自动创建 Release 并附带 IPA。
  - `build_standalone.sh` 支持 `APP_VERSION` / `APP_BUILD` 环境变量覆盖版本号；本地存在私有 `toolchain/`（LLVM17 + iPhoneOS16.5 SDK）时仍优先离线工具链，否则自动回退到 `xcrun`。
  - 版本号同步为 `1.3.7`（Build `19`）；SHA256 与文件大小以对应 Release 说明为准（每次构建压缩时间戳不同，哈希会有差异，属正常现象）。

## v1.3.6 更新说明（v1.3.7 功能代码与之一致）

- **Bundle ID**：`com.cbn5g.helper.orbitb7636514`（与旧版一致，可直接覆盖安装，原备份保留）
- **安装包**：`Operator5GA_1.3.6_unsigned.ipa`（未签名版，供爱思助手等自签）
- **SHA256**：`315d14c02b1cf0c704c64b4f71d45f8a82e18ce86818969f36bda964d1046a58`
- **文件大小**：593,168 字节

### 一、为什么 1.3.5 会出现「联通又掉了变 LTE」「65 键变 63 键」？

对照 1.3.1 源码逐行复查后，定位到后续版本改坏的几个关键点：

1. **误删了 1.3.1 就有的目录防回写锁**：1.3.1 写入完成后会对 Carrier Bundles 下的 `BundleLinks`、`Library`、`Preferences`、`Overlay`、`QPE` 五个子目录加 `0555 + uchg` 防回写保护。1.3.5（构建 16）去掉后，卡贴「重启 SIM 卡」或系统重选网可能把写好的 Overlay 回写成不带 `DerPri` 两键的原生状态（这就是体检看到「65 键变 63 键、DerPri 变无，但 `CMCC5GA.bundle` 里素材还在」的原因——素材没被删，只是挂载配置被还原了），联通也会因此「刚写好能用，过一阵又掉回 LTE」。
2. **之前版本对现存软链干预过多**：1.3.4/1.3.5 加入了「自动合并/重定向两根 Overlay 软链」，并把指向 `CarrierLab.bundle` 的 `CarrierBundle`/`OperatorBundle` 软链强行改成系统官方包。但很多卡贴/解锁架子本身依赖 `CarrierLab.bundle` 或特定软链指向工作，强改反而会破坏卡贴承载，引发联通掉 LTE 或通话异常。作者真机测试正常，是因为本机卡贴环境和软链初始状态与这部分网友不同，没踩到这些干预点。
3. **联通的 IMS 归属域被误删**：早期为修「移动按 46007 拼出 `mnc007` 域名导致打不了电话」，从 1.3.3 起把「不写归属域」一刀切用到了联通身上。实际上移动统一用 `mnc000`，而联通/电信的归属域按号段区分（如联通 46001→`mnc001`、46009→`mnc009`，电信 46003→`mnc003`）。
4. **独立 5G 开关代码在 1.3.4 合并提交中被覆盖丢失**：`Show5GStandaloneSwitch` 只决定「设置里是否显示独立 5G 开关」，不直接决定能否驻留 5G/5GA。该写入曾在 1.3.4 初版存在，随后在合并提交里被覆盖删掉，却残留了写死的假日志 `SA开关显示=YES`。

### 二、v1.3.6 改了什么？（回归 1.3.1 稳定基线，最小增量修正）

- **恢复 1.3.1 的目录防回写锁**：仅在全部写入成功（`ok`）后，重新对那 5 个子目录施加 `0555 + uchg` 保护，并逐一真实读回 `mode` 与 `UF_IMMUT` 状态打印日志（中途失败不加锁并自动回滚快照）。点「恢复配置」时会先自动解锁目录，再按最初安装前快照原样回滚，不做额外软链纠偏。
- **已存在的软链一律不动（对齐 1.3.1 克制策略）**：不再改动指向 `CarrierLab.bundle` 的承载软链（仅纠偏指向本工具自建 PRI 目录的误改）；不合并、不强重定向 `carrier`/`operator` 两根 Overlay 软链，已存在 100% 保留原指向，仅缺失时补齐。
- **分运营商正确处理 IMS 归属域**：
  - **移动**：保持官方底稿原生 `mnc000` 归属域完全不动，绝不按 IMSI 号段直拼 `mnc007`；
  - **联通 / 电信**：恢复按本卡真实号段（必须在对应运营商官方号段列表内）写入对应 `ims.mncXXX.mcc460.3gppnetwork.org` 与 `impi/impu` 格式，底稿自带的 `Voice / Signaling / Media` 官方 IMS 信令参数完整保留；手动 PLMN 按所选号段对齐参数（电信自动兜底优先本卡真实码或 `46003`，不误落 `46011`）。
- **只写安全的已存在文件，双卡不串号**：严格槽位映射读取双卡运营商；只写属于本运营商号段的已存在 Overlay 文件及本卡软链指向的 `Overlay/` 目录内配置文件，绝不凭空新建号段文件，绝不碰另一张卡或别家号段文件；写入范围与「恢复配置」白名单严格对齐，保证可还原。
- **显示「独立 5G」开关，VoNR 保持官方原值**：真实写入 `Show5GStandaloneSwitch=YES`、`Enable5GStandaloneByDefault=YES` 并做写后读回硬断言（失败自动回滚）；`ShowVoNRSwitch` 保持官方原值不强开。
- **广电（CBN）分支零改动**：广电安装代码与已验证稳定版本逐字节一致。
- **新增微信赞赏码**：主页赞赏卡片与赞赏页支持支付宝、微信双码并排展示与分别保存（纯 UI 改动，与引擎无关）。

## 更新后操作步骤（重要）
1. 用爱思助手覆盖安装新的未签名 IPA 并自签。
2. **从 1.3.5 升级建议先清一次旧软链状态**：打开 App 对开启过的卡点一次 **「恢复配置」**，然后**手动关机再开机**。
3. 再点一次 **「开启 5G/5GA」**，等待日志显示目录防回写保护读回 `mode=0555, uchg=有`。
4. 再次**手动关机再开机**，等待 1～2 分钟信号注册后查看右上角图标；到「设置 → 蜂窝网络 → 对应卡 → 语音与数据」确认「独立 5G」开关显示并已打开。
5. 注意：开启后带有目录防回写锁，若需进卡贴菜单切换解锁模式，请先点「恢复配置」解锁，再去卡贴菜单操作。

## 原理简述
美版 iPhone 18 Pro Max 采用与 iPhone 17 系列相同的 X80 基带。
本工具利用 hotd0g / worse_query 获取系统运营商配置目录的临时访问权限，在**不修改基带固件、不破坏系统签名**的前提下：
1. 写入匹配基带的官方 **PRI** 文件（6.2.162）及配套官方签名到独立载体目录，通过 `DerPriFileVersion` 与 6 层 `../` 的 `DerPriFileName` 相对路径挂载；
2. 以官方 74.0.2 纯净底稿保留 `IMSConfig` 信令参数（移动保留原生 `mnc000` 归属域；联通/电信按号段对齐归属域），写入显示「独立 5G」开关并写后读回硬校验；
3. 保留卡贴与系统现有的软链架子不动，只写属于本运营商的已存在 Overlay 文件，并在写入成功后开启 5 个目录的 `0555 + uchg` 防回写保护，防止系统或卡贴回写配置导致掉 LTE。

## 使用方法
1. 用你自己的 Apple ID 自签 `Operator5GA_1.3.7_unsigned.ipa`（见上方 Release 下载，或 `packages/` 内历史版本）并安装（证书 7 天有效足够完成写入）。
2. 打开 App（纯本地运行，无任何联网上报），主页自动识别卡 1 / 卡 2 运营商。
3. 点击对应卡片 **「开启 5G/5GA」**，工具会在写入前自动备份原配置并显示进度。PLMN 默认建议选「自动」（移动 IMS 归属域统一为 `mnc000` 不可直填 IMSI 号段；联通/电信自动按本卡真实号段匹配归属域）。
4. 写入成功后 **手动关机再开机**（滑动关机，等屏幕全黑约 10 秒后再按电源键开机）。
5. 开机后等待 1～2 分钟信号稳定，进入「设置 → 蜂窝网络 → 对应 SIM → 蜂窝数据选项（语音与数据）」确认「启用 5G」与「独立 5G」开关已打开。
6. 如需还原或进卡贴菜单改解锁模式：先点击对应卡片的「恢复配置」（自动解除目录防回写锁，只还原当前卡的软链与配置），再手动关机重启。

## 调试与日志
App 内置数据线 USB 日志通道（保持 App 在前台运行）：
- 沙盒 `Documents/engine_log.txt`：工具执行日志（如实打印写后读回的真实键值与目录锁状态）。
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
