<h4 align="center">
  <strong>简体中文</strong> | <a href="../README_en.md">English</a>
</h4>

<h1 align="center">⚡ Fluxora</h1>
<p align="center">
  <strong>Open-source cross-platform Mihomo routing client</strong>
</p>

**Fluxora 是一款使用 Mihomo(Clash Meta) 内核的多平台网络调试及规则分流客户端，也是 Bettbox 项目的独立延续版本**

秉承“清晰、可靠的路由”原则，Fluxora 专注于打造稳定、克制且易于理解的 Mihomo 控制界面。核心特性及实现目标：前台流畅高帧、后台省电无感，并以较少资源消耗长期稳定运行。

Fluxora意为: Make routing legible. - 更好的体验，亦开箱可用

我们的愿景：清晰的路由，平静的掌控。

[![Latest Release](https://img.shields.io/github/v/release/Tiam9173/fluxora?style=for-the-badge&logo=github&color=238636&label=Release)](https://github.com/Tiam9173/fluxora/releases/latest) [![Core](https://img.shields.io/github/v/release/MetaCubeX/mihomo?style=for-the-badge&logo=go&logoColor=white&color=8A2BE2&label=Mihomo)](https://github.com/MetaCubeX/mihomo/releases/latest)

<p align="center">
  <img src="../assets/images/fluxora_mark.svg" alt="Fluxora" />
</p>

---
### ✈️ Telegram 社区交流

</div>

<div align="left">

[![Telegram Group](https://img.shields.io/badge/Fluxora-Chat-2CA5E0?style=for-the-badge&logo=telegram&logoColor=white)](https://t.me/Fluxora_Group1) [![Telegram Channel](https://img.shields.io/badge/Fluxora-Channel-2CA5E0?style=for-the-badge&logo=telegram&logoColor=white)](https://t.me/Fluxora_Channel)

[![GitHub Discussions](https://img.shields.io/badge/Fluxora-Discussions-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Tiam9173/fluxora/discussions)

---
## 🚀 核心特性

* **开箱即用**：稳定的权限处理与舒适的 TUN/VPN 体验，大量预置优化细节，开箱即达可用状态。
* **精雕细琢**：打磨每处 UI 与功能交互细节，前台高帧率动画流畅，移动端低能耗，桌面端低占用。
* **安全守护**：内核紧跟 Mihomo 主线分支且积极适配最新特性，多平台保持严格的权限控制与校验。
* **稳定容错**：优化多平台极端场景下的边界问题并内置双重配置检测验证，媲美企业级的使用稳定性。
* **性能优先**：桌面端原生 ARM64 架构支持，提供硬件分级和 Flutter 以及原生优化，榨干硬件性能。
* **增强工具**：首个多平台无感智能启停、Android端休眠支持、一键禁用QUIC、托盘菜单增强等等。
* **可视化设置**：提供丰富参数的可视化调节界面，支持改动即时生效，无需繁琐修改配置。
* **首页小组件**：内置多款精致 Widget 小组件，在首页直观掌控实时网速与全局运行状态。
* **个性化定制**：支持丰富色彩主题、自定义图标/标题等，甚至还包含 10 种精美测速动画。
* **自定义适配**：提供首个JS覆写脚本可用的分流 UI 适配，以及自定义可用的可视化便捷开关。
* **专业编辑**：多平台内置高性能重构版code-forge编辑器，甚至可媲美专业级别的编辑器体验。
* **设备兼容**：持续维护面向旧版系统及老旧硬件的 Compatible 兼容版本，延长设备使用周期。
* **零隐私风险**：开源、无广告，全透明的 CI/CD 流程且接受全方位审计，杜绝后台隐私收集。
* **社区导向**：我们会认真评估社区反馈，优先对待高质量的 Issue，你的声音不会无故被淹没。

---
</div>

###   🛩️ 推荐服务
### 小众低调专线  〢  [百变小樱](https://www.bbxy01.com/v2/register?code=c09R)



--------------------------------
### 低价直连  〢  [良心云](https://xn--9kqz23b19z.com/#/register?code=VTnrQYAj)  〢  [吹雪云](https://xn--9kqs1lo79d.com/#/register?code=skKMTab7)  〢  [一分](https://xn--4gqx1hgtfdmt.com/#/register?code=AuCiXprV)

**简评** : ❚  大流量或资源机为主，跑路风险相对较低（也许大概可能），888G / 1000G不限时套餐通常更有性价比，量大管饱，价格低廉，适合要求不高的用户或备用流量及大流量下载选择

---
## 🛠️ 安装与下载

请前往 **[[Releases]](https://github.com/Tiam9173/fluxora/releases)** 页面下载最新适合您平台和系统的安装包


* **全平台桌面端**: 
**Windows 8.1+:** (x64/arm64)
**Linux Kernel 5.4+:** (x64/arm64)
**macOS 10.15+:** (Intel/Apple Silicon)
* **Android 8.0+:** Android (ARMv8/ ARMv7/ x86_64/ Universal) 
* **Android TV:** 已完整适配，可选 ARMv7 32位
* **鸿蒙 NEXT:** 可配合 [[卓易通]](https://harmonyos.cool/android-app) 使用

**其他安装方式:**<br>
**ArchLinux:** <code>yay -S fluxora-bin 或 paru -S fluxora-bin</code> (由[lyj404](https://github.com/lyj404/fluxora-aur)维护)<br>
**AMD64=v1:** <code>yay -S fluxora-compatible-bin 或 paru -S fluxora-compatible-bin</code> (由[VillagerTom](https://github.com/VillagerTom)维护)

---
##  常见问题

1.  **安装启动及安全问题**：
   - 安卓端设备，请检查**是否授予了充足的后台权限，并满足最低系统要求**:Android 8.0+
   - 桌面端旧设备，请检查系统平台架构**是否需要下载特定CPU等级的Compatible版本**
   - **安全相关：Fluxora 项目开源透明零隐私上传，当前代码已通过 Signpath 安全审计**

2.  **桌面端常见问题**：
   - Windows管理员权限：Fluxora在安装时已提前处理，**无需手动再次授权**
   - 无法开启TUN虚拟网卡：macOS和Linux**请确保输入正确密码给与权限授权**
   - 其他报错：请提供Debug信息，并**确保没有冲突的代理软件或服务正在运行**
   - 其他问题如持续存在，请提交ISSUE反馈

3.  **macOS安装注意事项**：
   - 根据所属平台(Intel/Apple Silicon)下载完成后，双击打开 Fluxora-macos-xx.dmg 文件
   - 将 Fluxora 图标拖拽至 Applications（应用程序）文件夹中即可完成安装
   - **安装或更新时避开系统安全拦截**（[由于当前暂未购买 Apple 开发者证书](https://support.apple.com/en-us/102445)）：
     - **推荐**：进入“应用程序”文件夹，**右键 Fluxora 图标**，选择 **“打开”**，在确认弹窗中再次点击 **“打开”** 即可
     - **备选**：如果直接双击被阻止，请前往 Mac 系统“设置” -> “隐私与安全性”，找到 Fluxora 并点击 **“仍要打开”**
   - 首次开启 TUN 模式时，系统会弹出密码授权窗口，请输入当前登录用户的密码以允许 Fluxora 配置网络

4.  **无法导入订阅链接**：
   - **请务必先尝试重置链接**，确保链接正常后导入
   - 其他问题如持续存在，请先联系服务商解决，如为APP原因，则提交ISSUE反馈

---

##  开发构建及UI适配

以 Windows 平台构建为例：

* 你需要一台 Windows 设备（系统 ≥ Windows 10）
* 其他必要环境：Git，Visual Studio，Flutter 3.44.x，Golang，Inno Setup，Rust
```bash
* flutter pub get (获取相关依赖)
* dart .\setup.dart windows --arch amd64 --out core (仅构建Core核心)
* dart .\setup.dart windows --arch amd64 --out app --compatible (可选兼容版本)
* 构建完成后，最终产物位于 `dist/` 目录
```

**Aether/WireGuard、Psiphon 与 Tor**。在支持的平台上，`setup.dart` 使用 Python 3.9+ 下载并校验 [Aether v2.5.0](https://github.com/CluvexStudio/Aether/releases/tag/v2.5.0)，运行时无需下载。Windows ARM64 暂无官方组件。Android 需要 10 或更高版本，64 位构建使用 Go 1.26.11 和项目 NDK 从固定源码重建两个传输程序，以支持 16 KiB 内存页。

Aether/WireGuard 以用户态代理运行，仅转发 TCP；不会创建系统 WireGuard 网卡，VPN/TUN 和高权限模式不可用。每个节点的生成身份保存在应用本地数据目录，未使用平台密钥库加密。

离线构建可用 `FLUXORA_CARRIER_CACHE` 指定已校验的归档缓存目录（默认 `build/carrier-cache`），Android 64 位还需预缓存上述 Go 工具链与模块。仅需本地构建主程序时，可在全新构建目录设置 `FLUXORA_SKIP_CARRIERS=1`，该包无法使用 Aether/WireGuard、Psiphon 和 Tor 节点。

自定义脚本 UI 适配：

* Fluxora自v1.18.8版本起支持外置覆写脚本适配UI，例如以AIsouler的**[脚本/配置分享](https://github.com/AIsouler/MyClash)**为例，仅需要在脚本首行添加以下声明，即可直接使用Fluxora内置的可视化开关。
* <code>const Compatible_With_Fluxora = { ruleOptionsEnable: true };</code>

---

### ☕ 赞助支持

**如果您觉得这个项目对您有所帮助，可通过以下方式赞助开发或使用[推荐链接](https://github.com/Tiam9173/fluxora#%EF%B8%8F-%E6%8E%A8%E8%8D%90%E6%9C%8D%E5%8A%A1)：**

* TRON (TRC-20)：   <code>TCkTtZfF2WrciZLaJj3e1aqrh3zdTnCkDa</code>
* Bitcoin： <code>bc1qu950cl6035qvllmzk6cfw3l30j2lg3cq9n6g6h</code>
---

##  致谢

<table>
  <tr>
    <td>
      <img alt="SignPath" src="https://signpath.org/assets/favicon-50x50.png" />
    </td>
    <td>
    Free code signing on Windows provided by <a href="https://signpath.io">SignPath.io</a>, certificate by <a href="https://signpath.org/">SignPath Foundation</a>
    </td>
  </tr>
</table>

**[Bettbox](https://github.com/appshubcc/Bettbox)** 〢 **[FlClash GUI](https://github.com/chen08209/FlClash)** 〢 **[Mihomo Core](https://github.com/MetaCubeX/mihomo)**

相关开源项目使用或参考

[Zashboard](https://github.com/Zephyruso/zashboard), [CMFA](https://github.com/MetaCubeX/ClashMetaForAndroid), [Sparkle](https://github.com/xishang0128/sparkle), [SFA](https://github.com/SagerNet/sing-box-for-android), [HUSI](https://github.com/xchacha20-poly1305/husi), [V2rayN](https://github.com/2dust/v2rayN)

---

## 📄 开源协议

GPL-3.0 license 开源协议
