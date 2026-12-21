# shellcheck shell=bash

_gpu_revamped_reply() {
  local words
  words=$(compgen "$@") || :
  IFS=$'\n' read -r -d '' -a COMPREPLY <<<"${words}" || :
}

_gpu_revamped() {
  local cur prev
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD - 1]}"

  case "${prev}" in
  --theme)
    _gpu_revamped_reply -W "kodougu catppuccin-mocha catppuccin-latte dracula nord gruvbox tokyo-night mono" -- "${cur}" || :
    return
    ;;
  status)
    _gpu_revamped_reply -W "gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_graph gpu_temp gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color gpu_freq gpu_power gpu_power_pct gpu_fan gpu_enc gpu_dec gpu_throttle gpu_pstate gpu_top_process gram_percentage gram_icon gram_fg_color gram_bg_color gram_used" -- "${cur}" || :
    return
    ;;
  --render)
    _gpu_revamped_reply -W "jobs options" -- "${cur}" || :
    return
    ;;
  --notify)
    _gpu_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --temp-unit)
    _gpu_revamped_reply -W "C F" -- "${cur}" || :
    return
    ;;
  --icons)
    _gpu_revamped_reply -W "ascii nerd" -- "${cur}" || :
    return
    ;;
  --fixed-width)
    _gpu_revamped_reply -W "on off" -- "${cur}" || :
    return
    ;;
  --popup-key | --popup-width | --popup-height | --popup-command | --medium | --compact | --interval | --detail-interval | --history-size | --medium-thresh | --high-thresh | --temp-medium-thresh | --temp-high-thresh | --gram-medium-thresh | --gram-high-thresh | --low-icon | --medium-icon | --high-icon | --temp-low-icon | --temp-medium-icon | --temp-high-icon | --gram-low-icon | --gram-medium-icon | --gram-high-icon | --low-fg-color | --medium-fg-color | --high-fg-color | --low-bg-color | --medium-bg-color | --high-bg-color | --temp-low-fg-color | --temp-medium-fg-color | --temp-high-fg-color | --temp-low-bg-color | --temp-medium-bg-color | --temp-high-bg-color | --gram-low-fg-color | --gram-medium-fg-color | --gram-high-fg-color | --gram-low-bg-color | --gram-medium-bg-color | --gram-high-bg-color | --percentage-format | --temp-format | --freq-format | --power-format | --power-pct-format | --fan-format | --enc-format | --dec-format | --throttle-format | --pstate-format | --top-process-format | --gram-format | --gram-abs-format | --percentage-label | --temp-label | --freq-label | --graph-label | --power-label | --power-pct-label | --fan-label | --enc-label | --dec-label | --throttle-label | --pstate-label | --top-process-label | --gram-percentage-label | --gram-used-label | --percentage-width | --temp-width | --freq-width | --graph-width | --power-width | --power-pct-width | --fan-width | --enc-width | --dec-width | --throttle-width | --pstate-width | --top-process-width | --gram-percentage-width | --gram-used-width)
    return
    ;;
  *) ;;
  esac

  _gpu_revamped_reply -W "apply list status refresh card popup daemon doctor version help --json --theme --popup-key --popup-width --popup-height --popup-command --interval --detail-interval --history-size --render --medium --compact --medium-thresh --high-thresh --temp-medium-thresh --temp-high-thresh --gram-medium-thresh --gram-high-thresh --low-icon --medium-icon --high-icon --temp-low-icon --temp-medium-icon --temp-high-icon --gram-low-icon --gram-medium-icon --gram-high-icon --low-fg-color --medium-fg-color --high-fg-color --low-bg-color --medium-bg-color --high-bg-color --temp-low-fg-color --temp-medium-fg-color --temp-high-fg-color --temp-low-bg-color --temp-medium-bg-color --temp-high-bg-color --gram-low-fg-color --gram-medium-fg-color --gram-high-fg-color --gram-low-bg-color --gram-medium-bg-color --gram-high-bg-color --temp-unit --notify --percentage-format --temp-format --freq-format --power-format --power-pct-format --fan-format --enc-format --dec-format --throttle-format --pstate-format --top-process-format --gram-format --gram-abs-format --icons --fixed-width --percentage-label --temp-label --freq-label --graph-label --power-label --power-pct-label --fan-label --enc-label --dec-label --throttle-label --pstate-label --top-process-label --gram-percentage-label --gram-used-label --percentage-width --temp-width --freq-width --graph-width --power-width --power-pct-width --fan-width --enc-width --dec-width --throttle-width --pstate-width --top-process-width --gram-percentage-width --gram-used-width" -- "${cur}" || :
}

complete -F _gpu_revamped gpu-revamped
