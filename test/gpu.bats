#!/usr/bin/env bats

# shellcheck source=test/gpu_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/gpu_helpers.bash"

shown() {
  lib_run gpu 'gpu_revamped_load; gpu_revamped_show '"$1"
}

each() {
  lib_run gpu 'gpu_revamped_load; for metric in '"$1""; do gpu_revamped_show \"\${metric}\"; done"
}

with_figure() {
  lib_run gpu "gpu_revamped_load; for figure in $2; do GPU_REVAMPED_S_$1=\"\${figure}\"; gpu_revamped_show $3; done"
}

status_of() {
  lib_run gpu 'gpu_revamped_status '"$1"
}

synchronous() {
  export REVAMPED_CACHE_SYNC=1
}

sample_once() {
  lib_run gpu "gpu_revamped_load; GPU_REVAMPED_WANT=\"\${GPU_REVAMPED_METRICS}\"; gpu_revamped_refresh"
}

stored() {
  sampled 45
  option temp 62
  option freq 1398
  option power 120
  option power_pct 48
  option fan 33
  option enc 12
  option dec 7
  option throttle thermal
  option pstate P2
  option top_process python
  option gram 25
  option gram_used 2048
  option gram_total 8192
  option util_history "0 50 100"
}

@test "gpu - the placeholders print the stored reading in their default formats" {
  # Arrange
  stored

  # Act
  each "gpu_percentage gpu_temp gpu_freq gpu_power gpu_power_pct gpu_fan gpu_enc gpu_dec gpu_throttle gpu_pstate gpu_top_process gram_percentage gram_used gpu_graph gpu_icon gram_icon"

  # Assert
  [[ "${lines[*]}" == "45% 62°C 1398MHz 120W 48% 33% 12% 7% thermal P2 python 25% 2.0G / 8.0G ▁▄█ ▰▰▱ ▰▱▱" ]]
}

@test "gpu - a format the person sets shapes its value" {
  # Arrange
  stored
  option percentage_format 'G %s'
  option temp_format 'T %s'
  option freq_format '%s MHz'
  option power_format '%s watts'
  option power_pct_format 'P%s'
  option fan_format 'fan %s'
  option enc_format 'e%s'
  option dec_format 'd%s'
  option throttle_format '<%s>'
  option pstate_format '[%s]'
  option top_process_format 'app %s'
  option gram_format 'mem %s'
  option gram_abs_format '%s of %s'

  # Act
  each "gpu_percentage gpu_temp gpu_freq gpu_power gpu_power_pct gpu_fan gpu_enc gpu_dec gpu_throttle gpu_pstate gpu_top_process gram_percentage gram_used"

  # Assert
  [[ "${lines[*]}" == "G 45 T 62 1398 MHz 120 watts P48 fan 33 e12 d7 <thermal> [P2] app python mem 25 2.0G of 8.0G" ]]
}

@test "gpu - an empty format means the default and off is printed as given" {
  # Arrange
  stored
  option percentage_format ''
  option power_format 'off'

  # Act
  each "gpu_percentage gpu_power"

  # Assert
  [[ "${lines[*]}" == "45% off" ]]
}

@test "gpu - the load tier picks the icon from the thresholds" {
  # Arrange
  stored

  # Act
  with_figure util "10 45 90 12.7 junk" gpu_icon

  # Assert
  [[ "${lines[*]}" == "▰▱▱ ▰▰▱ ▰▰▰ ▰▱▱ ▰▱▱" ]]
}

@test "gpu - the thresholds and icons of every tier follow the options" {
  # Arrange
  stored
  option medium_thresh 10
  option high_thresh 40
  option low_icon L
  option medium_icon M
  option high_icon H

  # Act
  with_figure util "5 20 50" gpu_icon

  # Assert
  [[ "${lines[*]}" == "L M H" ]]
}

@test "gpu - a tier colour prints its style, and a tier set to nothing prints nothing" {
  # Arrange
  stored
  option low_fg_color '#[fg=green]'
  option medium_fg_color '#[fg=yellow]'
  option high_fg_color '#[fg=red]'
  option high_bg_color '#[bg=red]'

  # Act
  with_figure util "5 45 90" gpu_fg_color

  # Assert
  [[ "${lines[*]}" == "#[fg=green] #[fg=yellow] #[fg=red]" ]]
}

@test "gpu - the background colours follow the same tiers" {
  # Arrange
  stored
  option low_bg_color '#[bg=blue]'
  option medium_bg_color '#[bg=cyan]'
  option high_bg_color '#[bg=red]'

  # Act
  with_figure util "5 45 90" gpu_bg_color

  # Assert
  [[ "${lines[*]}" == "#[bg=blue] #[bg=cyan] #[bg=red]" ]]
}

@test "gpu - the temperature tiers have their own thresholds, icons and colours" {
  # Arrange
  stored
  option temp_medium_thresh 50
  option temp_high_thresh 70
  option temp_low_icon c
  option temp_medium_icon w
  option temp_high_icon h
  option temp_low_fg_color '#[fg=blue]'
  option temp_medium_fg_color '#[fg=yellow]'
  option temp_high_fg_color '#[fg=red]'

  # Act
  each "gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color"

  # Assert
  [[ "${lines[*]}" == "w #[fg=yellow]" ]]
}

@test "gpu - the temperature tier colours cover low and high and the background" {
  # Arrange
  stored
  option temp_low_bg_color '#[bg=blue]'
  option temp_high_bg_color '#[bg=red]'
  option temp_high_icon HOT
  option temp_medium_bg_color '#[bg=yellow]'

  # Act
  with_figure temp "10 66 90" 'gpu_temp_bg_color; gpu_revamped_show gpu_temp_icon'

  # Assert
  [[ "${lines[*]}" == "#[bg=blue] #[bg=yellow] #[bg=red] HOT" ]]
}

@test "gpu - the memory tiers have their own thresholds, icons and colours" {
  # Arrange
  stored
  option gram_medium_thresh 20
  option gram_high_thresh 30
  option gram_medium_icon MID
  option gram_low_fg_color '#[fg=green]'
  option gram_medium_fg_color '#[fg=yellow]'
  option gram_high_fg_color '#[fg=red]'
  option gram_low_bg_color '#[bg=blue]'
  option gram_high_bg_color '#[bg=red]'

  # Act
  with_figure gram "10 25 90" 'gram_icon; gpu_revamped_show gram_fg_color; gpu_revamped_show gram_bg_color'

  # Assert
  [[ "${lines[*]}" == "▰▱▱ #[fg=green] #[bg=blue] MID #[fg=yellow] ▰▰▰ #[fg=red] #[bg=red]" ]]
}

@test "gpu - a tier option that is not a number falls back to the default threshold" {
  # Arrange
  stored
  option medium_thresh junk
  option high_thresh ''

  # Act
  with_figure util "45 85" gpu_icon

  # Assert
  [[ "${lines[*]}" == "▰▰▱ ▰▰▰" ]]
}

@test "gpu - the temperature is shown in Fahrenheit rounded to the nearest degree" {
  # Arrange
  stored
  option temp_unit F

  # Act
  with_figure temp "60 62 0" gpu_temp

  # Assert
  [[ "${lines[*]}" == "140°F 144°F 32°F" ]]
}

@test "gpu - a unit that is neither C nor F keeps the Celsius value under its own name" {
  # Arrange
  stored
  option temp_unit K

  # Act
  shown gpu_temp

  # Assert
  [[ "${output}" == "62°K" ]]
}

@test "gpu - the clock prints nothing for zero or no reading" {
  # Arrange
  stored

  # Act
  with_figure freq '0 ""' gpu_freq

  # Assert
  [[ -z "${output}" ]]
}

@test "gpu - a cold start prints nothing for every placeholder" {
  # Arrange
  local names="gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_graph gpu_temp gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color gpu_freq gpu_power gpu_power_pct gpu_fan gpu_enc gpu_dec gpu_throttle gpu_pstate gpu_top_process gram_percentage gram_icon gram_fg_color gram_bg_color gram_used"

  # Act
  each "${names}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ -z "${output}" ]]
}

@test "gpu - the memory in use needs both figures and a positive total" {
  # Arrange
  stored
  option gram_total 0

  # Act
  shown gram_used

  # Assert
  [[ -z "${output}" ]]
}

@test "gpu - the memory in use prints gibibytes with one decimal under ten" {
  # Arrange
  stored
  option gram_used 18432
  option gram_total 24576

  # Act
  shown gram_used

  # Assert
  [[ "${output}" == "18G / 24G" ]]
}

@test "gpu - the memory in use keeps its dot under a comma locale" {
  # Arrange
  stored
  option gram_used 1536
  option gram_total 24576

  # Act
  # shellcheck disable=SC2086
  run env LC_ALL=pt_BR.UTF-8 LC_NUMERIC=pt_BR.UTF-8 ${REVAMPED_TEST_SHELL:-sh} -c "[ -n \"\${ZSH_VERSION:-}\" ] && emulate sh; REVAMPED_LIB=\"${REVAMPED_TESTS_DIR}/../lib\"; . \"\${REVAMPED_LIB}/gpu.sh\"; gpu_revamped_load; gpu_revamped_show gram_used"

  # Assert
  [[ "${output}" == "1.5G / 24G" ]]
}

@test "gpu - the graph draws one bar per stored sample and skips junk" {
  # Arrange
  stored
  option util_history "0 x 100 7 50 250 007 12345"

  # Act
  shown gpu_graph

  # Assert
  [[ "${output}" == "▁█▁▄█▁█" ]]
}

@test "gpu - the medium form prints the value with no label and no padding" {
  # Arrange
  stored
  option percentage_label 'gpu:'
  option fixed_width on

  # Act
  status_of 'gpu_percentage medium'

  # Assert
  [[ "${output}" == "45%" ]]
}

@test "gpu - the compact form cuts a temperature to its figure and degree sign" {
  # Arrange
  stored
  option temp_label 'T:'

  # Act
  status_of 'gpu_temp compact'

  # Assert
  [[ "${output}" == "62°" ]]
}

@test "gpu - the compact form keeps a temperature whose format does not end in the unit" {
  # Arrange
  stored
  option temp_format '%s deg'

  # Act
  status_of 'gpu_temp compact'

  # Assert
  [[ "${output}" == "62 deg" ]]
}

@test "gpu - the compact form cuts a clock to its figure and the unit's first letter" {
  # Arrange
  stored

  # Act
  status_of 'gpu_freq compact'

  # Assert
  [[ "${output}" == "1398M" ]]
}

@test "gpu - the compact form cuts the power to whole watts" {
  # Arrange
  stored
  option power 45.2

  # Act
  status_of 'gpu_power compact'

  # Assert
  [[ "${output}" == "45W" ]]
}

@test "gpu - the compact form keeps a power that is already whole watts" {
  # Arrange
  stored
  option power 45

  # Act
  status_of 'gpu_power compact'

  # Assert
  [[ "${output}" == "45W" ]]
}

@test "gpu - the compact form of the memory in use keeps only the used figure" {
  # Arrange
  stored

  # Act
  status_of 'gram_used compact'

  # Assert
  [[ "${output}" == "2.0G" ]]
}

@test "gpu - the compact form of the graph draws only the last five readings" {
  # Arrange
  stored
  option util_history "0 10 20 30 40 50 60 70 100"

  # Act
  status_of 'gpu_graph compact'

  # Assert
  [[ "${output}" == "▃▄▅▅█" ]]
}

@test "gpu - the compact form cuts a process name to eight characters" {
  # Arrange
  stored
  option top_process 'blender-long-name'

  # Act
  status_of 'gpu_top_process compact'

  # Assert
  [[ "${output}" == "blender-" ]]
}

@test "gpu - the compact form cuts the throttle reason to four characters" {
  # Arrange
  stored

  # Act
  status_of 'gpu_throttle compact'

  # Assert
  [[ "${output}" == "ther" ]]
}

@test "gpu - a form the status command does not know prints the full form" {
  # Arrange
  stored
  option percentage_label 'gpu:'

  # Act
  status_of 'gpu_percentage wide'

  # Assert
  [[ "${output}" == "gpu: 45%" ]]
}

@test "gpu - the graph is empty without samples" {
  # Arrange
  stored
  option util_history "junk"

  # Act
  shown gpu_graph

  # Assert
  [[ -z "${output}" ]]
}

@test "gpu - the top process doubles every hash before tmux reads it" {
  # Arrange
  stored
  option top_process "/opt/evil#(touch pwned)"

  # Act
  shown gpu_top_process

  # Assert
  [[ "${output}" == "/opt/evil##(touch pwned)" ]]
}

@test "gpu - the nerd icon set labels a metric and leaves the colours alone" {
  # Arrange
  stored
  option icons nerd

  # Act
  each "gpu_percentage gpu_temp gpu_freq gpu_graph gpu_power gpu_power_pct gpu_fan gpu_enc gpu_dec gpu_throttle gpu_pstate gpu_top_process gram_percentage gram_used gpu_icon gpu_fg_color"

  # Assert
  [[ "${lines[0]}" == $'\xf3\xb0\xa2\xae'" 45%" ]]
  [[ "${lines[1]}" == $'\xf3\xb0\x94\x8f'" 62°C" ]]
  [[ "${lines[2]}" == $'\xf3\xb0\x93\x85'" 1398MHz" ]]
  [[ "${lines[3]}" == $'\xf3\xb0\x9e\xb1'" ▁▄█" ]]
  [[ "${lines[4]}" == $'\xf3\xb0\x89\x81'" 120W" ]]
  [[ "${lines[5]}" == $'\xf3\xb0\x89\x81'" 48%" ]]
  [[ "${lines[6]}" == $'\xf3\xb0\x88\x90'" 33%" ]]
  [[ "${lines[7]}" == $'\xf3\xb0\x95\xa7'" 12%" ]]
  [[ "${lines[8]}" == $'\xf3\xb0\x95\xa7'" 7%" ]]
  [[ "${lines[9]}" == $'\xf3\xb0\x80\xa9'" thermal" ]]
  [[ "${lines[10]}" == $'\xf3\xb0\x98\xae'" P2" ]]
  [[ "${lines[11]}" == $'\xf3\xb0\xa3\x86'" python" ]]
  [[ "${lines[12]}" == $'\xf3\xb0\x8d\x9b'" 25%" ]]
  [[ "${lines[13]}" == $'\xf3\xb0\x8d\x9b'" 2.0G / 8.0G" ]]
  [[ "${lines[14]}" == "▰▰▱" ]]
}

@test "gpu - a label the person sets replaces the glyph and an empty one keeps it" {
  # Arrange
  stored
  option icons nerd
  option percentage_label 'GPU'
  option temp_label ''
  option fan_label 'off'

  # Act
  each "gpu_percentage gpu_temp gpu_fan"

  # Assert
  [[ "${lines[0]}" == "GPU 45%" ]]
  [[ "${lines[1]}" == $'\xf3\xb0\x94\x8f'" 62°C" ]]
  [[ "${lines[2]}" == "33%" ]]
}

@test "gpu - a label shows without the nerd icon set and off hides it" {
  # Arrange
  stored
  option percentage_label 'load'
  option graph_label 'off'

  # Act
  each "gpu_percentage gpu_graph"

  # Assert
  [[ "${lines[*]}" == "load 45% ▁▄█" ]]
}

@test "gpu - the tier icons print nothing when set to off" {
  # Arrange
  stored
  option low_icon off
  option medium_icon off
  option high_icon off
  option gram_low_icon off
  option temp_medium_icon off

  # Act
  each "gpu_icon gram_icon gpu_temp_icon"

  # Assert
  [[ -z "${output}" ]]
}

@test "gpu - a width pads the value on the left between the label and the value" {
  # Arrange
  stored
  option percentage_width 6
  option temp_width 2
  option temp_label X

  # Act
  each "gpu_percentage gpu_temp"

  # Assert
  [[ "${lines[0]}" == "   45%" ]]
  [[ "${lines[1]}" == "X 62°C" ]]
}

@test "gpu - a width that is not a number adds no padding" {
  # Arrange
  stored
  option percentage_width wide

  # Act
  shown gpu_percentage

  # Assert
  [[ "${output}" == "45%" ]]
}

@test "gpu - fixed width pads each value to its natural width" {
  # Arrange
  stored
  sampled 9
  option fixed_width on
  option temp 5

  # Act
  each "gpu_percentage gpu_temp gram_percentage gpu_power_pct gpu_fan gpu_enc gpu_dec gpu_freq"

  # Assert
  [[ "${lines[0]}" == "  9%" ]]
  [[ "${lines[1]}" == "  5°C" ]]
  [[ "${lines[2]}" == " 25%" ]]
  [[ "${lines[3]}" == " 48%" ]]
  [[ "${lines[4]}" == " 33%" ]]
  [[ "${lines[5]}" == " 12%" ]]
  [[ "${lines[6]}" == "  7%" ]]
  [[ "${lines[7]}" == "1398MHz" ]]
}

@test "gpu - the width counts characters, not bytes" {
  # Arrange
  stored
  option throttle_width 9
  option throttle_format 'é%s'

  # Act
  shown gpu_throttle

  # Assert
  [[ "${output}" == " éthermal" ]]
}

@test "gpu - status prints a fresh sample at once and starts no reading" {
  # Arrange
  stored
  nvidia_host

  # Act
  status_of gpu_percentage

  # Assert
  [[ "${output}" == "45%" ]]
  [[ ! -s "${FAKE}/asked" ]]
}

@test "gpu - status of a stale sample takes a new reading before it prints" {
  # Arrange
  synchronous
  sampled 11 999000
  option published "gpu_percentage"
  nvidia_host

  # Act
  status_of gpu_percentage

  # Assert
  [[ "${output}" == "45%" ]]
}

@test "gpu - status leaves a reading that is under way alone" {
  # Arrange
  synchronous
  sampled 11 999000
  option util_lock 1
  option util_lock_ts 999999
  nvidia_host

  # Act
  status_of gpu_percentage

  # Assert
  [[ "${output}" == "11%" ]]
}

@test "gpu - status reads the detail a placeholder needs only when it is due" {
  # Arrange
  synchronous
  sampled 11 999000
  option temp 40
  option temp_ts 999990
  nvidia_host

  # Act
  status_of gpu_temp

  # Assert
  [[ "${output}" == "40°C" ]]
}

@test "gpu - a detail older than the detail interval is read again" {
  # Arrange
  synchronous
  sampled 11 999000
  option temp 40
  option temp_ts 900000
  option detail_interval 60
  nvidia_host

  # Act
  status_of gpu_temp

  # Assert
  [[ "${output}" == "62°C" ]]
}

@test "gpu - the interval option decides when a sample is stale" {
  # Arrange
  synchronous
  sampled 11 999990
  option interval 30
  nvidia_host

  # Act
  status_of gpu_percentage

  # Assert
  [[ "${output}" == "11%" ]]
}

@test "gpu - the history keeps the newest samples up to the size option" {
  # Arrange
  nvidia_host
  option history_size 2
  option util_history "1 2 3"

  # Act
  sample_once

  # Assert
  holds util_history "3 45"
}

@test "gpu - a history size that is zero or junk keeps twenty samples" {
  # Arrange
  local history expected
  nvidia_host
  option history_size 0
  history='1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25'
  option util_history "${history}"
  expected='7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25'

  # Act
  sample_once

  # Assert
  holds util_history "${expected} 45"
}

@test "gpu - a reading that is not a number leaves the history alone" {
  # Arrange
  linux
  option util_history "1 2"

  # Act
  sample_once

  # Assert
  holds util_history "1 2"
}

@test "gpu - the temperature colour of the low tier prints below the medium threshold" {
  # Arrange
  option temp_low_fg_color '#[fg=blue]'
  option temp_high_fg_color '#[fg=red]'

  # Act
  with_figure temp "40" gpu_temp_fg_color

  # Assert
  [[ "${output}" == "#[fg=blue]" ]]
}

@test "gpu - the temperature colour of the high tier prints from the high threshold" {
  # Arrange
  option temp_low_fg_color '#[fg=blue]'
  option temp_high_fg_color '#[fg=red]'

  # Act
  with_figure temp "90" gpu_temp_fg_color

  # Assert
  [[ "${output}" == "#[fg=red]" ]]
}
