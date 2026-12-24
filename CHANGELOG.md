# Changelog

## [4.1.0](https://github.com/tmux-revamped/tmux-gpu-revamped/compare/v4.0.0...v4.1.0) (2026-12-24)

### Bug Fixes

* **ci:** keep node_modules out of coverage gate ([48d3b4a](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/48d3b4a4e179af31a3992f259ec712dd0fb26e37))
* offer no file after a fish option's value ([357b5eb](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/357b5eb841378a6688d77517b7eae17c1c5dae7d))

### Features

* draw shorter gpu forms on narrow clients ([2131f01](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/2131f012123b0d04245103bd4103a022a2eea4ee))
* drop detail placeholders on narrow clients ([00884a6](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/00884a691393b738480a75cd7fdaef31bfa2f474))
* notify when the gpu runs hot ([2f382a2](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/2f382a278396486fc99f05556f259a58c014ac0d))

## [4.0.0](https://github.com/tmux-revamped/tmux-gpu-revamped/compare/v3.0.0...v4.0.0) (2026-12-11)

* feat!: rewrite the plugin in POSIX sh ([34bc11e](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/34bc11ed8bf66ac07d8f1058a9254d09bf11eab4))

### BREAKING CHANGES

* the script moved from src/gpu.sh to bin/gpu-revamped.
"gpu.sh start" is gone, because apply starts the background reader,
and "gpu.sh NAME" is now "gpu-revamped status NAME". An unknown
command is a usage error with exit 1. bash is no longer required.
@gpu_revamped_enable_logging, which no code path read, is gone, as are
the environment variables CACHE_PREFIX, CACHE_SYNC and the PLUGIN_LOG
ones. A tmux option set to nothing now means its default, where it
used to mean nothing; a label set to nothing no longer removes the
icon set's label, so set it to off to hide an icon or a label. The
popup key is not bound when another binding already holds M-g.

## [3.0.0](https://github.com/tmux-revamped/tmux-gpu-revamped/compare/v2.0.0...v3.0.0) (2026-11-18)

### Bug Fixes

* **family:** fail when git cannot read a mode ([1f046df](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/1f046dffdc1003a753fe070b2392b85617a5a45d))
* **family:** honor only active exceptions ([0a8e179](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/0a8e179523e376c95a47b88370b904a44fb3a932))
* **family:** reject unquoted replacements ([b027165](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/b027165fa9cbb36b6b4bf779d0eca0dbe737ccb2))
* **family:** require executable entry points ([81b6eba](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/81b6ebad133113e38af025819163326f3c1975e2))
* name a popup command that is missing ([5a24f43](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/5a24f438f6228a953ace111b086b12b5757476fb))

### Documentation

* add the settings and value rules ([9061a7c](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/9061a7cc634a27ea4eab4fe02f0186bcf38a88a0))

### Features

* add a shared desktop notifier ([5a92360](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/5a92360fdec4a61f6563cc4fcb3a4714f1173cbc))
* **family:** accept bot updates in the audit ([fe93ec6](https://github.com/tmux-revamped/tmux-gpu-revamped/commit/fe93ec69965867706bc95769ce0106b1781b4ed8))

### BREAKING CHANGES

* decided on its own, apart from the alias rule, which
is about names.

## [2.0.0] - 2026-10-17

### Added

* GPU temperature on macOS: `macmon` on Apple Silicon, read without sudo,
  and `osx-cpu-temp -g` on Intel, ahead of the `istats` fallback.
* `@gpu_revamped_render 'options'` replaces the `#()` calls with tmux option
  reads, written by one background process per server every
  `@gpu_revamped_interval` seconds, 5 by default. tmux reruns a `#()` call on every redraw, so a
  shared bar ran each one about once a second and painted values one by one.
* `@gpu_revamped_fixed_width 'on'` pads each value to its widest form, and
  `@gpu_revamped_<metric>_width` sets one metric's width, so a value changing
  length no longer shifts the rest of the status line.
* Metric labels. `@gpu_revamped_<metric>_label` prints an icon or word before a
  value only when the value is not empty, and `@gpu_revamped_icons` set to
  `nerd` labels every metric from a Nerd Font set. The default adds no labels.

### Changed

* **Breaking:** the detail popup is now bound to `prefix + M-g` by default, the
  key the family allocation gives this plugin, where it used to stay unbound
  until `@gpu_revamped_popup_key` was set. Set the option to `off` to keep it
  unbound.
* The options-mode background process reads every option it needs in one tmux
  call per tick, sends its cache writes and published values in a second, and
  keeps its functions out of the environment of the commands it runs.
  Temperature, frequency, power, fan, encoder, decoder, throttle, P-state and
  top process refresh every `@gpu_revamped_detail_interval` seconds, 60 by
  default.

### Fixed

* In options mode, running the entry point a second time, as two overlapping
  config reloads do, found no placeholders left in the status line and
  published nothing, which froze every value. A metric whose option read is
  already on the status line now counts as used.
* A comma-decimal locale such as pt_BR printed memory as `1,5G`. The
  formatters now run under the C locale.
* On macOS every refresh ran `ioreg` twice, once for GPU load and once for GPU
  memory. It now runs once per refresh and both readings share the output.
* A GPU process name containing `#` reached the status line unescaped, so a
  process named like a tmux format could inject one, including a `#()`
  command. The top process name now has every `#` doubled before it is cached.
* Switching `@gpu_revamped_render` from `options` back to jobs and reloading
  left the background ticker running forever, still publishing options nothing
  read. The entry point now releases the ticker in jobs mode, and the running
  ticker exits on its next tick.
* A plugin directory whose path held a space or a `'` broke every `#()` status
  call and the popup key, because the path went into the shell command
  unquoted. The path is now shell-quoted, with any `#` doubled for tmux.
* The README documented `@gpu_revamped_enable_logging`, but no code path ever
  wrote a log, so setting it did nothing. The option is no longer documented.
* The README said Apple Silicon GPU temperature needs root and that GPU memory
  is NVIDIA only. Temperature comes from `macmon` without root, and memory
  also reads AMD sysfs, `rocm-smi` and macOS `ioreg`; the README now says so.
* The `doctor` report told every Apple Silicon user that GPU temperature needs
  sudo, even with `macmon` installed and supplying it. It now reports whether
  `macmon` is present and asks for it only when it is missing.
* The render mode section named the option `@gpu_revamped_out_percentage`,
  which nothing writes. The option is `@gpu_revamped_out_gpu_percentage`.
* With no GPU monitor installed, the popup ran `less` with no input, which
  exits at once with an error, so the popup flashed and closed. It now falls
  back to `top`.

## [1.2.0] - 2026-06-29

### Added

* Cross-vendor VRAM: `#{gram_percentage}` and the new `#{gram_used}` absolute
  figure now populate on AMD (`rocm-smi`), Intel and generic Linux
  (`/sys/class/drm`), and Apple Silicon (`ioreg`), not only NVIDIA.
* History sparkline `#{gpu_graph}`, a bounded ring buffer kept in a tmux
  user-option with no temp file.
* Power draw `#{gpu_power}` and percent of TDP `#{gpu_power_pct}` on NVIDIA and
  AMD; fan speed `#{gpu_fan}` on NVIDIA and AMD.
* NVIDIA-only metrics that render empty on other vendors: encoder
  `#{gpu_enc}`, decoder `#{gpu_dec}`, throttle reason `#{gpu_throttle}`,
  performance state `#{gpu_pstate}`, and top compute app `#{gpu_top_process}`.
* Detail popup bound to `@gpu_revamped_popup_key`, opening nvtop, a vendor smi,
  or btop through `display-popup`.
* `doctor` subcommand reporting detected probes and why a token is empty,
  including the Apple Silicon temperature note.

## [1.1.1] - 2026-06-23

### Changed

* Reviewed the upstream `catppuccin/tmux` GPU work. The `#{gram_percentage}`
  VRAM placeholder already ships what catppuccin only proposed in PR #588, and
  the load, temperature, and frequency placeholders match the companion
  `tmux-cpu-revamped` plugin. No code change needed; confirmed ahead of upstream.

## [1.1.0] - 2026-06-20

### Added

* AMD (`rocm-smi`), Intel and generic Linux (`/sys/class/drm`), and Apple Silicon
  (`ioreg`) GPU load, so the plugin works beyond NVIDIA.
* GPU frequency placeholder `#{gpu_freq}` with per-chip clock tables for Apple
  Silicon and Intel Macs.
* macOS GPU temperature via `istats`.

### Changed

* Each metric now probes multiple vendors and renders empty only when no source
  exists on the host.

## [1.0.0] - 2026-06-19

### Added

* GPU load placeholders: `#{gpu_percentage}`, `#{gpu_icon}`, `#{gpu_fg_color}`,
  `#{gpu_bg_color}`.
* GPU temperature placeholders: `#{gpu_temp}`, `#{gpu_temp_icon}`,
  `#{gpu_temp_fg_color}`, `#{gpu_temp_bg_color}`.
* GPU memory placeholders: `#{gram_percentage}`, `#{gram_icon}`,
  `#{gram_fg_color}`, `#{gram_bg_color}`.
* Non-blocking design: one `nvidia-smi` query runs in a background worker and the
  three values are read from tmux user-options, with no temp files.
* Graceful empty output when no NVIDIA GPU is present.
