<h1 align="center">tmux-gpu-revamped</h1>

<div align="center">

<strong>NVIDIA、AMD、Intel、Apple の GPU の負荷、温度、クロック、電力、メモリを tmux のステータスバーに表示します。</strong>

[English](README.md) &nbsp;|&nbsp; 日本語 &nbsp;|&nbsp; [简体中文](README.zh-Hans.md) &nbsp;|&nbsp; [繁體中文（香港）](README.zh-HK.md)

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-gpu-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-gpu-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-gpu-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-gpu-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#クイックスタート"><strong>クイックスタート</strong></a> &nbsp;|&nbsp;
  <a href="#使い方">使い方</a> &nbsp;|&nbsp;
  <a href="#仕組み">仕組み</a> &nbsp;|&nbsp;
  <a href="#画面">画面</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="段階ごとの色で負荷と温度を表示し、モニターのポップアップを開き、Nerd Font のラベル、グラフ、options 描画モードに切り替える gpu-revamped" width="800">
</p>

```console
$ gpu-revamped refresh
Refreshed. The GPU is 10% busy.
$ gpu-revamped status gpu_percentage
10%
```

プレースホルダー **23** 個、描画モード **2** つ、macOS と Linux、tmux **3.2** 以降。

---

## クイックスタート

### 前提条件

| ツール | バージョン | 用途 |
| :-------- | :-------- | :-------- |
| tmux | 3.2 以降 | ファミリー共通の最低バージョン。ポップアップにも必要です |
| nvidia-smi | 任意 | Linux の NVIDIA GPU のすべての値 |
| rocm-smi | 任意 | Linux の AMD GPU の負荷、温度、クロック、メモリ、電力、ファン |
| nvtop, btop | 任意 | ポップアップが開くモニター。なければ `top` を実行します |
| gum | 任意 | `gpu-revamped` のメニュー、表、色。なければ、どのコマンドもプレーンテキストで出力します |

Linux と macOS で、BSD、GNU、uutils、BusyBox のツールとともに動きます。各値は OS やベンダーが提供するものから得ます。

| 値 | Linux | macOS Intel | macOS Apple Silicon |
| :-------- | :-------- | :-------- | :-------- |
| 負荷 | `nvidia-smi`、`gpu_busy_percent`、`rocm-smi -u` の順 | `ioreg` | `ioreg` |
| 温度 | `nvidia-smi`、`hwmon/temp1_input`、`rocm-smi -t` の順 | `osx-cpu-temp`、`istats` の順 | `macmon`、`osx-cpu-temp`、`istats` の順 |
| クロック | `nvidia-smi`、`gt_cur_freq_mhz`、`rocm-smi --showclocks` の順 | `system_profiler` のモデルごとの表 | `sysctl` のチップ世代ごとの表 |
| メモリ | `nvidia-smi`、`mem_info_vram_*`、`rocm-smi --showmeminfo` の順 | `ioreg` と `sysctl hw.memsize` | `ioreg` と `sysctl hw.memsize` |
| 電力 | `nvidia-smi`、`rocm-smi -P` の順 | なし | なし |
| ファン | `nvidia-smi`、`rocm-smi -f` の順 | なし | なし |
| エンコーダー、デコーダー、スロットリングの理由、パフォーマンスステート、トッププロセス | `nvidia-smi` | なし | なし |

| プラットフォーム | 温度のヘルパー |
| :-------- | :-------- |
| macOS Apple Silicon | `brew install macmon`。sudo なしでセンサーを読みます |
| macOS Intel | `brew install osx-cpu-temp`、または `gem install iStats` |
| Linux | 不要。`nvidia-smi`、drm のファイル、`rocm-smi` がまかないます |

取得元がなければ、そのプレースホルダーは空になり、`gpu-revamped doctor` がそれを表示します。`osx-cpu-temp` と `istats` は Apple Silicon で `0.0` を返し、これは値なしとして扱います。

### インストール

[TPM](https://github.com/tmux-plugins/tpm) を使う場合は、`~/.tmux.conf` にプラグインを追加して `prefix + I` を押します。

```tmux
set -g @plugin 'tmux-revamped/tmux-gpu-revamped'
```

手動でインストールする場合は、リポジトリをクローンし、`~/.tmux.conf` からエントリポイントを実行します。

```bash
git clone https://github.com/tmux-revamped/tmux-gpu-revamped ~/.tmux/plugins/tmux-gpu-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-gpu-revamped/gpu-revamped.tmux
```

`status-left` または `status-right` はプラグインを読み込む前に設定してください。プラグインは読み込み時に 1 回だけ、そこにあるプレースホルダーを置き換えます。

クローンで `make install` を実行すると、`gpu-revamped` が `~/.local/bin` に、manページと補完が `~/.local/share` の下に入ります。

### 確認

```bash
~/.tmux/plugins/tmux-gpu-revamped/bin/gpu-revamped doctor
```

## 使い方

このプラグインは、GPU の負荷を、温度、クロック、電力、ファン、エンコーダーとデコーダーの負荷、スロットリングの理由、パフォーマンスステート、メモリを最も使っているプロセス、最近の負荷のグラフ、使用中のメモリとともに表示します。ステータスラインは tmux がすでに持っている値を表示し、バックグラウンドの計測がそれを更新するため、ステータスの更新が GPU のツールを待つことはありません。

| プレースホルダー | 出力 |
| :-------- | :-------- |
| `#{gpu_percentage}` | GPU の負荷。例 `42%` |
| `#{gpu_icon}` | 負荷の段階のアイコン |
| `#{gpu_fg_color}` | 負荷の段階の前景スタイル |
| `#{gpu_bg_color}` | 負荷の段階の背景スタイル |
| `#{gpu_graph}` | 最近の負荷のスパークライン。例 `▁▂▄▆█` |
| `#{gpu_temp}` | 温度を整数の度で。例 `62°C` |
| `#{gpu_temp_icon}` | 温度の段階のアイコン |
| `#{gpu_temp_fg_color}` | 温度の段階の前景スタイル |
| `#{gpu_temp_bg_color}` | 温度の段階の背景スタイル |
| `#{gpu_freq}` | クロックをメガヘルツで。例 `1398MHz` |
| `#{gpu_power}` | 消費電力をワットで。例 `120W`。Linux のみ |
| `#{gpu_power_pct}` | 消費電力の上限に対する割合。例 `48%`。Linux の NVIDIA のみ |
| `#{gpu_fan}` | ファン速度。例 `33%`。Linux のみ |
| `#{gpu_enc}` | エンコーダーの負荷。例 `12%`。Linux の NVIDIA のみ |
| `#{gpu_dec}` | デコーダーの負荷。例 `7%`。Linux の NVIDIA のみ |
| `#{gpu_throttle}` | クロックが抑えられている理由。`thermal`、`power`、`hw`、`idle`、`active` のいずれか。Linux の NVIDIA のみ |
| `#{gpu_pstate}` | パフォーマンスステート。例 `P2`。Linux の NVIDIA のみ |
| `#{gpu_top_process}` | GPU メモリを最も使っているプロセス。例 `python`。Linux の NVIDIA のみ |
| `#{gram_percentage}` | 使用中のメモリ。例 `25%` |
| `#{gram_icon}` | メモリの段階のアイコン |
| `#{gram_fg_color}` | メモリの段階の前景スタイル |
| `#{gram_bg_color}` | メモリの段階の背景スタイル |
| `#{gram_used}` | 使用中のメモリと合計。例 `2.0G / 8.0G` |

プレースホルダーをステータスラインに置きます。

```tmux
set -g @gpu_revamped_low_fg_color '#[fg=green]'
set -g @gpu_revamped_medium_fg_color '#[fg=yellow]'
set -g @gpu_revamped_high_fg_color '#[fg=red]'

set -g status-right '#{gpu_fg_color}#{gpu_icon} #{gpu_percentage}#[default] #{gpu_temp} #{gram_used} '
```

オプションをいくつか足した同じ例は [examples/status-right.tmux.conf](examples/status-right.tmux.conf) にあります。

### ラベルと幅

どの値にもラベルと幅を付けられます。`@gpu_revamped_icons` を `nerd` にすると、ラベル付きの各指標の前に Nerd Font のグリフが付きます。`@gpu_revamped_<metric>_label` はグリフを置き換え、`off` はラベルを出さず、空のオプションは既定のままです。`@gpu_revamped_<metric>_width` は値を左側でその文字数まで埋め、`@gpu_revamped_fixed_width` を `on` にすると各値を本来の幅まで埋めます。幅を超える値は切りません。指標は `percentage`、`temp`、`freq`、`graph`、`power`、`power_pct`、`fan`、`enc`、`dec`、`throttle`、`pstate`、`top_process`、`gram_percentage`、`gram_used` です。アイコン、ラベル、テキストを `off` にすると何も出しません。

### 段階ごとの色

負荷、温度、メモリにはそれぞれ低、中、高の段階があります。`@gpu_revamped_<tier>_icon`、`_fg_color`、`_bg_color` が `#{gpu_icon}`、`#{gpu_fg_color}`、`#{gpu_bg_color}` を決め、`temp_` と `gram_` を前に付けた同じ名前が温度とメモリを決めます。負荷は `@gpu_revamped_medium_thresh` で中、`@gpu_revamped_high_thresh` で高になり、温度は度で `@gpu_revamped_temp_medium_thresh` と `@gpu_revamped_temp_high_thresh`、メモリは `@gpu_revamped_gram_medium_thresh` と `@gpu_revamped_gram_high_thresh` で決まります。計測値が保存されるまで、段階のプレースホルダーは何も出しません。

### 描画モード

`@gpu_revamped_render` を `options` にすると、各プレースホルダーは、1 つのバックグラウンドプロセスが毎回書き込む tmux のオプションを読み取るため、ステータスの更新でプロセスは起動しません。プロセスは `@gpu_revamped_ticker_pid` を確保し、別のプロセスが確保したときかサーバーが止まったときに終了し、再読み込みでプラグインが実行されると再び起動します。

### ステータスの幅

狭いクライアントはまず短い形で描き、さらに狭いとプレースホルダーを隠すので、混み合ったステータスラインでも収まります。ウェブページがスマートフォン、タブレット、デスクトップに合わせるのと同じです。ミディアムの形ではラベルと余白を省き、コンパクトの形では温度を単位の文字なし(例:`62°`)に、クロックを`Hz`なし(例:`1200M`)に、電力を小数なし(例:`45W`)に、使用メモリを合計なし(例:`4.0G`)に、グラフを直近5回の読み取りに、プロセス名を8文字に、スロットルの理由を4文字に縮めます。tmuxは描画のときにクライアントごとに形を選ぶので、プロセスは起動しません。共有の`@revamped_breakpoints`(既定は`120 200`)の2つの幅のうち大きい方より狭いクライアントは`@gpu_revamped_medium`が挙げるプレースホルダーだけを、小さい方より狭いクライアントは`@gpu_revamped_compact`が挙げるものだけを表示します。どちらの一覧もプレースホルダーの完全な名前を使います。`all`はすべてを残し、`off`は何も残さず、`@revamped_breakpoints`を`off`にするとどの幅でもすべてを表示します。

```tmux
set -g @revamped_breakpoints '100 180'
set -g @gpu_revamped_compact 'gpu_percentage gpu_temp_fg_color'
```

## 設定

### 計測

| オプション | 既定 | 内容 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_interval` | `5` | 計測値が新しいとみなす秒数 |
| `@gpu_revamped_detail_interval` | `60` | 温度、クロック、電力、ファン、コーデックの負荷、スロットリングの理由、パフォーマンスステート、トッププロセスが新しいとみなす秒数 |
| `@gpu_revamped_history_size` | `20` | グラフが保持するサンプル数 |
| `@gpu_revamped_render` | `jobs` | `jobs` または `options` |
| `@gpu_revamped_medium` | `gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color gram_percentage gram_icon gram_fg_color gram_bg_color` | 2つのブレークポイントの間の幅のクライアントが表示するプレースホルダー。`all`または`off` |
| `@gpu_revamped_compact` | `gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp_fg_color gpu_temp_bg_color gram_fg_color gram_bg_color` | 小さい方のブレークポイントより狭いクライアントが表示するプレースホルダー。`all`または`off` |
| `@revamped_breakpoints` | `120 200` | フル、ミディアム、コンパクトの形を選ぶ2つの幅(列数)。ファミリー共通。`off`はフルの形を保つ |

### 段階とアラート

| オプション | 既定 | 内容 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_medium_thresh` | `30` | 中の段階が始まる負荷のパーセント |
| `@gpu_revamped_high_thresh` | `80` | 高の段階が始まる負荷のパーセント |
| `@gpu_revamped_temp_medium_thresh` | `65` | 中の温度の段階が始まる度 |
| `@gpu_revamped_temp_high_thresh` | `80` | 高の温度の段階が始まる度 |
| `@gpu_revamped_gram_medium_thresh` | `50` | 中の段階が始まるメモリのパーセント |
| `@gpu_revamped_gram_high_thresh` | `85` | 高の段階が始まるメモリのパーセント |
| `@gpu_revamped_low_icon` | `▰▱▱` | 低の段階のアイコン。対象は 負荷 |
| `@gpu_revamped_medium_icon` | `▰▰▱` | 中の段階のアイコン。対象は 負荷 |
| `@gpu_revamped_high_icon` | `▰▰▰` | 高の段階のアイコン。対象は 負荷 |
| `@gpu_revamped_low_fg_color` | なし | 低の段階の前景スタイル。対象は 負荷 |
| `@gpu_revamped_medium_fg_color` | なし | 中の段階の前景スタイル。対象は 負荷 |
| `@gpu_revamped_high_fg_color` | なし | 高の段階の前景スタイル。対象は 負荷 |
| `@gpu_revamped_low_bg_color` | なし | 低の段階の背景スタイル。対象は 負荷 |
| `@gpu_revamped_medium_bg_color` | なし | 中の段階の背景スタイル。対象は 負荷 |
| `@gpu_revamped_high_bg_color` | なし | 高の段階の背景スタイル。対象は 負荷 |
| `@gpu_revamped_temp_low_icon` | なし | 低の段階のアイコン。対象は 温度 |
| `@gpu_revamped_temp_medium_icon` | なし | 中の段階のアイコン。対象は 温度 |
| `@gpu_revamped_temp_high_icon` | なし | 高の段階のアイコン。対象は 温度 |
| `@gpu_revamped_temp_low_fg_color` | なし | 低の段階の前景スタイル。対象は 温度 |
| `@gpu_revamped_temp_medium_fg_color` | なし | 中の段階の前景スタイル。対象は 温度 |
| `@gpu_revamped_temp_high_fg_color` | なし | 高の段階の前景スタイル。対象は 温度 |
| `@gpu_revamped_temp_low_bg_color` | なし | 低の段階の背景スタイル。対象は 温度 |
| `@gpu_revamped_temp_medium_bg_color` | なし | 中の段階の背景スタイル。対象は 温度 |
| `@gpu_revamped_temp_high_bg_color` | なし | 高の段階の背景スタイル。対象は 温度 |
| `@gpu_revamped_gram_low_icon` | `▰▱▱` | 低の段階のアイコン。対象は メモリ |
| `@gpu_revamped_gram_medium_icon` | `▰▰▱` | 中の段階のアイコン。対象は メモリ |
| `@gpu_revamped_gram_high_icon` | `▰▰▰` | 高の段階のアイコン。対象は メモリ |
| `@gpu_revamped_gram_low_fg_color` | なし | 低の段階の前景スタイル。対象は メモリ |
| `@gpu_revamped_gram_medium_fg_color` | なし | 中の段階の前景スタイル。対象は メモリ |
| `@gpu_revamped_gram_high_fg_color` | なし | 高の段階の前景スタイル。対象は メモリ |
| `@gpu_revamped_gram_low_bg_color` | なし | 低の段階の背景スタイル。対象は メモリ |
| `@gpu_revamped_gram_medium_bg_color` | なし | 中の段階の背景スタイル。対象は メモリ |
| `@gpu_revamped_gram_high_bg_color` | なし | 高の段階の背景スタイル。対象は メモリ |

### 書式とラベル

| オプション | 既定 | 内容 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_temp_unit` | `C` | `C` または `F` |
| `@gpu_revamped_percentage_format` | `%s%%` | printf 書式。対象は 負荷のパーセント |
| `@gpu_revamped_temp_format` | なし | printf 書式。対象は 温度。既定は `%s`、度の記号、単位 |
| `@gpu_revamped_freq_format` | `%sMHz` | printf 書式。対象は クロック |
| `@gpu_revamped_power_format` | `%sW` | printf 書式。対象は 消費電力 |
| `@gpu_revamped_power_pct_format` | `%s%%` | printf 書式。対象は 電力の上限に対する割合 |
| `@gpu_revamped_fan_format` | `%s%%` | printf 書式。対象は ファン速度 |
| `@gpu_revamped_enc_format` | `%s%%` | printf 書式。対象は エンコーダーの負荷 |
| `@gpu_revamped_dec_format` | `%s%%` | printf 書式。対象は デコーダーの負荷 |
| `@gpu_revamped_throttle_format` | `%s` | printf 書式。対象は スロットリングの理由 |
| `@gpu_revamped_pstate_format` | `%s` | printf 書式。対象は パフォーマンスステート |
| `@gpu_revamped_top_process_format` | `%s` | printf 書式。対象は トッププロセス |
| `@gpu_revamped_gram_format` | `%s%%` | printf 書式。対象は メモリ |
| `@gpu_revamped_gram_abs_format` | `%s / %s` | printf 書式。対象は 使用中と合計のメモリ |
| `@gpu_revamped_icons` | `ascii` | `ascii` または `nerd` |
| `@gpu_revamped_fixed_width` | `off` | `on` ですべての値を本来の幅まで埋めます |
| `@gpu_revamped_percentage_label` | なし | 前に付けるラベル。対象は 負荷のパーセント |
| `@gpu_revamped_temp_label` | なし | 前に付けるラベル。対象は 温度 |
| `@gpu_revamped_freq_label` | なし | 前に付けるラベル。対象は クロック |
| `@gpu_revamped_graph_label` | なし | 前に付けるラベル。対象は グラフ |
| `@gpu_revamped_power_label` | なし | 前に付けるラベル。対象は 消費電力 |
| `@gpu_revamped_power_pct_label` | なし | 前に付けるラベル。対象は 電力の上限に対する割合 |
| `@gpu_revamped_fan_label` | なし | 前に付けるラベル。対象は ファン速度 |
| `@gpu_revamped_enc_label` | なし | 前に付けるラベル。対象は エンコーダーの負荷 |
| `@gpu_revamped_dec_label` | なし | 前に付けるラベル。対象は デコーダーの負荷 |
| `@gpu_revamped_throttle_label` | なし | 前に付けるラベル。対象は スロットリングの理由 |
| `@gpu_revamped_pstate_label` | なし | 前に付けるラベル。対象は パフォーマンスステート |
| `@gpu_revamped_top_process_label` | なし | 前に付けるラベル。対象は トッププロセス |
| `@gpu_revamped_gram_percentage_label` | なし | 前に付けるラベル。対象は メモリのパーセント |
| `@gpu_revamped_gram_used_label` | なし | 前に付けるラベル。対象は 使用中のメモリ |
| `@gpu_revamped_percentage_width` | なし | 幅。対象は 負荷のパーセント |
| `@gpu_revamped_temp_width` | なし | 幅。対象は 温度 |
| `@gpu_revamped_freq_width` | なし | 幅。対象は クロック |
| `@gpu_revamped_graph_width` | なし | 幅。対象は グラフ |
| `@gpu_revamped_power_width` | なし | 幅。対象は 消費電力 |
| `@gpu_revamped_power_pct_width` | なし | 幅。対象は 電力の上限に対する割合 |
| `@gpu_revamped_fan_width` | なし | 幅。対象は ファン速度 |
| `@gpu_revamped_enc_width` | なし | 幅。対象は エンコーダーの負荷 |
| `@gpu_revamped_dec_width` | なし | 幅。対象は デコーダーの負荷 |
| `@gpu_revamped_throttle_width` | なし | 幅。対象は スロットリングの理由 |
| `@gpu_revamped_pstate_width` | なし | 幅。対象は パフォーマンスステート |
| `@gpu_revamped_top_process_width` | なし | 幅。対象は トッププロセス |
| `@gpu_revamped_gram_percentage_width` | なし | 幅。対象は メモリのパーセント |
| `@gpu_revamped_gram_used_width` | なし | 幅。対象は 使用中のメモリ |

### 通知

`@gpu_revamped_notify` を `1` にすると、温度を読み取ったサンプルがそれを高の段階と判定したときに、タイトル "GPU hot" のデスクトップ通知を 1 回送り、次の通知は温度がその段階を出たあとだけです。通知にはステータスラインに `#{gpu_temp}`、`#{gpu_temp_icon}`、`#{gpu_temp_fg_color}`、`#{gpu_temp_bg_color}` のどれかが必要です。使われているプレースホルダーの分だけ温度を読み取り、その間隔は `@gpu_revamped_detail_interval` 秒だからです。高の段階が始まる度は `@gpu_revamped_temp_high_thresh` で決まります。

| オプション | 既定 | 内容 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_notify` | `0` | `1`で温度が高の段階に入るとデスクトップ通知を送ります。1回の期間につき1回です |

### ポップアップ

| オプション | 既定 | 内容 |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_popup_key` | `M-g` | ポップアップの prefix キー。`off` で割り当てなし |
| `@gpu_revamped_popup_width` | `80%` | ポップアップの幅 |
| `@gpu_revamped_popup_height` | `80%` | ポップアップの高さ |
| `@gpu_revamped_popup_command` | なし | ポップアップが実行するもの。空なら `nvtop`、`watch -n 1 rocm-smi`、`watch -n 1 nvidia-smi`、`btop`、`top` の順 |

### 内部状態

保存された計測値は `@gpu_revamped_util`、`_temp`、`_freq`、`_gram`、`_gram_used`、`_gram_total`、`_power`、`_power_pct`、`_fan`、`_enc`、`_dec`、`_throttle`、`_pstate`、`_top_process`、`_util_history` に入り、それぞれの時刻は `_ts` で終わるオプションに入ります。`apply` は `@gpu_revamped_published` を、デーモンは `@gpu_revamped_out_<placeholder>` と `@gpu_revamped_ticker_pid` を書きます。いずれも設定ではありません。 `_notified` は、現在の高温の期間を通知済みなら 1 です。

## キーバインド

| キー | 動作 | 既定 |
| :-------- | :-------- | :-------- |
| `prefix + M-g` | GPU のモニターをポップアップで開きます。指定したコマンド、なければ nvtop、watch 経由の rocm-smi か nvidia-smi、btop、top の順です | 割り当て済み |

`@gpu_revamped_popup_key` で別のキーを指定でき、`off` にすると割り当てません。既定のキーがすでに他で使われている場合は触れず、`gpu-revamped doctor` がそれを表示します。

<a id="仕組み"></a>

## 仕組み

tmux がプラグインを読み込むと、[`gpu-revamped.tmux`](gpu-revamped.tmux) が 1 回実行されます。`status-left` と `status-right` が使うプレースホルダーを `@gpu_revamped_published` に記録し、それぞれを [`bin/gpu-revamped`](bin/gpu-revamped) の呼び出しに、`options` 描画モードではオプションの読み取りに置き換え、ポップアップのキーを割り当てます。これらはすべて 1 回の tmux 呼び出しで行います。

既定のモードでは、各 `#()` の呼び出しは保存済みの計測値をすぐに返します。計測値が間隔より古ければ、ロックを取ってバックグラウンドで更新を始めるため、同時に動く更新は 1 つだけです。負荷は更新のたびに読み、それ以外はステータスラインのプレースホルダーが使い、かつ自分の時間が過ぎたときだけ読みます。

Linux の負荷は `nvidia-smi`、`/sys/class/drm` のファイル、`rocm-smi` の順で得ます。macOS では 1 回の `ioreg` 呼び出しが負荷とメモリの両方をまかないます。Mac の温度は `macmon`、そのあとに `osx-cpu-temp` と `istats` から得ます。トッププロセスの名前は `nvidia-smi` から得られ、どのユーザーでも変えられるため、tmux がステータスラインを読む前にすべての `#` を二重にします。

<a id="画面"></a>

## 画面

<details>
<summary>実際の tmux の中で <code>make screens</code> により録画したすべての画面。押したキーをステータスラインに表示しています</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/status.png" alt="gpu-revamped: the status line"><br><sub><code>the status line</code>, より <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup.png" alt="gpu-revamped: prefix M-g"><br><sub><code>prefix M-g</code>, より <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/icons.png" alt="gpu-revamped: @gpu_revamped_icons nerd"><br><sub><code>@gpu_revamped_icons nerd</code>, より <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/graph.png" alt="gpu-revamped: #{gpu_graph}"><br><sub><code>#{gpu_graph}</code>, より <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/options.png" alt="gpu-revamped: @gpu_revamped_render options"><br><sub><code>@gpu_revamped_render options</code>, より <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/card.png" alt="gpu-revamped: gpu-revamped card"><br><sub><code>gpu-revamped card</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/refresh.png" alt="gpu-revamped: gpu-revamped refresh"><br><sub><code>gpu-revamped refresh</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/status-command.png" alt="gpu-revamped: gpu-revamped status gpu_percentage"><br><sub><code>gpu-revamped status gpu_percentage</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/linux-figures.png" alt="gpu-revamped: #{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}"><br><sub><code>#{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/linux-state.png" alt="gpu-revamped: #{gpu_throttle} #{gpu_pstate} #{gpu_top_process}"><br><sub><code>#{gpu_throttle} #{gpu_pstate} #{gpu_top_process}</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/load-tiers.png" alt="gpu-revamped: #{gpu_fg_color} #{gpu_bg_color} #{gpu_icon}"><br><sub><code>#{gpu_fg_color} #{gpu_bg_color} #{gpu_icon}</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/thresholds.png" alt="gpu-revamped: @gpu_revamped_medium_thresh and @gpu_revamped_high_thresh"><br><sub><code>@gpu_revamped_medium_thresh and @gpu_revamped_high_thresh</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/tier-icons.png" alt="gpu-revamped: @gpu_revamped_low_icon, _medium_icon and _high_icon"><br><sub><code>@gpu_revamped_low_icon, _medium_icon and _high_icon</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/temp-tiers.png" alt="gpu-revamped: #{gpu_temp_icon} #{gpu_temp_fg_color} #{gpu_temp_bg_color}"><br><sub><code>#{gpu_temp_icon} #{gpu_temp_fg_color} #{gpu_temp_bg_color}</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/memory.png" alt="gpu-revamped: #{gram_percentage} #{gram_icon} #{gram_used}"><br><sub><code>#{gram_percentage} #{gram_icon} #{gram_used}</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/memory-tiers.png" alt="gpu-revamped: @gpu_revamped_gram_medium_thresh and the gram tiers"><br><sub><code>@gpu_revamped_gram_medium_thresh and the gram tiers</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/unit.png" alt="gpu-revamped: @gpu_revamped_temp_unit F"><br><sub><code>@gpu_revamped_temp_unit F</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/temp-format.png" alt="gpu-revamped: @gpu_revamped_temp_format"><br><sub><code>@gpu_revamped_temp_format</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/formats.png" alt="gpu-revamped: @gpu_revamped_percentage_format and the other formats"><br><sub><code>@gpu_revamped_percentage_format and the other formats</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/state-formats.png" alt="gpu-revamped: @gpu_revamped_throttle_format, _pstate_format, _top_process_format and _gram_format"><br><sub><code>@gpu_revamped_throttle_format, _pstate_format, _top_process_format and _gram_format</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/nerd.png" alt="gpu-revamped: @gpu_revamped_icons nerd"><br><sub><code>@gpu_revamped_icons nerd</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/nerd-more.png" alt="gpu-revamped: @gpu_revamped_icons nerd on the rest"><br><sub><code>@gpu_revamped_icons nerd on the rest</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/labels.png" alt="gpu-revamped: @gpu_revamped_percentage_label and off"><br><sub><code>@gpu_revamped_percentage_label and off</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/fixed.png" alt="gpu-revamped: @gpu_revamped_fixed_width on"><br><sub><code>@gpu_revamped_fixed_width on</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/width.png" alt="gpu-revamped: @gpu_revamped_percentage_width"><br><sub><code>@gpu_revamped_percentage_width</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/graph-width.png" alt="gpu-revamped: @gpu_revamped_graph_width"><br><sub><code>@gpu_revamped_graph_width</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/history.png" alt="gpu-revamped: @gpu_revamped_history_size"><br><sub><code>@gpu_revamped_history_size</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/macos.png" alt="gpu-revamped: the macOS readers"><br><sub><code>the macOS readers</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/list.png" alt="gpu-revamped: gpu-revamped list"><br><sub><code>gpu-revamped list</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/json.png" alt="gpu-revamped: gpu-revamped list --json"><br><sub><code>gpu-revamped list --json</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/flags.png" alt="gpu-revamped: gpu-revamped --interval 3 --icons nerd list"><br><sub><code>gpu-revamped --interval 3 --icons nerd list</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/bad-value.png" alt="gpu-revamped: a bad value"><br><sub><code>a bad value</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/bad-status.png" alt="gpu-revamped: an unknown placeholder"><br><sub><code>an unknown placeholder</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup-command.png" alt="gpu-revamped: gpu-revamped popup"><br><sub><code>gpu-revamped popup</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/popup-missing.png" alt="gpu-revamped: @gpu_revamped_popup_command that is not installed"><br><sub><code>@gpu_revamped_popup_command that is not installed</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup-size.png" alt="gpu-revamped: @gpu_revamped_popup_width and _popup_height"><br><sub><code>@gpu_revamped_popup_width and _popup_height</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/apply.png" alt="gpu-revamped: gpu-revamped apply with a named key"><br><sub><code>gpu-revamped apply with a named key</code>, より <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/refresh-options.png" alt="gpu-revamped: @gpu_revamped_interval and _detail_interval"><br><sub><code>@gpu_revamped_interval and _detail_interval</code>, より <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/version.png" alt="gpu-revamped: gpu-revamped version"><br><sub><code>gpu-revamped version</code>, より <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/error.png" alt="gpu-revamped: an unknown command"><br><sub><code>an unknown command</code>, より <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="gpu-revamped: gpu-revamped doctor"><br><sub><code>gpu-revamped doctor</code>, より <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/plain-doctor.png" alt="gpu-revamped: NO_COLOR=1 gpu-revamped doctor"><br><sub><code>NO_COLOR=1 gpu-revamped doctor</code>, より <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/card-plain.png" alt="gpu-revamped: gpu-revamped card, again"><br><sub><code>gpu-revamped card, again</code>, より <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="gpu-revamped: the menu"><br><sub><code>the menu</code>, より <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/menu-list.png" alt="gpu-revamped: the menu's second choice"><br><sub><code>the menu's second choice</code>, より <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="gpu-revamped: gpu-revamped help"><br><sub><code>gpu-revamped help</code>, より <code>help.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-catppuccin-mocha.png" alt="gpu-revamped: --theme catppuccin-mocha"><br><sub><code>--theme catppuccin-mocha</code>, より <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-dracula.png" alt="gpu-revamped: --theme dracula"><br><sub><code>--theme dracula</code>, より <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-nord.png" alt="gpu-revamped: --theme nord"><br><sub><code>--theme nord</code>, より <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-gruvbox.png" alt="gpu-revamped: --theme gruvbox"><br><sub><code>--theme gruvbox</code>, より <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-tokyo-night.png" alt="gpu-revamped: --theme tokyo-night"><br><sub><code>--theme tokyo-night</code>, より <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-catppuccin-latte.png" alt="gpu-revamped: --theme catppuccin-latte"><br><sub><code>--theme catppuccin-latte</code>, より <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-mono.png" alt="gpu-revamped: --theme mono"><br><sub><code>--theme mono</code>, より <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/accent.png" alt="gpu-revamped: GPU_REVAMPED_ACCENT"><br><sub><code>GPU_REVAMPED_ACCENT</code>, より <code>themes.tape</code></sub></td>
</tr>
</table>

録画は本物のプラグインと tmux を動かします。`nvidia-smi`、`ioreg`、`sysctl`、`macmon`、`nvtop` は小さなスクリプトが代わりを務めるため、画面の数値はそれらのものです。`uname` の代役で、プラグインの Linux 用と macOS 用の読み取りを切り替えます。

</details>

## 移植性

プラグインは POSIX `sh` です。CI は下の各行ですべてのテストを実行します。

| シェル | 状態 |
| :------ | :------- |
| `dash`、macOS の `/bin/sh` | 対応 |
| `bash` 3.2 と 5.x、システムの `zsh` と Homebrew の `zsh` | 対応 |

| システム | 状態 |
| :------- | :------- |
| macOS | Apple Silicon の Tahoe。付属のツール、Homebrew の GNU ツール、Homebrew の uutils で確認 |
| Linux | x86_64 と arm64 の Ubuntu 26.04。GNU coreutils、uutils、BusyBox で確認 |

## 開発

| コマンド | 実行内容 |
| :-------- | :------------- |
| `make fmt` | すべてのスクリプトに shfmt `-i 2` をかけます |
| `make lint` | shfmt、ShellCheck、mandoc、yamllint、actionlint を、指摘ゼロで通します |
| `make test` | システムの `sh` で bats のテスト |
| `make test-all` | インストール済みのすべてのシェルでテスト。macOS では bash と zsh の両方のビルドを含みます |
| `make test-linux` | Ubuntu のコンテナでテスト |
| `make coverage` | この Mac と Ubuntu のコンテナで bashcov を実行し、合算して 100 パーセントで判定します |
| `make screens` | 上の画面を、本物のプラグインから tmux の中で VHS で録画します。macOS で実行します |
| `make install` | コマンド、manページ、補完を `PREFIX` の下に置きます |

macOS では、`brew bundle` を実行すると、これらのターゲットが使うツールがすべて [`Brewfile`](Brewfile) からインストールされます。

コミットは Conventional Commits の形式に従い、そのまま `main` に入ります。`main` で `ci` が成功すると、`release.yml` が semantic-release を実行します。前回のタグ以降に `feat` か `fix` があればリリースを公開し、バージョン定数を更新し、変更内容を [`CHANGELOG.md`](CHANGELOG.md) に追加します。

## ライセンス

[MIT](LICENSE)、copyright Gustavo Franco。

<!-- family:begin -->

## tmux-revamped ファミリー

このプラグインは tmux-revamped ファミリーの一員です。すべてのメンバーが [`FAMILY.md`](FAMILY.md) の同じ規約と同じ共有ライブラリを持ちます。メンバーは一緒にインストールする前提で作られており、ほかのメンバーが使うキーや tmux オプションを使うメンバーはありません。

あるメンバーで見つかった不具合は、修正完了とする前に全メンバーで同じ不具合を探します。

| メンバー | 機能 |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | tmuxの設定を編集して保存するだけで、キーもコマンドも使わずに自動で再読み込みされます |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | tmuxのステータスバーに電池の状態を表示し、ステータスの描画を一切止めません |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | 接続中のすべてのBluetooth機器とその電池残量をtmuxのステータスバーに表示し、描画を止めません |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | CPUの負荷、温度、周波数をtmuxのステータスバーに表示し、描画を一切止めません |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | tmuxのステータスバーにディスク使用量を表示し、ステータスの描画を一切止めません |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | 画面上の URL、パス、ハッシュなどのトークンを fzf で選び、カーソル位置に入力します。純粋なシェルだけで動きます |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | ポップアップ内の fzf ピッカーから、tmux のセッション、ウィンドウ、ペインの切り替え、終了、名前変更、作成を行います |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | アクティブなペインのgitブランチ、変更、プロバイダーの件数を、描画を止めずにtmuxのステータスバーに表示します |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | **このプラグイン**、NVIDIA、AMD、Intel、Apple の GPU の負荷、温度、クロック、電力、メモリを tmux のステータスバーに表示します |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | 現在の Kubernetes コンテキストと名前空間を、kubectl を使わずに kubeconfig から解析して tmux のステータスバーに表示します |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | 任意の TUI アプリを、現在のペインのディレクトリでポップアップまたはウィンドウとして起動します。アプリごとにキーを設定できます |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | 任意のペインをファイルに保存します。ライブのログ記録、スクロールバック全体、1 回限りのスクリーンショットに対応します |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | 再生中の曲をステータスバーに表示し、ステータスの描画を止めません |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | ネットワークのスループットをステータスバーに表示し、描画を止めません |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | tmux のペインとウィンドウの操作キー。tmux のバージョンに対応し、vim と共存でき、どの prefix キーも無効にできます |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | tmuxのすべてのセッション、ウィンドウ、ペインを保存し、タイマーで自動保存して、再起動後にすべて復元します |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | tmux-revampedプラグインの出発点です。共有ライブラリ、batsハーネス、CIを含みます |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | すべての状態をtmuxオプションに保持し、一時ファイルを使わない、tmuxステータスバーのポモドーロタイマーです |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | RAM、スワップ、メモリプレッシャーをtmuxのステータスバーに表示します。計測はバックグラウンドで行うため描画を待たせません |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | tmuxのステータスバー上でウィンドウのタブをマウスでドラッグして、そのウィンドウを移動します |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | 自分でスクロールできるアプリにはマウスホイールを渡し、それ以外ではtmuxのコピーモードに入ります |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | tmuxのバージョンと端末に合わせて適用され、ユーザーが設定したオプションには触れない、妥当な初期設定です |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | tmuxのタイル型ウィンドウ管理です。BSPのdwindleとspiralを含む8つのレイアウトと、レイアウトの取り消しがあります |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | ステータスバーにローカル時計と世界時計を時間帯ごとの色で表示し、カウントダウンと夏時間の警告も出します |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | wttr.inの天気をバックグラウンドで取得し、ステータスバーを待たせずに表示します |

<!-- family:end -->
