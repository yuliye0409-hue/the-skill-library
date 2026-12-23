---
name: localized-copy-image-prompt
description: >-
  端到端跨境电商产品图文案本地化重构与 Nano Banana 3 (gflow MCP, model="nano3") 自动改图工作流。
  支持单图或批量文件夹（含多级子目录）扫描、目标市场高转化本土化文案策划、商业安全与平面设计级排版规划
  （精准识别 5 级主副标题层级、严格控制紧凑行距与亲密性分组、按英文宽度预算防折行失衡）、
  专业改字保图 Prompt 产出、调用 Google Flow nano3 执行文案替换，并通过智能画布补边/裁切与无损重采样
  确保输出图片尺寸与原图像素级完全一致（先出首张图审核确认，确认后再批量执行）。
  当用户上传或指定产品详情图/海报文件夹，要求进行文案本地化翻译重构、排版优化并直接调用 nano3
  替换图中文案且严格保持原图视觉元素与原始像素尺寸时使用。
---

# localized-copy-image-prompt (Art-Director Typography + Nano3 Execution)

将电商详情图、卖点海报或批量产品图中的源语言卖点文案重构为符合目标市场文化语境的高转化本土化文案，基于**平面设计排版网格、五级层级体系与亲密性原则**产出严格保留原图视觉元素、仅替换文字的专业 Prompt，并直接调用 **Google Flow Nano Banana 3 (`gflow` MCP, `model="nano3"`)** 执行文字替换与**原图精确像素尺寸还原**。

---

## Core Constraints & Acceptance Criteria

每张交付图片必须同时满足以下 **6 项硬性标准**（缺一不可）：

1. **像素尺寸 100% 精确一致 (`exact_size_pass == true`)**：输出图片的 `width × height` 必须与原图完全一致，且零拉伸、零误裁切。
2. **严格视觉锁图**：原图产品形态、角度、键帽/机身自带标识、场景道具、灯光色彩、卡片结构与光影质感 100% 保持不变；除用户明确要求保留的元素外，严禁新增任何品牌 logo、水印或无关图标（若用户要求去品牌/去 logo，需连同桌垫、芯片、音箱、鼠标、屏幕 UI 及脚注中的品牌元素一并彻底清除）。
3. **五级主副标题精准识别与层级对比**：清晰区分「章节点题 / 前导眉标 / 核心大主标 / 辅助副文案 / 卡片正文与脚注」的字号比例、字重对比与明度对比，绝不出现主副平权、大小倒挂或层级模糊。
4. **亲密性原则与紧凑行距（杜绝大行距与空洞留白）**：
   - 同属一个主标块的多行文字，**行距严格控制在 `1.02x–1.12x`**（紧凑凝练，绝不出现松散大黑缝）。
   - 主标块与紧邻说明副文案紧密成组（间距约为副文案字高的 `0.7x–1.1x`），不悬空漂浮。
   - 呼吸留白仅存在于**不同语义区块之间**（如顶部章节点题组 ↔ 中部卖点主标组、文字区 ↔ 产品主体），绝不在标题行间制造尴尬大留白。
5. **英文篇幅预算与单行/双行锁死**：严格对照原图文字盒物理宽度控制英文词数——原图 1 行主标则英文压缩至 **2–4 个短词**以满字号单行呈现，原图 2 行主标则以**紧凑等势双行**呈现，严禁因直译过长导致被迫缩字或意外折成 3 行。
6. **零残字、零拼写错误、商用安全字体统一**：无残留汉字、无拼写错误、硬参数数字 100% 精准；同系列多图锁定同一套商用免费安全字体（如 `Montserrat ExtraBold/Black` + `Inter Regular/Medium`），严禁使用 Helvetica、Gotham、Futura 等付费版权字体。

---

## Typography & Editorial Grid Architecture（平面排版设计硬标准）

在分析每张原图并编写 Prompt 前，必须先为图中所有文字标注明确的**版式原型**与**五级视觉层级**：

### 1. 五级视觉层级表（Prompt 中必须显式量化比例与间距）

| 层级 | 典型场景 | 相对字号 | 字重与字体 | 字距 / 行距 / 色彩 | 组内亲密性 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Tier 1A：章节点题大词** | `超好看`、`超好用`、`超好听`、`超跟手` | `1.0x`（超大） | `Montserrat Black` | 紧字距 `-0.02em`，主题渐变色 | 与 Tier 1B 极紧绑定 |
| **Tier 1B：章节小副标** | `超颜值旗舰`、`实用更贴心` | `0.26x–0.32x` | `Inter Medium` 全大写 | 宽字距 `+0.22em`，纯白 | 紧贴 Tier 1A 下方（间隙仅 `0.35x` 小标高） |
| **Tier 2A：前导眉标** | 居中图 `沉浸氛围感`、`全新一代`、`首创EClear灵蛇轴` | `0.58x–0.68x` | `Montserrat Bold` | 紧凑行距 `1.06x`，主题亮色 | 紧贴 Tier 2B 上方，明显小于核心主标 |
| **Tier 2B：核心大主标** | `16M-COLOR ARGB`、`FLAGSHIP MCU`、左对齐双行主标 | `1.0x`（视觉中心） | `Montserrat Black / ExtraBold` | **紧行距 `1.04x–1.10x`**，纯白或高饱和主题色 | 严禁折成 3 行；左对齐双行主标两行字号与气势保持一致 |
| **Tier 3：说明副文案** | 主标下方 1–2 行补充解释 | `0.28x–0.34x` | `Inter Regular/Medium` | 行距 `1.28x–1.35x`，浅灰 `#A8B2C1` + 核心词纯白 | 紧跟主标块下方（间隙约为副文高的 `0.8x–1.0x`），不飘离 |
| **Tier 4：卡片标题 / 正文** | 宫格卡、卖点三栏、功能四卡、参数表 | 标题 `1.0x` / 正文 `0.58x` | `Montserrat Bold` + `Inter Regular` | 标题与正文间距仅 `0.28x–0.40x`，卡内留白均衡 | 每张卡片独立成块，视觉重心一致 |
| **Tier 5：微距脚注** | 底部免责说明 | `0.14x–0.18x` | `Inter Regular` | 紧凑 `1.25x` 行距，低对比深灰 `#6B7280` | 贴近底部安全边线 |

### 2. 三类电商详情图版式原型与排版策略

- **原型 A：左对齐双行旗舰主标页**（如灯光、延迟、热插拔、续航、驱动、Gasket 爆炸图）
  - 建立严格垂直左对齐基准线（距左约 `8%`）。
  - Line 1（主题色）与 Line 2（纯白）构成**同一视觉主标块**：两行字号相近（Line 2 不得缩水成弱副标）、**行距极紧（`1.04x–1.08x`）**、均控制在 2–4 个短词内保证不意外折行。
  - 若有说明副文案，字号骤降至主标的 `~30%`（浅灰），紧密排在主标块正下方，与下方产品之间留出清晰的大呼吸留白。
- **原型 B：居中章节点题 + 卖点主标页**（如 `超好看 / 超好用 / 超好听 / 超跟手` 章节首图）
  - 严格沿中心轴光学居中。
  - **两段式韵律分组**：
    - 顶部章节点题组（Tier 1A + 紧贴的宽字距 Tier 1B）紧密抱团；
    - 与中部卖点主标组之间保留清晰章节间隔（约 `1.2x` 主标高）；
    - 中部卖点主标组内部（Tier 2A 前导眉标 + 更大更重的 Tier 2B 核心主标 + 紧贴的 Tier 3 小号副文）极度紧凑，形成强弱分明的视觉金字塔。
- **原型 C：多卡片 / 参数表 / 爆炸图信息架构页**（如一图读懂、卖点四卡、轴体参数、11 层爆炸图）
  - 统一所有同级卡片的标题字号、正文字号与内边距，绝不忽大忽小。
  - 卡片内双行标题（如 NTC 卡片）必须采用 `1.05x` 紧凑行距，严禁两行之间裂开巨大空缝。

---

## Execution Modes

- **端到端生图模式（默认当用户提供文件夹/图片并要求直接改图时启用）**：执行完整 Phase 0 → Phase 1 → Phase 2（首图试跑与确认）→ Phase 3（批量生成与交付报告）。
- **纯方案/Prompt 模式（仅当用户明确要求"只给文案和 Prompt，不要生图"时启用）**：仅执行 Phase 1 与 Step 1~3 输出，不调用 `gflow`。

---

## Step-by-Step Workflow

### Phase 0: Google Flow Preflight & 需求确认（强制前置）

1. 调用 `gflow_auth_status` 检查 Google Flow 登录状态：
   - 若返回过期、`google_session_only` 或未登录，**立即停止**，提示用户在本地终端运行 `gflow auth login --profile <profile> --browser chrome`（或 `gflow auth login --browser chrome`）刷新会话。
   - **严禁**未经用户明确同意擅自回退到内置 `image-generator`。
2. 确定目标 Flow `project` ID：默认使用 `8c0fd319-1de1-40f9-8994-f8ecea5af513`（若用户指定其他项目则以用户为准）。
3. 固定使用 `model: "nano3"`（Nano Banana 3）。
4. 确认目标市场与品牌处理策略（若用户未说明，默认按欧美英语市场处理并在开头简短说明）。

---

### Phase 1: 文件夹扫描与等比防变形预处理

运行预处理脚本 [prepare_copy_inputs.ps1](./scripts/prepare_copy_inputs.ps1)，自动扫描单个图片、平铺目录或多级子目录：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<SKILL_DIR>\scripts\prepare_copy_inputs.ps1" -InputPath "<USER_FILE_OR_FOLDER>" -WorkDir "<SCRATCH_WORK_DIR>"
```

脚本自动完成：
- 忽略 `localized_output/`、`localized_output_v2/`、`output/` 等目录及已生成文件。
- 读取原图精确尺寸 `orig_width × orig_height` 与比例，自动切换 `direct_fit`（偏差 `<= 2.5%`）或 `pad_horizontal`/`pad_vertical` 对称补边并记录 `roi_norm`。

---

### Phase 2: 首图深度分析、Pilot 生成与人工确认门禁（必经步骤）

**绝对禁止在用户确认首图排版与文案效果前直接批量生成剩余图片。**

选取最具代表性的首图（Pilot Image），严格按以下 4 步执行：

#### 1. 视觉读图与三步方案策划
调用 `read_file` 查看首图，严格按三步输出：
- **Step 1 — 文案本地化重构（严控英文长度预算）**：提取图中全部文字模块，针对目标市场输出 **3 种版本**（痛点解决型 / 行动号召型 / 情感共鸣型），每版均需按原图文字盒宽度控制词数，避免主标被迫缩字或折行。
- **Step 2 — 平面排版与五级层级规划**：
  - 明确判定版式原型（原型 A 左对齐 / 原型 B 居中章节 / 原型 C 多卡片信息页）。
  - 逐项标注每个文字块的**层级归属（Tier 1–5）、行数锁定、相对字号比例、紧凑行距（`1.04x–1.10x`）、块内/块间留白比例与对齐基准线**。
  - 锁定全系列商用安全字体组合（`Montserrat Black/ExtraBold` + `Inter Regular/Medium`）。
- **Step 3 — 改字保图 Prompt 产出**：
  严格按结构组织英文 Prompt：
  `[约束保留参考图内容不变（及补边锁死指令）] + [显式量化排版网格：层级字号比、紧凑行距 tight leading 1.05x、行数锁定、亲密性分组与对齐基准线] + [逐区域双引号精准文案内容]`
  - **关键 Prompt 写法**：禁止只写模糊的 *"place X above Y"*；必须显式写清：
    - exact line count (`strictly single-line`, `tightly stacked two-line headline block`),
    - tight leading (`ultra-tight vertical line spacing ~1.05x with zero awkward gap between lines`),
    - explicit scale & weight hierarchy (`huge monumental Montserrat Black display headline`, `much smaller ~30% Inter Regular muted-grey subcopy tucked tightly below`),
    - clear proximity grouping (`tight internal grouping within each text block, keeping generous negative space ONLY between the text block and the product below`).

#### 2. 调用 Nano3 生成首图
调用 `gflow_generate_image`（`model="nano3"`, `aspect=<matched_aspect>`, `count=1`, `reference_images=[upload_path]`, `wait=true`）。

#### 3. 按需 2K 放大与原图精确像素尺寸还原
运行 [finalize_copy_output.ps1](./scripts/finalize_copy_output.ps1) 去补边并精确还原至 `orig_width × orig_height`，同时生成局部质检切片。

#### 4. 双图视觉与排版设计自检（Typography QA Gate）
使用 `read_file` **同时检查全图与局部放大图**，逐条核验：
1. `exact_size_pass == true` 且无黑边/裁切/拉伸？
2. **排版美学硬核验**：
   - 主标内部行距是否足够紧凑（无大黑缝）？
   - 主标、前导眉标、副文案的字号/字重/明度层级是否一眼清晰、无主副混淆？
   - 英文是否严格按规划行数排布，无意外折行或被迫缩字？
   - 留白分布是否合理（组内紧凑、组间呼吸、无空洞悬空区）？
3. 拼写 100% 正确、零残字、硬参数完全准确、锁图一致、去标彻底？

任一排版或文字项不达标则自动修正 Prompt 重试（最多 2 次），通过后提交首图给用户验收确认，**停下等待用户确认**后再进入 Phase 3。

---

### Phase 3: 批量生成与最终交付验收表

用户确认首图排版标准后：
1. 锁定已确认的**目标市场、去标规则、字体家族、五级层级字号比与紧凑行距规范**。
2. 逐张读图判定版式原型（A/B/C）并设计精准短文案与量化排版 Prompt -> 调用 `nano3` -> 还原原图精确尺寸 -> 执行**双图视觉 + 排版设计自检**（排版行距/留白/层级不达标同样触发自动重试）。
3. 输出完整 **批量验收总表**（原图文件名、成品链接、原图 vs 输出尺寸、版式原型与排版质检结果）。

---

## Gotchas

- **宁可精炼词数，绝不牺牲字号或强行折行**：英文比中文长 30%–50%，主标必须砍掉冗余虚词（如把 `ESPORTS ULTRA-LOW LATENCY` 精炼为单行 `0.05ms ESPORTS LATENCY` 或两行紧锁 `0.05ms` + `ULTRA-LOW LATENCY`），保证大主标拥有原图同等级的视觉体量感。
- **杜绝“主标行距裂开”**：AI 改图模型在收到模糊的 `line one ... directly beneath it` 时，经常把英文两行拉出 1.6x–2.0x 的松散行距并缩小第二行字号。必须在 Prompt 中显式强调 **`tightly stacked cohesive display block with ultra-tight 1.05x line-height, equal monumental font size, and zero large vertical gap`**。
- **区分章节点题与正文主标**：像 `超好看 / 超颜值旗舰` + `沉浸氛围感 / 约1600万色ARGB` 这类 4 行居中结构，必须明确告知模型这是 **TWO distinct typographic groups**（顶部紧凑点题组 + 底部层次主标组），不可把 4 行排成间距均等的清单。
- **禁止分析或重绘原图画面**：不要冗长描述原图背景物体或材质细节，直接用强约束锁图句保持原图不变。
