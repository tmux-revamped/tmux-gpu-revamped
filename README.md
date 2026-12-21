<h1 align="center">tmux-gpu-revamped</h1>

<div align="center">

<strong>GPU load, temperature, clock, power and memory in the tmux status bar, from NVIDIA, AMD, Intel and Apple GPUs.</strong>

English &nbsp;|&nbsp; [日本語](README.ja.md) &nbsp;|&nbsp; [简体中文](README.zh-Hans.md) &nbsp;|&nbsp; [繁體中文（香港）](README.zh-HK.md)

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-gpu-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-gpu-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-gpu-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-gpu-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-gpu-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#quick-start"><strong>Quick start</strong></a> &nbsp;|&nbsp;
  <a href="#usage">Usage</a> &nbsp;|&nbsp;
  <a href="#how-it-works">How it works</a> &nbsp;|&nbsp;
  <a href="#screens">Screens</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="gpu-revamped showing the load coloured by tier with the temperature and the memory, opening the monitor popup, switching to Nerd Font labels, the graph and the options render mode" width="800">
</p>

```console
$ gpu-revamped refresh
Refreshed. The GPU is 10% busy.
$ gpu-revamped status gpu_percentage
10%
```

**23** placeholders, **2** render modes, macOS and Linux, tmux **3.2** or later.

---

## Quick start

### Prerequisites

| Tool | Version | Used for |
| :-------- | :-------- | :-------- |
| tmux | 3.2 or later | the family floor, and the popup |
| nvidia-smi | optional | every figure on NVIDIA GPUs on Linux |
| rocm-smi | optional | load, temperature, clock, memory, power and fan on AMD GPUs on Linux |
| nvtop, btop | optional | the monitor the popup opens; without them it runs `top` |
| gum | optional | the menu, tables and colours of `gpu-revamped`; without it every command prints plain text |

It runs on Linux and macOS with BSD, GNU, uutils or BusyBox tools. Each figure comes from something the OS or the vendor ships:

| Figure | Linux | macOS Intel | macOS Apple Silicon |
| :-------- | :-------- | :-------- | :-------- |
| Load | `nvidia-smi`, then `gpu_busy_percent`, then `rocm-smi -u` | `ioreg` | `ioreg` |
| Temperature | `nvidia-smi`, then `hwmon/temp1_input`, then `rocm-smi -t` | `osx-cpu-temp`, then `istats` | `macmon`, then `osx-cpu-temp`, then `istats` |
| Clock | `nvidia-smi`, then `gt_cur_freq_mhz`, then `rocm-smi --showclocks` | a table by model from `system_profiler` | a table by chip generation from `sysctl` |
| Memory | `nvidia-smi`, then `mem_info_vram_*`, then `rocm-smi --showmeminfo` | `ioreg` over `sysctl hw.memsize` | `ioreg` over `sysctl hw.memsize` |
| Power | `nvidia-smi`, then `rocm-smi -P` | none | none |
| Fan | `nvidia-smi`, then `rocm-smi -f` | none | none |
| Encoder, decoder, throttle reason, performance state, top process | `nvidia-smi` | none | none |

| Platform | Temperature helper |
| :-------- | :-------- |
| macOS Apple Silicon | `brew install macmon`, which reads the sensors without sudo |
| macOS Intel | `brew install osx-cpu-temp`, or `gem install iStats` |
| Linux | none; `nvidia-smi`, the drm files and `rocm-smi` carry it |

A missing source leaves its placeholder empty, and `gpu-revamped doctor` names it. `osx-cpu-temp` and `istats` return `0.0` on Apple Silicon, which counts as no reading.

### Install

With [TPM](https://github.com/tmux-plugins/tpm), add the plugin to `~/.tmux.conf` and press `prefix + I`:

```tmux
set -g @plugin 'tmux-revamped/tmux-gpu-revamped'
```

To install by hand, clone the repository and run the entrypoint from `~/.tmux.conf`:

```bash
git clone https://github.com/tmux-revamped/tmux-gpu-revamped ~/.tmux/plugins/tmux-gpu-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-gpu-revamped/gpu-revamped.tmux
```

Set `status-left` or `status-right` before the plugin loads. The plugin replaces the placeholders it finds there once, at load time.

`make install` in the clone also puts `gpu-revamped` in `~/.local/bin`, with its man page and completions under `~/.local/share`.

### Verify

```bash
~/.tmux/plugins/tmux-gpu-revamped/bin/gpu-revamped doctor
```

## Usage

The plugin shows how busy the GPU is, with its temperature, clock, power, fan, encoder and decoder load, throttle reason, performance state, the process using the most memory, a graph of the recent load and the memory in use. The status line prints a value tmux already holds, and a background reading keeps it current, so a status refresh never waits on a GPU tool.

| Placeholder | Output |
| :-------- | :-------- |
| `#{gpu_percentage}` | GPU load, for example `42%` |
| `#{gpu_icon}` | Tier icon for the load |
| `#{gpu_fg_color}` | Foreground style for the load tier |
| `#{gpu_bg_color}` | Background style for the load tier |
| `#{gpu_graph}` | Sparkline of recent load samples, for example `▁▂▄▆█` |
| `#{gpu_temp}` | Temperature in whole degrees, for example `62°C` |
| `#{gpu_temp_icon}` | Tier icon for the temperature |
| `#{gpu_temp_fg_color}` | Foreground style for the temperature tier |
| `#{gpu_temp_bg_color}` | Background style for the temperature tier |
| `#{gpu_freq}` | Clock in megahertz, for example `1398MHz` |
| `#{gpu_power}` | Power draw in watts, for example `120W`; Linux only |
| `#{gpu_power_pct}` | Power draw as a share of its limit, for example `48%`; NVIDIA on Linux only |
| `#{gpu_fan}` | Fan speed, for example `33%`; Linux only |
| `#{gpu_enc}` | Encoder load, for example `12%`; NVIDIA on Linux only |
| `#{gpu_dec}` | Decoder load, for example `7%`; NVIDIA on Linux only |
| `#{gpu_throttle}` | Why the clocks are held back: `thermal`, `power`, `hw`, `idle` or `active`; NVIDIA on Linux only |
| `#{gpu_pstate}` | Performance state, for example `P2`; NVIDIA on Linux only |
| `#{gpu_top_process}` | The process using the most GPU memory, for example `python`; NVIDIA on Linux only |
| `#{gram_percentage}` | Memory in use, for example `25%` |
| `#{gram_icon}` | Tier icon for the memory |
| `#{gram_fg_color}` | Foreground style for the memory tier |
| `#{gram_bg_color}` | Background style for the memory tier |
| `#{gram_used}` | Memory in use and total, for example `2.0G / 8.0G` |

Put placeholders in the status line:

```tmux
set -g @gpu_revamped_low_fg_color '#[fg=green]'
set -g @gpu_revamped_medium_fg_color '#[fg=yellow]'
set -g @gpu_revamped_high_fg_color '#[fg=red]'

set -g status-right '#{gpu_fg_color}#{gpu_icon} #{gpu_percentage}#[default] #{gpu_temp} #{gram_used} '
```

The same example, with a few more options, is in [examples/status-right.tmux.conf](examples/status-right.tmux.conf).

### Labels and widths

Every value can carry a label and a width. `@gpu_revamped_icons` set to `nerd` puts a Nerd Font glyph before each labelled metric. `@gpu_revamped_<metric>_label` replaces the glyph, `off` prints no label, and an empty option keeps the default. `@gpu_revamped_<metric>_width` pads the value on the left to that many characters, and `@gpu_revamped_fixed_width` set to `on` pads each value to its natural width. A value wider than its width is never cut. The metrics are `percentage`, `temp`, `freq`, `graph`, `power`, `power_pct`, `fan`, `enc`, `dec`, `throttle`, `pstate`, `top_process`, `gram_percentage` and `gram_used`. An icon, a label or a text set to `off` prints nothing.

### Tier colors

The load, the temperature and the memory each have a low, a medium and a high tier. `@gpu_revamped_<tier>_icon`, `_fg_color` and `_bg_color` shape `#{gpu_icon}`, `#{gpu_fg_color}` and `#{gpu_bg_color}`; the same names behind `temp_` and `gram_` shape the temperature and the memory. The load goes medium at `@gpu_revamped_medium_thresh` and high at `@gpu_revamped_high_thresh`, the temperature at `@gpu_revamped_temp_medium_thresh` and `@gpu_revamped_temp_high_thresh` in degrees, and the memory at `@gpu_revamped_gram_medium_thresh` and `@gpu_revamped_gram_high_thresh`. A tier placeholder prints nothing until a reading is stored.

### Render mode

With `@gpu_revamped_render` set to `options`, each placeholder reads a tmux option that one background process fills on every tick, so a status refresh starts no process. The process claims `@gpu_revamped_ticker_pid`, ends when another process holds the claim or the server stops, and starts again when a reload runs the plugin.

### Status width

A narrower client first draws shorter forms and then hides placeholders, so a crowded status line still fits, as a web page adapts to a phone, a tablet and a desktop. In the medium form a placeholder drops its label and padding; in the compact form a temperature also drops its unit letter, as in `62°`, a clock its `Hz`, as in `1200M`, the power its decimals, as in `45W`, the memory used its total, as in `4.0G`, the graph to its last five readings, a process name to 8 characters and the throttle reason to 4. tmux picks the form per client while it draws, so no process runs. Below the higher of the two widths in the shared `@revamped_breakpoints`, `120 200` by default, a client shows only the placeholders `@gpu_revamped_medium` names; below the lower one, only those `@gpu_revamped_compact` names. Both lists use the whole placeholder names. `all` keeps every placeholder, `off` none, and `@revamped_breakpoints` set to `off` shows every placeholder at any width.

```tmux
set -g @revamped_breakpoints '100 180'
set -g @gpu_revamped_compact 'gpu_percentage gpu_temp_fg_color'
```

## Configuration

### Sampling

| Option | Default | What it does |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_interval` | `5` | Seconds a reading stays fresh |
| `@gpu_revamped_detail_interval` | `60` | Seconds the temperature, clock, power, fan, codec load, throttle reason, performance state and top process stay fresh |
| `@gpu_revamped_history_size` | `20` | Samples the graph keeps |
| `@gpu_revamped_render` | `jobs` | `jobs` or `options` |
| `@gpu_revamped_medium` | `gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color gram_percentage gram_icon gram_fg_color gram_bg_color` | Placeholders a client between the two breakpoints shows, `all` or `off` |
| `@gpu_revamped_compact` | `gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_temp_fg_color gpu_temp_bg_color gram_fg_color gram_bg_color` | Placeholders a client below the lower breakpoint shows, `all` or `off` |
| `@revamped_breakpoints` | `120 200` | The two widths in columns, shared by the family, that pick the full, medium and compact forms; `off` keeps the full form |

### Tiers and alerts

| Option | Default | What it does |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_medium_thresh` | `30` | Load percent where the medium tier starts |
| `@gpu_revamped_high_thresh` | `80` | Load percent where the high tier starts |
| `@gpu_revamped_temp_medium_thresh` | `65` | Degrees where the medium temperature tier starts |
| `@gpu_revamped_temp_high_thresh` | `80` | Degrees where the high temperature tier starts |
| `@gpu_revamped_gram_medium_thresh` | `50` | Memory percent where the medium tier starts |
| `@gpu_revamped_gram_high_thresh` | `85` | Memory percent where the high tier starts |
| `@gpu_revamped_low_icon` | `▰▱▱` | Icon of the low tier of the load |
| `@gpu_revamped_medium_icon` | `▰▰▱` | Icon of the medium tier of the load |
| `@gpu_revamped_high_icon` | `▰▰▰` | Icon of the high tier of the load |
| `@gpu_revamped_low_fg_color` | none | Foreground style of the low tier of the load |
| `@gpu_revamped_medium_fg_color` | none | Foreground style of the medium tier of the load |
| `@gpu_revamped_high_fg_color` | none | Foreground style of the high tier of the load |
| `@gpu_revamped_low_bg_color` | none | Background style of the low tier of the load |
| `@gpu_revamped_medium_bg_color` | none | Background style of the medium tier of the load |
| `@gpu_revamped_high_bg_color` | none | Background style of the high tier of the load |
| `@gpu_revamped_temp_low_icon` | none | Icon of the low tier of the temperature |
| `@gpu_revamped_temp_medium_icon` | none | Icon of the medium tier of the temperature |
| `@gpu_revamped_temp_high_icon` | none | Icon of the high tier of the temperature |
| `@gpu_revamped_temp_low_fg_color` | none | Foreground style of the low tier of the temperature |
| `@gpu_revamped_temp_medium_fg_color` | none | Foreground style of the medium tier of the temperature |
| `@gpu_revamped_temp_high_fg_color` | none | Foreground style of the high tier of the temperature |
| `@gpu_revamped_temp_low_bg_color` | none | Background style of the low tier of the temperature |
| `@gpu_revamped_temp_medium_bg_color` | none | Background style of the medium tier of the temperature |
| `@gpu_revamped_temp_high_bg_color` | none | Background style of the high tier of the temperature |
| `@gpu_revamped_gram_low_icon` | `▰▱▱` | Icon of the low tier of the memory |
| `@gpu_revamped_gram_medium_icon` | `▰▰▱` | Icon of the medium tier of the memory |
| `@gpu_revamped_gram_high_icon` | `▰▰▰` | Icon of the high tier of the memory |
| `@gpu_revamped_gram_low_fg_color` | none | Foreground style of the low tier of the memory |
| `@gpu_revamped_gram_medium_fg_color` | none | Foreground style of the medium tier of the memory |
| `@gpu_revamped_gram_high_fg_color` | none | Foreground style of the high tier of the memory |
| `@gpu_revamped_gram_low_bg_color` | none | Background style of the low tier of the memory |
| `@gpu_revamped_gram_medium_bg_color` | none | Background style of the medium tier of the memory |
| `@gpu_revamped_gram_high_bg_color` | none | Background style of the high tier of the memory |

### Formats and labels

| Option | Default | What it does |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_temp_unit` | `C` | `C` or `F` |
| `@gpu_revamped_percentage_format` | `%s%%` | printf format of the load percent |
| `@gpu_revamped_temp_format` | none | printf format of the temperature, default `%s` and the degree sign and the unit |
| `@gpu_revamped_freq_format` | `%sMHz` | printf format of the clock |
| `@gpu_revamped_power_format` | `%sW` | printf format of the power draw |
| `@gpu_revamped_power_pct_format` | `%s%%` | printf format of the power share of its limit |
| `@gpu_revamped_fan_format` | `%s%%` | printf format of the fan speed |
| `@gpu_revamped_enc_format` | `%s%%` | printf format of the encoder load |
| `@gpu_revamped_dec_format` | `%s%%` | printf format of the decoder load |
| `@gpu_revamped_throttle_format` | `%s` | printf format of the throttle reason |
| `@gpu_revamped_pstate_format` | `%s` | printf format of the performance state |
| `@gpu_revamped_top_process_format` | `%s` | printf format of the top process |
| `@gpu_revamped_gram_format` | `%s%%` | printf format of the memory |
| `@gpu_revamped_gram_abs_format` | `%s / %s` | printf format of the memory in use and total |
| `@gpu_revamped_icons` | `ascii` | `ascii` or `nerd` |
| `@gpu_revamped_fixed_width` | `off` | `on` pads every figure to its natural width |
| `@gpu_revamped_percentage_label` | none | Label before the load percent |
| `@gpu_revamped_temp_label` | none | Label before the temperature |
| `@gpu_revamped_freq_label` | none | Label before the clock |
| `@gpu_revamped_graph_label` | none | Label before the graph |
| `@gpu_revamped_power_label` | none | Label before the power draw |
| `@gpu_revamped_power_pct_label` | none | Label before the power share of its limit |
| `@gpu_revamped_fan_label` | none | Label before the fan speed |
| `@gpu_revamped_enc_label` | none | Label before the encoder load |
| `@gpu_revamped_dec_label` | none | Label before the decoder load |
| `@gpu_revamped_throttle_label` | none | Label before the throttle reason |
| `@gpu_revamped_pstate_label` | none | Label before the performance state |
| `@gpu_revamped_top_process_label` | none | Label before the top process |
| `@gpu_revamped_gram_percentage_label` | none | Label before the memory percent |
| `@gpu_revamped_gram_used_label` | none | Label before the memory in use |
| `@gpu_revamped_percentage_width` | none | Width of the load percent |
| `@gpu_revamped_temp_width` | none | Width of the temperature |
| `@gpu_revamped_freq_width` | none | Width of the clock |
| `@gpu_revamped_graph_width` | none | Width of the graph |
| `@gpu_revamped_power_width` | none | Width of the power draw |
| `@gpu_revamped_power_pct_width` | none | Width of the power share of its limit |
| `@gpu_revamped_fan_width` | none | Width of the fan speed |
| `@gpu_revamped_enc_width` | none | Width of the encoder load |
| `@gpu_revamped_dec_width` | none | Width of the decoder load |
| `@gpu_revamped_throttle_width` | none | Width of the throttle reason |
| `@gpu_revamped_pstate_width` | none | Width of the performance state |
| `@gpu_revamped_top_process_width` | none | Width of the top process |
| `@gpu_revamped_gram_percentage_width` | none | Width of the memory percent |
| `@gpu_revamped_gram_used_width` | none | Width of the memory in use |

### Notifications

`@gpu_revamped_notify` set to `1` sends one desktop notification, titled "GPU hot", when a sample that read the temperature finds it in the high tier, and the next only after it left that tier. Notifications need `#{gpu_temp}`, `#{gpu_temp_icon}`, `#{gpu_temp_fg_color}` or `#{gpu_temp_bg_color}` in the status line, because only a placeholder in use makes the plugin read the temperature, which it does every `@gpu_revamped_detail_interval` seconds. `@gpu_revamped_temp_high_thresh` sets where the high tier starts.

| Option | Default | What it does |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_notify` | `0` | `1` sends a desktop notification when the temperature reaches its high tier, once per episode |

### Popup

| Option | Default | What it does |
| :-------- | :-------- | :-------- |
| `@gpu_revamped_popup_key` | `M-g` | The prefix key of the popup, `off` binds none |
| `@gpu_revamped_popup_width` | `80%` | Width of the popup |
| `@gpu_revamped_popup_height` | `80%` | Height of the popup |
| `@gpu_revamped_popup_command` | none | What the popup runs; empty means `nvtop`, then `watch -n 1 rocm-smi`, `watch -n 1 nvidia-smi`, `btop` or `top` |

### Internal state

The stored reading lives in `@gpu_revamped_util`, `_temp`, `_freq`, `_gram`, `_gram_used`, `_gram_total`, `_power`, `_power_pct`, `_fan`, `_enc`, `_dec`, `_throttle`, `_pstate`, `_top_process` and `_util_history`, with the time of each in options that end in `_ts`. `apply` writes `@gpu_revamped_published`, and the daemon writes `@gpu_revamped_out_<placeholder>` and `@gpu_revamped_ticker_pid`. None of them is a setting. `_notified` is 1 while the current high temperature episode was notified.

## Key bindings

| Key | Action | Default |
| :-------- | :-------- | :-------- |
| `prefix + M-g` | Opens a GPU monitor in a popup: your command, else nvtop, else rocm-smi or nvidia-smi under watch, else btop, else top | Bound |

`@gpu_revamped_popup_key` names another key, and `off` binds none. The default key is left alone when something else already holds it, and `gpu-revamped doctor` says so.

<a id="how-it-works"></a>

## How it works

[`gpu-revamped.tmux`](gpu-revamped.tmux) runs once when tmux loads the plugin. It records which placeholders `status-left` and `status-right` use in `@gpu_revamped_published`, then replaces each one with a call to [`bin/gpu-revamped`](bin/gpu-revamped) or, in the `options` render mode, with a read of an option, and binds the popup key, all in one tmux call.

In the default mode, each `#()` call returns the stored reading at once. When the reading is older than its interval, the call starts a refresh in the background and takes a lock, so only one refresh runs at a time. The load is read at every refresh, and everything else only when a placeholder in the status line uses it and its own time has passed.

On Linux the load comes from `nvidia-smi`, then the `/sys/class/drm` files, then `rocm-smi`. On macOS one `ioreg` call serves both the load and the memory. The temperature on a Mac comes from `macmon`, then `osx-cpu-temp` and `istats`. The name of the top process comes from `nvidia-smi`, which any user controls, so every `#` in it is doubled before tmux reads the status line.

<a id="screens"></a>

## Screens

<details>
<summary>Every screen, recorded inside a real tmux with <code>make screens</code>, with each key on the status line</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/status.png" alt="gpu-revamped: the status line"><br><sub><code>the status line</code>, from <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup.png" alt="gpu-revamped: prefix M-g"><br><sub><code>prefix M-g</code>, from <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/icons.png" alt="gpu-revamped: @gpu_revamped_icons nerd"><br><sub><code>@gpu_revamped_icons nerd</code>, from <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/graph.png" alt="gpu-revamped: #{gpu_graph}"><br><sub><code>#{gpu_graph}</code>, from <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/options.png" alt="gpu-revamped: @gpu_revamped_render options"><br><sub><code>@gpu_revamped_render options</code>, from <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/card.png" alt="gpu-revamped: gpu-revamped card"><br><sub><code>gpu-revamped card</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/refresh.png" alt="gpu-revamped: gpu-revamped refresh"><br><sub><code>gpu-revamped refresh</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/status-command.png" alt="gpu-revamped: gpu-revamped status gpu_percentage"><br><sub><code>gpu-revamped status gpu_percentage</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/linux-figures.png" alt="gpu-revamped: #{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}"><br><sub><code>#{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/linux-state.png" alt="gpu-revamped: #{gpu_throttle} #{gpu_pstate} #{gpu_top_process}"><br><sub><code>#{gpu_throttle} #{gpu_pstate} #{gpu_top_process}</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/load-tiers.png" alt="gpu-revamped: #{gpu_fg_color} #{gpu_bg_color} #{gpu_icon}"><br><sub><code>#{gpu_fg_color} #{gpu_bg_color} #{gpu_icon}</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/thresholds.png" alt="gpu-revamped: @gpu_revamped_medium_thresh and @gpu_revamped_high_thresh"><br><sub><code>@gpu_revamped_medium_thresh and @gpu_revamped_high_thresh</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/tier-icons.png" alt="gpu-revamped: @gpu_revamped_low_icon, _medium_icon and _high_icon"><br><sub><code>@gpu_revamped_low_icon, _medium_icon and _high_icon</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/temp-tiers.png" alt="gpu-revamped: #{gpu_temp_icon} #{gpu_temp_fg_color} #{gpu_temp_bg_color}"><br><sub><code>#{gpu_temp_icon} #{gpu_temp_fg_color} #{gpu_temp_bg_color}</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/memory.png" alt="gpu-revamped: #{gram_percentage} #{gram_icon} #{gram_used}"><br><sub><code>#{gram_percentage} #{gram_icon} #{gram_used}</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/memory-tiers.png" alt="gpu-revamped: @gpu_revamped_gram_medium_thresh and the gram tiers"><br><sub><code>@gpu_revamped_gram_medium_thresh and the gram tiers</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/unit.png" alt="gpu-revamped: @gpu_revamped_temp_unit F"><br><sub><code>@gpu_revamped_temp_unit F</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/temp-format.png" alt="gpu-revamped: @gpu_revamped_temp_format"><br><sub><code>@gpu_revamped_temp_format</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/formats.png" alt="gpu-revamped: @gpu_revamped_percentage_format and the other formats"><br><sub><code>@gpu_revamped_percentage_format and the other formats</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/state-formats.png" alt="gpu-revamped: @gpu_revamped_throttle_format, _pstate_format, _top_process_format and _gram_format"><br><sub><code>@gpu_revamped_throttle_format, _pstate_format, _top_process_format and _gram_format</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/nerd.png" alt="gpu-revamped: @gpu_revamped_icons nerd"><br><sub><code>@gpu_revamped_icons nerd</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/nerd-more.png" alt="gpu-revamped: @gpu_revamped_icons nerd on the rest"><br><sub><code>@gpu_revamped_icons nerd on the rest</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/labels.png" alt="gpu-revamped: @gpu_revamped_percentage_label and off"><br><sub><code>@gpu_revamped_percentage_label and off</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/fixed.png" alt="gpu-revamped: @gpu_revamped_fixed_width on"><br><sub><code>@gpu_revamped_fixed_width on</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/width.png" alt="gpu-revamped: @gpu_revamped_percentage_width"><br><sub><code>@gpu_revamped_percentage_width</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/graph-width.png" alt="gpu-revamped: @gpu_revamped_graph_width"><br><sub><code>@gpu_revamped_graph_width</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/history.png" alt="gpu-revamped: @gpu_revamped_history_size"><br><sub><code>@gpu_revamped_history_size</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/macos.png" alt="gpu-revamped: the macOS readers"><br><sub><code>the macOS readers</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/list.png" alt="gpu-revamped: gpu-revamped list"><br><sub><code>gpu-revamped list</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/json.png" alt="gpu-revamped: gpu-revamped list --json"><br><sub><code>gpu-revamped list --json</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/flags.png" alt="gpu-revamped: gpu-revamped --interval 3 --icons nerd list"><br><sub><code>gpu-revamped --interval 3 --icons nerd list</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/bad-value.png" alt="gpu-revamped: a bad value"><br><sub><code>a bad value</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/bad-status.png" alt="gpu-revamped: an unknown placeholder"><br><sub><code>an unknown placeholder</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup-command.png" alt="gpu-revamped: gpu-revamped popup"><br><sub><code>gpu-revamped popup</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/popup-missing.png" alt="gpu-revamped: @gpu_revamped_popup_command that is not installed"><br><sub><code>@gpu_revamped_popup_command that is not installed</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/popup-size.png" alt="gpu-revamped: @gpu_revamped_popup_width and _popup_height"><br><sub><code>@gpu_revamped_popup_width and _popup_height</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/apply.png" alt="gpu-revamped: gpu-revamped apply with a named key"><br><sub><code>gpu-revamped apply with a named key</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/refresh-options.png" alt="gpu-revamped: @gpu_revamped_interval and _detail_interval"><br><sub><code>@gpu_revamped_interval and _detail_interval</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/version.png" alt="gpu-revamped: gpu-revamped version"><br><sub><code>gpu-revamped version</code>, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/error.png" alt="gpu-revamped: an unknown command"><br><sub><code>an unknown command</code>, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="gpu-revamped: gpu-revamped doctor"><br><sub><code>gpu-revamped doctor</code>, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/plain-doctor.png" alt="gpu-revamped: NO_COLOR=1 gpu-revamped doctor"><br><sub><code>NO_COLOR=1 gpu-revamped doctor</code>, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/card-plain.png" alt="gpu-revamped: gpu-revamped card, again"><br><sub><code>gpu-revamped card, again</code>, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="gpu-revamped: the menu"><br><sub><code>the menu</code>, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/menu-list.png" alt="gpu-revamped: the menu's second choice"><br><sub><code>the menu's second choice</code>, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="gpu-revamped: gpu-revamped help"><br><sub><code>gpu-revamped help</code>, from <code>help.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-catppuccin-mocha.png" alt="gpu-revamped: --theme catppuccin-mocha"><br><sub><code>--theme catppuccin-mocha</code>, from <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-dracula.png" alt="gpu-revamped: --theme dracula"><br><sub><code>--theme dracula</code>, from <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-nord.png" alt="gpu-revamped: --theme nord"><br><sub><code>--theme nord</code>, from <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-gruvbox.png" alt="gpu-revamped: --theme gruvbox"><br><sub><code>--theme gruvbox</code>, from <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-tokyo-night.png" alt="gpu-revamped: --theme tokyo-night"><br><sub><code>--theme tokyo-night</code>, from <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/theme-catppuccin-latte.png" alt="gpu-revamped: --theme catppuccin-latte"><br><sub><code>--theme catppuccin-latte</code>, from <code>themes.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/theme-mono.png" alt="gpu-revamped: --theme mono"><br><sub><code>--theme mono</code>, from <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/accent.png" alt="gpu-revamped: GPU_REVAMPED_ACCENT"><br><sub><code>GPU_REVAMPED_ACCENT</code>, from <code>themes.tape</code></sub></td>
</tr>
</table>

The recordings run the real plugin and tmux. Small scripts stand in for `nvidia-smi`, `ioreg`, `sysctl`, `macmon` and `nvtop`, so the figures on screen are theirs. A `uname` stand-in switches the plugin between its Linux and macOS readers.

</details>

## Portability

The plugin is POSIX `sh`. CI runs every suite on each row below.

| Shell | Status |
| :------ | :------- |
| `dash`, `/bin/sh` on macOS | Supported |
| `bash` 3.2 and 5.x, the system's `zsh` and Homebrew's | Supported |

| System | Status |
| :------- | :------- |
| macOS | Tahoe on Apple Silicon, with the tools it ships, Homebrew's GNU tools and Homebrew's uutils |
| Linux | Ubuntu 26.04 on x86_64 and arm64, with GNU coreutils, uutils and BusyBox |

## Development

| Command | What it runs |
| :-------- | :------------- |
| `make fmt` | shfmt `-i 2` on every script |
| `make lint` | shfmt, ShellCheck, mandoc, yamllint and actionlint, at zero findings |
| `make test` | The bats suites under the system `sh` |
| `make test-all` | The suites under every installed shell, both builds of bash and zsh on macOS |
| `make test-linux` | The suites in an Ubuntu container |
| `make coverage` | bashcov on this Mac and in the Ubuntu container, merged and gated at 100 percent |
| `make screens` | The screens above, recorded from the real plugin inside tmux with VHS, on macOS |
| `make install` | The command, its man page and completions under `PREFIX` |

On macOS, `brew bundle` installs every tool these targets call, from the [`Brewfile`](Brewfile).

Commits follow the conventional commit format and go straight to `main`. After a green `ci` run on `main`, `release.yml` runs semantic-release: every `feat` or `fix` since the last tag publishes a release, stamps the version constant and adds the notes to [`CHANGELOG.md`](CHANGELOG.md).

## License

[MIT](LICENSE), copyright Gustavo Franco.

<!-- family:begin -->

## The tmux-revamped family

This plugin is one member of the tmux-revamped family. Every member carries the same contract in [`FAMILY.md`](FAMILY.md) and the same shared library, and they are built to be installed together: no member claims a key or a tmux option that another member claims.

A defect found in one member is hunted across all of them before the fix is called done.

| Member | What it does |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | Edit your tmux config, save, and watch it reload itself, no key, no command |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | Battery status for your tmux status bar, without ever blocking the status render |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | Every connected Bluetooth device and its battery in your tmux status bar, without blocking the render |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | CPU load, temperature, and frequency in your tmux status bar, without ever blocking the render |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | Disk usage for your tmux status bar, without ever blocking the status render |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | Pick a URL, path, hash or any other token off the screen with fzf and type it at the cursor, in pure shell |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | Switch to, kill, rename or create tmux sessions, windows and panes from fzf pickers in a popup |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | Show the active pane's git branch, changes and provider counts in the tmux status bar without blocking it |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | **this plugin**, GPU load, temperature, clock, power and memory in the tmux status bar, from NVIDIA, AMD, Intel and Apple GPUs |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | Current Kubernetes context and namespace in the tmux status bar, parsed from kubeconfig without kubectl |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | Open any terminal app in a tmux popup, window or split from one menu, starting at the project root |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | Capture any pane to a file: live logging, full scrollback, or a one-shot screenshot |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | Now playing in your tmux status bar, without ever blocking the status render |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | Network throughput in your tmux status bar, without ever blocking the render |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | Pane and window management bindings for tmux, version aware, vim friendly, every prefix key can be disabled |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | Save every tmux session, window and pane, auto-save on a timer, and restore it all after a reboot |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | The starting point for a tmux-revamped plugin: shared library, bats harness and CI |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | A Pomodoro timer in the tmux status bar that keeps all of its state in tmux options, with no temp files |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | RAM, swap and memory pressure in the tmux status bar, sampled in the background so the render never waits |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | Drag a window tab along the tmux status bar with the mouse to move that window |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | Send the mouse wheel to apps that scroll themselves and into tmux copy-mode everywhere else |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | Sensible tmux defaults, gated by tmux version and terminal, that leave the options you set alone |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | Tiling window management for tmux: eight layouts including BSP dwindle and spiral, with layout undo |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | Local and world clocks for the tmux status bar, colored by time of day, with countdowns and a DST warning |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | Weather for the tmux status bar from wttr.in, fetched in the background so the status line never waits |

<!-- family:end -->
