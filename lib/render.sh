#!/bin/sh

[ -n "${GPU_REVAMPED_RENDER_LOADED:-}" ] && return 0
GPU_REVAMPED_RENDER_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/state.sh
. "${REVAMPED_LIB:?}/state.sh"
# shellcheck source=SCRIPTDIR/../lib/cache.sh
. "${REVAMPED_LIB}/cache.sh"
# shellcheck source=SCRIPTDIR/../lib/publish.sh
. "${REVAMPED_LIB}/publish.sh"

gpu_revamped_doubled() {
  gpu_revamped_doubled_rest="$1" gpu_revamped_doubled_hash='#' GPU_REVAMPED_DOUBLED=""
  while [ "${gpu_revamped_doubled_rest}" != "${gpu_revamped_doubled_rest#*"${gpu_revamped_doubled_hash}"}" ]; do
    GPU_REVAMPED_DOUBLED="${GPU_REVAMPED_DOUBLED}${gpu_revamped_doubled_rest%%"${gpu_revamped_doubled_hash}"*}${gpu_revamped_doubled_hash}${gpu_revamped_doubled_hash}"
    gpu_revamped_doubled_rest="${gpu_revamped_doubled_rest#*"${gpu_revamped_doubled_hash}"}"
  done
  GPU_REVAMPED_DOUBLED="${GPU_REVAMPED_DOUBLED}${gpu_revamped_doubled_rest}"
}

gpu_revamped_number() {
  GPU_REVAMPED_NUMBER="$1"
  revamped_cache_is_number "$1" || GPU_REVAMPED_NUMBER="$2"
}

gpu_revamped_level() {
  if [ "$1" -ge "$3" ]; then
    GPU_REVAMPED_TIER=high
  elif [ "$1" -ge "$2" ]; then
    GPU_REVAMPED_TIER=medium
  else
    GPU_REVAMPED_TIER=low
  fi
}

gpu_revamped_style() {
  case "$1${GPU_REVAMPED_TIER}_$2" in
  low_icon) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_low_icon}" ;;
  low_fg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_low_fg_color}" ;;
  low_bg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_low_bg_color}" ;;
  medium_icon) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_medium_icon}" ;;
  medium_fg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_medium_fg_color}" ;;
  medium_bg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_medium_bg_color}" ;;
  high_icon) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_high_icon}" ;;
  high_fg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_high_fg_color}" ;;
  high_bg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_high_bg_color}" ;;
  temp_low_icon) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_temp_low_icon}" ;;
  temp_low_fg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_temp_low_fg_color}" ;;
  temp_low_bg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_temp_low_bg_color}" ;;
  temp_medium_icon) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_temp_medium_icon}" ;;
  temp_medium_fg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_temp_medium_fg_color}" ;;
  temp_medium_bg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_temp_medium_bg_color}" ;;
  temp_high_icon) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_temp_high_icon}" ;;
  temp_high_fg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_temp_high_fg_color}" ;;
  temp_high_bg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_temp_high_bg_color}" ;;
  gram_low_icon) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_gram_low_icon}" ;;
  gram_low_fg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_gram_low_fg_color}" ;;
  gram_low_bg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_gram_low_bg_color}" ;;
  gram_medium_icon) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_gram_medium_icon}" ;;
  gram_medium_fg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_gram_medium_fg_color}" ;;
  gram_medium_bg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_gram_medium_bg_color}" ;;
  gram_high_icon) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_gram_high_icon}" ;;
  gram_high_fg_color) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_gram_high_fg_color}" ;;
  *) GPU_REVAMPED_OUT="${GPU_REVAMPED_S_gram_high_bg_color}" ;;
  esac
}

gpu_revamped_tiered() {
  GPU_REVAMPED_OUT=""
  [ -n "$3" ] || return 0
  gpu_revamped_tiered_figure="${3%%.*}"
  revamped_cache_is_number "${gpu_revamped_tiered_figure}" || gpu_revamped_tiered_figure=0
  gpu_revamped_number "$4" "$6"
  gpu_revamped_tiered_medium="${GPU_REVAMPED_NUMBER}"
  gpu_revamped_number "$5" "$7"
  gpu_revamped_level "${gpu_revamped_tiered_figure}" "${gpu_revamped_tiered_medium}" "${GPU_REVAMPED_NUMBER}"
  gpu_revamped_style "$1" "$2"
}

gpu_revamped_value_load() {
  gpu_revamped_tiered '' "$1" "${GPU_REVAMPED_S_util}" "${GPU_REVAMPED_S_medium_thresh}" "${GPU_REVAMPED_S_high_thresh}" "${GPU_REVAMPED_DEFAULT_MEDIUM}" "${GPU_REVAMPED_DEFAULT_HIGH}"
}

gpu_revamped_value_heat() {
  gpu_revamped_tiered temp_ "$1" "${GPU_REVAMPED_S_temp}" "${GPU_REVAMPED_S_temp_medium_thresh}" "${GPU_REVAMPED_S_temp_high_thresh}" "${GPU_REVAMPED_DEFAULT_TEMP_MEDIUM}" "${GPU_REVAMPED_DEFAULT_TEMP_HIGH}"
}

gpu_revamped_value_memory() {
  gpu_revamped_tiered gram_ "$1" "${GPU_REVAMPED_S_gram}" "${GPU_REVAMPED_S_gram_medium_thresh}" "${GPU_REVAMPED_S_gram_high_thresh}" "${GPU_REVAMPED_DEFAULT_GRAM_MEDIUM}" "${GPU_REVAMPED_DEFAULT_GRAM_HIGH}"
}

gpu_revamped_value_shaped() {
  GPU_REVAMPED_OUT=""
  [ -n "$2" ] || return 0
  GPU_REVAMPED_OUT=$(revamped_publish_format "$1" "$2")
}

gpu_revamped_value_temp() {
  GPU_REVAMPED_OUT=""
  [ -n "${GPU_REVAMPED_S_temp}" ] || return 0
  gpu_revamped_value_temp_shown="${GPU_REVAMPED_S_temp}"
  if [ "${GPU_REVAMPED_S_temp_unit}" = F ] && revamped_cache_is_number "${GPU_REVAMPED_S_temp}"; then
    gpu_revamped_value_temp_shown=$(LC_ALL=C awk -v c="${GPU_REVAMPED_S_temp}" 'BEGIN { printf "%.0f", (c * 9 / 5) + 32 }')
  fi
  gpu_revamped_value_temp_format="${GPU_REVAMPED_S_temp_format:-%s°${GPU_REVAMPED_S_temp_unit}}"
  GPU_REVAMPED_OUT=$(revamped_publish_format "${gpu_revamped_value_temp_format}" "${gpu_revamped_value_temp_shown}")
}

gpu_revamped_value_freq() {
  GPU_REVAMPED_OUT=""
  [ "${GPU_REVAMPED_S_freq}" != 0 ] || return 0
  gpu_revamped_value_shaped "${GPU_REVAMPED_S_freq_format}" "${GPU_REVAMPED_S_freq}"
}

gpu_revamped_mib_human() {
  LC_ALL=C awk -v m="$1" 'BEGIN { g = m / 1024; if (g >= 10) printf "%.0fG", g; else printf "%.1fG", g }'
}

gpu_revamped_value_gram_used() {
  GPU_REVAMPED_OUT=""
  revamped_cache_is_number "${GPU_REVAMPED_S_gram_used}" && revamped_cache_is_number "${GPU_REVAMPED_S_gram_total}" || return 0
  [ "${GPU_REVAMPED_S_gram_total}" -gt 0 ] || return 0
  gpu_revamped_value_gram_used_first=$(gpu_revamped_mib_human "${GPU_REVAMPED_S_gram_used}")
  gpu_revamped_value_gram_used_second=$(gpu_revamped_mib_human "${GPU_REVAMPED_S_gram_total}")
  GPU_REVAMPED_OUT=$(revamped_publish_format "${GPU_REVAMPED_S_gram_abs_format}" "${gpu_revamped_value_gram_used_first}" "${gpu_revamped_value_gram_used_second}")
}

gpu_revamped_value_top() {
  GPU_REVAMPED_OUT=""
  [ -n "${GPU_REVAMPED_S_top_process}" ] || return 0
  gpu_revamped_doubled "${GPU_REVAMPED_S_top_process}"
  GPU_REVAMPED_OUT=$(revamped_publish_format "${GPU_REVAMPED_S_top_process_format}" "${GPU_REVAMPED_DOUBLED}")
}

gpu_revamped_value_graph() {
  GPU_REVAMPED_OUT=""
  gpu_revamped_graph_rest="${GPU_REVAMPED_S_util_history}" gpu_revamped_graph_bytes=""
  while [ -n "${gpu_revamped_graph_rest}" ]; do
    gpu_revamped_graph_item="${gpu_revamped_graph_rest%% *}"
    gpu_revamped_graph_rest="${gpu_revamped_graph_rest#"${gpu_revamped_graph_item}"}"
    gpu_revamped_graph_rest="${gpu_revamped_graph_rest# }"
    revamped_cache_is_number "${gpu_revamped_graph_item}" || continue
    gpu_revamped_graph_figure="${gpu_revamped_graph_item#"${gpu_revamped_graph_item%%[!0]*}"}"
    gpu_revamped_graph_figure="${gpu_revamped_graph_figure:-0}"
    [ "${#gpu_revamped_graph_figure}" -le 3 ] || gpu_revamped_graph_figure=100
    [ "${gpu_revamped_graph_figure}" -le 100 ] || gpu_revamped_graph_figure=100
    set -- 201 202 203 204 205 206 207 210
    shift $((gpu_revamped_graph_figure * 7 / 100))
    gpu_revamped_graph_bytes="${gpu_revamped_graph_bytes}\\0342\\0226\\0$1"
  done
  [ -n "${gpu_revamped_graph_bytes}" ] || return 0
  GPU_REVAMPED_OUT=$(printf '%b' "${gpu_revamped_graph_bytes}")
}

gpu_revamped_off() {
  [ "${GPU_REVAMPED_OUT}" != off ] || GPU_REVAMPED_OUT=""
}

gpu_revamped_value() {
  case "$1" in
  gpu_percentage) gpu_revamped_value_shaped "${GPU_REVAMPED_S_percentage_format}" "${GPU_REVAMPED_S_util}" ;;
  gpu_icon)
    gpu_revamped_value_load icon
    gpu_revamped_off
    ;;
  gpu_fg_color) gpu_revamped_value_load fg_color ;;
  gpu_bg_color) gpu_revamped_value_load bg_color ;;
  gpu_graph) gpu_revamped_value_graph ;;
  gpu_temp) gpu_revamped_value_temp ;;
  gpu_temp_icon)
    gpu_revamped_value_heat icon
    gpu_revamped_off
    ;;
  gpu_temp_fg_color) gpu_revamped_value_heat fg_color ;;
  gpu_temp_bg_color) gpu_revamped_value_heat bg_color ;;
  gpu_freq) gpu_revamped_value_freq ;;
  gpu_power) gpu_revamped_value_shaped "${GPU_REVAMPED_S_power_format}" "${GPU_REVAMPED_S_power}" ;;
  gpu_power_pct) gpu_revamped_value_shaped "${GPU_REVAMPED_S_power_pct_format}" "${GPU_REVAMPED_S_power_pct}" ;;
  gpu_fan) gpu_revamped_value_shaped "${GPU_REVAMPED_S_fan_format}" "${GPU_REVAMPED_S_fan}" ;;
  gpu_enc) gpu_revamped_value_shaped "${GPU_REVAMPED_S_enc_format}" "${GPU_REVAMPED_S_enc}" ;;
  gpu_dec) gpu_revamped_value_shaped "${GPU_REVAMPED_S_dec_format}" "${GPU_REVAMPED_S_dec}" ;;
  gpu_throttle) gpu_revamped_value_shaped "${GPU_REVAMPED_S_throttle_format}" "${GPU_REVAMPED_S_throttle}" ;;
  gpu_pstate) gpu_revamped_value_shaped "${GPU_REVAMPED_S_pstate_format}" "${GPU_REVAMPED_S_pstate}" ;;
  gpu_top_process) gpu_revamped_value_top ;;
  gram_percentage) gpu_revamped_value_shaped "${GPU_REVAMPED_S_gram_format}" "${GPU_REVAMPED_S_gram}" ;;
  gram_icon)
    gpu_revamped_value_memory icon
    gpu_revamped_off
    ;;
  gram_fg_color) gpu_revamped_value_memory fg_color ;;
  gram_bg_color) gpu_revamped_value_memory bg_color ;;
  gram_used) gpu_revamped_value_gram_used ;;
  *) GPU_REVAMPED_OUT="" ;;
  esac
}

gpu_revamped_own_text() {
  case "$1" in
  percentage) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_percentage_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_percentage_width}" ;;
  temp) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_temp_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_temp_width}" ;;
  freq) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_freq_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_freq_width}" ;;
  graph) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_graph_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_graph_width}" ;;
  power) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_power_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_power_width}" ;;
  power_pct) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_power_pct_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_power_pct_width}" ;;
  fan) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_fan_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_fan_width}" ;;
  enc) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_enc_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_enc_width}" ;;
  dec) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_dec_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_dec_width}" ;;
  throttle) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_throttle_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_throttle_width}" ;;
  pstate) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_pstate_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_pstate_width}" ;;
  top_process) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_top_process_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_top_process_width}" ;;
  gram_percentage) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_gram_percentage_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_gram_percentage_width}" ;;
  *) GPU_REVAMPED_LABEL="${GPU_REVAMPED_S_gram_used_label}" GPU_REVAMPED_WIDTH="${GPU_REVAMPED_S_gram_used_width}" ;;
  esac
}

gpu_revamped_own() {
  GPU_REVAMPED_NATURAL=0
  gpu_revamped_own_key="${1#gpu_}"
  gpu_revamped_own_text "${gpu_revamped_own_key}"
  case "${gpu_revamped_own_key}" in
  percentage) GPU_REVAMPED_GLYPH='\0363\0260\0242\0256' GPU_REVAMPED_NATURAL=4 ;;
  temp) GPU_REVAMPED_GLYPH='\0363\0260\0224\0217' GPU_REVAMPED_NATURAL=5 ;;
  freq) GPU_REVAMPED_GLYPH='\0363\0260\0223\0205' ;;
  graph) GPU_REVAMPED_GLYPH='\0363\0260\0236\0261' ;;
  power) GPU_REVAMPED_GLYPH='\0363\0260\0211\0201' ;;
  power_pct) GPU_REVAMPED_GLYPH='\0363\0260\0211\0201' GPU_REVAMPED_NATURAL=4 ;;
  fan) GPU_REVAMPED_GLYPH='\0363\0260\0210\0220' GPU_REVAMPED_NATURAL=4 ;;
  enc) GPU_REVAMPED_GLYPH='\0363\0260\0225\0247' GPU_REVAMPED_NATURAL=4 ;;
  dec) GPU_REVAMPED_GLYPH='\0363\0260\0225\0247' GPU_REVAMPED_NATURAL=4 ;;
  throttle) GPU_REVAMPED_GLYPH='\0363\0260\0200\0251' ;;
  pstate) GPU_REVAMPED_GLYPH='\0363\0260\0230\0256' ;;
  top_process) GPU_REVAMPED_GLYPH='\0363\0260\0243\0206' ;;
  gram_percentage) GPU_REVAMPED_GLYPH='\0363\0260\0215\0233' GPU_REVAMPED_NATURAL=4 ;;
  *) GPU_REVAMPED_GLYPH='\0363\0260\0215\0233' ;;
  esac
}

gpu_revamped_pad() {
  if ! revamped_cache_is_number "${GPU_REVAMPED_WIDTH}"; then
    GPU_REVAMPED_WIDTH=0
    [ "${GPU_REVAMPED_S_fixed_width}" != on ] || GPU_REVAMPED_WIDTH="${GPU_REVAMPED_NATURAL}"
  fi
  [ "${GPU_REVAMPED_WIDTH}" -gt 0 ] || return 0
  revamped_publish_count "${GPU_REVAMPED_OUT}"
  [ "${revamped_publish_count_out}" -lt "${GPU_REVAMPED_WIDTH}" ] || return 0
  gpu_revamped_pad_gap=$(printf "%$((GPU_REVAMPED_WIDTH - revamped_publish_count_out))s" '')
  GPU_REVAMPED_OUT="${gpu_revamped_pad_gap}${GPU_REVAMPED_OUT}"
}

gpu_revamped_label() {
  if [ "${GPU_REVAMPED_LABEL}" = off ]; then
    GPU_REVAMPED_LABEL=""
    return 0
  fi
  [ -z "${GPU_REVAMPED_LABEL}" ] || return 0
  [ "${GPU_REVAMPED_S_icons}" = nerd ] || return 0
  GPU_REVAMPED_LABEL=$(printf '%b' "${GPU_REVAMPED_GLYPH}")
}

gpu_revamped_clip() {
  GPU_REVAMPED_CLIP="$1"
  while [ "${#GPU_REVAMPED_CLIP}" -gt "$2" ]; do
    GPU_REVAMPED_CLIP="${GPU_REVAMPED_CLIP%?}"
  done
}

gpu_revamped_drop_first() {
  gpu_revamped_drop_first_item="${GPU_REVAMPED_TRIM%% *}"
  GPU_REVAMPED_TRIM="${GPU_REVAMPED_TRIM#"${gpu_revamped_drop_first_item}"}"
  GPU_REVAMPED_TRIM="${GPU_REVAMPED_TRIM# }"
}

gpu_revamped_clip_history() {
  GPU_REVAMPED_TRIM="${GPU_REVAMPED_S_util_history}"
  gpu_revamped_clip_history_count=0
  while [ -n "${GPU_REVAMPED_TRIM}" ]; do
    gpu_revamped_drop_first
    gpu_revamped_clip_history_count=$((gpu_revamped_clip_history_count + 1))
  done
  GPU_REVAMPED_TRIM="${GPU_REVAMPED_S_util_history}"
  while [ "${gpu_revamped_clip_history_count}" -gt "${GPU_REVAMPED_COMPACT_GRAPH}" ]; do
    gpu_revamped_drop_first
    gpu_revamped_clip_history_count=$((gpu_revamped_clip_history_count - 1))
  done
  GPU_REVAMPED_S_util_history="${GPU_REVAMPED_TRIM}"
}

gpu_revamped_compact_value() {
  gpu_revamped_compact_keep_history="${GPU_REVAMPED_S_util_history}"
  gpu_revamped_compact_keep_process="${GPU_REVAMPED_S_top_process}"
  gpu_revamped_compact_keep_throttle="${GPU_REVAMPED_S_throttle}"
  gpu_revamped_clip_history
  gpu_revamped_clip "${GPU_REVAMPED_S_top_process}" "${GPU_REVAMPED_COMPACT_PROCESS}"
  GPU_REVAMPED_S_top_process="${GPU_REVAMPED_CLIP}"
  gpu_revamped_clip "${GPU_REVAMPED_S_throttle}" "${GPU_REVAMPED_COMPACT_REASON}"
  GPU_REVAMPED_S_throttle="${GPU_REVAMPED_CLIP}"
  gpu_revamped_value "$1"
  gpu_revamped_compact_status=$?
  GPU_REVAMPED_S_util_history="${gpu_revamped_compact_keep_history}"
  GPU_REVAMPED_S_top_process="${gpu_revamped_compact_keep_process}"
  GPU_REVAMPED_S_throttle="${gpu_revamped_compact_keep_throttle}"
  return "${gpu_revamped_compact_status}"
}

gpu_revamped_compact_unit() {
  case "$1" in
  gpu_temp)
    case "${GPU_REVAMPED_OUT}" in
    *°C | *°F) GPU_REVAMPED_OUT="${GPU_REVAMPED_OUT%?}" ;;
    *) : ;;
    esac
    ;;
  gpu_freq) GPU_REVAMPED_OUT="${GPU_REVAMPED_OUT%Hz}" ;;
  gpu_power)
    case "${GPU_REVAMPED_OUT}" in
    *.*W) GPU_REVAMPED_OUT="${GPU_REVAMPED_OUT%%.*}W" ;;
    *) : ;;
    esac
    ;;
  gram_used) GPU_REVAMPED_OUT="${GPU_REVAMPED_OUT%% / *}" ;;
  *) : ;;
  esac
}

gpu_revamped_output() {
  if [ "${GPU_REVAMPED_FORM}" = compact ]; then
    gpu_revamped_compact_value "$1" || return
    gpu_revamped_compact_unit "$1"
    return 0
  fi
  gpu_revamped_value "$1" || return
  [ -n "${GPU_REVAMPED_OUT}" ] || return 0
  [ "${GPU_REVAMPED_FORM}" != medium ] || return 0
  case " ${GPU_REVAMPED_LABELLED} " in
  *" ${1#gpu_} "*) gpu_revamped_own "$1" ;;
  *) return 0 ;;
  esac
  gpu_revamped_pad
  gpu_revamped_label
  [ -z "${GPU_REVAMPED_LABEL}" ] || GPU_REVAMPED_OUT="${GPU_REVAMPED_LABEL} ${GPU_REVAMPED_OUT}"
}

gpu_revamped_show() {
  gpu_revamped_output "$1" || return
  [ -z "${GPU_REVAMPED_OUT}" ] || printf '%s\n' "${GPU_REVAMPED_OUT}"
}
