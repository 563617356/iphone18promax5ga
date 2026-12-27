# iphone18promax5ga（运营商 5GA 助手）

美版 iPhone 18 Pro Max 运营商 5G / 5GA 参数配置工具。

- **已实测**：中国移动（46000，n41 频段跑出 5GA）、中国广电（46015）5GA 正常激活与驻留。
- **适配备用（未经真机插卡实测）**：中国联通、中国电信按相同原理完成官方参数适配，不保证所有环境可用。
- **适用前提**：美版**有锁**机器仍需配合原有可用的卡贴/解锁环境，**本工具不破解运营商网络锁**。

## 未签名安装包下载
直接下载仓库内 `packages/Operator5GA_1.3.4_unsigned.ipa`（纯未签名，不包含任何开发者证书/描述文件）：
- 浏览器打开：[Operator5GA_1.3.4_unsigned.ipa](https://github.com/biglod/iphone18promax5ga/raw/refs/heads/main/packages/Operator5GA_1.3.4_unsigned.ipa)
- Releases 备用下载：[Operator5GA_1.3.4_unsigned.ipa（Release）](https://github.com/biglod/iphone18promax5ga/releases/latest/download/Operator5GA_1.3.4_unsigned.ipa)

### v1.3.4 更新说明

1. **修复联通/电信反馈「没有独立 5G」的开关显示问题**
   - 排查四家官方 74.0.2 底稿发现：`Enable5GStandaloneByDefault` 原本就是开启的，但 **`Show5GStandaloneSwitch` 默认为 `false`**，导致系统「语音与数据」里把「独立 5G」开关隐藏了，大家看不到也开不了。
   - 本版移动 / 联通 / 电信写入时默认将 `Show5GStandaloneSwitch` 与 `ShowVoNRSwitch` 设为显示，`Enable5GStandaloneByDefault` 保持开启（广电已验证方案保持只改两键原样不动）。
   - 安装重启后请到 **「设置 → 蜂窝网络 → 对应卡 → 蜂窝数据选项（语音与数据）」确认「独立 5G」开关已打开**。
   - 诚实提醒：如果「独立 5G」开关已打开，依然只有 4G 或普通 5G（NSA），**很可能是卡贴正处于 TMSI 解锁模式**（核心网只放行 4G 和 NSA，无法完成 SA 独立组网鉴权），需在卡贴菜单切换至支持 SA 的解锁模式（如 IMSI / QPE）；5GA 还需要当地基站支持对应频段。详情已写进 App 内「问题指南」第 3 条。

2. **加入 `*3001#12345#*` 查 PLMN 归属提醒 + 修复 PLMN 联动缺陷**
   - 在 PLMN 选择弹窗和「问题指南」第 5 条加入提醒：**拨号键盘输入 `*3001#12345#*` 后拨打**，进入场测（Field Test）页查看 MCC+MNC（如 46009）即为 PLMN 归属。
   - 修复审查发现的真实逻辑 bug：此前未手动选过运营商时，手动选择某个 PLMN 不会自动联动切换对应运营商，导致写入仍按原识别运营商执行；现已修复，选 PLMN 会自动对齐所属运营商。

3. **「更改」按钮显眼化 + 桌面名称统一为「5GA助手」**
   - 卡片右上角原本不起眼的灰色小字「更改」改为蓝字浅蓝底描边胶囊按钮「更改 ▾」。
   - App 桌面名称与构建配置统一为 **`5GA助手`**（清除残留的「广电/运营商」旧字样，与软件全运营商定位一致；包名不变）。

4. **问题指南第 9 条改版：让大家自己的 AI 自己读取排查**
   - **方式一（不用电脑）**：本 App 点「生成体检」后，直接在手机自带「文件」App →「我的 iPhone」→ App 文件夹里，长按 `deep_diag_latest.txt` 和 `engine_log.txt` 一键分享给自己的手机 AI。
   - **方式二（连电脑）**：指南内置一段可整段复制的提示词（或点指南右上角直接分享整篇指南），电脑上的 AI 收到后可自己调用 `pymobiledevice3` 拉取日志、下发只读 `diag` / `status` 诊断指令（指南中明确约束 AI 未经用户同意不得下发写入类指令）。
   - 同步升级 USB 诊断协议：`slot` 兼容数字与字符串、`install` 支持单次临时 `plmn` 参数（不改动手机保存的偏好）、`result.json` 新增 `recent_logs`（本次任务完整执行日志），AI 只看 `result.json` 就能拿到全部排障信息。

5. **逻辑审查与稳定性小修**
   - 修复主页状态轮询每次只读查询都触发「使用该运营商现有 Overlay 作为底稿」日志、把真实报错顶出屏幕的问题（状态查询现在完全静默，安装规划时才正常打日志）。
   - 消除根目录权限预检的临时错误码污染后续 PRI 目录报错文案的隐患。
   - 关于网友截图中的 `chmod 0755 ... Carrier Bundles: Operation not permitted (errno 1)`：触发后 App 已在毫秒级自动回滚，手机原配置未被改坏；此类报错多因自签包未正确获得沙盒目录读写授权或系统目录属主限制（errno 1 为属主/授权层面拒绝，不同于普通文件权限 errno 13）。请确认自签工具与签名描述文件权限正常，并保持 App 在前台亮屏重试。

## 原理简述
美版 iPhone 18 Pro Max 采用与 iPhone 17 系列相同的 X80 基带。
本工具利用 hotd0g / worse_query 获取系统运营商配置目录的临时访问权限，在**不修改基带固件、不破坏系统签名**的前提下：
1. 写入匹配基带的官方 **PRI** 文件（6.2.162）及配套官方签名；
2. 以官方 74.0.2 IPCC（`carrier.plist` 与 `overrides` 递归深度合并）还原纯净配置底稿，完整保留 `IMSConfig.Signaling` 官方 IMS 信令参数；
3. 将 `73.0` 与 `74.0.2` Overlay 统一写入，并保持原生运营商 Bundle 软链指向；
4. 开启目录防回写锁，写入完成后持久保存在系统中，App 签名 7 天到期也不影响已生效配置。

许多旧工具（基于 CarrierLab / LockIPCC 思路）虽已能触发部分 5G 参数，但因缺乏完整的国内运营商 IMS 信令参数适配，IMS 注册与 IPv6 承载协商异常，常表现为开关飞行模式闪现一下 5G 后掉回 4G。本工具通过完整官方配置与官方 PRI 对齐大幅改善驻留稳定性。

## 使用方法
1. 用你自己的 Apple ID 自签 `packages/Operator5GA_1.3.4_unsigned.ipa` 并安装（证书 7 天有效足够完成写入）。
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
