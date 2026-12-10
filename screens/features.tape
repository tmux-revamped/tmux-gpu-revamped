Source common.tape
Output scratch.gif
Hide
Type "printf 2 >/Users/Shared/demo/phase; tmux -L revamped-screens attach -t demo"
Enter
Sleep 1.5s
Show
Sleep 3500ms
Hide
Ctrl+]
Sleep 300ms
Type@5ms "gpu-revamped card"
Enter
Show
Sleep 800ms
Type "gpu-revamped card"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 4s
Screenshot card.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "gpu-revamped refresh"
Enter
Show
Sleep 800ms
Type "gpu-revamped refresh"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot refresh.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "gpu-revamped status gpu_percentage"
Enter
Show
Sleep 800ms
Type "gpu-revamped status gpu_percentage"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 2s
Screenshot status-command.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 5s
Screenshot linux-figures.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_throttle} #{gpu_pstate} #{gpu_top_process}' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_throttle} #{gpu_pstate} #{gpu_top_process}' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 5s
Screenshot linux-state.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_fg_color}#{gpu_percentage}#[default] #{gpu_bg_color}#{gpu_icon}#[default] #{gpu_temp_icon}#{gpu_temp_fg_color}#{gpu_temp}#[default] #{gpu_temp_bg_color}x' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_fg_color}#{gpu_percentage}#[default] #{gpu_bg_color}#{gpu_icon}#[default] #{gpu_temp_icon}#{gpu_temp_fg_color}#{gpu_temp}#[default] #{gpu_temp_bg_color}x' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 5s
Screenshot load-tiers.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_medium_thresh 20"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_medium_thresh 20"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_high_thresh 60"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_high_thresh 60"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot thresholds.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_low_icon L"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_low_icon L"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_medium_icon M"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_medium_icon M"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_high_icon H"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_high_icon H"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot tier-icons.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_temp_medium_thresh 50"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_temp_medium_thresh 50"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_temp_high_thresh 75"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_temp_high_thresh 75"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_temp_low_icon cool"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_temp_low_icon cool"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_temp_medium_icon warm"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_temp_medium_icon warm"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_temp_high_icon hot"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_temp_high_icon hot"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_temp_low_bg_color '#[bg=#313244]'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_temp_low_bg_color '#[bg=#313244]'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_temp_medium_bg_color '#[bg=#45475a]'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_temp_medium_bg_color '#[bg=#45475a]'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_temp_high_bg_color '#[bg=#585b70]'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_temp_high_bg_color '#[bg=#585b70]'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot temp-tiers.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gram_percentage} #{gram_icon} #{gram_fg_color}#{gram_bg_color}mem#[default] #{gram_used}' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gram_percentage} #{gram_icon} #{gram_fg_color}#{gram_bg_color}mem#[default] #{gram_used}' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 5s
Screenshot memory.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_gram_medium_thresh 40"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_gram_medium_thresh 40"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_gram_high_thresh 70"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_gram_high_thresh 70"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_gram_low_icon g1"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_gram_low_icon g1"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_gram_medium_icon g2"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_gram_medium_icon g2"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_gram_high_icon g3"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_gram_high_icon g3"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_gram_low_bg_color '#[bg=#313244]'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_gram_low_bg_color '#[bg=#313244]'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_gram_abs_format '%s of %s'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_gram_abs_format '%s of %s'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot memory-tiers.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_temp} #{gpu_percentage} #{gram_used}' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_temp} #{gpu_percentage} #{gram_used}' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 2s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_temp_unit F"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_temp_unit F"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot unit.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_temp_format 'T %s'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_temp_format 'T %s'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot temp-format.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_percentage} #{gpu_freq} #{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_percentage} #{gpu_freq} #{gpu_power} #{gpu_power_pct} #{gpu_fan} #{gpu_enc} #{gpu_dec}' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_percentage_format 'G %s'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_percentage_format 'G %s'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_freq_format '%s MHz'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_freq_format '%s MHz'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_power_format '%s watts'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_power_format '%s watts'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_power_pct_format 'P%s'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_power_pct_format 'P%s'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_fan_format 'fan %s'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_fan_format 'fan %s'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_enc_format 'e%s'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_enc_format 'e%s'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_dec_format 'd%s'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_dec_format 'd%s'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 4s
Screenshot formats.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_throttle} #{gpu_pstate} #{gpu_top_process} #{gram_percentage}' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_throttle} #{gpu_pstate} #{gpu_top_process} #{gram_percentage}' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_throttle_format '<%s>'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_throttle_format '<%s>'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_pstate_format '[%s]'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_pstate_format '[%s]'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_top_process_format 'app %s'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_top_process_format 'app %s'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_gram_format 'mem %s'"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_gram_format 'mem %s'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 4s
Screenshot state-formats.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_icons nerd"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_icons nerd"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_percentage} #{gpu_temp} #{gpu_freq} #{gpu_graph} #{gpu_power} #{gpu_power_pct} #{gpu_fan}' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_percentage} #{gpu_temp} #{gpu_freq} #{gpu_graph} #{gpu_power} #{gpu_power_pct} #{gpu_fan}' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 5s
Screenshot nerd.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_enc} #{gpu_dec} #{gpu_throttle} #{gpu_pstate} #{gpu_top_process} #{gram_percentage} #{gram_used}' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_enc} #{gpu_dec} #{gpu_throttle} #{gpu_pstate} #{gpu_top_process} #{gram_percentage} #{gram_used}' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 5s
Screenshot nerd-more.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_percentage} #{gpu_temp} #{gpu_fan} #{gram_used}' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_percentage} #{gpu_temp} #{gpu_fan} #{gram_used}' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 2s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_percentage_label GPU"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_percentage_label GPU"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_fan_label off"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_fan_label off"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_temp_label ''"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_temp_label ''"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot labels.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_fixed_width on"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_fixed_width on"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot fixed.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_percentage_width 8"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_percentage_width 8"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot width.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Type "rm -f /Users/Shared/demo/phase"
Enter
Sleep 12s
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_percentage} #{gpu_graph}' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_percentage} #{gpu_graph}' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 2s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_graph_width 12"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_graph_width 12"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot graph-width.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_history_size 6"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_history_size 6"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 6s
Screenshot history.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Type "printf 2 >/Users/Shared/demo/phase"
Enter
Sleep 2s
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "printf Darwin >/Users/Shared/demo/system"
Enter
Show
Sleep 800ms
Type "printf Darwin >/Users/Shared/demo/system"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right '#{gpu_percentage} #{gpu_temp} #{gpu_freq} #{gram_used}' && gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{gpu_percentage} #{gpu_temp} #{gpu_freq} #{gram_used}' && gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 5s
Screenshot macos.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "gpu-revamped list"
Enter
Show
Sleep 800ms
Type "gpu-revamped list"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot list.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "gpu-revamped list --json"
Enter
Show
Sleep 800ms
Type "gpu-revamped list --json"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot json.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "gpu-revamped --interval 3 --icons nerd list"
Enter
Show
Sleep 800ms
Type "gpu-revamped --interval 3 --icons nerd list"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot flags.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "gpu-revamped --interval=oops list"
Enter
Show
Sleep 800ms
Type "gpu-revamped --interval=oops list"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 2s
Screenshot bad-value.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "gpu-revamped status frobnicate"
Enter
Show
Sleep 800ms
Type "gpu-revamped status frobnicate"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 2s
Screenshot bad-status.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "gpu-revamped popup"
Enter
Show
Sleep 800ms
Type "gpu-revamped popup"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot popup-command.png
Sleep 1s
Ctrl+C
Sleep 1500ms
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_popup_command glances"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_popup_command glances"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "prefix M-g"
Enter
Show
Ctrl+B
Escape
Type@1ms "g"
Sleep 1s
Screenshot popup-missing.png
Sleep 1s
Sleep 2500ms
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_popup_width 60%"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_popup_width 60%"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_popup_height 50%"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_popup_height 50%"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_popup_command nvtop"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_popup_command nvtop"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "prefix M-g"
Enter
Show
Ctrl+B
Escape
Type@1ms "g"
Sleep 3s
Screenshot popup-size.png
Sleep 1s
Ctrl+C
Sleep 1500ms
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_popup_key F8"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_popup_key F8"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "gpu-revamped apply"
Enter
Show
Sleep 800ms
Type "gpu-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3s
Screenshot apply.png
Sleep 1s
Hide
Type "clear"
Enter
Sleep 600ms
Show
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_interval 2"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_interval 2"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_detail_interval 10"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_detail_interval 10"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @gpu_revamped_fixed_width off"
Enter
Show
Sleep 800ms
Type "tmux set -g @gpu_revamped_fixed_width off"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 2s
Screenshot refresh-options.png
Sleep 1s
