#!/usr/bin/env bats

# shellcheck source=test/gpu_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/gpu_helpers.bash"

sample() {
  lib_run gpu "GPU_REVAMPED_SYS=\"${SYS}\"; gpu_revamped_load; GPU_REVAMPED_WANT=\"\${GPU_REVAMPED_METRICS}\"; gpu_revamped_refresh; printf \"stored=%s\\n\" \"\${GPU_REVAMPED_STORED}\""
}

figures() {
  local name figure
  FIGURES=""
  for name in "$@"; do
    figure=$(held "${name}")
    FIGURES="${FIGURES}${name}=[${figure}] "
  done
}

@test "readers - NVIDIA on Linux fills every figure" {
  # Arrange
  nvidia_host

  # Act
  sample

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "stored=1" ]]
  figures util temp freq gram gram_used gram_total power power_pct fan enc dec throttle pstate top_process
  [[ "${FIGURES}" == "util=[45] temp=[62] freq=[1700] gram=[25] gram_used=[2048] gram_total=[8192] power=[120] power_pct=[48] fan=[33] enc=[12] dec=[7] throttle=[power] pstate=[P2] top_process=[py#thon] " ]]
}

@test "readers - junk from nvidia-smi falls through to the sysfs files" {
  # Arrange
  linux
  nvidia_says utilization.gpu "N/A"
  nvidia_says temperature.gpu "N/A"
  nvidia_says clocks.current.graphics "0"
  nvidia_says memory.used,memory.total "x, y"
  drm_file 0 device/gpu_busy_percent 20
  drm_file 0 device/hwmon/hwmon3/temp1_input 054000
  drm_file 0 gt_cur_freq_mhz 1400
  drm_file 0 device/mem_info_vram_used 1073741824
  drm_file 0 device/mem_info_vram_total 8589934592

  # Act
  sample

  # Assert
  figures util temp freq gram gram_used gram_total
  [[ "${FIGURES}" == "util=[20] temp=[54] freq=[1400] gram=[12] gram_used=[1024] gram_total=[8192] " ]]
}

@test "readers - a sysfs file that is not a number is skipped for the next card" {
  # Arrange
  linux
  drm_file 0 device/gpu_busy_percent junk
  drm_file 1 device/gpu_busy_percent 7
  drm_file 0 device/hwmon/hwmon0/temp1_input 000
  drm_file 0 device/mem_info_vram_used 5
  drm_file 0 device/mem_info_vram_total junk

  # Act
  sample

  # Assert
  figures util temp gram
  [[ "${FIGURES}" == "util=[7] temp=[0] gram=[] " ]]
}

@test "readers - rocm-smi fills what sysfs lacks" {
  # Arrange
  rocm_host

  # Act
  sample

  # Assert
  figures util temp freq gram gram_used gram_total power power_pct fan enc
  [[ "${FIGURES}" == "util=[61] temp=[71] freq=[1450] gram=[38] gram_used=[3072] gram_total=[8192] power=[88] power_pct=[] fan=[29] enc=[] " ]]
}

@test "readers - rocm-smi junk leaves every figure empty" {
  # Arrange
  linux
  rocm_says "-u" "nothing"
  rocm_says "-t" "nothing"
  rocm_says "--showclocks" "nothing"
  rocm_says "--showmeminfo vram" "nothing"
  rocm_says "-P" "Average Graphics Package Power (W): n/a"
  rocm_says "-f" "Fan speed (%): n/a"

  # Act
  sample

  # Assert
  figures util temp freq gram power fan
  [[ "${FIGURES}" == "util=[] temp=[] freq=[] gram=[] power=[] fan=[] " ]]
}

@test "readers - a Linux host with no GPU source stores empty figures" {
  # Arrange
  linux

  # Act
  sample

  # Assert
  [[ "${output}" == "stored=1" ]]
  figures util temp freq gram power fan throttle pstate top_process
  [[ "${FIGURES}" == "util=[] temp=[] freq=[] gram=[] power=[] fan=[] throttle=[] pstate=[] top_process=[] " ]]
}

@test "readers - the power limit is empty when the limit is zero or junk" {
  # Arrange
  linux
  nvidia_says power.draw,power.limit "99, 0"

  # Act
  sample

  # Assert
  figures power power_pct
  [[ "${FIGURES}" == "power=[99] power_pct=[] " ]]
}

@test "readers - a power draw that is not a number is empty" {
  # Arrange
  linux
  nvidia_says power.draw,power.limit "N/A, N/A"

  # Act
  sample

  # Assert
  figures power power_pct
  [[ "${FIGURES}" == "power=[] power_pct=[] " ]]
}

@test "readers - the encoder and the decoder are read independently" {
  # Arrange
  linux
  nvidia_says utilization.encoder,utilization.decoder "x, 7"

  # Act
  sample

  # Assert
  figures enc dec
  [[ "${FIGURES}" == "enc=[] dec=[7] " ]]
}

@test "readers - the encoder is kept when the decoder is junk" {
  # Arrange
  linux
  nvidia_says utilization.encoder,utilization.decoder "10, y"

  # Act
  sample

  # Assert
  figures enc dec
  [[ "${FIGURES}" == "enc=[10] dec=[] " ]]
}

@test "readers - every throttle reason bit maps to its name" {
  # Arrange
  linux
  nvidia_says clocks_throttle_reasons.active ""
  local script
  read -r -d '' script <<'SCRIPT' || :
for reason in 0x0000000000000020 0x40 0x0000000000000004 0x80 0X8 0x1 0x10 0x0 zzz 0x 0000000000000020 ""; do printf "%s\n" "${reason}" >"${FAKE}/nvidia.clocks_throttle_reasons_active"; gpu_revamped_read_throttle; printf "%s|" "${GPU_REVAMPED_F_throttle}"; done
SCRIPT

  # Act
  lib_run gpu "${script}"

  # Assert
  [[ "${output}" == "thermal|thermal|power|power|hw|idle|active||||thermal||" ]]
}

@test "readers - a performance state must be a P and digits" {
  # Arrange
  linux
  nvidia_says pstate ""
  local script
  read -r -d '' script <<'SCRIPT' || :
for state in P0 P12 X1 P Px ""; do printf "%s\n" "${state}" >"${FAKE}/nvidia.pstate"; gpu_revamped_read_pstate; printf "%s|" "${GPU_REVAMPED_F_pstate}"; done
SCRIPT

  # Act
  lib_run gpu "${script}"

  # Assert
  [[ "${output}" == "P0|P12|||||" ]]
}

@test "readers - the top process is the one with the most memory, the last of a tie" {
  # Arrange
  linux
  nvidia_says used_memory,process_name "2048,   first
2048, second
100, small
x"

  # Act
  sample

  # Assert
  holds top_process "second"
}

@test "readers - the top process is empty without a compute app" {
  # Arrange
  linux
  nvidia_says used_memory,process_name ""

  # Act
  sample

  # Assert
  holds top_process ""
}

@test "readers - Apple Silicon reads the load, the memory, the temperature and the clock" {
  # Arrange
  apple_host
  says macmon '{"temp":{"cpu_temp_avg":71.9,"gpu_temp_avg":57.5}}'

  # Act
  sample

  # Assert
  figures util temp freq gram gram_used gram_total power fan
  [[ "${FIGURES}" == "util=[37] temp=[58] freq=[1398] gram=[25] gram_used=[4096] gram_total=[16384] power=[] fan=[] " ]]
}

@test "readers - macmon without a temperature falls to osx-cpu-temp then istats" {
  # Arrange
  apple_host
  says macmon '{"gpu_power":0.1}'
  says osx-cpu-temp "0.0°C"
  says istats "GPU temp: 45.2 C"

  # Act
  sample

  # Assert
  holds temp "45"
}

@test "readers - osx-cpu-temp rounds a reading on an Intel Mac" {
  # Arrange
  intel_host
  says osx-cpu-temp "44.6°C"

  # Act
  sample

  # Assert
  figures util temp freq gram
  [[ "${FIGURES}" == "util=[12] temp=[45] freq=[1266] gram=[12] " ]]
}

@test "readers - istats with no digits leaves the temperature empty" {
  # Arrange
  intel_host
  says istats "GPU temp: n/a"

  # Act
  sample

  # Assert
  holds temp ""
}

@test "readers - a macOS load above 100 is cut to 100" {
  # Arrange
  apple_host
  ioreg_says '"Device Utilization %"=150,"In use system memory"=1073741824'

  # Act
  sample

  # Assert
  figures util gram_used
  [[ "${FIGURES}" == "util=[100] gram_used=[1024] " ]]
}

@test "readers - macOS without the ioreg figures stores empty ones" {
  # Arrange
  apple_host
  ioreg_says "nothing"

  # Act
  sample

  # Assert
  figures util gram gram_used
  [[ "${FIGURES}" == "util=[] gram=[] gram_used=[] " ]]
}

@test "readers - macOS without a memory size has no memory figure" {
  # Arrange
  apple_host
  sysctl_set memsize ""

  # Act
  sample

  # Assert
  figures util gram
  [[ "${FIGURES}" == "util=[37] gram=[] " ]]
}

@test "readers - the Apple clock follows the chip and its variant" {
  # Arrange
  local script
  read -r -d '' script <<'SCRIPT' || :
for chip in "Apple M1" "Apple M1 Pro" "Apple M1 Max" "Apple M2 Ultra" "Apple M3 Pro" "Apple M5 Max" "Intel Core"; do gpu_revamped_freq_apple "${chip}"; printf "%s|" "${GPU_REVAMPED_F_freq}"; done
SCRIPT

  # Act
  lib_run gpu "${script}"

  # Assert
  [[ "${output}" == "1278|1278|1296|1398|1398|1580|0|" ]]
}

@test "readers - every Intel Mac model has its clock" {
  # Arrange
  local script
  read -r -d '' script <<'SCRIPT' || :
for model in "Radeon Pro W6800X" "Radeon Pro W6600X" "Radeon Pro 5600M" "Radeon Pro 5500M" "Radeon Pro 5300M" "Radeon Pro Vega 48" "Radeon Pro Vega 20" "Radeon Pro 580" "Radeon Pro 570" "Radeon Pro 560" "UHD Graphics 630" "Iris Plus Graphics" "HD Graphics 630" "HD Graphics 530" "Mystery"; do gpu_revamped_freq_intel_mac "${model}"; printf "%s|" "${GPU_REVAMPED_F_freq}"; done
SCRIPT

  # Act
  lib_run gpu "${script}"

  # Assert
  [[ "${output}" == "2045|1845|1035|1300|1233|1500|1398|1266|1176|1233|1200|1100|1150|1050|0|" ]]
}

@test "readers - a temperature reading rounds to the nearest degree and drops a zero" {
  # Arrange
  local script
  read -r -d '' script <<'SCRIPT' || :
for text in "44.6°C" "44.4" "0.0°C" "none" "57.5" "7"; do printf "[%s]" "$(gpu_revamped_round "${text}")"; done
SCRIPT

  # Act
  lib_run gpu "${script}"

  # Assert
  [[ "${output}" == "[45][44][][][58][7]" ]]
}

@test "readers - a decimal check takes digits with one dot" {
  # Arrange
  local script
  read -r -d '' script <<'SCRIPT' || :
for text in 5 5.5 5. .5 5.5.5 a "" 12.34; do if gpu_revamped_decimal "${text}"; then printf "y"; else printf "n"; fi; done
SCRIPT

  # Act
  lib_run gpu "${script}"

  # Assert
  [[ "${output}" == "yyynnnny" ]]
}

@test "readers - splitting reads a comma and blank separated pair" {
  # Arrange
  local script
  read -r -d '' script <<'SCRIPT' || :
gpu_revamped_split "10, 20"; printf "%s|%s|" "${GPU_REVAMPED_A}" "${GPU_REVAMPED_B}"; gpu_revamped_split "7"; printf "%s|%s" "${GPU_REVAMPED_A}" "${GPU_REVAMPED_B}"
SCRIPT

  # Act
  lib_run gpu "${script}"

  # Assert
  [[ "${output}" == "10|20|7|" ]]
}

@test "readers - blanks inside a value are squeezed out" {
  # Arrange
  local script
  read -r -d '' script <<'SCRIPT' || :
gpu_revamped_squeeze " 4 5 "; printf "[%s]" "${gpu_revamped_squeeze_out}"
SCRIPT

  # Act
  lib_run gpu "${script}"

  # Assert
  [[ "${output}" == "[45]" ]]
}

@test "readers - a tool that prints a NUL byte does not leak it" {
  # Arrange
  linux
  quiet nvidia-smi 'printf "4\0005\n"'

  # Act
  sample

  # Assert
  holds util "45"
}

@test "readers - the sysfs root decides where the drm files are read" {
  # Arrange
  linux
  drm_file 2 device/gpu_busy_percent 66

  # Act
  sample

  # Assert
  holds util "66"
}
