#!/bin/sh
set -eu

: "${SCREENS_REPO:?}"
demo=/Users/Shared/demo
rm -rf "${demo}"
mkdir -p "${demo}/home" "${demo}/bin" "${demo}/tmux-gpu-revamped"
cp -Rpf "${SCREENS_REPO}/bin" "${SCREENS_REPO}/lib" "${SCREENS_REPO}/gpu-revamped.tmux" "${demo}/tmux-gpu-revamped/"
for tool in tmux gum; do
  tool_path=$(command -v "${tool}")
  ln -s "${tool_path}" "${demo}/bin/${tool}"
done
printf 'Linux\n' >"${demo}/system"

cat >"${demo}/bin/uname" <<'SYSTEM'
#!/bin/sh
system=$(cat /Users/Shared/demo/system 2>/dev/null) || system=Linux
case "$1" in
-s) printf '%s\n' "${system}" ;;
-m)
  case "${system}" in
  Darwin) printf 'arm64\n' ;;
  *) printf 'x86_64\n' ;;
  esac
  ;;
*) exec /usr/bin/uname "$@" ;;
esac
SYSTEM

cat >"${demo}/bin/nvidia-smi" <<'NVIDIA'
#!/bin/sh
phase=$(cat /Users/Shared/demo/phase 2>/dev/null) || phase=$((($(date +%s) / 5) % 4))
case "${phase}" in
0) load=12 degrees=48 clock=540 used=1210 watts=38.4 fan=22 enc=0 dec=0 reasons=0x0000000000000001 state=P8 ;;
1) load=41 degrees=59 clock=1210 used=4380 watts=110.2 fan=38 enc=4 dec=2 reasons=0x0000000000000000 state=P5 ;;
2) load=68 degrees=71 clock=1710 used=9640 watts=210.8 fan=61 enc=12 dec=7 reasons=0x0000000000000004 state=P2 ;;
*) load=93 degrees=83 clock=1980 used=14820 watts=345.1 fan=88 enc=31 dec=19 reasons=0x0000000000000020 state=P0 ;;
esac
case "$*" in
*utilization.gpu*) printf '%s\n' "${load}" ;;
*temperature.gpu*) printf '%s\n' "${degrees}" ;;
*clocks.current.graphics*) printf '%s\n' "${clock}" ;;
*memory.used,memory.total*) printf '%s, 16384\n' "${used}" ;;
*power.draw,power.limit*) printf '%s, 350.00\n' "${watts}" ;;
*fan.speed*) printf '%s\n' "${fan}" ;;
*utilization.encoder*) printf '%s, %s\n' "${enc}" "${dec}" ;;
*clocks_throttle_reasons*) printf '%s\n' "${reasons}" ;;
*pstate*) printf '%s\n' "${state}" ;;
*compute-apps*) printf '512, Xorg\n%s, python\n' "$((used / 2))" ;;
*) exit 1 ;;
esac
NVIDIA

cat >"${demo}/bin/ioreg" <<'IOREG'
#!/bin/sh
phase=$(cat /Users/Shared/demo/phase 2>/dev/null) || phase=$((($(date +%s) / 5) % 4))
case "${phase}" in
0) load=11 bytes=2147483648 ;;
1) load=38 bytes=6442450944 ;;
2) load=66 bytes=10737418240 ;;
*) load=91 bytes=15032385536 ;;
esac
printf '"PerformanceStatistics" = {"Device Utilization %%"=%s,"Renderer Utilization %%"=%s,"In use system memory"=%s}\n' "${load}" "${load}" "${bytes}"
IOREG

cat >"${demo}/bin/sysctl" <<'SYSCTL'
#!/bin/sh
case "$*" in
"-n hw.memsize") printf '17179869184\n' ;;
"-n machdep.cpu.brand_string") printf 'Apple M2 Pro\n' ;;
*) exit 1 ;;
esac
SYSCTL

cat >"${demo}/bin/macmon" <<'MACMON'
#!/bin/sh
phase=$(cat /Users/Shared/demo/phase 2>/dev/null) || phase=$((($(date +%s) / 5) % 4))
case "${phase}" in
0) degrees=41.2 ;;
1) degrees=52.6 ;;
2) degrees=64.9 ;;
*) degrees=79.4 ;;
esac
printf '{"cpu_temp_avg":45.0,"gpu_temp_avg":%s}\n' "${degrees}"
MACMON

cat >"${demo}/bin/nvtop" <<'MONITOR'
#!/bin/sh
while :; do
  printf '\033[H\033[2J'
  printf 'Device 0 [GeForce RTX 4080] PCIe GEN 4@16x\n'
  printf 'GPU 1710MHz  MEM 10240MiB / 16384MiB  TEMP 71C  FAN 61%%  POW 211W\n\n'
  printf '  PID USER   GPU MEM  CPU  COMMAND\n'
  printf ' 4821 demo   9.4GiB   42%%  python\n'
  printf '  512 root   512MiB    1%%  Xorg\n'
  sleep 1
done
MONITOR

chmod +x "${demo}/bin/uname" "${demo}/bin/nvidia-smi" "${demo}/bin/ioreg" "${demo}/bin/sysctl" "${demo}/bin/macmon" "${demo}/bin/nvtop"
