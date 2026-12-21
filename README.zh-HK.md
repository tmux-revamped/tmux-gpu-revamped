<h1 align="center">tmux-gpu-revamped</h1>

<div align="center">

<strong>在 tmux 狀態列顯示 NVIDIA、AMD、Intel 和 Apple GPU 的負載、溫度、頻率、功耗和顯存。</strong>

[English](README.md) &nbsp;|&nbsp; [日本語](README.ja.md) &nbsp;|&nbsp; [简体中文](README.zh-Hans.md) &nbsp;|&nbsp; 繁體中文（香港）

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-gpu-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-gpu-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-gpu-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-gpu-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#快速開始"><strong>快速開始</strong></a> &nbsp;|&nbsp;
  <a href="#用法">用法</a> &nbsp;|&nbsp;
  <a href="#運作原理">運作原理</a> &nbsp;|&nbsp;
  <a href="#畫面">畫面</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="gpu-revamped 按級別著色顯示負載、溫度和顯存，打開監視器彈出視窗，切換為 Nerd Font 標籤，顯示圖表和 options 繪製模式" width="800">
</p>

```console
$ gpu-revamped refresh
Refreshed. The GPU is 10% busy.
$ gpu-revamped status gpu_percentage
10%
```

**23** 個佔位符，**2** 種繪製模式，支援 macOS 和 Linux，需要 tmux **3.2** 或更新版本。

---

## 快速開始

### 前提條件

| 工具 | 版本 | 用途 |
| :-------- | :-------- | :-------- |
| tmux | 3.2 或更新 | 家族的最低版本，也用於彈出視窗 |
| nvidia-smi | 可選 | Linux 上 NVIDIA GPU 的所有數值 |
| rocm-smi | 可選 | Linux 上 AMD GPU 的負載、溫度、頻率、顯存、功耗和風扇 |
| nvtop, btop | 可選 | 彈出視窗打開的監視器；沒有它們時執行 `top` |
| gum | 可選 | `gpu-revamped` 的選單、表格和顏色；沒有它時所有指令輸出純文字 |

可在 Linux 和 macOS 上配合 BSD、GNU、uutils 或 BusyBox 工具執行。每個數值都來自作業系統或廠商提供的東西：

| 數值 | Linux | macOS Intel | macOS Apple Silicon |
| :-------- | :-------- | :-------- | :-------- |
| 負載 | 依次為 `nvidia-smi`、`gpu_busy_percent`、`rocm-smi -u` | `ioreg` | `ioreg` |
| 溫度 | 依次為 `nvidia-smi`、`hwmon/temp1_input`、`rocm-smi -t` | 依次為 `osx-cpu-temp`、`istats` | 依次為 `macmon`、`osx-cpu-temp`、`istats` |
| 頻率 | 依次為 `nvidia-smi`、`gt_cur_freq_mhz`、`rocm-smi --showclocks` | `system_profiler` 的按型號查表 | `sysctl` 的按晶片世代查表 |
| 顯存 | 依次為 `nvidia-smi`、`mem_info_vram_*`、`rocm-smi --showmeminfo` | `ioreg` 除以 `sysctl hw.memsize` | `ioreg` 除以 `sysctl hw.memsize` |
| 功耗 | 依次為 `nvidia-smi`、`rocm-smi -P` | 無 | 無 |
| 風扇 | 依次為 `nvidia-smi`、`rocm-smi -f` | 無 | 無 |
| 編碼器、解碼器、降頻原因、效能狀態、最佔顯存的進程 | `nvidia-smi` | 無 | 無 |

| 平台 | 溫度輔助工具 |
| :-------- | :-------- |
| macOS Apple Silicon | `brew install macmon`，毋須 sudo 即可讀取感應器 |
| macOS Intel | `brew install osx-cpu-temp`，或 `gem install iStats` |
| Linux | 不需要；`nvidia-smi`、drm 檔案和 `rocm-smi` 已提供 |

缺少某個來源時，對應的佔位符為空，`gpu-revamped doctor` 會指出它。`osx-cpu-temp` 和 `istats` 在 Apple Silicon 上返回 `0.0`，視為沒有讀數。

### 安裝

使用 [TPM](https://github.com/tmux-plugins/tpm) 時，將插件加入 `~/.tmux.conf`，然後按 `prefix + I`：

```tmux
set -g @plugin 'tmux-revamped/tmux-gpu-revamped'
```

手動安裝時，複製儲存庫，並在 `~/.tmux.conf` 中執行入口腳本：

```bash
git clone https://github.com/tmux-revamped/tmux-gpu-revamped ~/.tmux/plugins/tmux-gpu-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-gpu-revamped/gpu-revamped.tmux
```

請在插件載入之前設定 `status-left` 或 `status-right`。插件只在載入時替換一次其中的佔位符。

在複製的目錄中執行 `make install`，亦會把 `gpu-revamped` 放入 `~/.local/bin`，並把它的 man 手冊和自動完成放在 `~/.local/share` 下。

### 驗證

```bash
~/.tmux/plugins/tmux-gpu-revamped/bin/gpu-revamped doctor
```

## 用法

本插件顯示 GPU 的忙碌程度，以及溫度、頻率、功耗、風扇、編碼器和解碼器負載、降頻原因、效能狀態、佔用顯存最多的進程、最近負載的圖表和已用顯存。狀態列顯示 tmux 已經儲存的值，背景讀取負責更新它，所以狀態列更新從不等待 GPU 工具。

| 佔位符 | 輸出 |
| :-------- | :-------- |
| `#{gpu_percentage}` | GPU 負載，例如 `42%` |
| `#{gpu_icon}` | 負載級別的圖示 |
| `#{gpu_fg_color}` | 負載級別的前景樣式 |
| `#{gpu_bg_color}` | 負載級別的背景樣式 |
| `#{gpu_graph}` | 最近負載的迷你圖，例如 `▁▂▄▆█` |
| `#{gpu_temp}` | 溫度，整數度，例如 `62°C` |
| `#{gpu_temp_icon}` | 溫度級別的圖示 |
| `#{gpu_temp_fg_color}` | 溫度級別的前景樣式 |
| `#{gpu_temp_bg_color}` | 溫度級別的背景樣式 |
| `#{gpu_freq}` | 頻率，單位兆赫，例如 `1398MHz` |
| `#{gpu_power}` | 功耗，單位瓦，例如 `120W`；僅 Linux |
| `#{gpu_power_pct}` | 功耗佔上限的比例，例如 `48%`；僅 Linux 上的 NVIDIA |
| `#{gpu_fan}` | 風扇轉速，例如 `33%`；僅 Linux |
| `#{gpu_enc}` | 編碼器負載，例如 `12%`；僅 Linux 上的 NVIDIA |
| `#{gpu_dec}` | 解碼器負載，例如 `7%`；僅 Linux 上的 NVIDIA |
| `#{gpu_throttle}` | 頻率被壓低的原因：`thermal`、`power`、`hw`、`idle` 或 `active`；僅 Linux 上的 NVIDIA |
| `#{gpu_pstate}` | 效能狀態，例如 `P2`；僅 Linux 上的 NVIDIA |
| `#{gpu_top_process}` | 佔用顯存最多的進程，例如 `python`；僅 Linux 上的 NVIDIA |
| `#{gram_percentage}` | 已用顯存，例如 `25%` |
| `#{gram_icon}` | 顯存級別的圖示 |
| `#{gram_fg_color}` | 顯存級別的前景樣式 |
| `#{gram_bg_color}` | 顯存級別的背景樣式 |
| `#{gram_used}` | 已用顯存和總量，例如 `2.0G / 8.0G` |

把佔位符放進狀態列：

```tmux
set -g @gpu_revamped_low_fg_color '#[fg=green]'
set -g @gpu_revamped_medium_fg_color '#[fg=yellow]'
set -g @gpu_revamped_high_fg_color '#[fg=red]'

set -g status-right '#{gpu_fg_color}#{gpu_icon} #{gpu_percentage}#[default] #{gpu_temp} #{gram_used} '
```

加上幾個選項的同一個範例在 [examples/status-right.tmux.conf](examples/status-right.tmux.conf) 中。

### 標籤和闊度

每個值都可以帶標籤和闊度。`@gpu_revamped_icons` 設為 `nerd` 時，每個帶標籤的指標前會加一個 Nerd Font 字形。`@gpu_revamped_<metric>_label` 取代該字形，`off` 不顯示標籤，空選項保持預設。`@gpu_revamped_<metric>_width` 把值在左側補到該字元數，`@gpu_revamped_fixed_width` 設為 `on` 時把每個值補到其自然闊度。超過闊度的值不會被截斷。指標有 `percentage`、`temp`、`freq`、`graph`、`power`、`power_pct`、`fan`、`enc`、`dec`、`throttle`、`pstate`、`top_process`、`gram_percentage` 和 `gram_used`。圖示、標籤或文字設為 `off` 時不輸出任何內容。

### 級別顏色

負載、溫度和顯存各有低、中、高三個級別。`@gpu_revamped_<tier>_icon`、`_fg_color` 和 `_bg_color` 決定 `#{gpu_icon}`、`#{gpu_fg_color}` 和 `#{gpu_bg_color}`；在前面加 `temp_` 和 `gram_` 的同名選項決定溫度和顯存。負載在 `@gpu_revamped_medium_thresh` 進入中級，在 `@gpu_revamped_high_thresh` 進入高級；溫度按度數使用 `@gpu_revamped_temp_medium_thresh` 和 `@gpu_revamped_temp_high_thresh`，顯存使用 `@gpu_revamped_gram_medium_thresh` 和 `@gpu_revamped_gram_high_thresh`。在儲存讀數之前，級別佔位符不輸出任何內容。

### 繪製模式

`@gpu_revamped_render` 設為 `options` 時，每個佔位符讀取一個 tmux 選項，由一個背景進程在每個週期寫入，所以狀態列更新不會啟動任何進程。該進程佔有 `@gpu_revamped_ticker_pid`，在別的進程佔有它或伺服器停止時結束，重新載入執行插件時再次啟動。

### 狀態列寬度

較窄的用戶端先繪製較短的形式，再隱藏佔位符，所以擠迫的狀態列也能放得下，就像網頁適應手機、平板電腦和桌面電腦一樣。中等形式省去標籤和填充；精簡形式還把溫度縮成不帶單位字母（例如 `62°`），把時脈縮成不帶 `Hz`（例如 `1200M`），把功耗縮成不帶小數（例如 `45W`），把已用顯存縮成不帶總量（例如 `4.0G`），把圖表縮成最近五次讀數，把程序名稱縮成 8 個字元，把降頻原因縮成 4 個字元。tmux 在繪製時為每個用戶端選擇形式，所以不會啟動任何程序。用戶端比共用選項 `@revamped_breakpoints`（預設 `120 200`）中較大的寬度窄時，只顯示 `@gpu_revamped_medium` 列出的佔位符；比較小的寬度窄時，只顯示 `@gpu_revamped_compact` 列出的佔位符。兩個列表都使用佔位符的完整名稱。`all` 保留全部，`off` 一個也不保留，把 `@revamped_breakpoints` 設為 `off` 則在任何寬度下都顯示全部佔位符。

```tmux
set -g @revamped_breakpoints '100 180'
set -g @gpu_revamped_compact 'gpu_percentage gpu_temp_fg_color'
```

## 設定

### 取樣

| 選項 | 預設值 | 作用 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_interval` | `5` | 讀數保持新鮮的秒數 |
| `@gpu_revamped_detail_interval` | `60` | 溫度、頻率、功耗、風扇、編解碼器負載、降頻原因、效能狀態和最佔顯存的進程保持新鮮的秒數 |
| `@gpu_revamped_history_size` | `20` | 圖表保留的樣本數 |
| `@gpu_revamped_render` | `jobs` | `jobs` 或 `options` |
| `@gpu_revamped_medium` | `gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color gram_percentage gram_icon gram_fg_color gram_bg_color` | 寬度在兩個斷點之間的用戶端顯示的佔位符，或 `all`、`off` |
| `@gpu_revamped_compact` | `gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp_fg_color gpu_temp_bg_color gram_fg_color gram_bg_color` | 比較小的斷點更窄的用戶端顯示的佔位符，或 `all`、`off` |
| `@revamped_breakpoints` | `120 200` | 選擇完整、中等和精簡形式的兩個寬度（列數），整個系列共用；`off` 保持完整形式 |

### 級別和警報

| 選項 | 預設值 | 作用 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_medium_thresh` | `30` | 中級開始的負載百分比 |
| `@gpu_revamped_high_thresh` | `80` | 高級開始的負載百分比 |
| `@gpu_revamped_temp_medium_thresh` | `65` | 溫度中級開始的度數 |
| `@gpu_revamped_temp_high_thresh` | `80` | 溫度高級開始的度數 |
| `@gpu_revamped_gram_medium_thresh` | `50` | 中級開始的顯存百分比 |
| `@gpu_revamped_gram_high_thresh` | `85` | 高級開始的顯存百分比 |
| `@gpu_revamped_low_icon` | `▰▱▱` | 低級的圖示，對象是 負載 |
| `@gpu_revamped_medium_icon` | `▰▰▱` | 中級的圖示，對象是 負載 |
| `@gpu_revamped_high_icon` | `▰▰▰` | 高級的圖示，對象是 負載 |
| `@gpu_revamped_low_fg_color` | 無 | 低級的前景樣式，對象是 負載 |
| `@gpu_revamped_medium_fg_color` | 無 | 中級的前景樣式，對象是 負載 |
| `@gpu_revamped_high_fg_color` | 無 | 高級的前景樣式，對象是 負載 |
| `@gpu_revamped_low_bg_color` | 無 | 低級的背景樣式，對象是 負載 |
| `@gpu_revamped_medium_bg_color` | 無 | 中級的背景樣式，對象是 負載 |
| `@gpu_revamped_high_bg_color` | 無 | 高級的背景樣式，對象是 負載 |
| `@gpu_revamped_temp_low_icon` | 無 | 低級的圖示，對象是 溫度 |
| `@gpu_revamped_temp_medium_icon` | 無 | 中級的圖示，對象是 溫度 |
| `@gpu_revamped_temp_high_icon` | 無 | 高級的圖示，對象是 溫度 |
| `@gpu_revamped_temp_low_fg_color` | 無 | 低級的前景樣式，對象是 溫度 |
| `@gpu_revamped_temp_medium_fg_color` | 無 | 中級的前景樣式，對象是 溫度 |
| `@gpu_revamped_temp_high_fg_color` | 無 | 高級的前景樣式，對象是 溫度 |
| `@gpu_revamped_temp_low_bg_color` | 無 | 低級的背景樣式，對象是 溫度 |
| `@gpu_revamped_temp_medium_bg_color` | 無 | 中級的背景樣式，對象是 溫度 |
| `@gpu_revamped_temp_high_bg_color` | 無 | 高級的背景樣式，對象是 溫度 |
| `@gpu_revamped_gram_low_icon` | `▰▱▱` | 低級的圖示，對象是 顯存 |
| `@gpu_revamped_gram_medium_icon` | `▰▰▱` | 中級的圖示，對象是 顯存 |
| `@gpu_revamped_gram_high_icon` | `▰▰▰` | 高級的圖示，對象是 顯存 |
| `@gpu_revamped_gram_low_fg_color` | 無 | 低級的前景樣式，對象是 顯存 |
| `@gpu_revamped_gram_medium_fg_color` | 無 | 中級的前景樣式，對象是 顯存 |
| `@gpu_revamped_gram_high_fg_color` | 無 | 高級的前景樣式，對象是 顯存 |
| `@gpu_revamped_gram_low_bg_color` | 無 | 低級的背景樣式，對象是 顯存 |
| `@gpu_revamped_gram_medium_bg_color` | 無 | 中級的背景樣式，對象是 顯存 |
| `@gpu_revamped_gram_high_bg_color` | 無 | 高級的背景樣式，對象是 顯存 |

### 格式和標籤

| 選項 | 預設值 | 作用 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_temp_unit` | `C` | `C` 或 `F` |
| `@gpu_revamped_percentage_format` | `%s%%` | printf 格式，對象是 負載百分比 |
| `@gpu_revamped_temp_format` | 無 | printf 格式，對象是 溫度，預設是 `%s`、度數符號和單位 |
| `@gpu_revamped_freq_format` | `%sMHz` | printf 格式，對象是 頻率 |
| `@gpu_revamped_power_format` | `%sW` | printf 格式，對象是 功耗 |
| `@gpu_revamped_power_pct_format` | `%s%%` | printf 格式，對象是 功耗佔上限的比例 |
| `@gpu_revamped_fan_format` | `%s%%` | printf 格式，對象是 風扇轉速 |
| `@gpu_revamped_enc_format` | `%s%%` | printf 格式，對象是 編碼器負載 |
| `@gpu_revamped_dec_format` | `%s%%` | printf 格式，對象是 解碼器負載 |
| `@gpu_revamped_throttle_format` | `%s` | printf 格式，對象是 降頻原因 |
| `@gpu_revamped_pstate_format` | `%s` | printf 格式，對象是 效能狀態 |
| `@gpu_revamped_top_process_format` | `%s` | printf 格式，對象是 最佔顯存的進程 |
| `@gpu_revamped_gram_format` | `%s%%` | printf 格式，對象是 顯存 |
| `@gpu_revamped_gram_abs_format` | `%s / %s` | printf 格式，對象是 已用顯存和總量 |
| `@gpu_revamped_icons` | `ascii` | `ascii` 或 `nerd` |
| `@gpu_revamped_fixed_width` | `off` | `on` 把每個數值補到其自然闊度 |
| `@gpu_revamped_percentage_label` | 無 | 前面的標籤，對象是 負載百分比 |
| `@gpu_revamped_temp_label` | 無 | 前面的標籤，對象是 溫度 |
| `@gpu_revamped_freq_label` | 無 | 前面的標籤，對象是 頻率 |
| `@gpu_revamped_graph_label` | 無 | 前面的標籤，對象是 圖表 |
| `@gpu_revamped_power_label` | 無 | 前面的標籤，對象是 功耗 |
| `@gpu_revamped_power_pct_label` | 無 | 前面的標籤，對象是 功耗佔上限的比例 |
| `@gpu_revamped_fan_label` | 無 | 前面的標籤，對象是 風扇轉速 |
| `@gpu_revamped_enc_label` | 無 | 前面的標籤，對象是 編碼器負載 |
| `@gpu_revamped_dec_label` | 無 | 前面的標籤，對象是 解碼器負載 |
| `@gpu_revamped_throttle_label` | 無 | 前面的標籤，對象是 降頻原因 |
| `@gpu_revamped_pstate_label` | 無 | 前面的標籤，對象是 效能狀態 |
| `@gpu_revamped_top_process_label` | 無 | 前面的標籤，對象是 最佔顯存的進程 |
| `@gpu_revamped_gram_percentage_label` | 無 | 前面的標籤，對象是 顯存百分比 |
| `@gpu_revamped_gram_used_label` | 無 | 前面的標籤，對象是 已用顯存 |
| `@gpu_revamped_percentage_width` | 無 | 闊度，對象是 負載百分比 |
| `@gpu_revamped_temp_width` | 無 | 闊度，對象是 溫度 |
| `@gpu_revamped_freq_width` | 無 | 闊度，對象是 頻率 |
| `@gpu_revamped_graph_width` | 無 | 闊度，對象是 圖表 |
| `@gpu_revamped_power_width` | 無 | 闊度，對象是 功耗 |
| `@gpu_revamped_power_pct_width` | 無 | 闊度，對象是 功耗佔上限的比例 |
| `@gpu_revamped_fan_width` | 無 | 闊度，對象是 風扇轉速 |
| `@gpu_revamped_enc_width` | 無 | 闊度，對象是 編碼器負載 |
| `@gpu_revamped_dec_width` | 無 | 闊度，對象是 解碼器負載 |
| `@gpu_revamped_throttle_width` | 無 | 闊度，對象是 降頻原因 |
| `@gpu_revamped_pstate_width` | 無 | 闊度，對象是 效能狀態 |
| `@gpu_revamped_top_process_width` | 無 | 闊度，對象是 最佔顯存的進程 |
| `@gpu_revamped_gram_percentage_width` | 無 | 闊度，對象是 顯存百分比 |
| `@gpu_revamped_gram_used_width` | 無 | 闊度，對象是 已用顯存 |

### 通知

把 `@gpu_revamped_notify` 設為 `1`，讀取了溫度的取樣發現它進入高級時，發送一次標題為 "GPU hot" 的桌面通知，下一次要等溫度離開該級之後。通知需要狀態列裏有 `#{gpu_temp}`、`#{gpu_temp_icon}`、`#{gpu_temp_fg_color}` 或 `#{gpu_temp_bg_color}`，因為只有被使用的佔位符才會令插件讀取溫度，讀取間隔是 `@gpu_revamped_detail_interval` 秒。高級從哪個度數開始由 `@gpu_revamped_temp_high_thresh` 決定。

| 選項 | 預設 | 作用 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_notify` | `0` | `1` 在溫度進入高級時發送桌面通知，每段高溫一次 |

### 彈出視窗

| 選項 | 預設值 | 作用 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_popup_key` | `M-g` | 彈出視窗的 prefix 按鍵，`off` 表示不綁定 |
| `@gpu_revamped_popup_width` | `80%` | 彈出視窗闊度 |
| `@gpu_revamped_popup_height` | `80%` | 彈出視窗高度 |
| `@gpu_revamped_popup_command` | 無 | 彈出視窗執行的指令；為空時依次為 `nvtop`、`watch -n 1 rocm-smi`、`watch -n 1 nvidia-smi`、`btop`、`top` |

### 內部狀態

已儲存的讀數位於 `@gpu_revamped_util`、`_temp`、`_freq`、`_gram`、`_gram_used`、`_gram_total`、`_power`、`_power_pct`、`_fan`、`_enc`、`_dec`、`_throttle`、`_pstate`、`_top_process` 和 `_util_history`，每項的時間在以 `_ts` 結尾的選項中。`apply` 寫入 `@gpu_revamped_published`，常駐進程寫入 `@gpu_revamped_out_<placeholder>` 和 `@gpu_revamped_ticker_pid`。它們都不是設定。 當前這段高溫已通知時，`_notified` 為 1。

## 按鍵綁定

| 按鍵 | 動作 | 預設 |
| :-------- | :-------- | :-------- |
| `prefix + M-g` | 在彈出視窗中打開 GPU 監視器：你指定的指令，否則是 nvtop，再否則是 watch 下的 rocm-smi 或 nvidia-smi，再否則是 btop，最後是 top | 已綁定 |

`@gpu_revamped_popup_key` 可指定另一個按鍵，`off` 表示不綁定。預設按鍵已被其他功能佔用時會保持不動，`gpu-revamped doctor` 會說明。

<a id="運作原理"></a>

## 運作原理

tmux 載入插件時，[`gpu-revamped.tmux`](gpu-revamped.tmux) 執行一次。它把 `status-left` 和 `status-right` 用到的佔位符記錄在 `@gpu_revamped_published` 中，再把每個佔位符取代為對 [`bin/gpu-revamped`](bin/gpu-revamped) 的呼叫，在 `options` 繪製模式下則取代為對選項的讀取，並綁定彈出視窗按鍵，全部在一次 tmux 呼叫中完成。

在預設模式下，每個 `#()` 呼叫立即返回已儲存的讀數。讀數比其間隔舊時，呼叫會在背景啟動一次更新並加鎖，所以同一時間只有一次更新在執行。負載每次更新都讀取，其餘內容只在狀態列中有佔位符用到它並且它自己的時間已到時才讀取。

在 Linux 上，負載依次來自 `nvidia-smi`、`/sys/class/drm` 下的檔案和 `rocm-smi`。在 macOS 上，一次 `ioreg` 呼叫同時提供負載和顯存。Mac 的溫度依次來自 `macmon`、`osx-cpu-temp` 和 `istats`。最佔顯存的進程名稱來自 `nvidia-smi`，任何使用者都能控制它，所以 tmux 讀取狀態列之前會把其中每個 `#` 加倍。

<a id="畫面"></a>

## 畫面

<details>
<summary>在真實的 tmux 中用 <code>make screens</code> 錄製的所有畫面，狀態列上顯示所按的每個鍵</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/status.png" alt="gpu-revamped: the status line"><br><sub><code>the status line</code>, 來自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup.png" alt="gpu-revamped: prefix M-g"><br><sub><code>prefix M-g</code>, 來自 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/icons.png" alt="gpu-revamped: @gpu_revamped_icons nerd"><br><sub><code>@gpu_revamped_icons nerd</code>, 來自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/graph.png" alt="gpu-revamped: #{gpu_graph}"><br><sub><code>#{gpu_graph}</code>, 來自 <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/options.png" alt="gpu-revamped: @gpu_revamped_render options"><br><sub><code>@gpu_revamped_render options</code>, 來自 <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/card.png" alt="gpu-revamped: gpu-revamped card"><br><sub><code>gpu-revamped card</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/refresh.png" alt="gpu-revamped: gpu-revamped refresh"><br><sub><code>gpu-revamped refresh</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/status-command.png" alt="gpu-revamped: gpu-revamped status gpu_percentage"><br><sub><code>gpu-revamped status gpu_percentage</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/linux-figures.png" alt="gpu-revamped: #{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}"><br><sub><code>#{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/linux-state.png" alt="gpu-revamped: #{gpu_throttle} #{gpu_pstate} #{gpu_top_process}"><br><sub><code>#{gpu_throttle} #{gpu_pstate} #{gpu_top_process}</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/load-tiers.png" alt="gpu-revamped: #{gpu_fg_color} #{gpu_bg_color} #{gpu_icon}"><br><sub><code>#{gpu_fg_color} #{gpu_bg_color} #{gpu_icon}</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/thresholds.png" alt="gpu-revamped: @gpu_revamped_medium_thresh and @gpu_revamped_high_thresh"><br><sub><code>@gpu_revamped_medium_thresh and @gpu_revamped_high_thresh</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/tier-icons.png" alt="gpu-revamped: @gpu_revamped_low_icon, _medium_icon and _high_icon"><br><sub><code>@gpu_revamped_low_icon, _medium_icon and _high_icon</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/temp-tiers.png" alt="gpu-revamped: #{gpu_temp_icon} #{gpu_temp_fg_color} #{gpu_temp_bg_color}"><br><sub><code>#{gpu_temp_icon} #{gpu_temp_fg_color} #{gpu_temp_bg_color}</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/memory.png" alt="gpu-revamped: #{gram_percentage} #{gram_icon} #{gram_used}"><br><sub><code>#{gram_percentage} #{gram_icon} #{gram_used}</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/memory-tiers.png" alt="gpu-revamped: @gpu_revamped_gram_medium_thresh and the gram tiers"><br><sub><code>@gpu_revamped_gram_medium_thresh and the gram tiers</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/unit.png" alt="gpu-revamped: @gpu_revamped_temp_unit F"><br><sub><code>@gpu_revamped_temp_unit F</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/temp-format.png" alt="gpu-revamped: @gpu_revamped_temp_format"><br><sub><code>@gpu_revamped_temp_format</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/formats.png" alt="gpu-revamped: @gpu_revamped_percentage_format and the other formats"><br><sub><code>@gpu_revamped_percentage_format and the other formats</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/state-formats.png" alt="gpu-revamped: @gpu_revamped_throttle_format, _pstate_format, _top_process_format and _gram_format"><br><sub><code>@gpu_revamped_throttle_format, _pstate_format, _top_process_format and _gram_format</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/nerd.png" alt="gpu-revamped: @gpu_revamped_icons nerd"><br><sub><code>@gpu_revamped_icons nerd</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/nerd-more.png" alt="gpu-revamped: @gpu_revamped_icons nerd on the rest"><br><sub><code>@gpu_revamped_icons nerd on the rest</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/labels.png" alt="gpu-revamped: @gpu_revamped_percentage_label and off"><br><sub><code>@gpu_revamped_percentage_label and off</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/fixed.png" alt="gpu-revamped: @gpu_revamped_fixed_width on"><br><sub><code>@gpu_revamped_fixed_width on</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/width.png" alt="gpu-revamped: @gpu_revamped_percentage_width"><br><sub><code>@gpu_revamped_percentage_width</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/graph-width.png" alt="gpu-revamped: @gpu_revamped_graph_width"><br><sub><code>@gpu_revamped_graph_width</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/history.png" alt="gpu-revamped: @gpu_revamped_history_size"><br><sub><code>@gpu_revamped_history_size</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/macos.png" alt="gpu-revamped: the macOS readers"><br><sub><code>the macOS readers</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/list.png" alt="gpu-revamped: gpu-revamped list"><br><sub><code>gpu-revamped list</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/json.png" alt="gpu-revamped: gpu-revamped list --json"><br><sub><code>gpu-revamped list --json</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/flags.png" alt="gpu-revamped: gpu-revamped --interval 3 --icons nerd list"><br><sub><code>gpu-revamped --interval 3 --icons nerd list</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/bad-value.png" alt="gpu-revamped: a bad value"><br><sub><code>a bad value</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/bad-status.png" alt="gpu-revamped: an unknown placeholder"><br><sub><code>an unknown placeholder</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup-command.png" alt="gpu-revamped: gpu-revamped popup"><br><sub><code>gpu-revamped popup</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/popup-missing.png" alt="gpu-revamped: @gpu_revamped_popup_command that is not installed"><br><sub><code>@gpu_revamped_popup_command that is not installed</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup-size.png" alt="gpu-revamped: @gpu_revamped_popup_width and _popup_height"><br><sub><code>@gpu_revamped_popup_width and _popup_height</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/apply.png" alt="gpu-revamped: gpu-revamped apply with a named key"><br><sub><code>gpu-revamped apply with a named key</code>, 來自 <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/refresh-options.png" alt="gpu-revamped: @gpu_revamped_interval and _detail_interval"><br><sub><code>@gpu_revamped_interval and _detail_interval</code>, 來自 <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/version.png" alt="gpu-revamped: gpu-revamped version"><br><sub><code>gpu-revamped version</code>, 來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/error.png" alt="gpu-revamped: an unknown command"><br><sub><code>an unknown command</code>, 來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="gpu-revamped: gpu-revamped doctor"><br><sub><code>gpu-revamped doctor</code>, 來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/plain-doctor.png" alt="gpu-revamped: NO_COLOR=1 gpu-revamped doctor"><br><sub><code>NO_COLOR=1 gpu-revamped doctor</code>, 來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/card-plain.png" alt="gpu-revamped: gpu-revamped card, again"><br><sub><code>gpu-revamped card, again</code>, 來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="gpu-revamped: the menu"><br><sub><code>the menu</code>, 來自 <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/menu-list.png" alt="gpu-revamped: the menu's second choice"><br><sub><code>the menu's second choice</code>, 來自 <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="gpu-revamped: gpu-revamped help"><br><sub><code>gpu-revamped help</code>, 來自 <code>help.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-catppuccin-mocha.png" alt="gpu-revamped: --theme catppuccin-mocha"><br><sub><code>--theme catppuccin-mocha</code>, 來自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-dracula.png" alt="gpu-revamped: --theme dracula"><br><sub><code>--theme dracula</code>, 來自 <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-nord.png" alt="gpu-revamped: --theme nord"><br><sub><code>--theme nord</code>, 來自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-gruvbox.png" alt="gpu-revamped: --theme gruvbox"><br><sub><code>--theme gruvbox</code>, 來自 <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-tokyo-night.png" alt="gpu-revamped: --theme tokyo-night"><br><sub><code>--theme tokyo-night</code>, 來自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-catppuccin-latte.png" alt="gpu-revamped: --theme catppuccin-latte"><br><sub><code>--theme catppuccin-latte</code>, 來自 <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-mono.png" alt="gpu-revamped: --theme mono"><br><sub><code>--theme mono</code>, 來自 <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/accent.png" alt="gpu-revamped: GPU_REVAMPED_ACCENT"><br><sub><code>GPU_REVAMPED_ACCENT</code>, 來自 <code>themes.tape</code></sub></td>
</tr>
</table>

錄製執行的是真實的插件和 tmux。`nvidia-smi`、`ioreg`、`sysctl`、`macmon` 和 `nvtop` 由小腳本代替，所以畫面上的數字來自它們。`uname` 的替身讓插件在 Linux 和 macOS 兩套讀取方式之間切換。

</details>

## 可攜性

插件是 POSIX `sh`。CI 在下列每一行上執行全部測試。

| Shell | 狀態 |
| :------ | :------- |
| `dash`、macOS 上的 `/bin/sh` | 支援 |
| `bash` 3.2 和 5.x、系統內建的 `zsh` 和 Homebrew 的 `zsh` | 支援 |

| 系統 | 狀態 |
| :------- | :------- |
| macOS | Apple Silicon 上的 Tahoe，使用內建的工具、Homebrew 的 GNU 工具和 Homebrew 的 uutils |
| Linux | x86_64 和 arm64 上的 Ubuntu 26.04，使用 GNU coreutils、uutils 和 BusyBox |

## 開發

| 指令 | 執行內容 |
| :-------- | :------------- |
| `make fmt` | 對每個腳本執行 shfmt `-i 2` |
| `make lint` | shfmt、ShellCheck、mandoc、yamllint 和 actionlint，零警告 |
| `make test` | 在系統 `sh` 下執行 bats 測試 |
| `make test-all` | 在每個已安裝的 shell 下執行測試，macOS 上包括 bash 和 zsh 的兩種版本 |
| `make test-linux` | 在 Ubuntu 容器中執行測試 |
| `make coverage` | 在這部 Mac 和 Ubuntu 容器中執行 bashcov，合併後以 100% 為門檻 |
| `make screens` | 以 VHS 在 tmux 中從真實插件錄製上述畫面，在 macOS 上執行 |
| `make install` | 把指令、man 手冊和自動完成安裝到 `PREFIX` 下 |

在 macOS 上，執行 `brew bundle` 會根據 [`Brewfile`](Brewfile) 安裝這些目標用到的所有工具。

提交遵循 Conventional Commits 格式，直接進入 `main`。`main` 上的 `ci` 通過後，`release.yml` 會執行 semantic-release：自上一個標籤以來的每個 `feat` 或 `fix` 都會發佈新版本，更新版本常數，並把說明寫入 [`CHANGELOG.md`](CHANGELOG.md)。

## 授權

[MIT](LICENSE)，copyright Gustavo Franco。

<!-- family:begin -->

## tmux-revamped 插件家族

這個插件是 tmux-revamped 插件家族的一員。每個成員都帶有 [`FAMILY.md`](FAMILY.md) 中相同的約定和相同的共用程式庫，並且設計為一起安裝：沒有成員佔用另一個成員佔用的按鍵或 tmux 選項。

在一個成員中發現的缺陷，要在全部成員中排查後才算修正完成。

| 成員 | 功能 |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | 編輯並儲存 tmux 設定後，它會自動重新載入，毋須按鍵，也毋須指令 |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | 在 tmux 狀態列顯示電池狀態，從不阻塞狀態列繪製 |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | 在 tmux 狀態列顯示每部已連接的藍牙裝置及其電量，不阻塞繪製 |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | 在 tmux 狀態列顯示 CPU 負載、溫度及頻率，從不阻塞繪製 |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | 在 tmux 狀態列顯示磁碟用量，從不阻塞狀態列繪製 |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | 用 fzf 從畫面上揀選 URL、路徑、雜湊值或任何其他字詞，並輸入到游標位置，全部以純 shell 實現 |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | 在彈出視窗的 fzf 選擇器中切換、關閉、重新命名或建立 tmux 工作階段、視窗和窗格 |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | 在 tmux 狀態列顯示當前窗格的 git 分支、改動和託管平台數目，而不會阻塞顯示 |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | **本插件**，在 tmux 狀態列顯示 NVIDIA、AMD、Intel 及 Apple GPU 的負載、溫度、時脈、功耗及記憶體 |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | 在 tmux 狀態列顯示目前的 Kubernetes 上下文及命名空間，毋須 kubectl，直接解析 kubeconfig |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | 在彈出視窗或新視窗中啟動任何 TUI 應用程式，從目前窗格的目錄開始，每個應用程式可設定一個按鍵 |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | 將任何窗格儲存到檔案：即時記錄、完整捲動緩衝區或一次性截圖 |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | 在 tmux 狀態列顯示正在播放的歌曲，從不阻塞狀態列的繪製 |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | 在 tmux 狀態列顯示網絡傳輸量，從不阻塞繪製 |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | tmux 的窗格和視窗管理按鍵，配合 tmux 版本，與 vim 相容，每個 prefix 按鍵都可停用 |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | 儲存 tmux 的所有工作階段、視窗及窗格，按計時器自動儲存，並在重新開機後全部還原 |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | tmux-revamped 插件的起點：共用程式庫、bats 測試框架和 CI |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | tmux 狀態列中的番茄鐘計時器，所有狀態都儲存在 tmux 選項中，不使用暫存檔 |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | 在 tmux 狀態列顯示記憶體、交換空間及記憶體壓力，在背景取樣，繪製從不等待 |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | 用滑鼠在 tmux 狀態列上拖動視窗標籤來移動該視窗 |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | 將滑鼠滾輪交給能自行捲動的應用程式，其他情況下進入 tmux 複製模式 |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | 按 tmux 版本和終端機區分的合理預設設定，不會改動你自己設定的選項 |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | tmux 的平鋪視窗管理：八種版面，包括 BSP dwindle 和 spiral，並支援復原版面 |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | 狀態列中的本地時鐘和世界時鐘，按一天中的時段著色，並提供倒數和夏令時間提示 |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | 在背景從 wttr.in 取得天氣並顯示在狀態列，狀態列毋須等待 |

<!-- family:end -->
