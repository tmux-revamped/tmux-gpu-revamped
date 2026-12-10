#!/usr/bin/env bash

# shellcheck source=test/helpers.bash
source "${BATS_TEST_DIRNAME:-.}/helpers.bash"

setup() {
  harness_setup
  for name in $(compgen -v GPU_REVAMPED_); do
    unset "${name}"
  done
  FAKE="${BATS_TEST_TMPDIR}/fake"
  SYS="${BATS_TEST_TMPDIR}/sys"
  export HOME="${BATS_TEST_TMPDIR}/home" FAKE SYS
  mkdir -p "${HOME}" "${FAKE}" "${SYS}" "${BATS_TEST_TMPDIR}/stubs"
  UNTRACED='{ set +x; } 2>/dev/null'
  printf '3.6\n' >"${FAKE}/version"
  : >"${FAKE}/vars"
  : >"${FAKE}/log"
  : >"${FAKE}/asked"
  : >"${FAKE}/slept"
  now 1000000
  fake_tmux
  fake_date
  fake_sleep
  linux
  harness_hide ioreg sysctl system_profiler macmon osx-cpu-temp istats nvidia-smi rocm-smi nvtop btop watch top
}

quiet() {
  printf '#!/bin/sh\n%s\n%s\n' "${UNTRACED}" "$2" >"${BATS_TEST_TMPDIR}/stubs/$1"
  chmod +x "${BATS_TEST_TMPDIR}/stubs/$1"
}

var() {
  local kept
  kept=$(grep -v "^$1	" "${FAKE}/vars" || :)
  printf '%s\n%s\t%s\n' "${kept}" "$1" "$2" | grep -v '^$' >"${FAKE}/vars.tmp"
  mv -f "${FAKE}/vars.tmp" "${FAKE}/vars"
}

value() {
  awk -F '\t' -v want="$1" '$1 == want { print $2 }' "${FAKE}/vars"
}

option() {
  var "@gpu_revamped_$1" "$2"
}

held() {
  value "@gpu_revamped_$1"
}

now() {
  printf '%s\n' "$1" >"${FAKE}/now"
}

later() {
  local current
  current=$(cat "${FAKE}/now")
  now $((current + ${1:-100}))
}

unstub() {
  rm -f "${BATS_TEST_TMPDIR}/stubs/$1"
}

fake_date() {
  quiet date 'cat "'"${FAKE}"'/now"'
}

fake_sleep() {
  quiet sleep 'printf "%s\n" "$*" >>"'"${FAKE}"'/slept"'
}

macos() {
  export REVAMPED_TEST_UNAME_S=Darwin
}

apple_silicon() {
  export REVAMPED_TEST_UNAME_S=Darwin REVAMPED_TEST_UNAME_M=arm64
}

intel_mac() {
  export REVAMPED_TEST_UNAME_S=Darwin REVAMPED_TEST_UNAME_M=x86_64
}

linux() {
  export REVAMPED_TEST_UNAME_S=Linux
}

says() {
  printf '%s\n' "$2" >"${FAKE}/$1.out"
  quiet "$1" 'printf "%s %s\n" "'"$1"'" "$*" >>"'"${FAKE}"'/asked"; cat "'"${FAKE}/$1"'.out"'
}

slug() {
  printf '%s' "$1" | tr -c 'A-Za-z0-9' '_'
}

nvidia_says() {
  printf '%s\n' "$2" >"${FAKE}/nvidia.$(slug "$1")"
  cat >"${BATS_TEST_TMPDIR}/stubs/nvidia-smi" <<STUB
#!/bin/sh
${UNTRACED}
printf "nvidia-smi %s\\n" "\$*" >>"${FAKE}/asked"
query=""
for argument in "\$@"; do
  case "\${argument}" in
  --query-gpu=*) query="\${argument#--query-gpu=}" ;;
  --query-compute-apps=*) query="\${argument#--query-compute-apps=}" ;;
  *) ;;
  esac
done
key=\$(printf "%s" "\${query}" | tr -c "A-Za-z0-9" "_")
[ -f "${FAKE}/nvidia.\${key}" ] || exit 1
exec "${BATS_TEST_TMPDIR}/farm/cat" "${FAKE}/nvidia.\${key}"
STUB
  chmod +x "${BATS_TEST_TMPDIR}/stubs/nvidia-smi"
}

rocm_says() {
  printf '%s\n' "$2" >"${FAKE}/rocm.$(slug "$1")"
  cat >"${BATS_TEST_TMPDIR}/stubs/rocm-smi" <<STUB
#!/bin/sh
${UNTRACED}
printf "rocm-smi %s\\n" "\$*" >>"${FAKE}/asked"
key=\$(printf "%s" "\$*" | tr -c "A-Za-z0-9" "_")
[ -f "${FAKE}/rocm.\${key}" ] || exit 1
exec "${BATS_TEST_TMPDIR}/farm/cat" "${FAKE}/rocm.\${key}"
STUB
  chmod +x "${BATS_TEST_TMPDIR}/stubs/rocm-smi"
}

sysctl_set() {
  printf '%s\n' "$2" >"${FAKE}/sysctl.$1"
  quiet sysctl 'case "$*" in
"-n hw.memsize") name=memsize ;;
"-n machdep.cpu.brand_string") name=brand ;;
*) exit 1 ;;
esac
[ -f "'"${FAKE}/sysctl.\${name}\" ] || exit 1
exec \"${BATS_TEST_TMPDIR}"'/farm/cat" "'"${FAKE}""/sysctl.\${name}\""
}

ioreg_says() {
  says ioreg "${1:-\"PerformanceStatistics\" = {\"Device Utilization %\"=37,\"Renderer Utilization %\"=30,\"In use system memory\"=4294967296}}"
}

apple_host() {
  apple_silicon
  ioreg_says
  sysctl_set memsize 17179869184
  sysctl_set brand "Apple M3 Max"
}

intel_host() {
  intel_mac
  ioreg_says '"Device Utilization %"=12,"In use system memory"=2147483648'
  sysctl_set memsize 17179869184
  says system_profiler "Graphics/Displays:
    Radeon Pro 580:
      Chipset Model: AMD Radeon Pro 580"
}

nvidia_host() {
  linux
  nvidia_says utilization.gpu " 45"
  nvidia_says temperature.gpu "62"
  nvidia_says clocks.current.graphics "1700"
  nvidia_says memory.used,memory.total "2048, 8192"
  nvidia_says power.draw,power.limit "120.4, 250.00"
  nvidia_says fan.speed "33"
  nvidia_says utilization.encoder,utilization.decoder "12, 7"
  nvidia_says clocks_throttle_reasons.active "0x0000000000000004"
  nvidia_says pstate "P2"
  nvidia_says used_memory,process_name "512, chrome
2048, py#thon"
}

rocm_host() {
  linux
  rocm_says "-u" "GPU[0] : GPU use (%): 61%"
  rocm_says "-t" "GPU[0] : Temperature (Sensor edge) (C): 71.0"
  rocm_says "--showclocks" "sclk: 1450Mhz"
  rocm_says "--showmeminfo vram" "GPU[0]		: VRAM Total Memory (B): 8589934592
GPU[0]		: VRAM Total Used Memory (B): 3221225472"
  rocm_says "-P" "GPU[0] : Average Graphics Package Power (W): 87.6"
  rocm_says "-f" "GPU[0] : Fan speed (%): 29"
}

drm_file() {
  mkdir -p "${SYS}/class/drm/card$1/$(dirname "$2")"
  printf '%s\n' "$3" >"${SYS}/class/drm/card$1/$2"
}

monitor() {
  quiet "$1" 'printf "monitor: '"$1"'\n"; read -r monitor_wait'
}

sampled() {
  option util "${1:-42}"
  option util_ts "${2:-1000000}"
}

asked() {
  cat "${FAKE}/asked"
}

fake_tmux() {
  cat >"${BATS_TEST_TMPDIR}/stubs/tmux" <<EOF
#!/bin/sh
${UNTRACED}
printf '%s\n' "\$*" >>"${FAKE}/log"
expanded() {
  printf '%s\n' "\$1" | awk -v vars="${FAKE}/vars" '
    BEGIN { while ((getline row < vars) > 0) { at = index(row, "\t"); value[substr(row, 1, at - 1)] = substr(row, at + 1) } }
    {
      line = \$0
      out = ""
      while ((at = index(line, "#{")) > 0) {
        stop = index(substr(line, at), "}")
        name = substr(line, at + 2, stop - 3)
        out = out substr(line, 1, at - 1) value[name]
        line = substr(line, at + stop)
      }
      print out line
    }
  '
}
looked() {
  awk -F '\t' -v want="\$1" '\$1 == want { print \$2 }' "${FAKE}/vars"
}
put() {
  kept=\$(grep -v "^\$1	" "${FAKE}/vars" || :)
  printf '%s\n%s\t%s\n' "\${kept}" "\$1" "\$2" | grep -v '^\$' >"${FAKE}/vars.tmp"
  mv -f "${FAKE}/vars.tmp" "${FAKE}/vars"
}
written() {
  while [ "\$#" -gt 0 ]; do
    if [ "\$1" = set-option ] && [ "\${2:-}" = -gq ] && [ "\$#" -ge 4 ]; then
      put "\$3" "\$4"
      shift 4
      continue
    fi
    shift
  done
}
case "\$1" in
-V)
  IFS= read -r version <"${FAKE}/version"
  printf 'tmux %s\n' "\${version}"
  ;;
display-message)
  [ "\$2" != -p ] || expanded "\$3"
  ;;
show-option)
  looked "\$3"
  ;;
list-keys)
  [ ! -f "${FAKE}/keys" ] || cat "${FAKE}/keys"
  ;;
list-clients)
  [ ! -f "${FAKE}/clients" ] || cat "${FAKE}/clients"
  ;;
*)
  case "\$*" in
  *" ; "*) [ ! -f "${FAKE}/refused" ] || exit 1 ;;
  *) [ ! -f "${FAKE}/refused" ] || ! grep -qF -- "\$*" "${FAKE}/refused" || exit 1 ;;
  esac
  written "\$@"
  ;;
esac
exit 0
EOF
  chmod +x "${BATS_TEST_TMPDIR}/stubs/tmux"
}

tmux_is() {
  printf '%s\n' "$1" >"${FAKE}/version"
}

planned() {
  lib_run gpu "${1:-}"'gpu_revamped_plan; gpu_revamped_lines'
}

sends() {
  grep -v -e '^display-message -p' -e '^-V' -e '^list-' -e '^show-option' "${FAKE}/log" || :
}

sent() {
  grep -c -- "$1" "${FAKE}/log" || :
}

tool() {
  local -a shell
  read -r -a shell <<<"${REVAMPED_TEST_SHELL:-sh}"
  run "${shell[@]}" "${REVAMPED_TESTS_DIR}/../bin/gpu-revamped" "$@"
}

tool_path() {
  printf "'%s'" "${REVAMPED_TESTS_DIR}/../bin/gpu-revamped"
}

bin_path() {
  printf "'%s'" "${REVAMPED_TESTS_DIR%/test}/bin/gpu-revamped"
}

has_line() {
  local line
  while IFS= read -r line; do
    [[ "${line}" == "$1" ]] && return 0
  done <<<"${output?}"
  return 1
}

answers() {
  export REVAMPED_TEST_GUM_ANSWERS="${BATS_TEST_TMPDIR}/answers"
  printf '%s\n' "$@" >"${REVAMPED_TEST_GUM_ANSWERS}"
}

eventually() {
  local delay
  for delay in 0.01 0.02 0.05 0.1 0.1 0.2 0.2 0.5 0.5 1 1 1 2 2; do
    "$@" && return 0
    /bin/sleep "${delay}"
  done
  "$@"
}

holds() {
  local now
  now=$(held "$1")
  [[ "${now}" == "$2" ]]
}
