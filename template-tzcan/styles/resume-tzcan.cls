% ============================================================
% resume-tzcan.cls —— 个人简历文档类
% ============================================================
% 本类支持 english 类选项：启用后，各组件将内置中文标签切换为英文；
% 未指定时保持中文。字号 11pt、纸张 A4、页边距等一律写死在下面。
% 理由：这些值与「照片 xshift」「边框几何」「分割线与照片右边界对齐」互相咬合，
% 拆成可调选项等于把耦合关系暴露给使用者，容易一改就错位。
% 要改版式请直接改本文件里的值，并同步检查 tzcan-personalinfo.sty
% 里 \cvphototopright 的 xshift。
\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{resume-tzcan}[2026/10/12 Created by Tzcan]

% 语言选项：默认中文，只有显式传入 english 时才切换组件内置标签。
\newif\ifcvenglish
\cvenglishfalse
\DeclareOption{english}{\cvenglishtrue}
\DeclareOption*{\ClassWarning{resume-tzcan}{本类不支持选项，已忽略 \CurrentOption}}
\ProcessOptions\relax

% 基础类。字号与纸张在这里定死，不接受使用者覆盖。
\LoadClass[11pt,a4paper]{article}

% ============================================================
% 一、第三方宏包
% ============================================================
\RequirePackage{graphicx}   % 必备，支持 PNG/PDF/JPG
\RequirePackage{eso-pic}    % 用于添加背景
\RequirePackage{tikz}       % 方便控制位置和透明度（也可直接用 eso-pic 的 \put）

% --- 字体图标 ---
\RequirePackage{fontawesome7}

% --- 颜色 ---
\RequirePackage{xcolor}

% --- 布局工具 ---
\RequirePackage{calc}
\RequirePackage{tabularx}
\RequirePackage{setspace}
\RequirePackage{enumitem}
\RequirePackage{ifthen}

% expl3：各组件键值接口依赖它（\keys_define:nn、\__cv_* 工具）
\RequirePackage{expl3}

% hyperref 保持在整个第三方包加载的最后
\RequirePackage[colorlinks=false, pdfborder={0 0 0}]{hyperref}

% ============================================================
% 二、自有组件
% ============================================================
% tzcan-common 必须最先：它提供四个主题色、\midbullet、两个 expl3 工具、
% \cvbulletlist 与 \cvlabelstyle / \cvfieldlabel（字段标签样式），
% 其余 11 个组件全部依赖它。
% 其余组件彼此无依赖，顺序可调。

\RequirePackage{tzcan-common}          % 底座：颜色 / 工具 / 圆点列表
\RequirePackage{tzcan-watermark}       % \addwatermark
\RequirePackage{tzcan-border}          % \cvborderframe
\RequirePackage{tzcan-section}         % \cvsection
\RequirePackage{tzcan-personalinfo}    % 个人信息区：\cvname \cvpersonalinfo \cvphototopright
\RequirePackage{tzcan-education}       % \cveducation
\RequirePackage{tzcan-honor}           % \cvhonor
\RequirePackage{tzcan-skill}           % \cvskillcategory
\RequirePackage{tzcan-project}         % \cvproject
\RequirePackage{tzcan-internship}      % \cvinternship
\RequirePackage{tzcan-workship}        % \cvwork
\RequirePackage{tzcan-selfassessment}  % \cvselfassessment

% ============================================================
% 三、文档级设置
% ============================================================
% 禁止页眉页脚以及页码
\pagestyle{empty}

% 左右页边距 1.5cm，与右上角照片的 xshift=-1.5cm 对齐：
%   · 所有分割线（\rule{\textwidth}）的右端正好落在证件照右边界上；
%   · 左右边距相等 ⇒ 正文与分割线都保持居中；
%   · 正文行宽 = 分割线长度（18cm），各模块内容与分割线左右两端都对齐。
% 注意：改动这里的数值时，要同步改 tzcan-personalinfo.sty 里
% \cvphototopright 的 xshift。
% top 说明：第 2 页及后续页从距页顶 0.89cm 处开始，使正文视觉上边距
% 与首页正文下边距一致；第一页再由 \AtBeginDocument 的 -0.39cm 微调
% 到原位置，因此两处取值需配套修改。
% bottom 说明：内框线带在距页底 0.475–0.625cm，所以正文区下边界低于约 0.8cm
% 时，最后一行就有压到内框的风险。当前 1.0cm ⇒ 下边界 28.70cm，距内框内沿
% 约 0.37cm。注意：调小 bottom 只是「允许正文往下排」，正文本身不会自动下移；
% 只有当内容长到用满新空间时，底部留白才会真的变小。
\RequirePackage[
  left=1.5cm, right=1.5cm, top=0.89cm, bottom=1.0cm
]{geometry}

% 中文支持。
% 固定使用 TeX Live 自带的 Fandol 字体集，避免 ctex 在 Windows / macOS 上
% 自动选用 SimSun、KaiTi、华文宋体等系统字体。这里只改变字体来源，
% 字号、行距、页边距、组件间距和边框几何仍由模板原有参数控制。
\RequirePackage[fontset=fandol]{ctex}

% 英文模式使用 TeX Live 自带的 Latin Modern Roman Demi。
% 只替换西文字体，ctex 的 Fandol 中文字体配置保持不变。
\ifcvenglish
  \setmainfont{lmromandemi10-regular.otf}[
    ItalicFont     = lmromandemi10-oblique.otf,
    BoldFont       = lmromandemi10-regular.otf,
    BoldItalicFont = lmromandemi10-oblique.otf
  ]
\fi

% 统一正文：模板中的 \small 统一定为 11pt，与常规字号一致。
% 行距同步设为模板正文的标准行距 13.6pt。
\renewcommand{\small}{\fontsize{11pt}{13.6pt}\selectfont}

% 添加双矩形边框包裹（几何旋钮见 tzcan-border.sty）
\cvborderframe

% 压掉 article 默认上边距的一部分，让首行上移到与照片顶部对齐的位置。
% 这是版式调整而非内容，故随文档类一起管理。
% 用 \AtBeginDocument 承载，执行时机等同于「正文第一行」；
% 若编译后发现整页纵向位置不对，第一嫌疑就是这一行。
\AtBeginDocument{\vspace*{-0.39cm}}

% ============================================================
% 文件结束
% ============================================================
