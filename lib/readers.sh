#!/bin/sh

[ -n "${GPU_REVAMPED_READERS_LOADED:-}" ] && return 0
GPU_REVAMPED_READERS_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/state.sh
. "${REVAMPED_LIB:?}/state.sh"
# shellcheck source=SCRIPTDIR/../lib/platform.sh
. "${REVAMPED_LIB}/platform.sh"
# shellcheck source=SCRIPTDIR/../lib/command.sh
. "${REVAMPED_LIB}/command.sh"
# shellcheck source=SCRIPTDIR/../lib/cache.sh
. "${REVAMPED_LIB}/cache.sh"
# shellcheck source=SCRIPTDIR/../lib/publish.sh
. "${REVAMPED_LIB}/publish.sh"

gpu_revamped_probe() {
  GPU_REVAMPED_TEXT=$({ "$@" 2>/dev/null || :; } | tr -d '\000') || GPU_REVAMPED_TEXT=""
}

gpu_revamped_first() {
  GPU_REVAMPED_LINE=""
  IFS= read -r GPU_REVAMPED_LINE <<EOF
$1
EOF
}

gpu_revamped_squeeze() {
  gpu_revamped_squeeze_out="$1"
  while :; do
    case "${gpu_revamped_squeeze_out}" in
    *" "*) gpu_revamped_squeeze_out="${gpu_revamped_squeeze_out%%" "*}${gpu_revamped_squeeze_out#*" "}" ;;
    *) break ;;
    esac
  done
}

gpu_revamped_split() {
  revamped_publish_replace ',' ' ' "$1"
  GPU_REVAMPED_A="" GPU_REVAMPED_B=""
  read -r GPU_REVAMPED_A GPU_REVAMPED_B _ <<EOF
${revamped_publish_replace_out}
EOF
}

gpu_revamped_decimal() {
  case "$1" in
  '' | *[!0-9.]* | .* | *.*.*) return 1 ;;
  *) return 0 ;;
  esac
}

gpu_revamped_slurp() {
  GPU_REVAMPED_LINE=""
  [ -r "$1" ] || return 1
  read -r GPU_REVAMPED_LINE 2>/dev/null <"$1"
}

gpu_revamped_take() {
  gpu_revamped_slurp "$1" || return 1
  revamped_cache_is_number "${GPU_REVAMPED_LINE}" || return 1
  GPU_REVAMPED_NUMBER="${GPU_REVAMPED_LINE}"
  [ "$2" -gt 1 ] || return 0
  gpu_revamped_take_value="${GPU_REVAMPED_LINE#"${GPU_REVAMPED_LINE%%[!0]*}"}"
  GPU_REVAMPED_NUMBER=$((${gpu_revamped_take_value:-0} / $2))
}

gpu_revamped_mib() {
  GPU_REVAMPED_NUMBER=""
  revamped_cache_is_number "$1" || return 1
  gpu_revamped_mib_value="${1#"${1%%[!0]*}"}"
  GPU_REVAMPED_NUMBER=$((${gpu_revamped_mib_value:-0} / 1048576))
}

gpu_revamped_pair() {
  GPU_REVAMPED_PAIR=""
  revamped_cache_is_number "$1" && revamped_cache_is_number "$2" || return 1
  [ "$2" -gt 0 ] || return 1
  GPU_REVAMPED_PAIR="$1 $2"
}

gpu_revamped_nvidia() {
  gpu_revamped_probe nvidia-smi --query-gpu="$1" --format="$2"
  gpu_revamped_first "${GPU_REVAMPED_TEXT}"
}

gpu_revamped_nvidia_number() {
  gpu_revamped_nvidia "$1" csv,noheader,nounits
  gpu_revamped_squeeze "${GPU_REVAMPED_LINE}"
  revamped_cache_is_number "${gpu_revamped_squeeze_out}" || return 1
  GPU_REVAMPED_NUMBER="${gpu_revamped_squeeze_out}"
}

gpu_revamped_sys_busy() {
  for gpu_revamped_sys_file in "${GPU_REVAMPED_SYS}"/class/drm/card[0-9]*/device/gpu_busy_percent; do
    gpu_revamped_take "${gpu_revamped_sys_file}" 1 && return 0
  done
  return 1
}

gpu_revamped_sys_temp() {
  for gpu_revamped_sys_file in "${GPU_REVAMPED_SYS}"/class/drm/card[0-9]*/device/hwmon/hwmon*/temp1_input; do
    gpu_revamped_take "${gpu_revamped_sys_file}" 1000 && return 0
  done
  return 1
}

gpu_revamped_sys_freq() {
  for gpu_revamped_sys_file in "${GPU_REVAMPED_SYS}"/class/drm/card[0-9]*/gt_cur_freq_mhz; do
    gpu_revamped_take "${gpu_revamped_sys_file}" 1 && return 0
  done
  return 1
}

gpu_revamped_sys_vram_used() {
  for gpu_revamped_sys_file in "${GPU_REVAMPED_SYS}"/class/drm/card[0-9]*/device/mem_info_vram_used; do
    gpu_revamped_take "${gpu_revamped_sys_file}" 1 && return 0
  done
  return 1
}

gpu_revamped_sys_vram_total() {
  for gpu_revamped_sys_file in "${GPU_REVAMPED_SYS}"/class/drm/card[0-9]*/device/mem_info_vram_total; do
    gpu_revamped_take "${gpu_revamped_sys_file}" 1 && return 0
  done
  return 1
}

gpu_revamped_ioreg_max() {
  printf '%s\n' "${GPU_REVAMPED_IOREG}" | LC_ALL=C awk -v key="$1" '
    {
      line = $0
      while (match(line, key "=[0-9]+")) {
        text = substr(line, RSTART, RLENGTH)
        sub(/.*=/, "", text)
        if (!found || text + 0 > best + 0) { best = text; found = 1 }
        line = substr(line, RSTART + RLENGTH)
      }
    }
    END { if (found) { printf "%.0f\n", best } }
  '
}

gpu_revamped_util_ioreg() {
  gpu_revamped_util_ioreg_value=$(gpu_revamped_ioreg_max '"[A-Za-z]* Utilization %"') || return 1
  revamped_cache_is_number "${gpu_revamped_util_ioreg_value}" || return 1
  [ "${gpu_revamped_util_ioreg_value}" -le 100 ] || gpu_revamped_util_ioreg_value=100
  GPU_REVAMPED_F_util="${gpu_revamped_util_ioreg_value}"
}

gpu_revamped_util_linux() {
  if revamped_has_command nvidia-smi && gpu_revamped_nvidia_number utilization.gpu; then
    GPU_REVAMPED_F_util="${GPU_REVAMPED_NUMBER}"
    return 0
  fi
  if gpu_revamped_sys_busy; then
    GPU_REVAMPED_F_util="${GPU_REVAMPED_NUMBER}"
    return 0
  fi
  revamped_has_command rocm-smi || return 0
  gpu_revamped_probe rocm-smi -u
  gpu_revamped_util_rocm_value=$(printf '%s\n' "${GPU_REVAMPED_TEXT}" | awk '/GPU use/ {gsub(/%/, ""); print $NF; exit}')
  ! revamped_cache_is_number "${gpu_revamped_util_rocm_value}" || GPU_REVAMPED_F_util="${gpu_revamped_util_rocm_value}"
}

gpu_revamped_vram_nvidia() {
  gpu_revamped_nvidia memory.used,memory.total csv,noheader,nounits
  gpu_revamped_split "${GPU_REVAMPED_LINE}"
  gpu_revamped_pair "${GPU_REVAMPED_A}" "${GPU_REVAMPED_B}"
}

gpu_revamped_vram_sys() {
  gpu_revamped_sys_vram_used || return 1
  gpu_revamped_vram_sys_used="${GPU_REVAMPED_NUMBER}"
  gpu_revamped_sys_vram_total || return 1
  gpu_revamped_vram_sys_total="${GPU_REVAMPED_NUMBER}"
  gpu_revamped_mib "${gpu_revamped_vram_sys_used}" || return 1
  gpu_revamped_vram_sys_used="${GPU_REVAMPED_NUMBER}"
  gpu_revamped_mib "${gpu_revamped_vram_sys_total}" || return 1
  gpu_revamped_pair "${gpu_revamped_vram_sys_used}" "${GPU_REVAMPED_NUMBER}"
}

gpu_revamped_rocm_field() {
  printf '%s\n' "${GPU_REVAMPED_TEXT}" | awk -v key="$1" 'index($0, key) { gsub(/[^0-9]/, "", $NF); print $NF; exit }'
}

gpu_revamped_vram_rocm() {
  gpu_revamped_probe rocm-smi --showmeminfo vram
  gpu_revamped_vram_rocm_total=$(gpu_revamped_rocm_field "VRAM Total Memory")
  gpu_revamped_vram_rocm_used=$(gpu_revamped_rocm_field "VRAM Total Used Memory")
  gpu_revamped_mib "${gpu_revamped_vram_rocm_used}" || return 1
  gpu_revamped_vram_rocm_mib="${GPU_REVAMPED_NUMBER}"
  gpu_revamped_mib "${gpu_revamped_vram_rocm_total}" || return 1
  gpu_revamped_pair "${gpu_revamped_vram_rocm_mib}" "${GPU_REVAMPED_NUMBER}"
}

gpu_revamped_vram_mac() {
  gpu_revamped_vram_mac_bytes=$(gpu_revamped_ioreg_max '"In use system memory"') || return 1
  gpu_revamped_mib "${gpu_revamped_vram_mac_bytes}" || return 1
  gpu_revamped_vram_mac_used="${GPU_REVAMPED_NUMBER}"
  gpu_revamped_probe sysctl -n hw.memsize
  gpu_revamped_first "${GPU_REVAMPED_TEXT}"
  gpu_revamped_mib "${GPU_REVAMPED_LINE}" || return 1
  gpu_revamped_pair "${gpu_revamped_vram_mac_used}" "${GPU_REVAMPED_NUMBER}"
}

gpu_revamped_vram_linux() {
  if revamped_has_command nvidia-smi && gpu_revamped_vram_nvidia; then
    return 0
  fi
  gpu_revamped_vram_sys && return 0
  revamped_has_command rocm-smi || return 1
  gpu_revamped_vram_rocm
}

gpu_revamped_vram() {
  GPU_REVAMPED_PAIR=""
  if revamped_is_macos; then
    gpu_revamped_vram_mac || :
  elif revamped_is_linux; then
    gpu_revamped_vram_linux || :
  fi
  GPU_REVAMPED_F_gram="" GPU_REVAMPED_F_gram_used="" GPU_REVAMPED_F_gram_total=""
  [ -n "${GPU_REVAMPED_PAIR}" ] || return 0
  GPU_REVAMPED_F_gram_used="${GPU_REVAMPED_PAIR% *}"
  GPU_REVAMPED_F_gram_total="${GPU_REVAMPED_PAIR#* }"
  GPU_REVAMPED_F_gram=$(LC_ALL=C awk -v u="${GPU_REVAMPED_F_gram_used}" -v t="${GPU_REVAMPED_F_gram_total}" 'BEGIN { printf "%.0f", (u / t) * 100 }') || GPU_REVAMPED_F_gram=""
}

gpu_revamped_round() {
  LC_ALL=C awk -v text="$1" 'BEGIN { if (match(text, /[0-9]+(\.[0-9])?/)) { value = substr(text, RSTART, RLENGTH) + 0; if (value > 0) { print int(value + 0.5) } } }'
}

gpu_revamped_temp_macmon() {
  gpu_revamped_probe macmon pipe -s 1 -i 200
  gpu_revamped_temp_macmon_rest="${GPU_REVAMPED_TEXT#*\"gpu_temp_avg\":}"
  [ "${gpu_revamped_temp_macmon_rest}" != "${GPU_REVAMPED_TEXT}" ] || return 0
  GPU_REVAMPED_F_temp=$(gpu_revamped_round "${gpu_revamped_temp_macmon_rest%%[!0-9.]*}")
}

gpu_revamped_temp_istats() {
  gpu_revamped_probe istats gpu temp
  GPU_REVAMPED_F_temp=$(printf '%s\n' "${GPU_REVAMPED_TEXT}" | awk '/GPU/ {for(i=1;i<=NF;i++) if($i ~ /[0-9]/) {gsub(/[^0-9.]/, "", $i); if($i != "") {print int($i); exit}}}')
}

gpu_revamped_temp_mac() {
  if revamped_is_apple_silicon && revamped_has_command macmon; then
    gpu_revamped_temp_macmon
  fi
  if [ -z "${GPU_REVAMPED_F_temp}" ] && revamped_has_command osx-cpu-temp; then
    gpu_revamped_probe osx-cpu-temp -C -g
    GPU_REVAMPED_F_temp=$(gpu_revamped_round "${GPU_REVAMPED_TEXT}")
  fi
  if [ -z "${GPU_REVAMPED_F_temp}" ] && revamped_has_command istats; then
    gpu_revamped_temp_istats
  fi
}

gpu_revamped_temp_linux() {
  if revamped_has_command nvidia-smi && gpu_revamped_nvidia_number temperature.gpu; then
    GPU_REVAMPED_F_temp="${GPU_REVAMPED_NUMBER}"
    return 0
  fi
  if gpu_revamped_sys_temp; then
    GPU_REVAMPED_F_temp="${GPU_REVAMPED_NUMBER}"
    return 0
  fi
  revamped_has_command rocm-smi || return 0
  gpu_revamped_probe rocm-smi -t
  GPU_REVAMPED_F_temp=$(printf '%s\n' "${GPU_REVAMPED_TEXT}" | awk '/edge/ {for(i=1;i<=NF;i++) if($i ~ /^[0-9]+\.?[0-9]*$/) {print int($i); exit}}')
}

gpu_revamped_read_temp() {
  GPU_REVAMPED_F_temp=""
  if revamped_is_macos; then
    gpu_revamped_temp_mac
  elif revamped_is_linux; then
    gpu_revamped_temp_linux
  fi
}

gpu_revamped_freq_apple() {
  GPU_REVAMPED_F_freq=$(awk -v brand="$1" '
    BEGIN {
      if (!match(brand, /M[1-5]/)) { print 0; exit }
      gen = substr(brand, RSTART + 1, 1)
      variant = ""
      if (match(brand, /(Pro|Max|Ultra)/)) { variant = substr(brand, RSTART, RLENGTH) }
      split("1278 1398 1398 1580 1580", base, " ")
      split("1296 1398 1398 1580 1580", top, " ")
      print (variant == "Ultra" || variant == "Max") ? top[gen] : base[gen]
    }
  ')
}

gpu_revamped_freq_intel_mac() {
  case "$1" in
  *"Radeon Pro W6800X"*) GPU_REVAMPED_F_freq=2045 ;;
  *"Radeon Pro W6600X"*) GPU_REVAMPED_F_freq=1845 ;;
  *"Radeon Pro 5600M"*) GPU_REVAMPED_F_freq=1035 ;;
  *"Radeon Pro 5500"*) GPU_REVAMPED_F_freq=1300 ;;
  *"Radeon Pro 5300"*) GPU_REVAMPED_F_freq=1233 ;;
  *"Radeon Pro Vega"*48*) GPU_REVAMPED_F_freq=1500 ;;
  *"Radeon Pro Vega"*20*) GPU_REVAMPED_F_freq=1398 ;;
  *"Radeon Pro 580"*) GPU_REVAMPED_F_freq=1266 ;;
  *"Radeon Pro 570"*) GPU_REVAMPED_F_freq=1176 ;;
  *"Radeon Pro 560"*) GPU_REVAMPED_F_freq=1233 ;;
  *"UHD Graphics 630"*) GPU_REVAMPED_F_freq=1200 ;;
  *"Iris Plus"*) GPU_REVAMPED_F_freq=1100 ;;
  *"HD Graphics 630"*) GPU_REVAMPED_F_freq=1150 ;;
  *"HD Graphics 530"*) GPU_REVAMPED_F_freq=1050 ;;
  *) GPU_REVAMPED_F_freq=0 ;;
  esac
}

gpu_revamped_freq_mac() {
  if revamped_is_apple_silicon; then
    gpu_revamped_probe sysctl -n machdep.cpu.brand_string
    gpu_revamped_first "${GPU_REVAMPED_TEXT}"
    gpu_revamped_freq_apple "${GPU_REVAMPED_LINE}"
    return 0
  fi
  gpu_revamped_probe system_profiler SPDisplaysDataType
  gpu_revamped_freq_mac_model=$(printf '%s\n' "${GPU_REVAMPED_TEXT}" | awk -F: '/Chipset Model/ {gsub(/^[ \t]+/, "", $2); print $2; exit}') || gpu_revamped_freq_mac_model=""
  gpu_revamped_freq_intel_mac "${gpu_revamped_freq_mac_model}"
}

gpu_revamped_freq_linux() {
  if revamped_has_command nvidia-smi && gpu_revamped_nvidia_number clocks.current.graphics && [ "${GPU_REVAMPED_NUMBER}" -gt 0 ]; then
    GPU_REVAMPED_F_freq="${GPU_REVAMPED_NUMBER}"
    return 0
  fi
  if gpu_revamped_sys_freq; then
    GPU_REVAMPED_F_freq="${GPU_REVAMPED_NUMBER}"
    return 0
  fi
  revamped_has_command rocm-smi || return 0
  gpu_revamped_probe rocm-smi --showclocks
  GPU_REVAMPED_F_freq=$(printf '%s\n' "${GPU_REVAMPED_TEXT}" | awk '/sclk/ && /Mhz/ {gsub(/[^0-9]/, "", $2); print $2; exit}')
}

gpu_revamped_read_freq() {
  GPU_REVAMPED_F_freq=""
  if revamped_is_macos; then
    gpu_revamped_freq_mac
  elif revamped_is_linux; then
    gpu_revamped_freq_linux
  fi
}

gpu_revamped_round_whole() {
  LC_ALL=C awk -v d="$1" 'BEGIN { printf "%.0f", d }'
}

gpu_revamped_power_nvidia() {
  gpu_revamped_nvidia power.draw,power.limit csv,noheader,nounits
  gpu_revamped_split "${GPU_REVAMPED_LINE}"
  gpu_revamped_decimal "${GPU_REVAMPED_A}" || return 0
  GPU_REVAMPED_F_power=$(gpu_revamped_round_whole "${GPU_REVAMPED_A}")
  gpu_revamped_decimal "${GPU_REVAMPED_B}" || return 0
  GPU_REVAMPED_F_power_pct=$(LC_ALL=C awk -v d="${GPU_REVAMPED_A}" -v l="${GPU_REVAMPED_B}" 'BEGIN { if (l <= 0) exit 0; printf "%.0f", (d / l) * 100 }')
}

gpu_revamped_power_rocm() {
  gpu_revamped_probe rocm-smi -P
  gpu_revamped_power_rocm_value=$(printf '%s\n' "${GPU_REVAMPED_TEXT}" | awk '/Average Graphics Package Power/ {gsub(/[^0-9.]/, "", $NF); print $NF; exit}')
  gpu_revamped_decimal "${gpu_revamped_power_rocm_value}" || return 0
  GPU_REVAMPED_F_power=$(gpu_revamped_round_whole "${gpu_revamped_power_rocm_value}")
}

gpu_revamped_read_power() {
  GPU_REVAMPED_F_power="" GPU_REVAMPED_F_power_pct=""
  revamped_is_linux || return 0
  if revamped_has_command nvidia-smi; then
    gpu_revamped_power_nvidia
  fi
  [ -z "${GPU_REVAMPED_F_power}" ] || return 0
  revamped_has_command rocm-smi || return 0
  gpu_revamped_power_rocm
}

gpu_revamped_read_fan() {
  GPU_REVAMPED_F_fan=""
  revamped_is_linux || return 0
  if revamped_has_command nvidia-smi && gpu_revamped_nvidia_number fan.speed; then
    GPU_REVAMPED_F_fan="${GPU_REVAMPED_NUMBER}"
    return 0
  fi
  revamped_has_command rocm-smi || return 0
  gpu_revamped_probe rocm-smi -f
  GPU_REVAMPED_F_fan=$(printf '%s\n' "${GPU_REVAMPED_TEXT}" | awk -F: '/Fan speed/ {gsub(/[^0-9]/, "", $NF); if ($NF != "") {print $NF; exit}}')
}

gpu_revamped_read_codec() {
  GPU_REVAMPED_F_enc="" GPU_REVAMPED_F_dec=""
  revamped_is_linux && revamped_has_command nvidia-smi || return 0
  gpu_revamped_nvidia utilization.encoder,utilization.decoder csv,noheader,nounits
  gpu_revamped_split "${GPU_REVAMPED_LINE}"
  ! revamped_cache_is_number "${GPU_REVAMPED_A}" || GPU_REVAMPED_F_enc="${GPU_REVAMPED_A}"
  ! revamped_cache_is_number "${GPU_REVAMPED_B}" || GPU_REVAMPED_F_dec="${GPU_REVAMPED_B}"
}

gpu_revamped_throttle_name() {
  if [ $(($1 & 96)) -ne 0 ]; then
    GPU_REVAMPED_F_throttle=thermal
  elif [ $(($1 & 196)) -ne 0 ]; then
    GPU_REVAMPED_F_throttle=power
  elif [ $(($1 & 8)) -ne 0 ]; then
    GPU_REVAMPED_F_throttle=hw
  elif [ $(($1 & 1)) -ne 0 ]; then
    GPU_REVAMPED_F_throttle=idle
  else
    GPU_REVAMPED_F_throttle=active
  fi
}

gpu_revamped_read_throttle() {
  GPU_REVAMPED_F_throttle=""
  revamped_is_linux && revamped_has_command nvidia-smi || return 0
  gpu_revamped_nvidia clocks_throttle_reasons.active csv,noheader
  gpu_revamped_squeeze "${GPU_REVAMPED_LINE}"
  gpu_revamped_read_throttle_hex="${gpu_revamped_squeeze_out}"
  case "${gpu_revamped_read_throttle_hex}" in
  0x* | 0X*) gpu_revamped_read_throttle_hex="${gpu_revamped_read_throttle_hex#??}" ;;
  *) ;;
  esac
  case "${gpu_revamped_read_throttle_hex}" in
  '' | *[!0-9a-fA-F]*) return 0 ;;
  *) ;;
  esac
  gpu_revamped_read_throttle_bits=$((0x${gpu_revamped_read_throttle_hex}))
  [ "${gpu_revamped_read_throttle_bits}" -ne 0 ] || return 0
  gpu_revamped_throttle_name "${gpu_revamped_read_throttle_bits}"
}

gpu_revamped_read_pstate() {
  GPU_REVAMPED_F_pstate=""
  revamped_is_linux && revamped_has_command nvidia-smi || return 0
  gpu_revamped_nvidia pstate csv,noheader
  gpu_revamped_squeeze "${GPU_REVAMPED_LINE}"
  case "${gpu_revamped_squeeze_out}" in
  P[0-9]*) ;;
  *) return 0 ;;
  esac
  ! revamped_cache_is_number "${gpu_revamped_squeeze_out#P}" || GPU_REVAMPED_F_pstate="${gpu_revamped_squeeze_out}"
}

gpu_revamped_read_top_process() {
  GPU_REVAMPED_F_top_process=""
  revamped_is_linux && revamped_has_command nvidia-smi || return 0
  gpu_revamped_probe nvidia-smi --query-compute-apps=used_memory,process_name --format=csv,noheader,nounits
  GPU_REVAMPED_F_top_process=$(printf '%s\n' "${GPU_REVAMPED_TEXT}" | awk -F, 'NF >= 2 {n=$1+0; name=$2; sub(/^[ \t]+/, "", name); if (n >= max) {max=n; top=name}} END {if (top != "") print top}')
}
