# tmux-gpu-revamped

Guidance for anyone, human or agent, changing tmux-gpu-revamped. What it is and how to use it lives in [README.md](README.md).

[FAMILY.md](FAMILY.md) holds everything this plugin shares with the rest of the tmux-revamped family, and it is the same in every member. This file holds only what is exclusive to tmux-gpu-revamped, under the same headings as the agent guide of every member. Read both before changing anything; a rule that would serve the other members goes into [`FAMILY.md`](FAMILY.md) instead of here.

## Layout

| Path | Holds |
| :----- | :------ |
| [`gpu-revamped.tmux`](gpu-revamped.tmux) | The entry point TPM runs: it runs `bin/gpu-revamped apply` |
| [`bin/gpu-revamped`](bin/gpu-revamped) | The command: `apply`, `list`, `status`, `refresh`, `card`, `popup`, `daemon`, `doctor`, `version`, `help` and the menu. `apply`, `status`, `popup` and `daemon` run without loading the interface modules |
| [`lib/gpu.sh`](lib/gpu.sh) | Which readings a sample takes and when, storing them, the status call, the publisher's tick, the daemon and the popup |
| [`lib/readers.sh`](lib/readers.sh) | The readers for NVIDIA, AMD, Intel and Apple GPUs on both systems, and the parsers of their output |
| [`lib/render.sh`](lib/render.sh) | The tiers, the placeholders with their formats, labels and widths, and the graph |
| [`lib/plan.sh`](lib/plan.sh) | Reading the settings and the stored reading, the plan of tmux commands, the binding, the status replacement and `apply` |
| [`lib/state.sh`](lib/state.sh) | Every global, including `GPU_REVAMPED_SETTINGS`, the table of setting names and defaults, `GPU_REVAMPED_LIVE`, the names of the options that hold the reading, and `GPU_REVAMPED_KINDS` |
| [`lib/core.sh`](lib/core.sh) | The version |
| [`lib/`](lib) | Every other file is the shared library, identical in every member |
| [`test/readers.bats`](test/readers.bats), [`test/gpu.bats`](test/gpu.bats), [`test/plan.bats`](test/plan.bats), [`test/cli.bats`](test/cli.bats), [`test/commands.bats`](test/commands.bats), [`test/alert.bats`](test/alert.bats) | The readers on both systems, every placeholder with its tiers, formats, labels and widths, the high temperature notification, the plan, the daemon and the popup, every command, and every option, bad value and doctor row, against a stand-in tmux from [`test/gpu_helpers.bash`](test/gpu_helpers.bash) that keeps options in a file, with stand-ins for `nvidia-smi`, `rocm-smi`, `ioreg`, `sysctl`, `system_profiler`, `macmon`, `osx-cpu-temp` and `istats`, and a fixture folder for the `/sys/class/drm` files, which `REVAMPED_TEST_SYS` points the readers at |
| [`test/entrypoint.bats`](test/entrypoint.bats), [`test/keys.bats`](test/keys.bats) | The plugin on a private tmux server, with the popup key pressed through a second tmux attached to it, in both render modes; both share [`test/server_helpers.bash`](test/server_helpers.bash), whose stand-ins give the same figures on macOS and Linux |
| [`screens/`](screens) | The tapes and the recording's tmux config. `prepare.sh` copies the plugin to a neutral folder and writes stand-ins for `uname`, `nvidia-smi`, `ioreg`, `sysctl`, `macmon` and `nvtop` |
| [`examples/`](examples) | A status line to copy |

## Names

- Settings are the tmux options `@gpu_revamped_<setting>` listed in `GPU_REVAMPED_SETTINGS`, the long options with dashes, such as `--top-process-label`, and the environment variables `GPU_REVAMPED_<SETTING>`. `@gpu_revamped_history_size` is the number of samples the graph keeps, and `@gpu_revamped_graph_width` the width the graph is padded to.
- The stored reading is `@gpu_revamped_util`, `_temp`, `_freq`, `_gram`, `_gram_used`, `_gram_total`, `_power`, `_power_pct`, `_fan`, `_enc`, `_dec`, `_throttle`, `_pstate`, `_top_process` and `_util_history`, with `_util_ts`, `_temp_ts`, `_freq_ts`, `_power_ts`, `_fan_ts`, `_codec_ts`, `_throttle_ts`, `_pstate_ts`, `_top_process_ts`, `_util_lock`, `_util_lock_ts` and `_notified`. `apply` writes `@gpu_revamped_published`, the daemon `@gpu_revamped_out_<placeholder>` and `@gpu_revamped_ticker_pid`. None of them is a setting.
- The placeholders are `#{gpu_percentage}`, `#{gpu_icon}`, `#{gpu_fg_color}`, `#{gpu_bg_color}`, `#{gpu_graph}`, `#{gpu_temp}`, `#{gpu_temp_icon}`, `#{gpu_temp_fg_color}`, `#{gpu_temp_bg_color}`, `#{gpu_freq}`, `#{gpu_power}`, `#{gpu_power_pct}`, `#{gpu_fan}`, `#{gpu_enc}`, `#{gpu_dec}`, `#{gpu_throttle}`, `#{gpu_pstate}`, `#{gpu_top_process}`, `#{gram_percentage}`, `#{gram_icon}`, `#{gram_fg_color}`, `#{gram_bg_color}` and `#{gram_used}`; `status` takes each one by its whole name. Memory placeholders start with `gram_`, the rest with `gpu_`. A label or width setting is named for its placeholder without a leading `gpu_`, such as `percentage_label` and `gram_used_width`.
- The version constant is `GPU_REVAMPED_VERSION`.
- The command's own functions and the library's never share a name, because the command is sourced after the library and would replace it.

## Behaviour

- `apply` reads every setting and the stored reading with one `tmux display-message` call and one `env` read, reads the prefix table once, and sends the binding and the replaced status strings in one tmux call. When that call fails, it sends each command alone and `apply` exits 1.
- In `jobs` mode each placeholder in `status-left` or `status-right` becomes `#(<tool> status <placeholder>)`, with the tool's path and every carried value quoted for a shell and every `#` and `%` doubled, since tmux reads the status line as a format and as a time format. In `options` mode it becomes `#{E:@gpu_revamped_out_<placeholder>}`, `apply` starts the daemon, and a status refresh starts no process. A render mode other than `options` means `jobs`. A string already rewritten is not written again, and the names it uses stay in `@gpu_revamped_published`, so loading twice changes nothing.
- Each placeholder that `@gpu_revamped_medium` or `@gpu_revamped_compact` drops is wrapped, through `revamped_publish_placeholders`, in the `#{client_width}` conditional of the shared `@revamped_breakpoints`, which `apply` reads in the same `display-message` call; one every tier keeps is written bare. Both lists name placeholders by their whole names. The defaults keep the load, its icon and every colour placeholder at every width, and the temperature, its icon, the memory load and its icon at the medium one. Every labelled placeholder and the graph, listed in `GPU_REVAMPED_SHORT`, has short forms: `status NAME medium` drops the label and the padding, `status NAME compact` also cuts a temperature to `62°`, a clock to `1200M`, the power to whole watts, the memory used to its used figure, the graph to its last `GPU_REVAMPED_COMPACT_GRAPH` readings, a process name to `GPU_REVAMPED_COMPACT_PROCESS` characters and the throttle reason to `GPU_REVAMPED_COMPACT_REASON`, and the daemon publishes `@gpu_revamped_out_<name>_medium` and `_compact` beside the full value.
- `status` makes one tmux read and one `date` call, and prints the stored reading at once. Only when the reading is older than `@gpu_revamped_interval` and none is under way does it start one in the background through the shared cache module.
- A sample reads the load every time, and the memory when a `gram_` placeholder is in `@gpu_revamped_published` or was asked for. The temperature, the clock, the power with its share of the limit, the fan, the encoder with the decoder, the throttle reason, the performance state and the top process are read each when a placeholder uses it and its own time is older than `@gpu_revamped_detail_interval`. `card` and `refresh` read what they print. Everything is written in one tmux call.
- The daemon is the shared ticker: it claims `@gpu_revamped_ticker_pid`, takes a sample and publishes every name in `@gpu_revamped_published` in one tmux call per tick, sleeps for the interval, and ends when another process holds the claim or the server is gone. At the ticker's tick cap it starts itself again.
- `M-g` opens the popup of `@gpu_revamped_popup_width` by `@gpu_revamped_popup_height`, running `@gpu_revamped_popup_command`, else `nvtop`, else `watch -n 1 rocm-smi`, else `watch -n 1 nvidia-smi`, else `btop`, else `top`. A command whose first word is not installed is named in a message, with each `#` doubled, and no popup opens. A tmux older than 3.2 gets a message that says so. `popup` returns 0 whatever the monitor returns.
- A key set to `off` binds nothing. Only the default key is skipped when someone else holds it, and `doctor` names it; a key the person names is bound whoever holds it.
- A setting `apply` got from the command line or the environment rides, as an option, on the popup key and on every status call; `GPU_REVAMPED_CARRIED` lists the ones that ride. The daemon inherits the environment of the `apply` that started it.

## Domain rules

- Linux reads `nvidia-smi` first, then the `/sys/class/drm/card*` files, then `rocm-smi`, taking the first source that gives a usable number for each figure. macOS reads `ioreg` once per sample, which serves both the load and the memory, and `sysctl` for the memory size.
- The load is the highest `... Utilization %` value of `ioreg -r -d 1 -w 0 -c IOAccelerator`, cut to 100, on macOS; `utilization.gpu`, then `gpu_busy_percent`, then the `GPU use` line of `rocm-smi -u` on Linux. A reading that is no whole number is no reading.
- The memory is a pair of used and total mebibytes: `memory.used,memory.total`, then `mem_info_vram_used` and `mem_info_vram_total` in bytes, then `rocm-smi --showmeminfo vram` on Linux; the largest `In use system memory` of `ioreg` over `hw.memsize` on macOS. The percent is the used share, rounded by awk's `%.0f`. A pair with a total of zero or a figure that is no whole number is no reading. `#{gram_used}` prints both in gibibytes, with one decimal under ten.
- The temperature is `temperature.gpu`, then `hwmon/temp1_input` in millidegrees cut to whole degrees, then the `edge` line of `rocm-smi -t` on Linux; `macmon` on Apple Silicon, then `osx-cpu-temp -C -g`, then `istats gpu temp` on a Mac. The Mac tools round to the nearest degree, and a reading of zero is no reading.
- The clock is `clocks.current.graphics` above zero, then `gt_cur_freq_mhz`, then the `sclk` line of `rocm-smi --showclocks` on Linux; on macOS it is a table keyed on the chip generation and its Pro, Max or Ultra variant on Apple Silicon, and on the model name of `system_profiler SPDisplaysDataType` on an Intel Mac. A clock of 0 prints nothing.
- Power and its share of the limit come from `power.draw,power.limit`, the share only when the limit is above zero, else the package power of `rocm-smi -P`; the fan from `fan.speed`, else `rocm-smi -f`; the encoder and decoder from `utilization.encoder,utilization.decoder`; the throttle reason from the bits of `clocks_throttle_reasons.active`, tested in this order: `0x60` is `thermal`, `0xC4` is `power`, `0x8` is `hw`, `0x1` is `idle`, anything else non-zero is `active`, and zero is empty; the performance state from `pstate` when it is a `P` and digits; the top process from the row of `--query-compute-apps=used_memory,process_name` with the most memory, the last row of a tie. All of them work on Linux only.
- The top process name comes from outside, so each `#` in it is doubled when a placeholder prints it; `card` prints it as read.
- Each sample joins `@gpu_revamped_util_history`, which keeps the newest `@gpu_revamped_history_size` samples; zero or junk there means 20. The graph draws one of eight bars per sample, at the sample times seven over a hundred, and skips a sample that is no whole number.
- `@gpu_revamped_notify` works only while a temperature placeholder is in the status line, because a temperature nobody shows is never read. A sample that read the temperature notifies once, titled `GPU hot` with the reading in whole degrees, when the temperature goes into the high tier, and stores `@gpu_revamped_notified` as 1; it stores 0 when a reading leaves the high tier, which arms the next notification. A sample that read no temperature, or one that could not read it, changes nothing. At `0`, which is the default, nothing is sent and nothing is stored.
- The tier of the load is high from `@gpu_revamped_high_thresh`, medium from `@gpu_revamped_medium_thresh`, else low; the temperature follows `@gpu_revamped_temp_high_thresh` and `@gpu_revamped_temp_medium_thresh`, the memory `@gpu_revamped_gram_high_thresh` and `@gpu_revamped_gram_medium_thresh`. The icon and the colours follow the tier, and a tier placeholder prints nothing while no reading is stored.
- The temperature is printed in Celsius, or in Fahrenheit rounded to the nearest degree when the unit is `F`; a unit that is neither keeps the Celsius value under its own name. The default format is `%s`, the degree sign and the unit.
- A label is printed only before a value. In the `nerd` set each labelled metric gets its glyph unless its own label is set; an empty tmux option means its default, so a label set to nothing keeps the glyph.
- A value is padded on the left to its own `_width`, else, with `@gpu_revamped_fixed_width` at `on`, to its natural width: 4 for the load, the memory percent, the power share, the fan, the encoder and the decoder, and 5 for the temperature. Width counts characters, and a longer value is never cut.
- An icon or a label set to `off` prints nothing, because an empty option means its default. This covers every tier icon and every `_label`, including the Nerd Font glyph a label stands in for. The formats and the colours are not texts and print `off` as given.
- An argument that ends in `;` is sent as `\;`: tmux reads a bare trailing semicolon in an argument as a command separator. The command list keeps an empty argument as the marker in `GPU_REVAMPED_EMPTY`; only an empty line ends a command.

## Release

- `GPU_REVAMPED_VERSION` in [`lib/core.sh`](lib/core.sh) holds the version. Nobody edits it by hand.
- After a green `ci` run on `main`, [`release.yml`](.github/workflows/release.yml) runs semantic-release: a `feat` or `fix` since the last tag publishes a release, [`set-version.sh`](.github/scripts/set-version.sh) stamps the constant, and the notes go into [`CHANGELOG.md`](CHANGELOG.md).

## Gaps against FAMILY.md

As of 2026-12-17:

- No screen records the medium and compact forms a narrower client draws yet.
- Power, power share, fan, encoder, decoder, throttle reason, performance state and top process work on Linux only, from `nvidia-smi` and `rocm-smi`: macOS has no source for them that the plugin reads.
- The macOS clock is a nominal value from a table keyed on the chip or the model, not a live reading.
- The tapes in [`screens/`](screens) are written and not recorded, so the stills and the hero GIF the README names do not exist until `make screens` runs on a Mac.
- A `#` in `@gpu_revamped_popup_command` reaches the popup's command as typed, where FAMILY.md has a popup's command carry none: the command is the person's own shell line, and rewriting its `#` would change what a quoted `#` means.
- The value `off` on an icon prints nothing here, as FAMILY.md states for a label; FAMILY.md does not state it for icons yet.
