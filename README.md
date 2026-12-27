# iphone18promax5ga（运营商 5GA 助手）

美版 iPhone 18 Pro Max 运营商 5G / 5GA 参数配置工具。

- **已实测**：中国移动（46000，n41 频段跑出 5GA）、中国广电（46015）5GA 正常激活与驻留。
- **适配备用（未经真机插卡实测）**：中国联通、中国电信按相同原理完成官方参数适配，不保证所有环境可用。
- **适用前提**：美版**有锁**机器仍需配合原有可用的卡贴/解锁环境，**本工具不破解运营商网络锁**。

## 未签名安装包下载（最新版 v1.3.5）
请使用爱思助手 Apple ID 签名、AltStore / SideStore 等方式**使用你自己的账号自签**后安装（纯未签名包，不包含任何开发者证书/描述文件）。请勿使用他人证书代签的安装包。
- **Release 直接下载（推荐）**：[Operator5GA_1.3.5_unsigned.ipa](https://github.com/biglod/iphone18promax5ga/releases/download/v1.3.5/Operator5GA_1.3.5_unsigned.ipa)
- 仓库内文件下载：[packages/Operator5GA_1.3.5_unsigned.ipa](https://github.com/biglod/iphone18promax5ga/raw/refs/heads/main/packages/Operator5GA_1.3.5_unsigned.ipa)
- 最新 Release 页面：[Releases · biglod/iphone18promax5ga](https://github.com/biglod/iphone18promax5ga/releases/latest)

## 历史版本与安装包归档
仓库 `packages/` 目录与 GitHub Releases 均**长期保留所有历史版本安装包**，不会因发新版而删除或覆盖；每个 Release 均对应当时的源码 tag 与独立更新说明。

| 版本 | 更新重点 | Release 下载（含说明与校验值） | 仓库内历史包 |
| :--- | :--- | :--- | :--- |
| **v1.3.5**（最新） | 修复 CarrierLab 软链残留导致只有 LTE、恢复后误显示电信；纠正移动 IMSI 号段填归属域误导 | [v1.3.5](https://github.com/biglod/iphone18promax5ga/releases/tag/v1.3.5) | `packages/Operator5GA_1.3.5_unsigned.ipa` |
| v1.3.4 | 放出独立 5G 开关、修复 SupportedSIMs 号段不全与 PLMN 污染/软链归位 | [v1.3.4](https://github.com/biglod/iphone18promax5ga/releases/tag/v1.3.4) | `packages/Operator5GA_1.3.4_unsigned.ipa` |
| v1.3.3 | 修复 PLMN/IMS 归属域导致能上网打不了电话、新增手动 PLMN 选择 | [v1.3.3](https://github.com/biglod/iphone18promax5ga/releases/tag/v1.3.3) | `packages/Operator5GA_1.3.3_unsigned.ipa` |
| v1.3.2 | 新增 Overlay 原子替换兜底，缓解 root 属主原生文件 errno 13 | [v1.3.2](https://github.com/biglod/iphone18promax5ga/releases/tag/v1.3.2) | `packages/Operator5GA_1.3.2_unsigned.ipa` |
| v1.3.1 | 初始开源版（官方 74.0.2 底稿 + 6.2.162 PRI，支持移动/广电实测） | [v1.3.1](https://github.com/biglod/iphone18promax5ga/releases/tag/v1.3.1) | `packages/Operator5GA_1.3.1_unsigned.ipa` |

### v1.3.5 更新说明

**一、本次针对网友实测反馈的根因修复**
1. **修复「App 显示已开启 5G/5GA，右上角却一直是 LTE（4G）、打不了电话」**：查明部分机器此前用过其它改运营商工具，`CarrierXBundle.bundle` 底层运营商包软链残留指向 `CarrierLab.bundle` 测试目录，与写入的 Overlay 冲突。本版开启时会自动检测并把这类异常软链恢复为本卡官方运营商包（移动 `CMCC_cn`、联通 `Unicom_cn`、电信 `ChinaTelecom_USIM_cn`；广电已验证流程保持不变）。
2. **修复「恢复配置后设置里显示中国电信」**：原因是首次安装时的初始软链快照本身就指向了异常包。本版在恢复配置时也会自动纠偏这类指向 `CarrierLab.bundle` 或别家运营商官方包的初始异常软链（恢复后不额外加目录锁）。
3. **纠正「按 IMSI 号段填 PLMN」导致的移动打不了电话问题**：SIM 卡的 IMSI 号段（如移动 `46007`、`46002`）不等于 IMS 语音归属域！移动语音归属域统一是 `mnc000.mcc460`（对应 `46000`），照 IMSI 直填会注册被拒。已修正 PLMN 选择弹窗与问题指南说明：移动用户请优先选「自动」或手动选 `46000`。
4. **卡 2 未插卡时不再一直显示黄字「状态读取中」**：未识别到 SIM 时直接显示灰色「未检测到 SIM 卡或软链未就绪」，已识别但需授权读取时提示「配置待读取（点此处授权刷新）」。

**二、包含的 1.3.4 全部改进（从 1.3.3 升级一并获得）**
- 让联通、电信「独立 5G（SA）」与「独立 5G 语音」开关在系统设置中正常显示并默认开启（苹果官方底稿默认隐藏该开关）。
- 修复官方 `SupportedSIMs` 名单不全导致部分号段（如联通 `46006/46010`、电信 `46003/46005` 等）被系统忽略配置的问题。
- 修复手动 PLMN 污染同卡其它号段配置文件、切回「自动」时软链残留不归位的问题。
- 「更改」按钮改为醒目的浅蓝胶囊样式；加入拨号输入 `*3001#12345#*` 查询 PLMN 归属的提醒。
- 问题指南第 9 条改为支持网友用自己的 AI 通过电脑数据线自动读取日志与体检报告；第 5 条补充电话与上网同时不可用的完整排查步骤。

### 安装与升级说明
- 本包为**未签名 IPA**，包名 `com.cbn5g.helper.orbitb7636514` 不变，请使用爱思助手等工具自签后覆盖安装。
- 覆盖安装后若你之前手动选过 `46007` 等非归属域 PLMN，请改为「自动」重新点一次「开启 5G/5GA」，然后**手动关机再开机**生效。
- 若写入时报 `errno 1` / `errno 13`（Operation not permitted / Permission denied），多为自签证书或权限未生效，请重新自签或换签名方式。

### 校验值（SHA256）
`Operator5GA_1.3.5_unsigned.ipa`
SHA256: `553924037ebdaade1e9c4085c3a9384d0b324709483d794684fa11d04b376777`

<details>
<summary>点击展开历史版本更新说明存档（v1.3.4 / v1.3.3 / v1.3.2 / v1.3.1）</summary>

#### v1.3.4（合并版）
1. **打不了电话、换 PLMN 没效果？修复号段名单与 PLMN 切换逻辑**
   - **重点修复：部分号段写入后系统拒用配置**。排查发现官方 74.0.2 底稿的 `SupportedSIMs`（支持的 SIM 归属码名单）不全：联通只列了 `46001/46009`、电信只列了 `46011`、移动没列全部分号段。系统一旦发现 SIM 归属码不在这份名单里，就可能拒用这份 Overlay 配置。本版写入时会自动把**本卡 SIM 真实归属码合并进 `SupportedSIMs`**（原有项不动），保证本运营商各个号段都能正常匹配。
   - **修复「手动 PLMN → 切回自动」切不干净**：手动指定 PLMN 只作用于目标 PLMN 的文件，不污染其它号段文件；切回「自动」会自动把软链归位到本卡归属码对应的干净配置（只动本卡软链，不影响另一张卡）。同时修复了“未手动选过运营商时选 PLMN 不联动所属运营商”的问题。
   - **PLMN 查询与切换**：拨号键盘输入 **`*3001#12345#*`** 后拨打，在场测（Field Test）页看 MCC+MNC（如 46009）即 PLMN。切换入口在右上角「更改 ▾」→「PLMN 归属域」，先选「自动」，不行再换同运营商其它 PLMN，写入后**手动关机再开机**。若 SIM 卡内置 ISIM 身份或受卡贴语音策略限制，改 PLMN 可能不生效，也请确认号码已开通 VoLTE。

2. **「电话和上网同时不能用」排查指引已加入问题指南（第 5 条）**
   - PLMN 归属域只管语音注册，**管不了数据上网**！换遍 PLMN 还是电话、上网一起断，请按顺序自查：
     1) 打开「设置 → 蜂窝网络 → 对应卡 → **数据漫游**」开关（有锁机卡贴常被识别成漫游，不开漫游直接断网）；
     2) 把卡插普通手机上测一下（排除欠费或运营商风控停机），或进卡贴菜单点「重启 SIM 卡」排除假信号；
     3) 回本 App 对该卡点「恢复配置」并手动关机重启，先测原生状态；原生正常后再用「自动」重新开启。

3. **联通/电信「没有独立 5G」：开关已显示**
   - 官方底稿默认隐藏了「独立 5G」开关（`Show5GStandaloneSwitch=false`），本版移动/联通/电信写入时已默认放出「独立 5G」和「独立 5G 语音」开关。重启后去「设置 → 蜂窝网络 → 对应卡 → 语音与数据」确认「独立 5G」已打开（广电已验证方案保持原样不动）。
   - 若开关已开仍只有普通 5G（NSA）或 4G，多半是卡贴处于 **TMSI 解锁模式**（核心网限制无法做 SA 鉴权），需在卡贴菜单换支持 SA 的解锁模式（如 IMSI / QPE，切模式前建议先点「恢复配置」解锁目录锁）。5GA 另需当地基站支持对应频段。

4. **界面与名称优化**
   - 右上角「更改」改为蓝字浅蓝底胶囊按钮「更改 ▾」；App 桌面名称统一为「**5GA助手**」。

5. **日志排障升级：让你自己的 AI 自己读（问题指南第 9 条）**
   - **不用电脑**：App 点「生成体检」→ 手机自带「文件」App →「我的 iPhone」→ App 文件夹，长按 `deep_diag_latest.txt` 和 `engine_log.txt` 直接分享给你的手机 AI。
   - **插电脑**：保持 App 前台亮屏，复制第 9 条内置的提示词发给电脑上的 AI（或点指南右上角直接分享指南），AI 会自己用 `pymobiledevice3` 拉日志、下发只读诊断拿结果（已限制未经你同意不准下写入指令）。
   - 同时修复了主页刷新每 3 秒刷屏“使用现有 Overlay 作为底稿”把真实报错顶掉的问题，以及个别报错文案串扰的问题。
   - 备注：遇到 `chmod 0755 ... errno 1` 提示时手机已自动回滚、配置没坏，多因自签沙盒豁免或目录属主限制，请确认自签正常并保持 App 前台亮屏重试。
- 本版文件 SHA256：`aec2d1226497cffcc5b794ceb1162325887c528ddcaf1a3cebf9ee3c0eb4a119`

#### v1.3.3
- **修复部分号码「能上网但打不了电话」（PLMN / IMS 归属域适配）**：旧版在读取不到 SIM 码时会把联通 IMS 语音域名兜底写死为 `ims.mnc001.mcc460.3gppnetwork.org`（对应 `46001`），导致归属 `46009` 等其他 PLMN 的号码注册不上语音域、电话打不出去。本版默认「自动」模式不再硬编码该域名，保留官方原生 IMS 配置，由系统按 SIM 卡真实 IMSI 自动匹配归属域。
- **新增手动 PLMN 归属域选项**：点击卡片右上角「更改」→「PLMN 归属域」，可按运营商切换：联通 `46001 / 46006 / 46009 / 46010`、移动 `46000 / 46002 / 46007 / 46008`、电信 `46011 / 46003 / 46005`。手动指定后会同步对齐 `CarrierDomain`、`SupportedSIMs` 及本卡 Overlay 软链指向，卡片副行会显示当前 PLMN。选定后需重新点「开启 5G/5GA」写入并关机重启生效。
- **修复「问题指南」只有点四个字才可点击的问题**：现整张「问题指南」卡片任意位置点击均可打开；指南正文同步新增「能上网但打不了电话（VoLTE / VoNR）怎么办？」排查指引。
- 继续沿用上一版的写入兼容修复（同目录临时文件写入后原子替换兜底，解决部分设备原生 Overlay 文件属主为 `root` 时报 `Permission denied (errno 13)` 的问题）及写前快照、失败自动回滚保护。
- 请使用爱思助手 Apple ID 签名、AltStore / SideStore 等方式**使用你自己的账号自签**后安装。
- 请勿下载或使用他人证书代签的安装包（个人证书绑定设备 UDID，他人代签包既装不上也可能被篡改，并涉及隐私泄露）。
- 本版文件 SHA256：`1f6f06d755abfdd0ae71cfc3cfce34633d75996ff0402afc2a4efce56c8bf5f2`

#### v1.3.2
- 修复部分设备因系统原生 Overlay 文件属主为 `root` 导致写入时报 `open ... Permission denied (errno 13)` 而中止的问题：新增同目录临时文件写入后原子替换（`rename`）兜底，保留写前完整快照与失败自动回滚。
- 写入异常提示中附带文件属主、权限位与当前进程身份，便于快速定位权限问题。
- 请使用爱思助手 Apple ID 签名、AltStore / SideStore 等方式**使用你自己的账号自签**后安装。
- 请勿下载或使用他人证书代签的安装包（个人证书绑定设备 UDID，他人代签包既装不上也可能被篡改，并涉及隐私泄露）。
- 本版文件 SHA256：`501eb4196cc5c5aa8e32e5bf16a43137f7169ec021ed0384bb51834afff2542a`

#### v1.3.1（初始开源版）
- 首个公开开源版本（对应 commit `281ef43`）：基于 X80 基带，写入官方 6.2.162 PRI 及配套签名，以官方 74.0.2 IPCC 深度合并还原纯净配置底稿并保留官方 IMS 信令参数，`73.0` 与 `74.0.2` Overlay 统一写入并保持原生运营商 Bundle 软链。
- 已实测中国移动（46000，n41 频段）与中国广电（46015）5GA 驻留；联通、电信为同原理初始适配。
- 本版文件 SHA256：`7571518290e2c0ce2669bc95cfec01db46b3525f7fb88d3fd61175331b3bad12`

</details>

## 原理简述
美版 iPhone 18 Pro Max 采用与 iPhone 17 系列相同的 X80 基带。
本工具利用 hotd0g / worse_query 获取系统运营商配置目录的临时访问权限，在**不修改基带固件、不破坏系统签名**的前提下：
1. 写入匹配基带的官方 **PRI** 文件（6.2.162）及配套官方签名；
2. 以官方 74.0.2 IPCC（`carrier.plist` 与 `overrides` 递归深度合并）还原纯净配置底稿，完整保留 `IMSConfig.Signaling` 官方 IMS 信令参数；
3. 将 `73.0` 与 `74.0.2` Overlay 统一写入，并保持原生运营商 Bundle 软链指向；
4. 开启目录防回写锁，写入完成后持久保存在系统中，App 签名 7 天到期也不影响已生效配置。

许多旧工具（基于 CarrierLab / LockIPCC 思路）虽已能触发部分 5G 参数，但因缺乏完整的国内运营商 IMS 信令参数适配，IMS 注册与 IPv6 承载协商异常，常表现为开关飞行模式闪现一下 5G 后掉回 4G。本工具通过完整官方配置与官方 PRI 对齐大幅改善驻留稳定性。

## 使用方法
1. 用你自己的 Apple ID 自签 `packages/Operator5GA_1.3.5_unsigned.ipa` 并安装（证书 7 天有效足够完成写入）。
2. 打开 App（纯本地运行，无任何联网上报），主页自动识别卡 1 / 卡 2 运营商。
3. 点击对应卡片 **「开启 5G/5GA」**，工具会在写入前自动备份原配置并显示进度。若出现能上网但打不了电话，可先在右上角「更改」→「PLMN 归属域」切换归属域后再写入。
4. 写入成功后 **手动关机再开机**（滑动关机，等屏幕全黑约 10 秒后再按电源键开机）。
5. 开机后进入「设置 → 蜂窝网络 → 对应 SIM → 蜂窝数据选项（语音与数据）」，选择「启用 5G」或「自动 5G」，等待 1～2 分钟网络注册。
6. 如需还原：点击对应卡片的「恢复配置」（单卡独立恢复，不回滚另一张卡的配置），再手动关机重启。

## 调试与日志
App 内置数据线 USB 日志通道（保持 App 在前台运行）：
- 沙盒 `Documents/engine_log.txt`：工具执行日志。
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
