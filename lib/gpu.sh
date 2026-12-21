#!/bin/sh

[ -n "${GPU_REVAMPED_GPU_LOADED:-}" ] && return 0
GPU_REVAMPED_GPU_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/state.sh
. "${REVAMPED_LIB:?}/state.sh"
# shellcheck source=SCRIPTDIR/../lib/platform.sh
. "${REVAMPED_LIB}/platform.sh"
# shellcheck source=SCRIPTDIR/../lib/command.sh
. "${REVAMPED_LIB}/command.sh"
# shellcheck source=SCRIPTDIR/../lib/notify.sh
. "${REVAMPED_LIB}/notify.sh"
# shellcheck source=SCRIPTDIR/../lib/cache.sh
. "${REVAMPED_LIB}/cache.sh"
# shellcheck source=SCRIPTDIR/../lib/publish.sh
. "${REVAMPED_LIB}/publish.sh"
# shellcheck source=SCRIPTDIR/../lib/ticker.sh
. "${REVAMPED_LIB}/ticker.sh"
# shellcheck source=SCRIPTDIR/../lib/readers.sh
. "${REVAMPED_LIB}/readers.sh"
# shellcheck source=SCRIPTDIR/../lib/render.sh
. "${REVAMPED_LIB}/render.sh"
# shellcheck source=SCRIPTDIR/../lib/plan.sh
. "${REVAMPED_LIB}/plan.sh"

gpu_revamped_wanted() {
  for gpu_revamped_wanted_name in "$@"; do
    case " ${GPU_REVAMPED_WANT} " in
    *" ${gpu_revamped_wanted_name} "*) return 0 ;;
    *) ;;
    esac
  done
  return 1
}

gpu_revamped_due() {
  gpu_revamped_due_ts="$1"
  shift
  gpu_revamped_wanted "$@" || return 1
  revamped_cache_is_number "${gpu_revamped_due_ts}" || return 0
  [ "$((GPU_REVAMPED_NOW - gpu_revamped_due_ts))" -gt "${GPU_REVAMPED_DETAIL}" ]
}

gpu_revamped_kept() {
  case " ${GPU_REVAMPED_DUE} " in
  *" $1 "*) return 0 ;;
  *) return 1 ;;
  esac
}

gpu_revamped_read_util() {
  GPU_REVAMPED_F_util="" GPU_REVAMPED_IOREG=""
  if revamped_is_macos; then
    gpu_revamped_probe ioreg -r -d 1 -w 0 -c IOAccelerator
    GPU_REVAMPED_IOREG="${GPU_REVAMPED_TEXT}"
    gpu_revamped_util_ioreg || :
  elif revamped_is_linux; then
    gpu_revamped_util_linux
  fi
  GPU_REVAMPED_F_gram="" GPU_REVAMPED_F_gram_used="" GPU_REVAMPED_F_gram_total=""
  if gpu_revamped_wanted gram_percentage gram_icon gram_fg_color gram_bg_color gram_used; then
    GPU_REVAMPED_DUE="${GPU_REVAMPED_DUE} gram"
    gpu_revamped_vram
  fi
}

gpu_revamped_gather() {
  gpu_revamped_read_util
  if gpu_revamped_due "${GPU_REVAMPED_S_temp_ts}" gpu_temp gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color; then
    GPU_REVAMPED_DUE="${GPU_REVAMPED_DUE} temp"
    gpu_revamped_read_temp
  fi
  if gpu_revamped_due "${GPU_REVAMPED_S_freq_ts}" gpu_freq; then
    GPU_REVAMPED_DUE="${GPU_REVAMPED_DUE} freq"
    gpu_revamped_read_freq
  fi
  if gpu_revamped_due "${GPU_REVAMPED_S_power_ts}" gpu_power gpu_power_pct; then
    GPU_REVAMPED_DUE="${GPU_REVAMPED_DUE} power"
    gpu_revamped_read_power
  fi
  if gpu_revamped_due "${GPU_REVAMPED_S_fan_ts}" gpu_fan; then
    GPU_REVAMPED_DUE="${GPU_REVAMPED_DUE} fan"
    gpu_revamped_read_fan
  fi
  gpu_revamped_gather_rest
}

gpu_revamped_gather_rest() {
  if gpu_revamped_due "${GPU_REVAMPED_S_codec_ts}" gpu_enc gpu_dec; then
    GPU_REVAMPED_DUE="${GPU_REVAMPED_DUE} codec"
    gpu_revamped_read_codec
  fi
  if gpu_revamped_due "${GPU_REVAMPED_S_throttle_ts}" gpu_throttle; then
    GPU_REVAMPED_DUE="${GPU_REVAMPED_DUE} throttle"
    gpu_revamped_read_throttle
  fi
  if gpu_revamped_due "${GPU_REVAMPED_S_pstate_ts}" gpu_pstate; then
    GPU_REVAMPED_DUE="${GPU_REVAMPED_DUE} pstate"
    gpu_revamped_read_pstate
  fi
  if gpu_revamped_due "${GPU_REVAMPED_S_top_process_ts}" gpu_top_process; then
    GPU_REVAMPED_DUE="${GPU_REVAMPED_DUE} top_process"
    gpu_revamped_read_top_process
  fi
}

gpu_revamped_history() {
  revamped_cache_is_number "${GPU_REVAMPED_F_util}" || return 0
  gpu_revamped_number "${GPU_REVAMPED_S_history_size}" "${GPU_REVAMPED_DEFAULT_HISTORY}"
  [ "${GPU_REVAMPED_NUMBER}" -gt 0 ] || GPU_REVAMPED_NUMBER="${GPU_REVAMPED_DEFAULT_HISTORY}"
  GPU_REVAMPED_HISTORY=$(awk -v list="${GPU_REVAMPED_S_util_history}" -v value="${GPU_REVAMPED_F_util}" -v max="${GPU_REVAMPED_NUMBER}" 'BEGIN { n = split(list " " value, a, " "); start = (n > max) ? n - max + 1 : 1; for (i = start; i <= n; i++) { out = out (out == "" ? "" : " ") a[i] } print out }') || return
  gpu_revamped_store util_history "${GPU_REVAMPED_HISTORY}"
}

gpu_revamped_keep_pairs() {
  if gpu_revamped_kept gram; then
    gpu_revamped_store gram "${GPU_REVAMPED_F_gram}" || return
    gpu_revamped_store gram_used "${GPU_REVAMPED_F_gram_used}" || return
    gpu_revamped_store gram_total "${GPU_REVAMPED_F_gram_total}" || return
  fi
  if gpu_revamped_kept temp; then
    gpu_revamped_store temp "${GPU_REVAMPED_F_temp}" || return
    gpu_revamped_store temp_ts "${GPU_REVAMPED_NOW}" || return
  fi
  if gpu_revamped_kept freq; then
    gpu_revamped_store freq "${GPU_REVAMPED_F_freq}" || return
    gpu_revamped_store freq_ts "${GPU_REVAMPED_NOW}" || return
  fi
  if gpu_revamped_kept power; then
    gpu_revamped_store power "${GPU_REVAMPED_F_power}" || return
    gpu_revamped_store power_pct "${GPU_REVAMPED_F_power_pct}" || return
    gpu_revamped_store power_ts "${GPU_REVAMPED_NOW}" || return
  fi
}

gpu_revamped_keep() {
  gpu_revamped_store util "${GPU_REVAMPED_F_util}" || return
  gpu_revamped_store util_ts "${GPU_REVAMPED_NOW}" || return
  gpu_revamped_history || return
  gpu_revamped_keep_pairs || return
  if gpu_revamped_kept fan; then
    gpu_revamped_store fan "${GPU_REVAMPED_F_fan}" || return
    gpu_revamped_store fan_ts "${GPU_REVAMPED_NOW}" || return
  fi
  if gpu_revamped_kept codec; then
    gpu_revamped_store enc "${GPU_REVAMPED_F_enc}" || return
    gpu_revamped_store dec "${GPU_REVAMPED_F_dec}" || return
    gpu_revamped_store codec_ts "${GPU_REVAMPED_NOW}" || return
  fi
  gpu_revamped_keep_rest
}

gpu_revamped_keep_rest() {
  if gpu_revamped_kept throttle; then
    gpu_revamped_store throttle "${GPU_REVAMPED_F_throttle}" || return
    gpu_revamped_store throttle_ts "${GPU_REVAMPED_NOW}" || return
  fi
  if gpu_revamped_kept pstate; then
    gpu_revamped_store pstate "${GPU_REVAMPED_F_pstate}" || return
    gpu_revamped_store pstate_ts "${GPU_REVAMPED_NOW}" || return
  fi
  if gpu_revamped_kept top_process; then
    gpu_revamped_store top_process "${GPU_REVAMPED_F_top_process}" || return
    gpu_revamped_store top_process_ts "${GPU_REVAMPED_NOW}" || return
  fi
}

gpu_revamped_alert() {
  [ "${GPU_REVAMPED_S_notify}" = 1 ] || return 0
  gpu_revamped_kept temp || return 0
  [ -n "${GPU_REVAMPED_S_temp}" ] || return 0
  gpu_revamped_value_heat icon
  case "${GPU_REVAMPED_TIER}:${GPU_REVAMPED_S_notified}" in
  high:1) return 0 ;;
  high:*)
    gpu_revamped_store notified 1 || return
    revamped_notify_send "GPU hot" "The GPU is at ${GPU_REVAMPED_S_temp%%.*}°C."
    ;;
  *:1) gpu_revamped_store notified 0 ;;
  *) return 0 ;;
  esac
}

gpu_revamped_sample() {
  gpu_revamped_number "${GPU_REVAMPED_S_detail_interval}" "${GPU_REVAMPED_DEFAULT_DETAIL}"
  GPU_REVAMPED_DETAIL="${GPU_REVAMPED_NUMBER}"
  GPU_REVAMPED_DUE=""
  gpu_revamped_gather || return
  gpu_revamped_keep || return
  gpu_revamped_alert
}

gpu_revamped_refresh() {
  GPU_REVAMPED_PLAN=""
  gpu_revamped_now
  gpu_revamped_sample || return
  GPU_REVAMPED_STORED=1
  gpu_revamped_send || GPU_REVAMPED_STORED=0
}

gpu_revamped_limit() {
  gpu_revamped_number "${GPU_REVAMPED_S_interval}" "${GPU_REVAMPED_DEFAULT_INTERVAL}"
  GPU_REVAMPED_LIMIT="${GPU_REVAMPED_NUMBER}"
}

gpu_revamped_stale() {
  revamped_cache_is_number "${GPU_REVAMPED_S_util_ts}" || return 0
  [ "$((GPU_REVAMPED_NOW - GPU_REVAMPED_S_util_ts))" -gt "${GPU_REVAMPED_LIMIT}" ]
}

gpu_revamped_locked() {
  [ "${GPU_REVAMPED_S_util_lock}" = 1 ] || return 1
  revamped_cache_is_number "${GPU_REVAMPED_S_util_lock_ts}" || return 1
  [ "$((GPU_REVAMPED_NOW - GPU_REVAMPED_S_util_lock_ts))" -lt "${REVAMPED_CACHE_MAX_RUN_DEFAULT}" ]
}

gpu_revamped_status() {
  case "${2:-}" in
  medium | compact) GPU_REVAMPED_FORM="$2" ;;
  *) GPU_REVAMPED_FORM=full ;;
  esac
  gpu_revamped_load || return
  gpu_revamped_now
  gpu_revamped_limit
  GPU_REVAMPED_WANT="${GPU_REVAMPED_S_published} $1"
  if gpu_revamped_stale && ! gpu_revamped_locked; then
    revamped_cache_refresh_if_stale util "${GPU_REVAMPED_LIMIT}" gpu_revamped_refresh || :
  fi
  gpu_revamped_show "$1"
}

gpu_revamped_publish_forms() {
  GPU_REVAMPED_FORM=full
  gpu_revamped_output "$1"
  revamped_publish_add "@gpu_revamped_out_$1" "${GPU_REVAMPED_OUT}"
  case " ${GPU_REVAMPED_SHORT} " in
  *" $1 "*) : ;;
  *) return 0 ;;
  esac
  for GPU_REVAMPED_FORM in medium compact; do
    gpu_revamped_output "$1"
    revamped_publish_add "@gpu_revamped_out_$1_${GPU_REVAMPED_FORM}" "${GPU_REVAMPED_OUT}"
  done
  GPU_REVAMPED_FORM=full
}

gpu_revamped_publish() {
  GPU_REVAMPED_WANT="${GPU_REVAMPED_S_published}"
  gpu_revamped_refresh
  [ "${GPU_REVAMPED_STORED}" = 1 ] || return 0
  gpu_revamped_publish_rest="${GPU_REVAMPED_S_published}"
  while [ -n "${gpu_revamped_publish_rest}" ]; do
    gpu_revamped_publish_metric="${gpu_revamped_publish_rest%% *}"
    gpu_revamped_publish_rest="${gpu_revamped_publish_rest#"${gpu_revamped_publish_metric}"}"
    gpu_revamped_publish_rest="${gpu_revamped_publish_rest# }"
    [ -n "${gpu_revamped_publish_metric}" ] || continue
    gpu_revamped_publish_forms "${gpu_revamped_publish_metric}"
  done
  revamped_publish_commit || :
}

gpu_revamped_tick() {
  gpu_revamped_load
  gpu_revamped_publish
}

gpu_revamped_daemon() {
  revamped_ticker_run gpu_revamped gpu_revamped_tick "$$" "${GPU_REVAMPED_DEFAULT_INTERVAL}"
}

gpu_revamped_monitor() {
  if [ -n "${GPU_REVAMPED_S_popup_command}" ]; then
    GPU_REVAMPED_MONITOR="${GPU_REVAMPED_S_popup_command}"
  elif revamped_has_command nvtop; then
    GPU_REVAMPED_MONITOR=nvtop
  elif revamped_has_command rocm-smi; then
    GPU_REVAMPED_MONITOR="watch -n 1 rocm-smi"
  elif revamped_has_command nvidia-smi; then
    GPU_REVAMPED_MONITOR="watch -n 1 nvidia-smi"
  elif revamped_has_command btop; then
    GPU_REVAMPED_MONITOR=btop
  else
    GPU_REVAMPED_MONITOR=top
  fi
}

gpu_revamped_popup_check() {
  GPU_REVAMPED_POPUP_OK=0
  ! gpu_revamped_version_ge "${GPU_REVAMPED_TMUX}" "${GPU_REVAMPED_POPUP_SINCE}" || GPU_REVAMPED_POPUP_OK=1
}

gpu_revamped_popup() {
  gpu_revamped_load || return
  gpu_revamped_version || return
  gpu_revamped_popup_check
  if [ "${GPU_REVAMPED_POPUP_OK}" != 1 ]; then
    tmux display-message "gpu-revamped: tmux 3.2+ is required for the GPU detail popup" 2>/dev/null || :
    return 0
  fi
  gpu_revamped_monitor
  gpu_revamped_popup_program="${GPU_REVAMPED_MONITOR%% *}"
  if ! revamped_has_command "${gpu_revamped_popup_program}"; then
    gpu_revamped_doubled "${gpu_revamped_popup_program}"
    tmux display-message "gpu-revamped: ${GPU_REVAMPED_DOUBLED} is not installed" 2>/dev/null || :
    return 0
  fi
  tmux display-popup -E -w "${GPU_REVAMPED_S_popup_width}" -h "${GPU_REVAMPED_S_popup_height}" "${GPU_REVAMPED_MONITOR}" 2>/dev/null || :
}
