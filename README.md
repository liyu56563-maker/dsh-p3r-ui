# P3R 风格主题（dsh-p3r-ui）

把 **DSH 客户端本身**换成 Persona 3 Reload 的蓝黑界面：蓝色渐变工作区 + 底部海面水波 + 全页壁纸 + 整盘 token 换色 + 切角 / 玻璃 / 选中色块 / 月相图标 / P3R 对话板输入框。

> 插件页显示名：**P3R 风格主题**；包名（安装 id）仍是 `dsh-p3r-ui`。
> 要改代码、要交接 → 先看 **[HANDOVER.md](./HANDOVER.md)**（结构、数值、流程、20+ 条踩坑记录）。
> 只改外观 → 看 **[UI-HANDOVER.md](./UI-HANDOVER.md)**（调色板、CSS 地图、改哪个数值）。

## 预览

![P3R 风格主题](./dev/cover/cover-16x9.png)

<sub>竖屏与方图版本见 `dev/cover/`。</sub>

## 开场动画

主题开启时，**每次启动 DSH / 页面加载**都会先播放开场：全屏视频 + 右侧极简排版（`DEEPSEEK HARNESS ×` / `PERSONA 3` / `RELOAD` / 跳过提示 / © ATLUS © SEGA）。**不加深背景、不加线条**，白字直接贴在视频上。

字体动画：标题先是**白框空心字**，视频 `playing` 后延迟 **1.2s**，一道**白色斜向边缘**从左上扫到右下（2s、只扫一遍、不来回），扫过的地方变成实心白字，最后整行全白。

- **点击任意处 / 按普通键跳过**（Tab 与 Ctrl/Alt/Cmd 放行，按键不会漏进输入框）。
- 不点也会在视频播完（约 6 秒）后自动淡出；淡出时标题保持**全白**，不会退回白框。
- 文字块比上一版晚约 **0.3s** 出现（`.65s` 起淡入）。
- 字体与比例：副标题 Inter Medium `3.2vh`；主标题 Archivo Black `10vh`、字距 `-3%`、行高 `.88`；提示/版权 Inter `1.5vh`。主标题分 `PERSONA 3` / `RELOAD` 两行，整体略微下移（`top: 56%`）。
- 字体内嵌，`font-licenses/` 附 OFL；系统开启「减少动画」时不播开场；手动重开主题也会重播。

## 安装 / 打包

```powershell
# 在 dsh-p3r-ui 目录里生成可分发的 npm 包
pnpm pack          # -> dsh-p3r-ui-1.2.9.tgz
```

- **本地目录安装**：解压后，在 DSH 的 插件 → 添加插件 里选这个目录（宿主会链接整个目录，`files` 不生效）。
- **tgz**：npm 生态的标准包，可 `pnpm add ./dsh-p3r-ui-1.2.9.tgz` 到某个 profile，或发布到 registry / 交给别人安装。
- 运行期只依赖 `lib/`、`locale/`、`icon.svg`、`cordis.patch.yml`、`font-licenses/`；`assets/` 与 `dev/` 只用于开发和素材再生成。

## 素材与版权

- **代码**：MIT（见 [LICENSE](./LICENSE)）。
- **Persona 3 Reload 的角色图、界面素材、开场视频**版权归 **ATLUS / SEGA**；这里只作为**非商业粉丝向同人改造**使用。
- 如果要公开到 GitHub：建议仓库设为 **private**，或把 `assets/` 里的官方素材与 `intro.mp4` 换成自制/已授权素材再公开，避免版权投诉。

## 场景层级（从后到前）

| 层 | 落点 | 说明 |
|---|---|---|
| 海面 | `[class*="_frame"]:has(> [class*="_centerCol"])` 的 `background-image` | 900×106 无缝 SVG 图块：水色渐变剪成波浪轮廓 + 三道白色浪线；`background-position-x` 46s 漂移。**在列之下**，靠列的玻璃显色 |
| 工作区 | `[class*="_sidebarCol"]` | 磨砂玻璃：`::before` 是一层高斯模糊的蓝（floor + 深度渐变，右缘 mask 渐隐），`::after` 是细颗粒噪点；列内 `.root` 的实心底已置透明 |
| 对话列 | `[class*="_centerCol"]` | 透明，直接透出海面与壁纸 |
| 底部玻璃 | `[class*="_bottomRow"]`、`[class*="_composerSeat"]` | 不透明度跟 `--p3r-occ` 走 |
| 输入框（对话框） | `[data-composer-card]::before` | P3R 对话板外框：斜升顶边 + 向右加宽的蓝框 + 平顶深蓝板身 + 底/左深青投影 + 左下蓝色反光。固定像素边框，草稿变高只拉长板身 |
| 壁纸 | overlay `.p3r-decor-makoto` | 整页作品图（含工作区），强度 `--p3r-art`；右下角人物立绘层已移除，只留这张整页图 |
| 接缝光 | overlay `.p3r-decor-fade` | 以接缝为中心的对称高斯光脊（左右各 200px，无裁剪） |
| 设置面板 | `[class*="_panel"]:has(> [class*="_options"])` | 切角玻璃面板、青色描边、导航斜切色块 + 左侧强调条 |
| 设置里的控件 | 面板内 `button` / `[role="combobox"]` / `input` | 与主页面同一套按钮语言：两角斜切、hover 抬 1px + 青色 glow、按下回弹；选中项 / 激活导航 / 开关都有呼吸（只呼吸描边，不移动文字） |
| 查询用量（平台页） | `[class*="_viewport"]` 内嵌原生视图 | 页面本身是原生子视图（远程站点），改不了；皮肤只包外框 |
| 新会话按钮 | `_newSessionRow` + `sidebar.session.action > button` | 与普通会话行同款：8px 斜切、hover 抬升、30% 蓝底 |
| 运行文案 | `useRunningLabel()` | 「深度求索中」→「阿尔卡那占卜中」（宿主字典够不到，同时改文本节点和 `data-shimmer-text` 属性） |
| 思考 / 运行图标 | `[class*="_runningIcon"]`、思考行 `[class*="_title"]::before` | 鲸尾 APNG → **36 帧月相循环**；结束停在弯月 |
| 选中色块 | overlay `.p3r-slab` | 一整块蓝色平行四边形，点选整体右移 40px 压进聊天区；4.6s 浮动 + 阴影呼吸只作用在 `.p3r-slab-fill` 上，标题/时间保持静止（避免小数像素抖动模糊） |
| 选中块的状态点 | `.p3r-slab-dot` | 弯月；该行正在跑 Turn 时切月相循环 |

## 自适应不透明度（防遮挡）

`useOcclusionWatcher` 每 400ms 量一次：正文尾部是否压到输入框（`--p3r-occ`）、正文浓淡（`--p3r-art`）。输入框 / 底部玻璃用 `calc(.38 + .42 * var(--p3r-occ,0))` 这类插值，于是：新对话时玻璃更透、海面更亮、壁纸更浓；对话长了玻璃变实、壁纸退后。两个变量用 `@property` 注册并在 `html` 上做 `.32s / .46s` 过渡，切换对话或上拉输入框时时不会突然跳一下；变化幅度也比之前更小。

同一轮询还会给对话里的图片**在壁纸遮罩上挖洞**：壁纸层在 transcript 之上，原本会给图片盖 22% 的蓝；现在按图片实际矩形在壁纸 mask 里开透明洞，图片保持 **100% 不透明**，壁纸仍然覆盖其余区域。

## 目录

```
lib/client.js      ★ 全部皮肤逻辑（一个 ES module，含 CSS 字符串）
lib/index.js       宿主侧入口
cordis.patch.yml   bundle patch
locale/*.json      UI 文案
assets/            素材
dev/               开发脚本：shot / crop / click / focus / tickle-profile / asar / load-check
```

## 开发

```powershell
# 语法 + 加载自检（秒级，比重启快）
$env:ELECTRON_RUN_AS_NODE=1
& "...\DeepSeek Harness.exe" --check lib\client.js
& "...\DeepSeek Harness.exe" dev\load-check.mjs     # LOAD OK: inject,apply

# 改完让宿主重建插件，再重载页面（Ctrl+Shift+R 无效）
& "...\DeepSeek Harness.exe" dev\tickle-profile.mjs
.\dev\focus.ps1 -Keys "^r"
```

## 开关

顶栏 P3R 徽标，或 设置 → 通用设置 里的皮肤开关。状态存在 `localStorage['dsh-p3r-ui']`（默认 `on`）。
