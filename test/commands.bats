#!/usr/bin/env bats

# shellcheck source=test/gpu_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/gpu_helpers.bash"

logged() {
  grep -qxF -- "$1" "${FAKE}/log"
}

other_owner() {
  quiet sleep "kept=\$(grep -v \"^@gpu_revamped_ticker_pid	\" \"""${FAKE}/vars\" || :)
printf \"%s\\n@gpu_revamped_ticker_pid\\tsomeone-else\\n\" \"\${kept}\" | grep -v \"^\$\" >\"${FAKE}"'/vars.next"
mv -f "'"${FAKE}"'/vars.next" "'"${FAKE}"'/vars"'
}

@test "commands - doctor shows the path and the use of a macOS tool that is installed" {
  # Arrange
  macos
  quiet ioreg ':'

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  has_line "ioreg              ok       ${BATS_TEST_TMPDIR}/stubs/ioreg, reads the load and the memory"
}

@test "commands - doctor reports sysfs when a drm card is present" {
  # Arrange
  drm_file 0 device/gpu_busy_percent 10
  export REVAMPED_TEST_SYS="${SYS}"

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  has_line "sysfs              ok       ${SYS}/class/drm, reads AMD and Intel load, temperature, clock and memory"
}

@test "commands - doctor reports the monitor the popup opens" {
  # Arrange
  quiet nvtop ':'

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  has_line "monitor            ok       ${BATS_TEST_TMPDIR}/stubs/nvtop, opens in the popup"
}

@test "commands - doctor names the notifier" {
  # Arrange
  linux
  quiet notify-send ':'

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ notifier\ +ok\ +notify-send ]]
}

@test "commands - doctor warns when tmux is too old for the popup" {
  # Arrange
  tmux_is 3.1

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  has_line "popup              warn     the detail popup needs tmux 3.2 or later"
}

@test "commands - doctor names a default key that someone else holds" {
  # Arrange
  printf 'bind-key -T prefix M-g display-message taken\n' >"${FAKE}/keys"

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  has_line "keys               warn     already bound and left alone: M-g"
}

@test "commands - list --json prints the plan as one JSON object" {
  # Arrange
  local job
  job=$(bin_path)

  # Act
  tool list --json

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == '{"bindings":[["bind-key","-N","GPU details","M-g","run-shell","'"${job}"' popup"]]}' ]]
}

@test "commands - list prints one line per tmux command" {
  # Arrange
  local job
  job=$(bin_path)

  # Act
  tool list

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "bind-key -N GPU details M-g run-shell ${job} popup" ]]
}

@test "commands - refresh reads the GPU and says how busy it is" {
  # Arrange
  nvidia_host

  # Act
  tool refresh

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "Refreshed. The GPU is 45% busy." ]]
}

@test "commands - card draws a table and the closing sentence where gum draws" {
  # Arrange
  nvidia_host
  export REVAMPED_TEST_GUM=1 REVAMPED_TEST_GUM_LOG="${BATS_TEST_TMPDIR}/gum.log"

  # Act
  tool card

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == *"Read. The GPU is 45% busy."* ]]
}

@test "commands - status prints the stored figure of the placeholder it is given" {
  # Arrange
  sampled 42

  # Act
  tool status gpu_percentage

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "42%" ]]
}

@test "commands - status without a placeholder is a usage error" {
  # Arrange
  local command=status

  # Act
  tool "${command}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "gpu-revamped: no placeholder given. run 'gpu-revamped help' for usage." ]]
}

@test "commands - status of a name it does not know lists the placeholders" {
  # Arrange
  local name=gpu_bogus

  # Act
  tool status "${name}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "gpu-revamped: status must be one of gpu_percentage gpu_icon gpu_fg_color gpu_bg_color gpu_graph gpu_temp gpu_temp_icon gpu_temp_fg_color gpu_temp_bg_color gpu_freq gpu_power gpu_power_pct gpu_fan gpu_enc gpu_dec gpu_throttle gpu_pstate gpu_top_process gram_percentage gram_icon gram_fg_color gram_bg_color gram_used, got: gpu_bogus" ]]
}

@test "commands - a setting given as --name=value changes what status prints" {
  # Arrange
  sampled 42

  # Act
  tool --percentage-format='<%s>' status gpu_percentage

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "<42>" ]]
}

@test "commands - a setting given as --name value changes what status prints" {
  # Arrange
  sampled 42

  # Act
  tool --percentage-format '[%s]' status gpu_percentage

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "[42]" ]]
}

@test "commands - an unknown option with a value is a usage error" {
  # Arrange
  local option=--bogus=1

  # Act
  tool "${option}" help

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "gpu-revamped: unknown option '--bogus'. run 'gpu-revamped help' for usage." ]]
}

@test "commands - an unknown short option is a usage error" {
  # Arrange
  local option=-x

  # Act
  tool "${option}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "gpu-revamped: unknown option '-x'. run 'gpu-revamped help' for usage." ]]
}

@test "commands - an argument after -- is a command, not an option" {
  # Arrange
  local word=--bogus

  # Act
  tool -- "${word}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "gpu-revamped: unknown command '--bogus'. run 'gpu-revamped help' for usage." ]]
}

@test "commands - --icons refuses a set it does not know" {
  # Arrange
  local value=emoji

  # Act
  tool --icons "${value}" version

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "gpu-revamped: --icons must be ascii or nerd, got: emoji" ]]
}

@test "commands - --fixed-width refuses a value other than on or off" {
  # Arrange
  local value=yes

  # Act
  tool --fixed-width "${value}" version

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "gpu-revamped: --fixed-width must be on or off, got: yes" ]]
}

@test "commands - --temp-unit refuses a unit other than C or F" {
  # Arrange
  local value=K

  # Act
  tool --temp-unit "${value}" version

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "gpu-revamped: --temp-unit must be C or F, got: K" ]]
}

@test "commands - --notify refuses a value other than 0 or 1" {
  # Arrange
  local value=yes

  # Act
  tool --notify "${value}" version

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "gpu-revamped: --notify must be 0 or 1, got: yes" ]]
}

@test "commands - --render refuses a mode other than jobs or options" {
  # Arrange
  local value=inline

  # Act
  tool --render "${value}" version

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "gpu-revamped: --render must be jobs or options, got: inline" ]]
}

@test "commands - apply binds the popup key" {
  # Arrange
  local job
  job=$(bin_path)

  # Act
  tool apply

  # Assert
  [[ "${status}" -eq 0 ]]
  logged "bind-key -N GPU details M-g run-shell ${job} popup"
}

@test "commands - popup opens the monitor in a tmux popup" {
  # Arrange
  quiet nvtop ':'

  # Act
  tool popup

  # Assert
  [[ "${status}" -eq 0 ]]
  logged "display-popup -E -w 80% -h 80% nvtop"
}

@test "commands - a status line that ends in a semicolon reaches tmux with it escaped" {
  # Arrange
  local job
  job=$(bin_path)
  var @revamped_breakpoints off
  option popup_key off
  var status-right '#{gpu_percentage};'

  # Act
  tool apply

  # Assert
  [[ "${status}" -eq 0 ]]
  run sends
  [[ "${lines[0]}" == "set-option -gq status-right #(${job} status gpu_percentage)\\; ; set-option -gq @gpu_revamped_published gpu_percentage" ]]
}

@test "commands - the daemon publishes an empty option for a name it does not know" {
  # Arrange
  linux
  option published "gpu_bogus"
  other_owner

  # Act
  tool daemon

  # Assert
  [[ "${status}" -eq 0 ]]
  holds out_gpu_bogus ""
}
