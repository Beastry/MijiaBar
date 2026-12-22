# MijiaBar 设计规范 · Design Guide

这份文档记录界面和动效的约定，改 UI 前请先读一遍。代码里的来源是 [`Motion.swift`](../Sources/MijiaBarApp/Motion.swift)（动效）、[`Theme.swift`](../Sources/MijiaBarApp/Theme.swift)（颜色）和 [`TypeKit.swift`](../Sources/MijiaBarApp/TypeKit.swift)（详情页骨架）。

动效原则参考了 Emil Kowalski 的设计工程理念（[emilkowalski/skill](https://github.com/emilkowalski/skill)，MIT）和 Apple WWDC 2018《Designing Fluid Interfaces》，并按菜单栏应用的使用场景做了取舍。

## 1. 核心原则：克制

MijiaBar 一天会被打开几十次。用得越频繁，动画就越要少、越要快。

**先问「多久看到一次」，再决定要不要动：**

| 频率 | 例子 | 做法 |
| --- | --- | --- |
| 每天上百次 | 键盘 ↑↓ ↩ Esc ← → 空格、搜索输入 | **不做动画**，瞬间响应 |
| 每天几十次 | 悬停、打开菜单栏、列表、开关切换 | 几乎察觉不到：只变亮度/颜色，不位移、不缩放 |
| 偶尔 | 点击进入详情、设置、提示、重命名弹窗 | 标准进出动画 |
| 很少 / 首次 | 登录页 | 可以多一点（依次淡入、扫描线） |

**每个动画都必须说得出理由**，只能是这几种：反馈（按下有回应）、状态（设备在运行、模式变了）、空间关系（页面从哪来回哪去）、避免突兀（内容凭空出现/消失）。「好看」不是理由。

## 2. 动效参数

全部用 `Motion` 里的常量，不要在视图里手写曲线（`.easeInOut(duration:)`、`.snappy` 等）。

| 常量 | 参数 | 用途 |
| --- | --- | --- |
| `Motion.press` | `spring(duration: 0.16, bounce: 0)` | 按压反馈 |
| `Motion.snappy` | `spring(duration: 0.2, bounce: 0)` | 悬停、颜色、小状态 |
| `Motion.smooth` | `spring(duration: 0.3, bounce: 0)` | 设备状态（开关、模式、色调） |
| `Motion.enter` | `spring(duration: 0.28, bounce: 0)` | 进入：页面推入、弹窗、提示 |
| `Motion.exit` | `spring(duration: 0.2, bounce: 0)` | 退出：总比进入快 |
| `Motion.breathe` | `easeOut(duration: 1.4)` 循环 | 「正在进行」的状态指示（直播角标的光圈），不受 300ms 限制 |

规则：

- **不超过 300ms**，**不要回弹**。回弹只属于有惯性的手势（甩、拖拽释放），这个应用里没有。SF Symbols 也不用 `.symbolEffect(.bounce)`；图标换样子用 `.contentTransition(.symbolEffect(.replace))`。
- **退出比进入快**：出现/消失用 `.transition(.pop())`；页面用 `m.open(_:)`（`enter`）和 `m.back()`（`exit`）。
- **键盘操作不做动画**：导航用 `m.open(d, animated: false)` / `m.back(animated: false)`；改状态包在 `withoutAnimation { }` 里。
- **不要从 0 放大**：出现时从 `0.9–0.97` 缩放 + 淡入（`.pop(0.95)`）。
- **按压**：`.buttonStyle(.pressable)`，缩放 0.95–0.97。**悬停**：`.hoverHighlight()` 或换 `Theme.hover` 底色，不放大、不上浮。
- **持续动画只用来表达状态**：空调气流（模式/风速/扫风）、风扇转速、插座电流、播放中的音箱。设备关着就停（`TimelineView(.animation(paused: !on))`）。列表里的图标保持静止。
- **直接操作 1:1 跟手**：拖动滑条时滑块跟着指针走，松手后再吸附（`TempSlider`、`GradientSlider`）；拖动过程中不要给数值加动画。
- **触感反馈**只用在「吸附到档位」这类有意义的时刻，并与视觉变化同一帧。

## 3. 减弱动态效果（Reduce Motion）

系统开启「减弱动态效果」后：页面切换、出现/消失只保留淡入淡出；停掉所有持续动画（气流、风扇、电流、扫描线）；涟漪不显示。新增动画时用 `@Environment(\.accessibilityReduceMotion)` 或 `Motion.reduced` 判断。减弱 ≠ 全部去掉：帮助理解的颜色、透明度变化要保留。

## 4. 颜色与布局

### Chrome 令牌

圆角和常用字号统一由 `Theme.swift` 提供（单位 pt）；只用于界面 chrome，不替换产品插画的几何尺寸。

| Radius | 数值 | 用途 |
| --- | --- | --- |
| `xs` | 7 | 列表悬停块、设备图标底板 |
| `sm` | 9 | 设备行、搜索框（原 8，归并为 9） |
| `md` | 12 | 收藏空调小卡片 |
| `lg` | 14 | 磁贴、整行按钮、音量区域、通用读数区域、设置分组、直播画面 |
| `xl` | 20 | 现有较大的通用详情 chrome |
| `card` | 26 | `TypeShell` 详情卡片 |

| TypeSize | 数值 | 用途 |
| --- | --- | --- |
| `micro` | 10 | 磁贴说明、小号辅助文字 |
| `caption` | 11 | 次要文字、设置分组标题 |
| `body` | 12 | 设置正文、读数 |
| `callout` | 13 | 卡片标题、设备名称、整行按钮 |
| `title` | 15 | 磁贴图标、章节标题 |

同心嵌套使用 `Theme.Radius.inset(outer, by: padding)`，即 `max(0, outer − padding)`；例如 26 − 18 = 8。只有共用同一边界的嵌套形状才需要同心，独立磁贴不由卡片圆角推导。`Readout` 胶囊保留 `Capsule`；`BigValue` 的 40/60pt 是展示数值，不属于 chrome 字号。重命名弹窗 16pt、插画和比例缩放图标保留原尺寸，不为这些特例扩充令牌。

### 颜色与组件

- **只用语义色**：背景、卡片、描边、磁贴都用 `Theme`（`bg`、`card`、`tile`、`hover`、`stroke`），它们基于 `Color.primary` 透明度和系统色，浅色/深色自动适配。不要写死 `Color.white.opacity(…)` 或 `Color.black`（拟物插画里的金属、玻璃材质除外）。
- **设备色**：`DeviceCategory.color`；空调按冷暖用 `Theme.warm(_:)`（沿温度色带取色，制冷固定偏蓝、制热固定偏橙，不会出现灰色中间色）；灯按色温用 `kelvinColor(_:)`。关闭时用 `.secondary`，关机时彩色滑条也要褪色。
- **详情页**：所有设备（包括空调）都用 `TypeShell`（头部状态 + 电源 → 插画 → 内容），宽度固定 `cardWidth`（336），插画高 136。标题说设备在做什么（「制冷中」「已开启」），副标题放读数，不要重复下方按钮里已有的信息。底部按钮用 `PropTile` / `ToggleTile` / `MenuTile` / `ActionTile`，一行最多 4 个；设备不支持的功能直接不显示，不要占一个「不支持」的磁贴。常驻的操作提示（如「← → 微调」）放进 `.help` 提示里。
- **插画**（`Art.swift`）：统一用空调卡片那种「产品渲染」风格，全部用 SwiftUI 形状画：
  - **外形像真实产品**：外壳用 `Shape.appliance(tint, k)`（亮白渐变 + 顶部高光 + 开机时带设备色的投影），不要线稿、卡通表情或多余零件。参考 Apple 的画法：一条连续的轮廓、少量材质（亮面白 `shellFill`、磨砂铝 `aluminum`、黑色玻璃 `darkGlass`）、细边高光代替高光斑。插画里不放 SF Symbols 和文字（读数已在标题和大号数值里）。
  - **状态用光表达**：开机后身后的环境光（`Ambient`）和投影带上设备色；灯泡的光从内部亮起。
  - **能量用设备色粒子表达**：空调出风口铺开的气帘和流线、风扇两侧的气流、插座电线上的电流、锅的蒸汽、取暖器的热，速度和亮度跟随真实读数（风速、功率、档位），统一用 `particles(_:_:tint:)` 画（柔光 + 白色亮芯）。不要用波浪线、火焰这类卡通符号。
  - **开关过渡统一**：用 `PowerTimeline`（开机约 0.9 秒渐入，关机约 0.6 秒渐隐）；有转动部件的要有惯性（风扇加速、滑行）。
  - **不动的东西不加动画**：灯泡、摄像机没有循环动画（摄像机的状态灯常亮，不闪烁；隐私模式是镜头转出玻璃视野，而不是贴一个图标）；状态（开关、档位、色温）要在静止画面里也能看出来。
- **应用图标**：和登录页同一个 `BrandMark`，`scripts/make-icon.sh` 按 macOS 图标模板（1024 画布、824 主体居中、自带投影）生成 `Resources/AppIcon.icns`。改标志时两处一起变。
- **登录页**：顶部用 `BrandMark`（天蓝单色渐变圆角方块 + 白色房子，门里透出一点暖光；不要用蓝橙直接混合的渐变，中间会发灰发浊）；二维码放在白色卡片里（描边、投影同磁贴）；地区选择和设置页一样放进分组卡片；底部操作用 `.pressable` + `.hoverHighlight()` 的次要文字按钮。只有依次淡入和扫描线两种动效，不加循环浮动。
- **没有状态时的详情页**（读取中、离线、读取失败）：同样用 `TypeShell`（`DeviceStatusCard`），插画是该设备关着的样子（`offArt`），读到状态后原地换成正常卡片；不要在页面中央单独放一个图标和一行字。空调、灯、风扇、电视、插座、墙壁开关、油烟机、门锁（door lock）、晾衣架（clothes airer）、摄像机、门铃、加湿器、扫地机、冰箱、洗衣机、热水器、窗帘、空气净化器、取暖器、除湿机、音箱、电饭煲、电热水壶、洗碗机、榨汁机、电磁炉、多功能料理锅、净水器、饮水机、空气检测仪、体重秤、万能遥控器、烤箱（oven）、无线开关、微波炉（microwave）、宠物喂食器（pet feeder）、宠物饮水机（pet water fountain）、吹风机（hair dryer）、空气炸锅（air fryer）、电蒸锅（steamer）、咖啡机（coffee machine）、路由器（router）、投影仪（projector）、智能马桶（smart toilet）、人体传感器、烟雾传感器、燃气传感器、闹钟、网关、浴霸和打印机已有专门的 `TypeShell` 页面和插画；未知类型仍用 `DeviceCardView` + `GenericArt`，同样包含 `BigValue`、`Readout` 和磁贴。插画要一眼认出是什么设备：正面的深色圆形部件会被认成摄像头，只有摄像机才用。

宠物饮水机（pet water fountain）独立归为 `pet-waterer`：`PetWatererDetail` + `PetWatererArt` 使用紧凑可见水箱、较宽底座和前侧低位饮水池及循环出水口；与宠物喂食器的粮仓 / 食盆、厨房饮水机的高机身 / 前出水嘴 / 接水盘分开设计，不借用它们或通用方块（同类不同形）。开启时水流与状态灯点亮，关闭或离线时熄灭；水位、滤芯、模式及控制仅按真实属性显示，不虚构电源、泵或水位控制。小屋只新增专属徽章，不新增固定装置。

猫砂盆（litter box）独立归为 `litter-box`：`LitterBoxDetail` + `LitterBoxArt` 使用带前入口的封闭圆鼓机身和底座，与宠物饮水机、宠物喂食器分开设计。状态灯仅在开启且在线时点亮；读数与控制只按真实属性显示，不虚构清理动作或电源开关。小屋只新增专属徽章，不新增固定装置。

吹风机（hair dryer）独立归为 `hair-dryer`，与猫砂盆、宠物饮水机分开，也不归入洗衣机、风扇或取暖器。`HairDryerDetail` + `HairDryerArt` 使用横向风筒、出风口、后进风口和手枪握把；开启时出风口有短气流、状态灯点亮，关闭或离线时气流消失、灯熄灭。不画扇叶、取暖器格栅或洗衣机滚筒。详情优先显示真实温度、风速或模式；只为真实可写属性提供控件，不虚构电源、风速或温度控制。`hairdryer` / `hair_dryer` / `hair-dryer` / `.hair.dryer.` 归入此类，干衣机（`xiaomi.dryer.demo`）仍是洗衣机。小屋只新增专属徽章，不新增固定装置。

空气炸锅（air fryer）独立归为 `air-fryer`，与烤箱、微波炉、厨房锅具和吹风机分开，也不使用通用方块。`AirFryerDetail` + `AirFryerArt` 使用紧凑圆角方形台面机身、前抽拉炸篮、横把手和小触控面板；烹饪或保温时炸篮前沿有暖光、状态灯点亮，待机、关闭或离线时暖光和灯都熄灭。不画烤箱门、微波炉键盘、电饭煲锅盖或扇叶。公开规格没有 `on`，标题显示在线 / 离线和真实 `status`（0 关机中、1 待机中、4 烹饪中、10 保温中），主读数优先目标温度、剩余时间或模式；只为真实可写属性提供控件，不虚构电源开关或开始 / 取消烹饪。`.fryer.` / `airfryer` / `air_fryer` / `air-fryer`（如 `xiaomi.fryer.maf65`、`xiaomi.fryer.maf16`）归入此类，`chunmi.oven.demo` 仍是烤箱，`chunmi.microwaveoven.demo` 仍是微波炉。小屋只新增专属徽章，不新增固定装置。

电蒸锅（steamer，如 `xiaomi.esteamer.mes01`）独立归为 `steamer`，与厨房锅具、烤箱、微波炉和空气炸锅分开。`SteamerDetail` + `SteamerArt` 使用矮水箱底座、双层透明蒸笼和拱盖。在线烹饪或保温（`status` 为 4 或 6）时冒蒸汽、亮状态灯，待机、关机或离线时熄灭。详情只按真实可写属性提供控件，不虚构电源或烹饪操作。小屋只用徽章。

咖啡机（coffee machine，如 `scishare.coffee.s1102`、`xiaomi.coffee.m1`）独立归为 `coffee-machine`，与厨房锅具、电热水壶、饮水机、净水器、烤箱、微波炉、空气炸锅和电蒸锅分开。`CoffeeMachineDetail` + `CoffeeMachineArt` 使用立式机身、侧水箱、冲煮头、滴水盘和杯子。在线开机且冲煮或预热时冒蒸汽、亮状态灯，待机、关机或离线时熄灭。详情只按真实可写属性提供控件，不虚构电源或冲煮操作。小屋只用徽章。

路由器（router，如 `xiaomi.router.r3600`、`xiaomi.router.ax3000`、`xiaomi.router.be7000`、`redmi.router.ax6`）独立归为 `router`，与网关和通用设备分开。`RouterDetail` + `RouterArt` 使用低矮横向机身、后侧天线、前侧状态灯和无线信号弧线；在线且开启时状态灯亮起，离线、关机或空闲时熄灭。详情优先显示状态、连接设备数量或下载速度，只显示真实规格中的电源、Wi-Fi 和其他读写属性，不虚构控制。小屋只用徽章。

投影仪（projector，如 `fengmi.projector.m045j`、`fengmi.projector.l176fcn`、`xiaomi.projector.p1`、`mijia.projector.m055mgn`、`wanbo.projector.t2max`）独立归为 `projector`，与电视、摄像机和通用设备分开。`ProjectorDetail` + `ProjectorArt` 使用紧凑桌面机身、侧面散热孔、偏置前镜头和投影光束；在线且开启时镜头、状态灯和光束带上设备色，待机、关机或离线时镜头变暗、光束消失。详情优先显示真实亮度、音量或状态，只显示规格中真实可写的电源、输入、模式和其他属性，不虚构控制。小屋只用徽章。

智能马桶（smart toilet，如 `xiaomi.toilet.s1`、`tinymu.toiletlid.v1`、`tinymu.toiletlid.v2`、`viomi.toilet.v1`、`horow.toilet.s4`、`zhimi.toilet.sa1`、`babai.toilet.m1`）独立归为 `toilet`，与热水器、浴霸、净水器、饮水机和通用设备分开。`ToiletDetail` + `ToiletArt` 使用陶瓷座体与底座、后侧薄控制台、侧面指示键和贴合的座圈 / 上盖；在线且开机或座圈加热时座圈泛暖光、指示键带设备色，关机、空闲或离线时熄灭。详情只显示规格中真实存在的电源、座圈加热、座圈温度、水温、模式、状态以及冲洗 / 冲水控制，不虚构属性。`.toilet.` / `.toiletlid.` / `smart-toilet` / `smart_toilet` / `smarttoilet` 归入此类。小屋只用徽章。

空气检测仪（air monitor，`airmonitor` / `air-monitor` / `air_monitor` / `.airm.`）与饮水机、网关一样有独立类别：`air-monitor` 使用 `AirMonitorDetail` + `AirMonitorArt`（矮立式桌面矩形机身、正面读数屏和传感器格栅），不借用空气净化器、温度计或通用插画。详情以 PM2.5、CO₂、空气质量指数或温度为主读数；只显示真实规格中的读数和屏幕控制，不给常开设备虚构电源开关。小屋使用专属徽章，不新增固定装置。

体重秤 / 体脂秤（scale，`.scale.` / `.scales.` / `.scale_` / `bodyfat` / `body-fat` / `body_fat`）同样独立归为 `scale`，加入专属 `TypeShell` 页面列表：`ScaleDetail` + `ScaleArt` 使用低矮矩形平台、中央读数屏和四只短脚，不借用通用方块、冰箱或温度计插画。详情优先显示最近体重（kg），其次 BMI；体脂、肌肉、心率、阻抗、单位、电量和设置仅按真实属性显示，不虚构电源开关。离线保留最近读数但屏幕熄灭；小屋只新增体重秤徽章，不新增固定装置。

万能遥控器（IR remote，`.ir.` / `chuangmi.remote.` / `ir-remote` / `ir_remote` / `irremote`）与体重秤、空气检测仪一样有独立类别 `ir-remote`：`IRRemoteDetail` + `IRRemoteArt` 使用低矮圆角桌面盒、正面胶囊形红外窗口和小状态灯，不画成长条按键遥控器，也不借用电视、音箱、摄像机或通用方块。在线时状态灯亮起，关闭或离线时窗口和灯熄灭；详情显示在线状态及真实电量，不虚构电源开关或红外命令。分类放在所有既有类别之后，不匹配普通 `remote` 或 `miir.` 前缀，避免误收无线开关与虚拟家电；小屋只新增专属徽章，不新增固定装置。

烤箱（oven）只匹配 `.oven.`，不用裸 `oven` 子串，独立归为 `DeviceCategory.oven`。`OvenDetail` + `OvenArt` 使用紧凑台式机身、前玻璃门、把手与右侧控制面板，开启时门窗透出设备色暖光，关闭、待机或离线时变暗；不复用 `CookerArt`、电热水壶、微波炉式方盒、冰箱或 `GenericArt`。分类放在 `.other` 前最后判断，不抢微波炉或既有厨房 cooker 等型号；小屋只新增烤箱徽章，不新增固定装置。

微波炉 / Microwave（`microwave`，含 `microwaveoven` / `microwave_oven`）独立归为 `microwave`，与烤箱 `oven` 和厨房锅具 `kitchen` 分开。`MicrowaveDetail` + `MicrowaveArt` 使用更宽矮的台式机身、大前窗、竖向门把与侧面数字键盘，不复用烤箱的横把手和旋钮；开启时窗内透暖光，关闭或离线时变暗。详情优先显示真实温度，其次模式、剩余时间；仅真实可写属性提供控件，不虚构电源或温度。分类在所有既有判断之后，小屋只新增微波炉徽章，不新增固定装置。

宠物喂食器 / Pet feeder（`.feeder.` / `petfeeder` / `pet-feeder` / `pet_feeder`）与微波炉、烤箱一样独立分类为 `pet-feeder`，加入专属 `TypeShell` 页面列表，不归入饮水机或厨房家电。`PetFeederDetail` + `PetFeederArt` 使用磨砂立式储粮桶、宽底座和前置食碗，不画出水嘴或接水盘；开启时粮粒和底座状态灯亮起，关闭或离线时变暗。详情优先显示真实剩余粮量、下次喂食或排程，其次模式和份量；只为真实可写属性提供控件，不虚构电源、出粮动作或粮量控制。分类放在所有既有判断之后；小屋只新增专属徽章，不新增固定装置。

无线开关 / Wireless switch（`lumi.remote.`）独立归为 `wireless-switch`，加入专属 `TypeShell` 页面列表：`WirelessSwitchDetail` + `WirelessSwitchArt` 使用薄圆角方形电池墙贴、双大翘板和小状态灯，区别于有线墙壁开关（`plug` / `DeviceForm.wallSwitch`）的深底盒，也区别于万能遥控器（`ir-remote`）的桌面红外盒。在线时灯和翘板高光使用设备色，关闭或离线时变暗；详情显示在线状态和真实电量，只在规格确有可写开关时提供电源操作，不虚构点击、场景或多键动作。小屋只新增专属徽章，不新增固定装置。
- **设置页**：每组用 `SettingsGroup`（小标题 + 圆角 14 的 `Theme.card`）。行都是「文字在左、控件在右」：取值用 `row`，开关用 `SwitchRow`（系统开关，不用勾选框），操作用 `ActionRow`（整行可点、按压/悬停反馈；退出登录、完全退出这类危险操作用红色）。不要在分组之间放单独的大按钮。
- **语言**：界面只有简体中文、繁體中文（台湾用语，人工校对的 `i18n/zh-Hant.tsv`）和 English 三种。所有文案走 `L("简体", "English")`，繁体用台湾说法（裝置、設定、網路、預設），不用机器直转的大陆词；按小米服务器地区推荐默认语言（中国大陆→简体，台湾/香港→繁体，其余→英文）。README、Agent 说明和网站同样只做这三种。
- **网站**（`site/template.html`，由 `scripts/gen-site.py` 生成英文和简体中文页面）：同一套原则搬到网页上。颜色是 `:root` 里的语义 token，浅色/深色各一套；动效只用无回弹的 `--ease` 曲线，按压缩放 0.97，悬停只变底色；只有首屏依次淡入和各区块第一次进入视野时淡入，没有循环浮动；`prefers-reduced-motion` 时全部去掉。图片只用 App 自己渲染的截图和插画（`--snapshot`、`--art`），跟随系统浅色/深色切换，不另外画。
- **同类不同形**：同一类别里外形差别大的设备按型号区分（`Device.form`），插画和列表图标（`Device.icon`）都跟着换：可视门铃用 `DoorbellArt`，不用摄像机插画；厨房电热水壶用 `KettleArt`，不用电饭煲 `CookerArt`；厨房洗碗机用 `DishwasherArt`，不用电饭煲 `CookerArt`；厨房榨汁机用 `JuicerArt`（高杯体与底座），不用电饭煲 `CookerArt`；厨房电磁炉用 `IHCookerArt`（平板与加热线圈），不用电饭煲 `CookerArt`；厨房多功能料理锅（multifunction cooking pot）用 `MfcpArt`（宽浅锅身、拱盖、双侧把手与短加热底座），不用电饭煲 `CookerArt`；门窗传感器用 `ContactSensorArt`（打开时两块分开、缝隙里透出设备色的光），水浸传感器用 `LeakSensorArt`（浸水时身下一摊水、状态灯和卡片变橙色），都不用温度计；烟雾传感器用 `SmokeArt`（扁平圆盘、通风格栅与中央状态灯，报警时变橙色），不用 `MotionSensorArt` 或 `ThermoArt`；燃气传感器用 `GasArt`（壁挂底板、厚圆柱机身、正面网孔与中央状态灯），不用 `MotionSensorArt`、`SmokeArt` 或 `ThermoArt`。网关独立归为 `gateway`，用 `GatewayDetail` + `GatewayArt`（矮圆角方形桌面机身、顶部状态灯环和细网孔），不用音箱、闹钟或 `GenericArt`，顶部灯环不画成摄像头镜头。浴霸因 `bhf_light` 含有 `light` 曾被误分为灯泡；现在独立归为 `bath-heater`，用 `BathHeaterDetail` + `BathHeaterArt`（嵌入式矩形吊顶面板，同一外壳内有照明面板和加热换气格栅），不用 `BulbArt`、便携取暖器或通用插画。小屋仍用浴霸徽章，不新增固定装置插画。饮水机（`.ysj.` / `water-dispenser`）独立归为 `water-dispenser`，用 `WaterDispenserDetail` + `WaterDispenserArt`（同一竖直矩形外壳内有可见水箱、小控制面板、前出水嘴与接水盘），不用净水器、电热水壶、储水式热水器或通用插画；`waterpuri` / `water_purifier` / `.wp.` 仍是 `PurifierDetail` + `PurifierArt` 的净水器。小屋只用饮水机徽章，不新增固定装置或剖面美术。标题同样说设备的状态（「已打开」「检测到浸水」）。**遇到还没有设计过的型号**（落到别的类型的插画或通用卡片上），照这一节的标准补上插画、标题和列表图标，再放进 `ArtGallery` 对照，不要借用外形不同的插画。
- **插画总览**：`--snapshot` 会输出 `art-gallery-*.png`，所有插画开/关并排，改了一个插画后看看它和其他插画是否还是一家人。
- **墙壁开关 / Wall switch**：同门铃、电热水壶一样按 `Device.form` 分流，仍属插座类别；用 `WallSwitchArt`（墙面翘板与状态灯）和 `lightswitch.on` 列表图标，不用带插头、电线与功率徽标的 `PlugArt`。墙壁开关也有专门的 `TypeShell` 页面及 `offArt`；指示灯、童锁按属性显示，没有功率属性就不放功率读数或历史。小屋仍用徽章，不加固定装置插画。

- **大号数值**：统一用 `BigValue`（60pt 细体 + 说明文字），在 `TypeShell` 里自动带上色调渐变和光晕（`cardAccent`）；传入 `number` 时数字按增减方向滚动。
- **图标**：磁贴和按钮用线框（outline）SF Symbols；只有播放、停止、上一首、下一首这类媒体控制用实心。
- **直播画面**（`LiveVideo.swift`）：在插画区原地替换（同为 136 高、圆角 14），不另开一块区域。
  - 画面是黑底视频，不随浅色/深色变化；浮在画面上的角标和按钮统一用 `LiveChrome.scrim` 底色、`LiveChrome.size` 高度，左右对齐在同一条线上。
  - 一个操作只放一个入口：开始/停止都用下方的主按钮，画面上只放「弹出窗口」。
  - 主按钮和磁贴同圆角（14）、同描边、同按压/悬停反馈；不能看时（离家、离线）显示同尺寸的禁用态，原因放进 `.help`，不要换成一段长文字让布局跳动。
  - 「直播」角标的红点常亮，只让身后的光圈呼吸；减弱动态效果时完全静止。状态文字（启动中、已暂停、出错）之间淡入淡出。
  - 门铃耗电这类提醒用次要色正文 + 彩色图标，不要整段彩色。

## 5. 实现约束

- **只动 transform 和 opacity**（`offset` / `scaleEffect` / `opacity`），不要动画 `frame` 宽高、padding。需要「变粗」用 `scaleEffect(y:)`。
- **光晕放在 `.background { }` 或 `overlay` 里**，不要放进 `ZStack` 当兄弟视图：ZStack 会用最大的固定尺寸子视图给其他弹性子视图定尺寸，把按钮、圆形撑大。
- **不要用 `.blur` 和 `rotation3DEffect`**：`--snapshot` / `--gif` 走的 `cacheDisplay` 画不出来（模糊变成硬边圆盘，3D 旋转的位置会错），截图会和真机不一致；在 `TimelineView` 里每帧模糊也很耗性能。光晕用 `RadialGradient` / `EllipticalGradient`（或 `Art.swift` 里的 `Glow`），3D 摆动用 `scaleEffect(x:)` 模拟。Canvas 内部的 `addFilter(.blur)` 没问题。
- 依赖 macOS 15 的 API（如 `symbolEffect(.rotate)`）放在 `if #available(macOS 15, *)` 里，并提供 macOS 14 的退路。

## 6. 无障碍

- 详情页的电源、开关/操作磁贴、菜单磁贴及直播/重试整行按钮保留原生 Button/Menu 语义，并在控件本身加入键盘焦点（不在 label 内再造一个 Tab 停靠点）。label 的 `keyboardFocusChrome` 读取 `isFocused`，在轮廓外偏移 3pt 画 2pt 系统强调色环；关闭系统重复焦点效果。焦点环不动画、不响应点击、不加入 VoiceOver，悬停或 Reduce Motion 不影响可见性，禁用态不画环。按钮的 Space/Return 优先执行本控件操作并禁用事务动画，避免冒泡成页面电源快捷键；页面自身聚焦时原有 Space 电源行为不变。菜单保留原生键盘打开/选择行为。
- 只有图标的按钮必须有 `.accessibilityLabel`（`IconButton` 已自动用 `help` 文案）。电源按钮用 `.powerAccessibility(on)`。
- 可点击但不是 `Button` 的视图（设备行、收藏空调卡片）要加 `.accessibilityAddTraits(.isButton)` 和 `.accessibilityAction`。
- 有状态的控件要给 `.accessibilityValue`（开/关、当前模式、温度）。`MiniSwitch` 传入设备名作为 `label`。
- 滑条支持 VoiceOver 上下调节：`GradientSlider` 传 `a11yLabel`。
- 菜单里的单选项用 `OptionPicker`（系统画勾选，VoiceOver 能读出选中项），不要手写「✓」。
- 错误提示（`showToast(_:error: true)`）带橙色警示图标、停留 5 秒（成功提示 3 秒），并且只有它会通过 `AccessibilityNotification.Announcement` 播报；「已复制」「已执行」这类成功提示只显示，不打断 VoiceOver。
- 纯装饰的图形（插画、列表图标）加 `.accessibilityHidden(true)`。插画区里有可操作内容时（直播画面），给 `TypeShell` 传 `artInteractive: true`，由插画自己隐藏装饰部分，否则画面上的按钮 VoiceOver 读不到。

## 7. UI polish 进度与边界

- **已实现：圆角和字号 token**。§4 的令牌覆盖详情外壳、磁贴、整行按钮、设置分组、直播画面、列表与收藏空调卡片；常用 chrome 字号迁移到 `TypeSize`，同心计算与常量有单元测试。
- **已实现：详情控件焦点样式**。电源、ToggleTile、ActionTile、MenuTile、直播/重试按钮共享静态焦点环。快照入口与测试已加入；真实 Tab 顺序、菜单激活及浅/深色视觉验收仍需执行器检查，编译与强制焦点图不等于真实键盘验收。
- **已实现：网站 CSS 令牌**。`site/template.html` 的 `:root` 已建立与 `Theme.Radius`、常用 `TypeSize` 对应的变量；官网 chrome 的圆角和已对齐字号改用这些变量。产品插画几何、营销展示字号和胶囊形按钮不捉进这套令牌。
- **已实现：列表、设置与登录焦点审计**。设备行、收藏空调卡片、搜索框、设置开关/操作行（含危险操作）与登录主控件复用静态焦点环；禁用项不画环、不停靠。列表游标有独立焦点停靠点，只有该停靠点处理方向键、Return 打开与 Space 电源；行焦点的 Space/Return 只打开该行。新增 `ui-polish-focus-list`、`ui-polish-focus-settings`、`ui-polish-focus-login` 浅/深色演示快照入口；强制焦点图与编译不能替代真实 Tab/Shift-Tab、控件激活、禁用跳过及游标切换验收，仍需执行器检查。
- **明确延期**：`Art.swift` 圆角属于产品几何；House 编辑器、宠物与像素排列界面不做字号/圆角扫荡；Motion/Theme 色彩重设计、其余全应用焦点审计另开任务，避免混入不同设计范围。

## 8. 改完怎么检查

```bash
swift build
.build/debug/MijiaBarApp --ui-polish-snapshot /tmp/ui-polish -AppleLanguages "(zh-Hans)" # 演示灯详情 + 焦点环；只由执行器运行
.build/debug/MijiaBarApp --snapshot /tmp/shots -AppleLanguages "(zh-Hans)"   # 每个页面的浅色/深色截图（*-light.png / *-dark.png）
.build/debug/MijiaBarApp --gif /tmp/demo.gif -AppleLanguages "(zh-Hans)"     # 录一段空调卡片动效
```

`--ui-polish-snapshot` 只使用 `AppModel(mock: true)`，即使附带 `--real` 也不读取真实家庭。输出 `ui-polish-detail-light.png` / `ui-polish-detail-dark.png`、`ui-polish-focus-power.png` / `ui-polish-focus-tile.png` 及两张对应的 `-dark.png`。内部 `forceFocusChrome` 环境值默认 false，只在这组焦点快照设置 true；不改变真实焦点或正常 UI。焦点样张同时展示多个焦点仅用于对照，包含禁用对照。快照不能证明 Tab 可达：执行器另验 Tab/Shift-Tab、Space/Return、菜单打开/关闭、禁用控件跳过以及页面 Space 快捷键；有焦点的非电源控件不能误触电源。在系统开启/关闭 Reduce Motion 后分别检查焦点环，它本身始终没有动画。

逐帧看 GIF（例如 `ffmpeg -i demo.gif -vf fps=4,tile=6x3 sheet.png`）：颜色过渡是否干净、有没有突然停住、多个属性是否同步。浅色和深色都要看。隔天再看一遍，常能发现当时没注意到的问题。

**提交前自查：**

- [ ] 这个动画说得出理由吗？频率表允许吗？
- [ ] 键盘触发的路径没有动画？
- [ ] 用的是 `Motion` 常量、无回弹、≤ 300ms、退出更快？
- [ ] 没有从 0 放大、没有悬停放大？
- [ ] Reduce Motion 下只剩淡入淡出，持续动画停了？
- [ ] 只用了 `Theme` 语义色，浅色/深色都清楚？
- [ ] 新控件有无障碍标签和值？
- [ ] 没用 `.blur` / `rotation3DEffect`，`--snapshot` 截图和真机一致？
