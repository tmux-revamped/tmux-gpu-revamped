<h1 align="center">tmux-gpu-revamped</h1>

<div align="center">

<strong>在 tmux 状态栏显示 NVIDIA、AMD、Intel 和 Apple GPU 的负载、温度、频率、功耗和显存。</strong>

[English](README.md) &nbsp;|&nbsp; [日本語](README.ja.md) &nbsp;|&nbsp; 简体中文 &nbsp;|&nbsp; [繁體中文（香港）](README.zh-HK.md)

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-gpu-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-gpu-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-gpu-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-gpu-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#快速开始"><strong>快速开始</strong></a> &nbsp;|&nbsp;
  <a href="#用法">用法</a> &nbsp;|&nbsp;
  <a href="#工作原理">工作原理</a> &nbsp;|&nbsp;
  <a href="#界面">界面</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="gpu-revamped 按档位着色显示负载、温度和显存，打开监视器弹窗，切换为 Nerd Font 标签，显示图表和 options 渲染模式" width="800">
</p>

```console
$ gpu-revamped refresh
Refreshed. The GPU is 10% busy.
$ gpu-revamped status gpu_percentage
10%
```

**23** 个占位符，**2** 种渲染模式，支持 macOS 和 Linux，需要 tmux **3.2** 或更高版本。

---

## 快速开始

### 前提条件

| 工具 | 版本 | 用途 |
| :-------- | :-------- | :-------- |
| tmux | 3.2 或更高 | 家族的最低版本，也用于弹窗 |
| nvidia-smi | 可选 | Linux 上 NVIDIA GPU 的所有数值 |
| rocm-smi | 可选 | Linux 上 AMD GPU 的负载、温度、频率、显存、功耗和风扇 |
| nvtop, btop | 可选 | 弹窗打开的监视器；没有它们时运行 `top` |
| gum | 可选 | `gpu-revamped` 的菜单、表格和颜色；没有它时所有命令输出纯文本 |

可在 Linux 和 macOS 上配合 BSD、GNU、uutils 或 BusyBox 工具运行。每个数值都来自操作系统或厂商提供的东西：

| 数值 | Linux | macOS Intel | macOS Apple Silicon |
| :-------- | :-------- | :-------- | :-------- |
| 负载 | 依次为 `nvidia-smi`、`gpu_busy_percent`、`rocm-smi -u` | `ioreg` | `ioreg` |
| 温度 | 依次为 `nvidia-smi`、`hwmon/temp1_input`、`rocm-smi -t` | 依次为 `osx-cpu-temp`、`istats` | 依次为 `macmon`、`osx-cpu-temp`、`istats` |
| 频率 | 依次为 `nvidia-smi`、`gt_cur_freq_mhz`、`rocm-smi --showclocks` | `system_profiler` 的按型号查表 | `sysctl` 的按芯片代际查表 |
| 显存 | 依次为 `nvidia-smi`、`mem_info_vram_*`、`rocm-smi --showmeminfo` | `ioreg` 除以 `sysctl hw.memsize` | `ioreg` 除以 `sysctl hw.memsize` |
| 功耗 | 依次为 `nvidia-smi`、`rocm-smi -P` | 无 | 无 |
| 风扇 | 依次为 `nvidia-smi`、`rocm-smi -f` | 无 | 无 |
| 编码器、解码器、降频原因、性能状态、最占显存的进程 | `nvidia-smi` | 无 | 无 |

| 平台 | 温度辅助工具 |
| :-------- | :-------- |
| macOS Apple Silicon | `brew install macmon`，无需 sudo 即可读取传感器 |
| macOS Intel | `brew install osx-cpu-temp`，或 `gem install iStats` |
| Linux | 不需要；`nvidia-smi`、drm 文件和 `rocm-smi` 已提供 |

缺少某个来源时，对应的占位符为空，`gpu-revamped doctor` 会指出它。`osx-cpu-temp` 和 `istats` 在 Apple Silicon 上返回 `0.0`，视为没有读数。

### 安装

使用 [TPM](https://github.com/tmux-plugins/tpm) 时，把插件加入 `~/.tmux.conf`，然后按 `prefix + I`：

```tmux
set -g @plugin 'tmux-revamped/tmux-gpu-revamped'
```

手动安装时，克隆仓库，并在 `~/.tmux.conf` 中运行入口脚本：

```bash
git clone https://github.com/tmux-revamped/tmux-gpu-revamped ~/.tmux/plugins/tmux-gpu-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-gpu-revamped/gpu-revamped.tmux
```

请在插件加载之前设置 `status-left` 或 `status-right`。插件只在加载时替换一次其中的占位符。

在克隆的目录中运行 `make install`，还会把 `gpu-revamped` 放进 `~/.local/bin`，把它的 man 手册和补全放在 `~/.local/share` 下。

### 验证

```bash
~/.tmux/plugins/tmux-gpu-revamped/bin/gpu-revamped doctor
```

## 用法

本插件显示 GPU 的忙碌程度，以及温度、频率、功耗、风扇、编码器和解码器负载、降频原因、性能状态、占用显存最多的进程、最近负载的图表和已用显存。状态栏显示 tmux 已经保存的值，后台读取负责更新它，所以状态栏刷新从不等待 GPU 工具。

| 占位符 | 输出 |
| :-------- | :-------- |
| `#{gpu_percentage}` | GPU 负载，例如 `42%` |
| `#{gpu_icon}` | 负载档位的图标 |
| `#{gpu_fg_color}` | 负载档位的前景样式 |
| `#{gpu_bg_color}` | 负载档位的背景样式 |
| `#{gpu_graph}` | 最近负载的迷你图，例如 `▁▂▄▆█` |
| `#{gpu_temp}` | 温度，整数度，例如 `62°C` |
| `#{gpu_temp_icon}` | 温度档位的图标 |
| `#{gpu_temp_fg_color}` | 温度档位的前景样式 |
| `#{gpu_temp_bg_color}` | 温度档位的背景样式 |
| `#{gpu_freq}` | 频率，单位兆赫，例如 `1398MHz` |
| `#{gpu_power}` | 功耗，单位瓦，例如 `120W`；仅 Linux |
| `#{gpu_power_pct}` | 功耗占上限的比例，例如 `48%`；仅 Linux 上的 NVIDIA |
| `#{gpu_fan}` | 风扇转速，例如 `33%`；仅 Linux |
| `#{gpu_enc}` | 编码器负载，例如 `12%`；仅 Linux 上的 NVIDIA |
| `#{gpu_dec}` | 解码器负载，例如 `7%`；仅 Linux 上的 NVIDIA |
| `#{gpu_throttle}` | 频率被压低的原因：`thermal`、`power`、`hw`、`idle` 或 `active`；仅 Linux 上的 NVIDIA |
| `#{gpu_pstate}` | 性能状态，例如 `P2`；仅 Linux 上的 NVIDIA |
| `#{gpu_top_process}` | 占用显存最多的进程，例如 `python`；仅 Linux 上的 NVIDIA |
| `#{gram_percentage}` | 已用显存，例如 `25%` |
| `#{gram_icon}` | 显存档位的图标 |
| `#{gram_fg_color}` | 显存档位的前景样式 |
| `#{gram_bg_color}` | 显存档位的背景样式 |
| `#{gram_used}` | 已用显存和总量，例如 `2.0G / 8.0G` |

把占位符放进状态栏：

```tmux
set -g @gpu_revamped_low_fg_color '#[fg=green]'
set -g @gpu_revamped_medium_fg_color '#[fg=yellow]'
set -g @gpu_revamped_high_fg_color '#[fg=red]'

set -g status-right '#{gpu_fg_color}#{gpu_icon} #{gpu_percentage}#[default] #{gpu_temp} #{gram_used} '
```

加上几个选项的同一个示例在 [examples/status-right.tmux.conf](examples/status-right.tmux.conf) 中。

### 标签和宽度

每个值都可以带标签和宽度。`@gpu_revamped_icons` 设为 `nerd` 时，每个带标签的指标前会加一个 Nerd Font 字形。`@gpu_revamped_<metric>_label` 替换该字形，`off` 不显示标签，空选项保持默认。`@gpu_revamped_<metric>_width` 把值在左侧补到该字符数，`@gpu_revamped_fixed_width` 设为 `on` 时把每个值补到其自然宽度。超过宽度的值不会被截断。指标有 `percentage`、`temp`、`freq`、`graph`、`power`、`power_pct`、`fan`、`enc`、`dec`、`throttle`、`pstate`、`top_process`、`gram_percentage` 和 `gram_used`。图标、标签或文本设为 `off` 时不输出任何内容。

### 档位颜色

负载、温度和显存各有低、中、高三个档位。`@gpu_revamped_<tier>_icon`、`_fg_color` 和 `_bg_color` 决定 `#{gpu_icon}`、`#{gpu_fg_color}` 和 `#{gpu_bg_color}`；在前面加 `temp_` 和 `gram_` 的同名选项决定温度和显存。负载在 `@gpu_revamped_medium_thresh` 进入中档，在 `@gpu_revamped_high_thresh` 进入高档；温度按度数使用 `@gpu_revamped_temp_medium_thresh` 和 `@gpu_revamped_temp_high_thresh`，显存使用 `@gpu_revamped_gram_medium_thresh` 和 `@gpu_revamped_gram_high_thresh`。在保存读数之前，档位占位符不输出任何内容。

### 渲染模式

`@gpu_revamped_render` 设为 `options` 时，每个占位符读取一个 tmux 选项，由一个后台进程在每个周期写入，所以状态栏刷新不会启动任何进程。该进程占有 `@gpu_revamped_ticker_pid`，在别的进程占有它或服务器停止时结束，重新加载运行插件时再次启动。

### 状态栏宽度

较窄的客户端先绘制较短的形式，再隐藏占位符，所以拥挤的状态栏也能放得下，就像网页适配手机、平板和桌面一样。中等形式省去标签和填充；紧凑形式还把温度缩成不带单位字母（例如 `62°`），把频率缩成不带 `Hz`（例如 `1200M`），把功耗缩成不带小数（例如 `45W`），把已用显存缩成不带总量（例如 `4.0G`），把图表缩成最近五次读数，把进程名缩成 8 个字符，把降频原因缩成 4 个字符。tmux 在绘制时为每个客户端选择形式，所以不会启动任何进程。客户端比共享选项 `@revamped_breakpoints`（默认 `120 200`）中较大的宽度窄时，只显示 `@gpu_revamped_medium` 列出的占位符；比较小的宽度窄时，只显示 `@gpu_revamped_compact` 列出的占位符。两个列表都使用占位符的完整名称。`all` 保留全部，`off` 一个也不保留，把 `@revamped_breakpoints` 设为 `off` 则在任何宽度下都显示全部占位符。

```tmux
set -g @revamped_breakpoints '100 180'
set -g @gpu_revamped_compact 'gpu_percentage gpu_temp_fg_color'
```

## 配置

### 采样

| 选项 | 默认值 | 作用 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_interval` | `5` | 读数保持新鲜的秒数 |
| `@gpu_revamped_detail_interval` | `60` | 温度、频率、功耗、风扇、编解码器负载、降频原因、性能状态和最占显存的进程保持新鲜的秒数 |
| `@gpu_revamped_history_size` | `20` | 图表保留的样本数 |
| `@gpu_revamped_render` | `jobs` | `jobs` 或 `options` |
| `@gpu_revamped_medium` | `gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color gram_percentage gram_icon gram_fg_color gram_bg_color` | 宽度在两个断点之间的客户端显示的占位符，或 `all`、`off` |
| `@gpu_revamped_compact` | `gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp_fg_color gpu_temp_bg_color gram_fg_color gram_bg_color` | 比较小的断点更窄的客户端显示的占位符，或 `all`、`off` |
| `@revamped_breakpoints` | `120 200` | 选择完整、中等和紧凑形式的两个宽度（列数），整个家族共用；`off` 保持完整形式 |

### 档位和警报

| 选项 | 默认值 | 作用 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_medium_thresh` | `30` | 中档开始的负载百分比 |
| `@gpu_revamped_high_thresh` | `80` | 高档开始的负载百分比 |
| `@gpu_revamped_temp_medium_thresh` | `65` | 温度中档开始的度数 |
| `@gpu_revamped_temp_high_thresh` | `80` | 温度高档开始的度数 |
| `@gpu_revamped_gram_medium_thresh` | `50` | 中档开始的显存百分比 |
| `@gpu_revamped_gram_high_thresh` | `85` | 高档开始的显存百分比 |
| `@gpu_revamped_low_icon` | `▰▱▱` | 低档的图标，对象是 负载 |
| `@gpu_revamped_medium_icon` | `▰▰▱` | 中档的图标，对象是 负载 |
| `@gpu_revamped_high_icon` | `▰▰▰` | 高档的图标，对象是 负载 |
| `@gpu_revamped_low_fg_color` | 无 | 低档的前景样式，对象是 负载 |
| `@gpu_revamped_medium_fg_color` | 无 | 中档的前景样式，对象是 负载 |
| `@gpu_revamped_high_fg_color` | 无 | 高档的前景样式，对象是 负载 |
| `@gpu_revamped_low_bg_color` | 无 | 低档的背景样式，对象是 负载 |
| `@gpu_revamped_medium_bg_color` | 无 | 中档的背景样式，对象是 负载 |
| `@gpu_revamped_high_bg_color` | 无 | 高档的背景样式，对象是 负载 |
| `@gpu_revamped_temp_low_icon` | 无 | 低档的图标，对象是 温度 |
| `@gpu_revamped_temp_medium_icon` | 无 | 中档的图标，对象是 温度 |
| `@gpu_revamped_temp_high_icon` | 无 | 高档的图标，对象是 温度 |
| `@gpu_revamped_temp_low_fg_color` | 无 | 低档的前景样式，对象是 温度 |
| `@gpu_revamped_temp_medium_fg_color` | 无 | 中档的前景样式，对象是 温度 |
| `@gpu_revamped_temp_high_fg_color` | 无 | 高档的前景样式，对象是 温度 |
| `@gpu_revamped_temp_low_bg_color` | 无 | 低档的背景样式，对象是 温度 |
| `@gpu_revamped_temp_medium_bg_color` | 无 | 中档的背景样式，对象是 温度 |
| `@gpu_revamped_temp_high_bg_color` | 无 | 高档的背景样式，对象是 温度 |
| `@gpu_revamped_gram_low_icon` | `▰▱▱` | 低档的图标，对象是 显存 |
| `@gpu_revamped_gram_medium_icon` | `▰▰▱` | 中档的图标，对象是 显存 |
| `@gpu_revamped_gram_high_icon` | `▰▰▰` | 高档的图标，对象是 显存 |
| `@gpu_revamped_gram_low_fg_color` | 无 | 低档的前景样式，对象是 显存 |
| `@gpu_revamped_gram_medium_fg_color` | 无 | 中档的前景样式，对象是 显存 |
| `@gpu_revamped_gram_high_fg_color` | 无 | 高档的前景样式，对象是 显存 |
| `@gpu_revamped_gram_low_bg_color` | 无 | 低档的背景样式，对象是 显存 |
| `@gpu_revamped_gram_medium_bg_color` | 无 | 中档的背景样式，对象是 显存 |
| `@gpu_revamped_gram_high_bg_color` | 无 | 高档的背景样式，对象是 显存 |

### 格式和标签

| 选项 | 默认值 | 作用 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_temp_unit` | `C` | `C` 或 `F` |
| `@gpu_revamped_percentage_format` | `%s%%` | printf 格式，对象是 负载百分比 |
| `@gpu_revamped_temp_format` | 无 | printf 格式，对象是 温度，默认是 `%s`、度数符号和单位 |
| `@gpu_revamped_freq_format` | `%sMHz` | printf 格式，对象是 频率 |
| `@gpu_revamped_power_format` | `%sW` | printf 格式，对象是 功耗 |
| `@gpu_revamped_power_pct_format` | `%s%%` | printf 格式，对象是 功耗占上限的比例 |
| `@gpu_revamped_fan_format` | `%s%%` | printf 格式，对象是 风扇转速 |
| `@gpu_revamped_enc_format` | `%s%%` | printf 格式，对象是 编码器负载 |
| `@gpu_revamped_dec_format` | `%s%%` | printf 格式，对象是 解码器负载 |
| `@gpu_revamped_throttle_format` | `%s` | printf 格式，对象是 降频原因 |
| `@gpu_revamped_pstate_format` | `%s` | printf 格式，对象是 性能状态 |
| `@gpu_revamped_top_process_format` | `%s` | printf 格式，对象是 最占显存的进程 |
| `@gpu_revamped_gram_format` | `%s%%` | printf 格式，对象是 显存 |
| `@gpu_revamped_gram_abs_format` | `%s / %s` | printf 格式，对象是 已用显存和总量 |
| `@gpu_revamped_icons` | `ascii` | `ascii` 或 `nerd` |
| `@gpu_revamped_fixed_width` | `off` | `on` 把每个数值补到其自然宽度 |
| `@gpu_revamped_percentage_label` | 无 | 前面的标签，对象是 负载百分比 |
| `@gpu_revamped_temp_label` | 无 | 前面的标签，对象是 温度 |
| `@gpu_revamped_freq_label` | 无 | 前面的标签，对象是 频率 |
| `@gpu_revamped_graph_label` | 无 | 前面的标签，对象是 图表 |
| `@gpu_revamped_power_label` | 无 | 前面的标签，对象是 功耗 |
| `@gpu_revamped_power_pct_label` | 无 | 前面的标签，对象是 功耗占上限的比例 |
| `@gpu_revamped_fan_label` | 无 | 前面的标签，对象是 风扇转速 |
| `@gpu_revamped_enc_label` | 无 | 前面的标签，对象是 编码器负载 |
| `@gpu_revamped_dec_label` | 无 | 前面的标签，对象是 解码器负载 |
| `@gpu_revamped_throttle_label` | 无 | 前面的标签，对象是 降频原因 |
| `@gpu_revamped_pstate_label` | 无 | 前面的标签，对象是 性能状态 |
| `@gpu_revamped_top_process_label` | 无 | 前面的标签，对象是 最占显存的进程 |
| `@gpu_revamped_gram_percentage_label` | 无 | 前面的标签，对象是 显存百分比 |
| `@gpu_revamped_gram_used_label` | 无 | 前面的标签，对象是 已用显存 |
| `@gpu_revamped_percentage_width` | 无 | 宽度，对象是 负载百分比 |
| `@gpu_revamped_temp_width` | 无 | 宽度，对象是 温度 |
| `@gpu_revamped_freq_width` | 无 | 宽度，对象是 频率 |
| `@gpu_revamped_graph_width` | 无 | 宽度，对象是 图表 |
| `@gpu_revamped_power_width` | 无 | 宽度，对象是 功耗 |
| `@gpu_revamped_power_pct_width` | 无 | 宽度，对象是 功耗占上限的比例 |
| `@gpu_revamped_fan_width` | 无 | 宽度，对象是 风扇转速 |
| `@gpu_revamped_enc_width` | 无 | 宽度，对象是 编码器负载 |
| `@gpu_revamped_dec_width` | 无 | 宽度，对象是 解码器负载 |
| `@gpu_revamped_throttle_width` | 无 | 宽度，对象是 降频原因 |
| `@gpu_revamped_pstate_width` | 无 | 宽度，对象是 性能状态 |
| `@gpu_revamped_top_process_width` | 无 | 宽度，对象是 最占显存的进程 |
| `@gpu_revamped_gram_percentage_width` | 无 | 宽度，对象是 显存百分比 |
| `@gpu_revamped_gram_used_width` | 无 | 宽度，对象是 已用显存 |

### 通知

把 `@gpu_revamped_notify` 设为 `1`，读取了温度的采样发现它进入高档时，发送一次标题为 "GPU hot" 的桌面通知，下一次要等温度离开该档之后。通知需要状态栏里有 `#{gpu_temp}`、`#{gpu_temp_icon}`、`#{gpu_temp_fg_color}` 或 `#{gpu_temp_bg_color}`，因为只有被使用的占位符才会让插件读取温度，读取间隔是 `@gpu_revamped_detail_interval` 秒。高档从哪个度数开始由 `@gpu_revamped_temp_high_thresh` 决定。

| 选项 | 默认 | 作用 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_notify` | `0` | `1` 在温度进入高档时发送桌面通知，每段高温一次 |

### 弹窗

| 选项 | 默认值 | 作用 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_popup_key` | `M-g` | 弹窗的 prefix 按键，`off` 表示不绑定 |
| `@gpu_revamped_popup_width` | `80%` | 弹窗宽度 |
| `@gpu_revamped_popup_height` | `80%` | 弹窗高度 |
| `@gpu_revamped_popup_command` | 无 | 弹窗运行的命令；为空时依次为 `nvtop`、`watch -n 1 rocm-smi`、`watch -n 1 nvidia-smi`、`btop`、`top` |

### 内部状态

已保存的读数位于 `@gpu_revamped_util`、`_temp`、`_freq`、`_gram`、`_gram_used`、`_gram_total`、`_power`、`_power_pct`、`_fan`、`_enc`、`_dec`、`_throttle`、`_pstate`、`_top_process` 和 `_util_history`，每项的时间在以 `_ts` 结尾的选项中。`apply` 写入 `@gpu_revamped_published`，守护进程写入 `@gpu_revamped_out_<placeholder>` 和 `@gpu_revamped_ticker_pid`。它们都不是设置。 当前这段高温已通知时，`_notified` 为 1。

## 按键绑定

| 按键 | 动作 | 默认 |
| :-------- | :-------- | :-------- |
| `prefix + M-g` | 在弹窗中打开 GPU 监视器：你指定的命令，否则是 nvtop，再否则是 watch 下的 rocm-smi 或 nvidia-smi，再否则是 btop，最后是 top | 已绑定 |

`@gpu_revamped_popup_key` 可指定另一个按键，`off` 表示不绑定。默认按键已被其他功能占用时会保持不动，`gpu-revamped doctor` 会说明。

<a id="工作原理"></a>

## 运作原理

tmux 加载插件时，[`gpu-revamped.tmux`](gpu-revamped.tmux) 运行一次。它把 `status-left` 和 `status-right` 用到的占位符记录在 `@gpu_revamped_published` 中，再把每个占位符替换为对 [`bin/gpu-revamped`](bin/gpu-revamped) 的调用，在 `options` 渲染模式下则替换为对选项的读取，并绑定弹窗按键，全部在一次 tmux 调用中完成。

在默认模式下，每个 `#()` 调用立即返回已保存的读数。读数比其间隔旧时，调用会在后台启动一次刷新并加锁，所以同一时间只有一次刷新在运行。负载每次刷新都读取，其余内容只在状态栏中有占位符用到它并且它自己的时间已到时才读取。

在 Linux 上，负载依次来自 `nvidia-smi`、`/sys/class/drm` 下的文件和 `rocm-smi`。在 macOS 上，一次 `ioreg` 调用同时提供负载和显存。Mac 的温度依次来自 `macmon`、`osx-cpu-temp` 和 `istats`。最占显存的进程名称来自 `nvidia-smi`，任何用户都能控制它，所以 tmux 读取状态栏之前会把其中每个 `#` 加倍。

<a id="界面"></a>

## 界面

<details>
<summary>在真实的 tmux 中用 <code>make screens</code> 录制的所有界面，状态栏上显示所按的每个键</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/status.png" alt="gpu-revamped: the status line"><br><sub><code>the status line</code>, 来自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup.png" alt="gpu-revamped: prefix M-g"><br><sub><code>prefix M-g</code>, 来自 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/icons.png" alt="gpu-revamped: @gpu_revamped_icons nerd"><br><sub><code>@gpu_revamped_icons nerd</code>, 来自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/graph.png" alt="gpu-revamped: #{gpu_graph}"><br><sub><code>#{gpu_graph}</code>, 来自 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/options.png" alt="gpu-revamped: @gpu_revamped_render options"><br><sub><code>@gpu_revamped_render options</code>, 来自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/card.png" alt="gpu-revamped: gpu-revamped card"><br><sub><code>gpu-revamped card</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/refresh.png" alt="gpu-revamped: gpu-revamped refresh"><br><sub><code>gpu-revamped refresh</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/status-command.png" alt="gpu-revamped: gpu-revamped status gpu_percentage"><br><sub><code>gpu-revamped status gpu_percentage</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/linux-figures.png" alt="gpu-revamped: #{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}"><br><sub><code>#{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/linux-state.png" alt="gpu-revamped: #{gpu_throttle} #{gpu_pstate} #{gpu_top_process}"><br><sub><code>#{gpu_throttle} #{gpu_pstate} #{gpu_top_process}</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/load-tiers.png" alt="gpu-revamped: #{gpu_fg_color} #{gpu_bg_color} #{gpu_icon}"><br><sub><code>#{gpu_fg_color} #{gpu_bg_color} #{gpu_icon}</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/thresholds.png" alt="gpu-revamped: @gpu_revamped_medium_thresh and @gpu_revamped_high_thresh"><br><sub><code>@gpu_revamped_medium_thresh and @gpu_revamped_high_thresh</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/tier-icons.png" alt="gpu-revamped: @gpu_revamped_low_icon, _medium_icon and _high_icon"><br><sub><code>@gpu_revamped_low_icon, _medium_icon and _high_icon</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/temp-tiers.png" alt="gpu-revamped: #{gpu_temp_icon} #{gpu_temp_fg_color} #{gpu_temp_bg_color}"><br><sub><code>#{gpu_temp_icon} #{gpu_temp_fg_color} #{gpu_temp_bg_color}</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/memory.png" alt="gpu-revamped: #{gram_percentage} #{gram_icon} #{gram_used}"><br><sub><code>#{gram_percentage} #{gram_icon} #{gram_used}</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/memory-tiers.png" alt="gpu-revamped: @gpu_revamped_gram_medium_thresh and the gram tiers"><br><sub><code>@gpu_revamped_gram_medium_thresh and the gram tiers</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/unit.png" alt="gpu-revamped: @gpu_revamped_temp_unit F"><br><sub><code>@gpu_revamped_temp_unit F</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/temp-format.png" alt="gpu-revamped: @gpu_revamped_temp_format"><br><sub><code>@gpu_revamped_temp_format</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/formats.png" alt="gpu-revamped: @gpu_revamped_percentage_format and the other formats"><br><sub><code>@gpu_revamped_percentage_format and the other formats</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/state-formats.png" alt="gpu-revamped: @gpu_revamped_throttle_format, _pstate_format, _top_process_format and _gram_format"><br><sub><code>@gpu_revamped_throttle_format, _pstate_format, _top_process_format and _gram_format</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/nerd.png" alt="gpu-revamped: @gpu_revamped_icons nerd"><br><sub><code>@gpu_revamped_icons nerd</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/nerd-more.png" alt="gpu-revamped: @gpu_revamped_icons nerd on the rest"><br><sub><code>@gpu_revamped_icons nerd on the rest</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/labels.png" alt="gpu-revamped: @gpu_revamped_percentage_label and off"><br><sub><code>@gpu_revamped_percentage_label and off</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/fixed.png" alt="gpu-revamped: @gpu_revamped_fixed_width on"><br><sub><code>@gpu_revamped_fixed_width on</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/width.png" alt="gpu-revamped: @gpu_revamped_percentage_width"><br><sub><code>@gpu_revamped_percentage_width</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/graph-width.png" alt="gpu-revamped: @gpu_revamped_graph_width"><br><sub><code>@gpu_revamped_graph_width</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/history.png" alt="gpu-revamped: @gpu_revamped_history_size"><br><sub><code>@gpu_revamped_history_size</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/macos.png" alt="gpu-revamped: the macOS readers"><br><sub><code>the macOS readers</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/list.png" alt="gpu-revamped: gpu-revamped list"><br><sub><code>gpu-revamped list</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/json.png" alt="gpu-revamped: gpu-revamped list --json"><br><sub><code>gpu-revamped list --json</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/flags.png" alt="gpu-revamped: gpu-revamped --interval 3 --icons nerd list"><br><sub><code>gpu-revamped --interval 3 --icons nerd list</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/bad-value.png" alt="gpu-revamped: a bad value"><br><sub><code>a bad value</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/bad-status.png" alt="gpu-revamped: an unknown placeholder"><br><sub><code>an unknown placeholder</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup-command.png" alt="gpu-revamped: gpu-revamped popup"><br><sub><code>gpu-revamped popup</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/popup-missing.png" alt="gpu-revamped: @gpu_revamped_popup_command that is not installed"><br><sub><code>@gpu_revamped_popup_command that is not installed</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup-size.png" alt="gpu-revamped: @gpu_revamped_popup_width and _popup_height"><br><sub><code>@gpu_revamped_popup_width and _popup_height</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/apply.png" alt="gpu-revamped: gpu-revamped apply with a named key"><br><sub><code>gpu-revamped apply with a named key</code>, 来自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/refresh-options.png" alt="gpu-revamped: @gpu_revamped_interval and _detail_interval"><br><sub><code>@gpu_revamped_interval and _detail_interval</code>, 来自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/version.png" alt="gpu-revamped: gpu-revamped version"><br><sub><code>gpu-revamped version</code>, 来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/error.png" alt="gpu-revamped: an unknown command"><br><sub><code>an unknown command</code>, 来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="gpu-revamped: gpu-revamped doctor"><br><sub><code>gpu-revamped doctor</code>, 来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/plain-doctor.png" alt="gpu-revamped: NO_COLOR=1 gpu-revamped doctor"><br><sub><code>NO_COLOR=1 gpu-revamped doctor</code>, 来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/card-plain.png" alt="gpu-revamped: gpu-revamped card, again"><br><sub><code>gpu-revamped card, again</code>, 来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="gpu-revamped: the menu"><br><sub><code>the menu</code>, 来自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/menu-list.png" alt="gpu-revamped: the menu's second choice"><br><sub><code>the menu's second choice</code>, 来自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="gpu-revamped: gpu-revamped help"><br><sub><code>gpu-revamped help</code>, 来自 <code>help.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-catppuccin-mocha.png" alt="gpu-revamped: --theme catppuccin-mocha"><br><sub><code>--theme catppuccin-mocha</code>, 来自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-dracula.png" alt="gpu-revamped: --theme dracula"><br><sub><code>--theme dracula</code>, 来自 <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-nord.png" alt="gpu-revamped: --theme nord"><br><sub><code>--theme nord</code>, 来自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-gruvbox.png" alt="gpu-revamped: --theme gruvbox"><br><sub><code>--theme gruvbox</code>, 来自 <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-tokyo-night.png" alt="gpu-revamped: --theme tokyo-night"><br><sub><code>--theme tokyo-night</code>, 来自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-catppuccin-latte.png" alt="gpu-revamped: --theme catppuccin-latte"><br><sub><code>--theme catppuccin-latte</code>, 来自 <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-mono.png" alt="gpu-revamped: --theme mono"><br><sub><code>--theme mono</code>, 来自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/accent.png" alt="gpu-revamped: GPU_REVAMPED_ACCENT"><br><sub><code>GPU_REVAMPED_ACCENT</code>, 来自 <code>themes.tape</code></sub></td>
</tr>
</table>

录制运行的是真实的插件和 tmux。`nvidia-smi`、`ioreg`、`sysctl`、`macmon` 和 `nvtop` 由小脚本代替，所以画面上的数字来自它们。`uname` 的替身让插件在 Linux 和 macOS 两套读取方式之间切换。

</details>

## 可移植性

插件是 POSIX `sh`。CI 在下面每一行上运行全部测试。

| Shell | 状态 |
| :------ | :------- |
| `dash`、macOS 上的 `/bin/sh` | 支持 |
| `bash` 3.2 和 5.x、系统自带的 `zsh` 和 Homebrew 的 `zsh` | 支持 |

| 系统 | 状态 |
| :------- | :------- |
| macOS | Apple Silicon 上的 Tahoe，使用系统自带的工具、Homebrew 的 GNU 工具和 Homebrew 的 uutils |
| Linux | x86_64 和 arm64 上的 Ubuntu 26.04，使用 GNU coreutils、uutils 和 BusyBox |

## 开发

| 命令 | 运行内容 |
| :-------- | :------------- |
| `make fmt` | 对每个脚本运行 shfmt `-i 2` |
| `make lint` | shfmt、ShellCheck、mandoc、yamllint 和 actionlint，零告警 |
| `make test` | 在系统 `sh` 下运行 bats 测试 |
| `make test-all` | 在每个已安装的 shell 下运行测试，macOS 上包括 bash 和 zsh 的两种构建 |
| `make test-linux` | 在 Ubuntu 容器中运行测试 |
| `make coverage` | 在这台 Mac 和 Ubuntu 容器中运行 bashcov，合并后以 100% 为门槛 |
| `make screens` | 用 VHS 在 tmux 中从真实插件录制上面的界面，在 macOS 上运行 |
| `make install` | 把命令、man 手册和补全安装到 `PREFIX` 下 |

在 macOS 上，运行 `brew bundle` 会根据 [`Brewfile`](Brewfile) 安装这些目标用到的所有工具。

提交遵循 Conventional Commits 格式，直接进入 `main`。`main` 上的 `ci` 通过后，`release.yml` 运行 semantic-release：自上一个标签以来的每个 `feat` 或 `fix` 都会发布新版本，更新版本常量，并把说明写进 [`CHANGELOG.md`](CHANGELOG.md)。

## 许可证

[MIT](LICENSE)，copyright Gustavo Franco。

<!-- family:begin -->

## tmux-revamped 插件家族

这个插件是 tmux-revamped 插件家族的一员。每个成员都带有 [`FAMILY.md`](FAMILY.md) 中相同的约定和相同的共享库，并且设计为一起安装：没有成员占用另一个成员占用的按键或 tmux 选项。

在一个成员中发现的缺陷，要在全部成员中排查之后才算修复完成。

| 成员 | 功能 |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | 编辑并保存 tmux 配置后，它会自动重新加载，无需按键，也无需命令 |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | 在 tmux 状态栏显示电池状态，从不阻塞状态栏渲染 |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | 在 tmux 状态栏显示每个已连接的蓝牙设备及其电量，不阻塞渲染 |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | 在 tmux 状态栏显示 CPU 负载、温度和频率，从不阻塞渲染 |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | 在 tmux 状态栏显示磁盘用量，从不阻塞状态栏渲染 |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | 用 fzf 从屏幕上挑选 URL、路径、哈希或任意其他词元，并输入到光标处，全部用纯 shell 实现 |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | 在弹出窗口中的 fzf 选择器里切换、关闭、重命名或创建 tmux 会话、窗口和窗格 |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | 在 tmux 状态栏中显示活动窗格的 git 分支、改动和托管平台计数，且不阻塞渲染 |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | **本插件**，在 tmux 状态栏中显示 NVIDIA、AMD、Intel 和 Apple GPU 的负载、温度、频率、功耗和显存 |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | 在 tmux 状态栏中显示当前的 Kubernetes 上下文和命名空间，不依赖 kubectl，直接解析 kubeconfig |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | 在弹出窗口或新窗口中启动任意 TUI 应用，从当前窗格的目录开始，每个应用可配置一个按键 |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | 将任意窗格保存到文件：实时日志、完整回滚缓冲区或一次性截图 |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | 在 tmux 状态栏显示正在播放的曲目，从不阻塞状态栏渲染 |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | 在 tmux 状态栏显示网络吞吐量，从不阻塞渲染 |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | tmux 的窗格和窗口管理按键，适配 tmux 版本，兼容 vim，每个 prefix 按键都可禁用 |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | 保存 tmux 的所有会话、窗口和窗格，按定时器自动保存，并在重启后全部恢复 |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | tmux-revamped 插件的起点：共享库、bats 测试框架和 CI |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | tmux 状态栏中的番茄钟计时器，所有状态都保存在 tmux 选项中，不使用临时文件 |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | 在 tmux 状态栏显示内存、交换空间和内存压力，在后台采样，渲染从不等待 |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | 用鼠标在 tmux 状态栏上拖动窗口标签来移动该窗口 |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | 将鼠标滚轮交给能自行滚动的应用，其他情况下进入 tmux 复制模式 |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | 按 tmux 版本和终端区分的合理默认设置，不改动你自己设置的选项 |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | tmux 的平铺窗口管理：八种布局，包括 BSP dwindle 和 spiral，并支持撤销布局 |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | 状态栏中的本地时钟和世界时钟，按一天中的时段着色，并提供倒计时和夏令时提醒 |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | 在后台从 wttr.in 获取天气并显示在状态栏，状态栏无需等待 |

<!-- family:end -->
