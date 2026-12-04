# P3R 皮肤 · UI 交接（只看外观的人读这份）

> 这份只管「长得怎么样」：调色板、玻璃、海面、切角、月相、选中色块、开场动画。
> 插件怎么装、slot 怎么注册、locale/存储怎么跑 —— 不看这份，去看 [HANDOVER.md](./HANDOVER.md)。
> 最后更新：2026-11-25（v1.2.9：音乐浮窗已移除）。

---

## 1. 纯 UI 就是这几块

全部在 **`lib/client.js`** 里，加上 `assets/` 和字体。行号以 v1.2.9 为准（2300 行）。

| # | 内容 | 位置 |
|---|---|---|
| 1 | **调色板 `P`** —— 全部颜色只在这里定义一次 | `25–52` |
| 2 | **语义 token `TOKENS`** —— 把 `P` 映射到宿主的 `--dsw-alias-*` | `56–237` |
| 3 | **生成器**：海面 `WAVE_SEA`、颗粒 `GRAIN`、月相 `moonFrame` | `259–382` |
| 4 | **结构 CSS `const CSS = \`...\``** | `383–1558`（1175 行，分 15 段） |
| 5 | **UI 组件**：徽标、开关、开场卡、选中色块、扫光 | `1673–1760`、`1816–1970`、`2132–2200` |
| 6 | **素材** `assets/` + 字体 `font-licenses/`（内嵌进 client.js） | — |

**不用碰的**（这些属于“插件机制”，改 UI 时不需要动）：
`apply(ctx)`、slot 注册（`conversation.header.leading` / `shell.overlay` / `settings.general.item`）、`locale`、`store/readEnabled`、`useRunningLabel`（只改文案）。

**半个 UI 的**：`useOcclusionWatcher`（1972）负责把“实际遮挡程度”写进 `--p3r-occ` / `--p3r-art`，玻璃与壁纸的浓淡全靠它——改观感时经常要一起看。

### 素材清单

| 文件 | 用途 | 大小 |
|---|---|---|
| `assets/backdrop-makoto.jpg` | 全页壁纸 | 125 KB |
| `assets/makoto.webp` | 壁纸（裁剪版 / 更小的落点） | 59 KB |
| `assets/intro.mp4` | 开场视频（`EntryOverlay` 播放） | 2.1 MB |
| `assets/brand-p3.webp` | 顶栏 P3R 标记 | 11 KB |
| `font-licenses/*.txt` | Archivo Black / Inter 的 OFL 许可 | — |

> 素材以 base64 内嵌进 `client.js`（`INTRO_VIDEO`、`BRAND_MARK`），所以 `client.js` 有 3.3 MB 是正常的。

---

## 2. 改色模型：P → TOKENS → CSS

```
P（原始色）──► TOKENS（宿主语义别名）──► CSS 里的 var(--dsw-alias-*, …)
                        └──► 兜底值写在各处 var() 的第二个参数
```

- **改整体色调**：只动 `P`（24 个键）。比如 `accent: '#19b9e6'` 是青色主调，`night/base/layer1-3` 是四层蓝黑背景。
- **改某个界面元素**：找 `TOKENS` 里对应的 `--dsw-alias-xxx`，改映射；不要去 CSS 里改 `var()` 的兜底值（那只在 token 层失效时生效）。
- **加自定义变量**：写进 `TOKENS` 之外的 `:root`（CSS 开头 `html {}` 段），例如 `--p3r-occ`、`--p3r-art`、`--p3r-slab-fade`、`--p3r-moon-still`。

`P` 的键：`night base layer1 layer2 layer3 ink ink2 ink3 ink4 cyan rim accent accentHi accentDeep danger dangerSoft success successSoft warn warnSoft violet line1…4 inkOnAccent`。

---

## 3. CSS 15 段地图

| 行 | 段 | 内容 |
|---|---|---|
| 384 | structural extras | `:root` 变量、`body` 底色、选区色 |
| 406 | scene | 整页背景：顶部渐变带 + 加深渐变 + 海面（三层 `background-image`） |
| 418 | the sea | 900×106 图块、`p3r-sea-drift` 46s、底部压暗 |
| 465 | workspace column | 侧栏磨砂玻璃：`::before` 模糊蓝 + mask 渐隐、`::after` 颗粒 |
| 555 | composer plate | 输入板（P3R 对话板）：切角、玻璃、两侧 96px mask |
| 601 | layout language | 斜切选中块、切角 chip、行 hover 语言 |
| 638 | settings row | 设置里“外观”那一行 |
| 814 | settings controls | 面板内控件统一按钮语言（切角/hover/呼吸） |
| 870 | settings dialog | 设置面板本体 |
| 917 | native platform page | 查询用量/充值的外框（内容改不了，原生视图） |
| 963 | thinking indicator | 鲸尾 → 月相；思考行 `::before` 的月亮 |
| 1004 | entry pages | 插件管理器/自动化/设置等整页的外壳 |
| 1106 | P3R selection | 选中色块 `.p3r-slab`（charge/float/retract/ghost）+ 弯月状态点 |
| 1338 | sidebar brand | 侧栏 P3R 标记与字标 |
| 1385 | entry animation | 开场卡：视频淡出 + 标题白框→实心扫光 |
| 1514 | header controls | 顶栏右侧控件 |

---

## 4. 设计系统速查

### 切角几何（`clip-path: polygon(...)`）

| 用途 | 值 |
|---|---|
| 面板 / 大卡片 | 18px 切角：`0 0, calc(100% - 18px) 0, 100% 18px, 100% 100%, 18px 100%, 0 calc(100% - 18px)` |
| 按钮 / 图标钮 | 8px 切角（同上结构，8px） |
| 小 chip / 标签 | 6px 切角 |
| 会话行（斜切平行四边形） | `5px 0, 100% 0, calc(100% - 5px) 100%, 0 100%` |
| 输入板（对话板） | `0 9px, 100% 0, 100% 55%, calc(100% - 16px) 100%, 10px 100%` |

> 切角会裁掉 `box-shadow` → hover 光晕用 `filter: drop-shadow()`，焦点环用 `inset` shadow。

### 玻璃配方

| 表面 | 做法 |
|---|---|
| 侧栏 | 列透明 + `::before`：`filter: blur(28px) saturate(140%)`，mask `#000 58% → .58 72% → .12 82% → 0 88%`；`::after` 颗粒 `soft-light` |
| 底部玻璃 `_bottomRow` | `backdrop-filter: blur(18px) saturate(150%)`，底色 `rgba(7,18,46, calc(.38 + .42*--p3r-occ))` |
| 输入板（P3R 对话板） | 宿主卡片透明化（`[data-composer-card]` 去圆角/底色/阴影），`::before` 用多层渐变画板：青色斜边 + 2px 蓝色高光线 + 底部渐隐；`::after` 内层；`_composerSeat` 两侧 96px `mask-image` 与画面融合 |
| 菜单/弹层 | `--dsw-menu-backdrop-filter: blur(18px) saturate(150%)` |
| 接缝光脊 | `.p3r-decor-fade` 的 `::before`：对称渐变 + `filter: blur(58px)`，**不裁剪** |

### 海面

`SEA_W=900 / SEA_H=106`，图块 = 水色渐变剪成波浪轮廓 + 三道白色浪线，`background-size: 900px 106px`，`background-position-x` 由 `p3r-sea-drift` 46s 线性漂移。

### 月相

`MOON_FRAMES=36`，`moonFrame(i)` 用一条参数化路径生成 36 张 SVG data URI，`@keyframes p3r-moon-cycle` 3s `steps(1, end)` 硬切；`MOON_STILL = moonFrame(5)` = 静止弯月（约 23% 亮）。
用法三处：思考行 `::before`、运行状态图标、选中块状态点（`.p3r-slab-dot`）。

### 选中色块

| 参数 | 值 |
|---|---|
| `SLAB_CHARGE` | 40px（整块平移，左右两边一起移） |
| 滑入 | `p3r-slab-charge .62s cubic-bezier(.16,.9,.2,1)` |
| 浮动 | `p3r-slab-float 4.6s`（`translate` 属性，0.6px ↔ -2.6px） |
| 阴影呼吸 | `p3r-slab-glow 4.6s`（同相，与浮动一起“漂在水面”） |
| 收走 | `p3r-slab-retract .5s` + `p3r-slab-ghost-fade .5s` |

### 动效总表

`p3r-sea-drift 46s` · `p3r-sweep-run .95s` · `p3r-entry-text .7s @.65s` · `p3r-title-fill 2s @1.2s` · `p3r-nav-breathe 3.4s` · `p3r-breathe-glow 3.6s` · `p3r-moon-cycle 3s` · `p3r-slab-*` 见上。

### 自适应浓淡
`useOcclusionWatcher` 每 400ms 写两个变量：

- `--p3r-occ`（0–1）：正文尾部压到输入框的程度 → 玻璃/底栏不透明度用 `calc(.38 + .42 * var(--p3r-occ,0))` 这类插值；
- `--p3r-art`（~0.8–1.3）：壁纸强度 → 新对话更亮更浓，对话长了退后。

两个变量都用 `@property` 注册成 `<number>`，才能平滑过渡。

---

## 5. 想改 X → 改哪里

| 我想… | 改这里 |
|---|---|
| 换主色（青→其他） | `P.accent / accentHi / cyan / rim`（+ `TOKENS` 里 `border-selected`、`state-business-primary` 等） |
| 侧栏更糊 / 更清 | 465 段 `.p3r-decor` 的 `::before` `filter: blur(28px)`，以及 mask 的 58%→88% |
| 接缝光带更宽/更亮 | `.p3r-decor-fade` 的宽度（440px）与 `::before` 渐变峰值、`blur(58px)` |
| 海面更高/更低 | `SEA_H`（同时改 `background-size` 的 `900px 106px`）；浪线形状改 `seaEdge` / `crestTop` |
| 月相更大/更快/换静止帧 | `moonFrame()` 的 R=44、`p3r-moon-cycle 3s`、`MOON_STILL = moonFrame(5)` |
| 选中块少移一点 | `SLAB_CHARGE`（一个数字，40 → 30 就少 10px） |
| 选中块别浮 | 删掉 `.p3r-slab` 的 `p3r-slab-float` 那一行 |
| 切角更锋利/更圆 | 各 `polygon()` 的 px 值（18/8/6/5） |
| 输入板形状 | 555 段的 `clip-path: polygon(0 9px, …)` |
| 开场更快/不扫光 | `p3r-title-fill` 的 `2s` 与 `1.2s` 延迟；整段在 1385 段 |
| 关掉所有动画 | 各 `@media (prefers-reduced-motion: reduce)` 分支 |
| 换壁纸 | 换 `assets/backdrop-makoto.jpg`，重跑内嵌脚本（`dev/` 里生成 data URI 的那步） |

---

## 6. 预览与验收

```powershell
cd dsh-p3r-ui

# 1) 加载自检（秒级，能立刻抓到语法/模板错误）
$env:ELECTRON_RUN_AS_NODE=1
& "...\DeepSeek Harness.exe" --check lib\client.js
& "...\DeepSeek Harness.exe" dev\load-check.mjs        # 期望：LOAD OK: inject,apply

# 2) 让宿主重建插件（必须！Ctrl+R 只重载页面，不重建插件）
& "...\DeepSeek Harness.exe" dev\tickle-profile.mjs
Start-Sleep -Seconds 10
.\dev\focus.ps1 -Keys "^r"

# 3) 截图 / 放大看像素 / 悬停
.\dev\shot.ps1 -Out dev\shots\ui.png
.\dev\crop.ps1 -In dev\shots\ui.png -Out dev\shots\ui-crop.png -X 0 -Y 380 -W 360 -H 140 -Zoom 3
.\dev\click.ps1 -X 150 -Y 445 -Hover
```

**验收动画**：隔 1 秒截两张，逐像素 diff（浮动的色块 y 会差 2–3px；月相点区域会有上千像素变化）。

---

## 7. UI 专属的坑

1. **CSS 注释里不能出现反引号** —— `const CSS = \`` 是模板字符串，注释里写一对反引号会把模板提前闭合，加载即崩。已经踩过一次，整个插件消失。
2. **`!important` 会打死动画** —— 被 `@keyframes` 驱动的属性（`background-position`、`border-color`、`transform`）如果基础声明带 `!important`，动画永远不生效。
3. **不要给列加 `backdrop-filter`** —— 模糊/清晰边界会在列边形成 1px 硬缝；磨砂要用 `::before` 糊一层。
4. **高斯光脊不要套 `overflow: hidden`** —— 会把渐变从中间裁断，留一条竖线。
5. **`clip-path` 会裁掉 `box-shadow`** —— 切角元素的光晕用 `filter: drop-shadow()`。
6. **mask 必须在到达边界前归零** —— 侧栏 mask 到 88% 就归零，否则列边会有一条硬线。
7. **z 序**：海面（frame 背景）< 列（玻璃）< overlay（装饰 z 20 / 选中色块 z 40）。色块必须在 overlay 里才能压过列边界。

---

## 8. 现状与缺口

**已做**：蓝黑渐变 + 磨砂侧栏 + 高斯接缝 + 海面漂移 + 全页壁纸 + 自适应浓淡 + 设置面板/控件统一 + 查询用量外框 + 新会话按钮 + 选中色块（40px 滑入 / 4.6s 浮动 / 弯月状态点 / 月相循环）+ 思考行月相 + 开场卡扫光。

**缺口 / 可继续的**：

- 侧栏状态点：宿主 `StateDot` 内部结构随状态变化，目前只在「忙碌行」用背景替换成月相，非忙碌行保持宿主样式。
- 海面顶部没做 alpha 羽化，靠“高度压到输入框之下”规避；窗口 < 600px 高时仍可能露边。
- 查询用量页内容是原生子视图，无法改。
- 深色/浅色：目前统一按深色渲染（两套 scheme 给同一个值）。
- 未做 UI 缩放适配（侧栏 280px 固定、切角 px 固定），大字号模式下需要复测。
