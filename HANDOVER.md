# dsh-p3r-ui 交接文档

> 一份可以直接照着改的交接：现状、结构、数值、流程、以及 20 多条踩过的坑。
> 只关心**外观/样式**、想接着做视觉 → 看 **[UI-HANDOVER.md](./UI-HANDOVER.md)**（调色板、CSS 15 段地图、改哪个值）。
> 最后更新：2026-11-25（音乐浮窗已移除，版本回到 1.2.9）。

---

## 1. 一句话现状

`dsh-p3r-ui` 是给 DSH 桌面客户端做的 **Persona 3 Reload 皮肤**：蓝色渐变工作区 + 底部海面水波 + 高斯接缝 + 磨砂侧栏 + 壁纸铺满全页；思考/运行状态用**月相动画**；侧栏选中的会话是一块**会浮动、会把斜切压进聊天区的蓝色色块**。

- 插件页显示名：**P3R 风格主题**（`locale/*.json` 的 `meta.title`；包名 / 安装 id 仍是 `dsh-p3r-ui`）。
- 当前版本 **1.2.9**：1.1.0 的视觉/结构 + **每次启动自动开场** + **开场排版**（右侧字块、字号缩小下移、点击/按键跳过、**白框字 → 白色斜扫一遍 → 全白**、无 scrim/线条）+ 顶栏右上角控制按钮跟随主题。切换会话的碎片转场已移除；遮挡自适应平滑；聊天图片在壁纸遮罩上挖洞，保持 100% 不透明。
- 打包产物在 `dist/`（见 §7.5）；1.1.0 / 1.1.2 / 1.1.3 的历史包在 `dist/archive-*`。

工作目录：`C:\Users\33480\Documents\deepseek-harness\default-workspace\dsh-p3r-ui`
通过 profile 的 `link:` 依赖装到 `C:\Users\33480\.dsh\profiles\desktop`，并在该 profile 的 `dsh.profile.bundles` 里登记。

---

## 2. 它做了什么（视觉清单）

| 区域 | 效果 |
|---|---|
| 工作区（侧栏） | 蓝色渐变 + 磨砂玻璃（`::before` 高斯模糊蓝 + `::after` 细颗粒），右缘渐隐与聊天区相接 |
| 对话区 | 透明列，直接透出海面与壁纸 |
| 接缝 | 以列边界为中心的**对称高斯光脊**（左右各 200px，无裁剪） |
| 底部 | 900×106 无缝海水图块（渐变波 + 三道浪线），46s 横向漂移；高度压到输入框之下，不再露出上缘浪线 |
| 壁纸 | overlay 全页覆盖（含工作区），强度跟 `--p3r-art` 走；**只有 `.p3r-decor-makoto` 这一张整页图**，右下角人物立绘层（`-fig`）已按要求删除 |
| 顶部条 | 融进画面；不透明度跟 `--p3r-occ`（实际遮挡度）走 |
| 输入框（对话框） | **P3R 对话板外框**：斜升的顶边、向右加宽的蓝色边框、平顶深蓝板身、底部与左缘的深青投影、左下角蓝色反光；边框按固定像素画在 `::before` 上，草稿变高只拉长板身 |
| 开场 | 主题开启时，**每次启动/页面加载自动播放**：全屏视频 + 右侧白字（无加深背景、无线条）：`DEEPSEEK HARNESS ×` / `PERSONA 3` + `RELOAD` 两行 / `CLICK ANYWHERE TO SKIP` / © ATLUS © SEGA。标题先是**白框空心字**，视频 `onPlaying` 后**延迟 1.2s**，一道**白色斜向边缘**从左上扫到右下（**2s、只扫一遍**），扫过处变实心白字，最后全白。**点击任意处或按普通键跳过**（Tab / Ctrl 等快捷键放行），不点约 6s 自动淡出；手动重开主题也会重播；淡出时标题保持全白（`.is-out` 强制 fill 全开）；文字块比上一版晚 0.3s（`.65s` 起淡入）；`prefers-reduced-motion` 时不播 |
| 顶栏右上控制 | 标题右侧的「…」菜单与右侧栏开关加斜切、hover 抬升 + 青色 glow、按下回弹，跟主按钮一套语言（`.p3r-entry` 的同级 CSS 段）。**Windows 原生窗口按钮（— □ ×）由 Electron 画在页面之上，CSS 改不了**，只能由宿主改 titleBarOverlay 配色 |
| 设置面板 | 切角玻璃、青色描边、导航斜切色块；面板内所有控件与主页面同一套按钮语言（斜切、hover 抬升 + glow、按下回弹、选中/激活呼吸） |
| 查询用量 | 内容是**原生子视图**（远程站点）改不了；只包外框：蓝色玻璃标题条、斜切返回键、内缩 10/12px 青边 |
| 新会话按钮 | 与普通会话行同款：8px 斜切、hover 抬升、30% 蓝底 |
| 选中的会话行 | overlay 一整块蓝色平行四边形，点选时**整体右移 40px** 压进聊天区；平时**色块轻微浮动**（4.6s，浮动只作用在 fill 上，文字不动），阴影随之涨落 |
| 状态点（选中块内） | **弯月**；该行正在跑 Turn 时变成 36 帧月相循环 |
| 思考行 | 行首图标是月相：进行中播放循环，结束后停在弯月 |
| 运行状态（输入框上方） | 鲸尾 APNG → 月相；文案「深度求索中」→「阿尔卡那占卜中」 |

截图索引：上级目录 `p3r-skin-screenshots/`（16–51 号，编号即演进顺序；最新的在 `49-restored.png`、`50-float-crescent.png`、`51-crescent-dot.png`）。

---

## 3. 文件地图

```
dsh-p3r-ui/
  lib/client.js        ★ 全部皮肤逻辑（一个 ES module，~2100 行，含 CSS 字符串）
  lib/index.js         宿主侧入口（几乎不需要改）
  cordis.patch.yml     bundle patch：insert 一条 id/name = dsh-p3r-ui
  package.json         清单：exports ./client、dsh.manifestVersion、dsh.bundle.patch、dsh.client
  locale/*.json        UI 文案（徽标 on/off 等）
  icon.svg             插件图标
  font-licenses/       Archivo Black / Inter 的 OFL 授权文本（字体以 base64 内嵌在 client.js）
  assets/              素材（水波、壁纸、月相来源等）
  dev/                 自动化脚本：shot/crop/click/focus/tickle-profile/asar.mjs，以及 load-check.mjs（加载自检）、make-test-tone.mjs（自检用合成音）
  ../p3r-skin-screenshots/   验收截图
```

`lib/client.js` 的结构顺序（从上往下）：

1. 头部注释 + `STORAGE_KEY` / `NS`
2. 生成器：海面 `WAVE_SEA`（900×106）、颗粒 `GRAIN`、**月相 `moonFrame()` / `MOON_KEYFRAMES` / `MOON_STILL`**
3. `const CSS` 模板字符串 —— 全部结构样式（**注释里不能出现反引号**，见 §8.13）
4. React 组件：`Mark`、`SkinToggle`、`SkinSetting`、`SkinDecor`、`SelectedSlab`、`EntryOverlay`、`Sweep`
5. hooks：`useOcclusionWatcher`（遮挡自适应）、`useRunningLabel`（运行文案替换 + 忙碌行标记）
6. `apply(ctx)`：注册 slot、注入样式、token 层、存储订阅

---

## 4. 运行时结构

### 4.1 三层

1. **token 层**：`theme.overrideTokens(LAYER, tokenLayer())` —— 把宿主的 `--dsw-alias-*` 换成 P3R 配色。改颜色先改这里，不要到处写死。
2. **结构 CSS**：注入 `<style data-plugin="dsh-p3r-ui">`，做渐变、磨砂、接缝、海面、切角、动画。
3. **overlay 装饰**：`shell.overlay` 里的 `.p3r-decor*`（壁纸/光脊）+ `.p3r-slab`（选中色块）+ 进场动画。

### 4.2 注册的扩展点

| 扩展点 | 用途 |
|---|---|
| `conversation.header.leading` | 顶栏 P3R 徽标开关（`SkinToggle`） |
| `shell.overlay` | 壁纸 / 光脊 / 选中色块 / 进场动画 |
| `settings.general.item` | 设置里的皮肤开关行（`SkinSetting`） |
| `theme`（服务） | token 层 |
| `locale`（服务） | 自己的字典 + **覆盖 chat 包的运行文案键** |

### 4.3 状态

`localStorage['dsh-p3r-ui']` = `'on' | 'off'`（默认 on）。关闭时 `SkinDecor` 返回 null、token 层撤掉，但**样式表仍在**——所以关掉后界面会回到宿主配色而不是完全没样式。


## 5. 关键数值（改一处全生效）

| 常量 / 变量 | 值 | 说明 |
|---|---|---|
| `SEA_W` / `SEA_H` | 900 / **106** | 海面图块尺寸；高度要小于输入框高度，否则上缘浪线会露出来 |
| `MOON_FRAMES` | **36** | 月相帧数（`steps(1,end)` 硬切，3s 一轮） |
| `MOON_STILL` | **`moonFrame(5)`** | 静止帧 = 弯月（k≈0.23）。改成 `moonFrame(9)` 是半月，`moonFrame(18)` 是满月 |
| `SLAB_CHARGE` | **40**（px） | 选中色块整体右移量（左右两条边一起移动） |
| `POP` | 100 | 只用于算 overhang / 淡出宽度，clamp 上限 120 |
| `--p3r-occ` / `--p3r-art` | 0..1 / 0.8..1.3 | 遮挡度 / 壁纸强度，由 `useOcclusionWatcher` 每 400ms 写一次 |
| `p3r-slab-float` | 4.6s | 浮动周期（`translate: 0 0.6px → -2.6px`），**作用在 `.p3r-slab-fill` 上**，不是整块 |
| `p3r-slab-glow` | 4.6s | 阴影涨落（与浮动同相），同样只作用在 fill |
| 输入框板框 | 顶 13px 为平顶板身起点 / 右缩 10px 留蓝边 / 底 13px 深青投影 / 左 12px 青边 / 顶边斜切 9px / 右下内收 16px | 全部是 `[data-composer-card]::before` 的 `background` 图层 + `clip-path`；高度变化只拉长板身 |
| 输入框内边距 | `16px 12px 12px` | 让文字/按钮落在板身里，不压在边框上 |
| `p3r-sea-drift` | 46s | 海面横向漂移 |
| 侧栏宽度 | `var(--dsh-sidebar-width, 280px)` | 接缝光脊的定位依赖它 |

---

## 6. 场景与层级（改之前先看）

z 序：`海面（frame 背景）< 列（玻璃）< overlay（z 20 装饰 / z 40 选中色块）`。

- **海面**：`[class*="_frame"]:has(> [class*="_centerCol"])` 的 `background-image` 第三层；`background-position: 0 0, 0 0, 0 100%`（**不能加 `!important`**，否则动画失效，见 §8.6）。
- **侧栏磨砂**：`[class*="_sidebarCol"]` 透明底 + `isolation: isolate`；`::before` 是模糊蓝（`inset: -70px 0 -90px 0`，右缘 mask 渐隐到 0），`::after` 是颗粒。**列上不要加 `backdrop-filter`**（会和聊天区形成 1px 硬缝）。
- **接缝光脊**：`.p3r-decor-fade`，`left: calc(var(--dsh-sidebar-width,280px) - 220px)`，宽 440px，`::before` 对称渐变 + `blur(58px)`；**不要加 `overflow: hidden`**。
- **输入框 seat**：`[class*="_composerSeat"]` 是全列宽玻璃板，左右各加 96px 的 `mask-image` 让它和两侧融合。
- **输入框板框**：`[data-composer-card]`（宿主自己的属性钩子，比哈希类名稳）—— 卡片圆角/底色/阴影全部清掉，板子画在 `::before` 上：`background` 图层叠出蓝底、平顶板身、右蓝边、底/左青投影与左下反光，`clip-path` 切出斜顶边和右下收口。**裁剪只在伪元素上**，卡片本身不能加 `clip-path`（会裁掉卡片内锚定的下拉菜单）。
- **选中色块**：`.p3r-slab`（fixed, z 40）—— **一整块**，行的 rect 出发，`animation: p3r-slab-charge` 把 `translateX` 推到 `--p3r-charge`；行本身被 `color: transparent` 置空。**不要再拆成"行自绘 + 小舌"**（见 §8.15）。浮动与辉光只挂在 `.p3r-slab-fill` 上（见 §8.21）。

---

## 7. 修改与验证流程

### 7.1 改样式（最常见）

```powershell
cd dsh-p3r-ui
# 1) 改 lib/client.js
$env:ELECTRON_RUN_AS_NODE=1
& "C:\Users\33480\AppData\Local\Programs\DeepSeek Harness\DeepSeek Harness.exe" --check lib\client.js
# 2) 让宿主重建插件 revision（关键！Ctrl+R 只重载页面，不重建插件）
& "...DeepSeek Harness.exe" dev\tickle-profile.mjs
Start-Sleep -Seconds 10
# 3) 页面重载
.\dev\focus.ps1 -Keys "^r"
```

`Ctrl+Shift+R` 在这个客户端里**不会**重载，只有 `Ctrl+R` 有效。改完一定要"tickle → 等 ~10s → Ctrl+R"三连。

### 7.2 改完先做加载自检（比重启快得多）

`dev/load-check.mjs` 把 `lib/client.js` 丢进一个 stub 了 `window/document/React` 的环境里执行 factory，加载期异常 1 秒内就能抓到：

```powershell
$env:ELECTRON_RUN_AS_NODE=1
& "...DeepSeek Harness.exe" dev\load-check.mjs   # 成功输出：LOAD OK: inject,apply
```

（这套 harness 就是这次从"重启也不管用"里救命的工具：它直接指出了 CSS 注释里的反引号。）

### 7.3 验收（没有浏览器自动化时）

```powershell
.\dev\shot.ps1 -Out dev\shots\xxx.png                 # 截图（不抢焦点）
.\dev\crop.ps1 -In ... -Out ... -X 0 -Y 380 -W 360 -H 140 -Zoom 3   # 裁剪放大
.\dev\click.ps1 -X 150 -Y 445                          # 点击（窗口坐标，脚本自动加窗口原点）
.\dev\click.ps1 -X 150 -Y 445 -Hover                   # 悬停
.\dev\focus.ps1 -Keys "^r"                             # 抢焦点 + 发键
```

窗口位置/尺寸会漂，点之前**先截图定位**；涉及动画的验收用"隔 1s 截两张 + 逐像素 diff"。

`shot.ps1` 优先用 `PrintWindow(PW_RENDERFULLCONTENT)`；Chromium 偶尔会拒绝（报 `PrintWindow failed`），此时脚本自动退回**桌面截屏**——窗口必须完全可见、且不被其他窗口盖住。要做"帧间位移"测量时直接读 PNG：文字区最优对齐位移应为 0，fill 的上缘应移动 2–3px。

### 7.4 查宿主源码

```powershell
& "...DeepSeek Harness.exe" dev\asar.mjs list  "chat/src/client/chat/"
& "...DeepSeek Harness.exe" dev\asar.mjs dump  "<asar 内路径>" "dev/ref/xxx"
& "...DeepSeek Harness.exe" dev\asar.mjs grep  "sessionRow"
```

### 7.5 打包 / 分发

```powershell
# 生成 npm 包（尊重 package.json 的 files 字段）
pnpm pack --pack-destination dist      # -> dist/dsh-p3r-ui-<version>.tgz
```

- 运行期只需要 `lib/`、`locale/`、`icon.svg`、`cordis.patch.yml`；`assets/` 与 `dev/` 不进 tgz。
- `dist/` 里同时放了本地目录安装用的 zip、GitHub 源码 zip 与 `安装与上传说明.md`（含 SHA-256）。发布/上传前先改 `version`，并注意官方素材版权（README 的「素材与版权」）。
- 显示名来自 `locale/{zh,en}.json` 的 `meta.title`，改完重载页面即可在插件页看到；包名/安装 id 仍是 `dsh-p3r-ui`。

---

## 8. 踩过的坑（每条都是真金白银）

### 8.1 `#root >` 前缀基本匹配不上
AppFrame 是 `#root > div > div.frame` 的孙节点，`#root > [class*="_frame"]` 永远不命中。用 `[class*="_frame"]:has(> [class*="_centerCol"])` 或去掉前缀。

### 8.2 CSS module 的类名是哈希的
真实类名形如 `V4vHZW_frame`，一律用 `[class*="_localName"]` 选择器。

### 8.3 侧栏的实心底在 `SidebarRoot .root`，不在列上
`[class*="_sidebarCol"] [class*="_root"] { background: transparent !important }`，否则磨砂层看不到。

### 8.4 磨砂不要用列的 `backdrop-filter`
模糊/清晰边界会在列边形成 33–38/255 的硬缝。做法：列透明 + `::before` 糊一层高斯蓝 + `::after` 颗粒。

### 8.5 高斯光脊不要套 `overflow: hidden`
会把渐变从中间裁断，留下一条竖线。

### 8.6 ★ `!important` 会打死动画
`background-position` / `border-color` 这类被 `@keyframes` 驱动的属性，基础声明带 `!important` 会让动画**永远不生效**。海面漂移、开关呼吸都这么静默失效过。

### 8.7 `.scrollFade` 会画一条横杠
宿主用不透明 `--dsw-specific-sidebar-fill` 淡出，改成半透明。

### 8.8 查询用量是原生子视图
`bridge.open(page, bounds)` 打开的是远程站点的子 WebContents，样式改不了；只能做 `.viewport` inset + 标题条外框。

### 8.9 新会话按钮的内容在 slot 锚点下面两层
`[data-slot="sidebar.session.action"] > button`，不是 `> *`。

### 8.10 设置面板的钩子
`[class*="_panel"]:has(> [class*="_options"])`；token 用 `--dsw-alias-settings-card-fill/stroke`。

### 8.11 宿主在交互态会把手图标换成箭头
思考行的图标在 `_iconIdle` 里，进入交互态换成 `_chevronHover`——这就是"选中时看不到思考图标"的原因。现在隐藏 `_iconIdle`，月亮挂在 `[class*="_title"]::before`（文字前面，永远可见）。

### 8.12 `TextShimmer` 的闪光层是伪元素
`.text[data-shimmer-text]::after { content: attr(data-shimmer-text) }`——只改文本节点，旧文案会从属性里再画一遍盖在上面。**属性必须一起替换**。

### 8.13 ★ CSS 里注释也不能出现反引号

`const CSS` 是一个模板字符串；注释里再用一对反引号包住类名，会把模板**提前闭合**，后面那句就变成 JS，加载即 `ReferenceError: busy is not defined`，插件当场挂掉。CSS 注释里别用反引号。
### 8.14 ★ `package.json` 带 UTF-8 BOM = 插件彻底不可用
用 PowerShell `Set-Content -Encoding utf8` 改清单会写 BOM；宿主解析失败 → 插件页显示「异常 / 包不可用」，**重启也救不回来**。改 JSON 一律：
```powershell
[System.IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($false)))
```

### 8.15 ★ 选中色块不要再拆成两块
"行自绘 + overlay 小舌"无论怎么重叠都会露缝/错位（看起来就是"割裂"），而且行做 `translateY` 会抖字。现在：**一整块** + `SLAB_CHARGE` 平移；浮动/辉光只挂在 fill 上（见 §8.21）。

### 8.16 选中行的矩形会被 hover 变换污染
量 rect 前先确保没 hover；hover 规则里把 `transform/box-shadow` 清掉。

### 8.17 `clip-path` 会裁掉 `box-shadow`
切角色块的 hover 光晕要用 `filter: drop-shadow()`，焦点环用 inset shadow。

### 8.18 data URI 里的 `#` 会让 SVG 静默失效
必须 `encodeURIComponent`。

### 8.19 ★ 别用 PowerShell 文本 cmdlet 读写 `client.js`
`Get-Content/Set-Content` 会因编码把中文写坏（GBK 乱码 + 引号断裂）。改文件用 `write`/`edit` 工具或 Node 脚本。

### 8.20 插件管理器"禁用再启用"会连条目一起删
`plugin_manager set_plugin enabled=false` 会把 profile 里的 bundle 条目移除；重启后插件彻底消失（`include:dsh-p3r-ui` 不在图里）。恢复：`set_bundle target=dsh-p3r-ui enabled=true`，不要手写 `cordis.patch.yml`（手写的 `- id:` 条目不会被组合）。

### 8.21 ★ 带文字的层不要做持续 `translate` / `filter` 动画
"呼吸/浮动"如果挂在一整块带文字的容器上，每帧都会把整数像素上的字形放到小数设备像素上，合成器再重采样一次——表现就是**文字发虚、轻微抖动**（选中会话标题、设置导航都中过招）。做法：把 `translate` / `drop-shadow` / `brightness` 动画挪到只画底色的子层（`.p3r-slab-fill`）或伪元素上，文字那一层保持静止；设置导航的呼吸改成纯 `box-shadow` 脉冲。验收时隔 0.7s 截两张图，文字区最优对齐位移应为 0，Laplacian 方差应约翻倍。

### 8.22 输入框板框别用 `clip-path` 裁卡片
卡片里有 `data-composer-overlay` 锚定的下拉，给卡片加 `clip-path` 会把它们一起裁掉。板框画在 `::before` 上、只裁伪元素；卡片本身保持透明 + `isolation: isolate`，内容才不会被盖住。

### 8.23 ★ 弯月别用 CSS inset 阴影画
`border-radius: 50%` + `box-shadow: inset -5.5px 0 0 0 cyan` 在这套皮肤里画出来的是**一个硬边的 ">" 箭头**，不是月牙（播放器封面 34px、竖条 20px 都中过）。改用 SVG：`M12 2 C 4.6 4.4, 4.6 19.6, 12 22 C 9.4 19, 9.4 5, 12 2 Z` + `fill: currentColor`，缩放不变形。

### 8.24 ★ SVG `mask` 引用失效 = 元素直接不渲染
先试过 `<mask id="p3r-moon-cut">` + `mask="url(#...)"` 做弯月，结果元素**整个消失**（引用解析不了就不画，也没有报错）。真要抠洞用 path 的 `fill-rule` 或老老实实画路径，别赌 mask。

### 8.25 ★ 桌面端 `Ctrl+R` 不会重载页面
`dev/focus.ps1 -Keys "^r"` 在这个桌面客户端里**观察不到页面重载**（开场动画不播、mount 副作用不重跑）；客户端改动实际是靠 HMR 重新 `apply` 生效的。所以凡是"只在 mount 时拉一次"的数据都必须带手动刷新——音乐库的 ↻ 就是这么来的。


---

## 9. 已知问题 / TODO

- **侧栏状态点**：宿主只在会话有状态（运行/错误等）时才画点，`StateDot` 内部结构随状态变化。目前"忙碌行换月相"是通过 `.p3r-busy`（该行 dot 有动画）+ 背景替换实现的；非忙碌行保持宿主原样。若要做更精确的替换，需要再探一次 `StateDot` 的 DOM。
- 选中色块的浮动是 `translate` 属性（Chromium 支持），老内核会退化为不动；浮动挂在 fill 上，文字不动是刻意的（见 §8.21）。
- 输入框板框是用 CSS 图层近似参考图：右下收口是直线而不是参考图的轻微外弧；要更贴图可以换成 SVG + 九宫格，但会牺牲"草稿变高时边框不跟着变粗"。
- 海面图块顶部没有做 alpha 羽化，靠"高度压到输入框以下"规避；若窗口很矮（<600px）仍可能露边。
- 查询用量页内容无法改（原生子视图）。
- 页面里所有动画都是 CSS 硬切，减少动画（`prefers-reduced-motion`）时尚未统一降级。

---

## 10. 回滚 / 卸载

1. 设置 → 通用设置 → 皮肤开关（或顶栏 P3R 徽标）关掉：立即恢复宿主配色。
2. 彻底移除：
   ```powershell
   # 从 profile 的 bundles 里删掉 dsh-p3r-ui
   # 然后
   cd C:\Users\33480\.dsh\profiles\desktop
   node <pnpm.mjs> remove dsh-p3r-ui
   ```
3. 皮肤本身不改宿主文件，删掉 link 目录即可完全复原。

---

## 11. 最近一次改动（本会话）

- **音乐浮窗（1.3.0）已移除**：client.js 的样式段、组件、`shell.overlay` 第二次注册、宿主 `/p3r-music` 路由、`assets/music` 全部删除，版本回到 1.2.9。
- **1.2.9 聊天图片 100%**：壁纸层在 `z-index:20` 的 overlay 里，会给所有消息图片盖 22% 的蓝。`useOcclusionWatcher` 现在每 400ms 找 `[data-slot="conversation.chat.flow"] img`（≥64×64），按视口百分比生成一张带透明洞的 SVG mask，写入 `--p3r-art-mask` 并给 `<html>` 加 `.p3r-art-mask`；`p3r-decor-makoto` 用该 mask 后，图片处壁纸完全挖空，图片本身保持 100% 不透明，其余区域壁纸不变。SVG mask 里保留了左侧/底部渐隐。
- **1.2.8 遮挡过渡**：`--p3r-occ` / `--p3r-art` 用 `@property` 注册为 `<number>`，`html` 上做 `.32s / .46s` 过渡；切换对话或上拉输入框时玻璃/壁纸不再瞬间跳变。同时收窄范围（底部玻璃 `.38 + .42*occ`，输入框 `.48 + .36*occ` / `.54 + .34*occ`，fresh 壁纸 1.3→1.16、遮挡斜率 .42→.3），变化更不显眼。
- **1.2.7 移除切换碎片**：按用户要求删掉对话区玻璃碎裂转场——删除 `useSessionShard`、`.p3r-swap` 样式与 `SkinDecor` 的调用，会话切换恢复为无覆盖动画；开场字体动画不变。
- **1.2.6 40 片 + 透视**：碎片固定 40 片（8 个 Voronoi 种子、扇形三角化后按面积取前 40）；`.p3r-swap` 恢复 `overflow:hidden`/`contain:strict`，只在对话区显示、不碰侧栏；每片 `translateZ` 220–730 + `rotateX/Y` + `perspective: 1000px`，朝最近对话区边缘冲出；时长 2.3–3.0s、linear、70% 前保持不透明。
- **1.2.5 冲出屏幕**：14 个种子约 70 片、按最近屏幕边缘过冲、`overflow:visible`；1.2.6 已改为 40 片、裁在对话区、用透视。
- **1.2.4 三角 + 半透明**：Voronoi 块扇形三角化，约 90 片；背景改 rgba 半透明；1.2.5 减量并改成冲出屏幕。
- **1.2.3 真实玻璃碎裂**：Voronoi 约 60 个不规则凸多边形、3D 翻转；1.2.4 已改成三角形 + 半透明。
- **1.2.2 不规则碎片**：放射状 14 裂纹 × 3 圈；1.2.3 已用 Voronoi 取代。
- **1.2.1 切换会话碎片**：按参考素材 BV1bA3ZzdE1o 的语言，用 CSS 做对话区碎片转场；同版修复 `.is-out` 保持纯白、文字块淡入 .35→.65s。
- **1.2.0 开场简化**：去掉故障闪烁/残影/来回扫动；标题改成**白框空心字**，`onPlaying` 后延迟 1.2s，一道**白色斜向边缘**（`clip-path` 多边形）用 2s 只扫一遍，扫过处填充为实心白字，最后全白。
- **1.1.9 字体动画复刻**：按参考视频（BV16SHe6pE6n 主页面 UI）把青色斜切扫光替换成 P3R 故障字体动画；1.2.0 已按反馈简化。
- **1.1.8 开场再调**：斜切方向翻转为**右上 → 左下**；启动延迟到视频 `onPlaying` 之后 **1.2s**；单次扫过时长 **2s**。
- **1.1.7 开场再调**：色块改为斜切，改为单次，并只在视频 `onPlaying` 后启动；速度从 4.2s/循环提到 1s/一次。
- **1.1.6 开场微调**：删掉横向/纵向两条装饰线；去掉所有 scrim（不刻意加深背景）；蓝白效果改为标题副本的青色硬边色块横扫；整块文字下移到 `top: 56%`。
- **1.1.5 开场调整**：删掉覆盖画面的蓝白扫光条，改成字形内蓝白擦拭；字号缩小（副标题 3.2vh、主标题 10vh、版权/提示 1.5vh 量级）。1.1.4 的右侧字块/跳过/字体内嵌保留。
- **1.1.4 开场重做**：右侧极简字块（副标题 Inter Medium、主标题 Archivo Black、版权 Inter）+ 字体从 1.1.2 包里内嵌回来并补 `font-licenses/`；**点击/普通键跳过**，不点仍约 6s 自动淡出。
- **顶栏右上控制**：`_headerActions` / `_headerUtilities` / `_headerCorner` 里的按钮加斜切、hover 抬升与 glow、按下回弹。原生 Windows 标题栏按钮仍由宿主绘制，改不了。
- **回退到 1.1.0 视觉，只补开场行为（1.1.3）**：放弃 1.1.2 的字体/新海面/原生色块/ENTER 门；`store.entrySeq` 初始值改为 `initiallyEnabled ? 1 : 0`，于是主题开启时**每次启动/加载都自动播放开场**。开场视频的卡顿属于 Harness 窗口重绘节奏（~50ms/帧），不在皮肤逻辑内。
- 选中色块：**一整块**、`SLAB_CHARGE = 40`、`translate` 浮动 + 阴影呼吸。
- 选中块的状态点：**弯月**（`MOON_STILL = moonFrame(5)`），忙碌时切 36 帧月相循环。
- 思考行 / 运行状态：月相替换原本的转圈（进行中循环、结束停弯月）。
- 运行文案：`深度求索中` → `阿尔卡那占卜中`（同时改文本节点和 `data-shimmer-text` 属性）。
- 侧栏忙碌行的状态点：忙碌时换月相（非忙碌行不动）。
- 删除背景右下角的结城理人物立绘层（`.p3r-decor-makoto-fig`，含 CSS 里 ~88KB 的 base64）：壁纸现在只剩 `.p3r-decor-makoto` 这张整页作品图（`assets/backdrop-makoto.jpg`），设置说明里的"人像水印"文案同步去掉。
- 输入框（对话框）换成 P3R 对话板外框：斜顶边、向右加宽的蓝框、平顶深蓝板身、底/左深青投影、左下反光；画在 `[data-composer-card]::before` 上，固定像素边框只拉长板身（见 §8.22）。
- **修掉呼吸动画时文字抖动/发虚**：浮动与辉光从 `.p3r-slab` 挪到 `.p3r-slab-fill`，标题/时间不再参与逐帧位移；设置导航的呼吸从 `translateY` 改成 `box-shadow` 脉冲（见 §8.21）。实测文字区 0.7s 帧间位移 0，边缘锐度约翻倍。
- **改名 + 打包**：插件页显示名改为「P3R 风格主题」（`locale` 的 `meta.title`），版本升到 **1.1.0**；`dist/` 生成 tgz / 本地安装 zip / GitHub 源码 zip 与说明。
- `dev/_findwin.ps1` 加进程名校验：标题里带 "DeepSeek Harness" 的浏览器标签页不再被误当成客户端窗口（之前 `focus.ps1` 曾把按键发给 Edge）。
- 之前的事故修复：CSS 注释反引号、`package.json` BOM、bundle 条目丢失（见 §8.13–8.15、§8.20）。

---

## 12. 给接手人的四句话

1. **改之前先 tickle + Ctrl+R**，否则你会以为代码没生效（90% 的"怎么没变"都是这个）。
2. **颜色进 token 层，结构进 CSS 字符串，装饰进 overlay**——三层别混。
3. **改完先跑加载自检**（stub harness），能在 1 秒内抓到加载期异常，比重启快 20 倍。
4. **清单文件（package.json）不要碰编码**，CSS 注释不要用反引号——这两条各让整个插件消失过一次。
