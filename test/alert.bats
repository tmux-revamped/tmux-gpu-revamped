#!/usr/bin/env bats

# shellcheck source=test/gpu_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/gpu_helpers.bash"

sample() {
  lib_run gpu "GPU_REVAMPED_WANT=\"${1:-gpu_temp}\"; gpu_revamped_load; gpu_revamped_refresh; printf \"stored=%s\\n\" \"\${GPU_REVAMPED_STORED}\""
}

reading() {
  nvidia_says utilization.gpu 45
  nvidia_says temperature.gpu "$1"
}

episode() {
  reading "$1"
  sample "${2:-gpu_temp}"
  later
}

notifier_says() {
  quiet notify-send 'printf "%s\n" "$*" >>"'"${FAKE}"'/notices"'
}

notices() {
  cat "${FAKE}/notices" 2>/dev/null || :
}

holds() {
  local current
  current=$(held "$1")
  [[ "${current}" == "$2" ]]
}

@test "alert - at 0, the default, a high temperature sends nothing and remembers nothing" {
  # Arrange
  linux
  notifier_says
  reading 91

  # Act
  sample

  # Assert
  holds temp 91
  holds notified ""
  run notices
  [[ -z "${output}" ]]
}

@test "alert - one notification when the temperature reaches the high tier, with the reading in the message" {
  # Arrange
  linux
  notifier_says
  option notify 1
  episode 70

  # Act
  episode 91

  # Assert
  holds notified 1
  run notices
  [[ "${output}" == "-- GPU hot The GPU is at 91°C." ]]
}

@test "alert - a temperature that stays high sends no second notification" {
  # Arrange
  linux
  notifier_says
  option notify 1
  episode 91

  # Act
  episode 93

  # Assert
  holds notified 1
  run notices
  [[ "${#lines[@]}" -eq 1 ]]
}

@test "alert - leaving the high tier re-arms and sends nothing" {
  # Arrange
  linux
  notifier_says
  option notify 1
  episode 91

  # Act
  episode 60

  # Assert
  holds notified 0
  run notices
  [[ "${#lines[@]}" -eq 1 ]]
}

@test "alert - a second crossing after leaving sends again" {
  # Arrange
  linux
  notifier_says
  option notify 1
  episode 91
  episode 60

  # Act
  episode 95

  # Assert
  holds notified 1
  run notices
  [[ "${output}" == "-- GPU hot The GPU is at 91°C.
-- GPU hot The GPU is at 95°C." ]]
}

@test "alert - a temperature below the high tier sends nothing and remembers nothing" {
  # Arrange
  linux
  notifier_says
  option notify 1

  # Act
  episode 79

  # Assert
  holds notified ""
  run notices
  [[ -z "${output}" ]]
}

@test "alert - the high tier follows the temp_high_thresh option" {
  # Arrange
  linux
  notifier_says
  option notify 1
  option temp_high_thresh 95

  # Act
  episode 91

  # Assert
  holds notified ""
  run notices
  [[ -z "${output}" ]]
}

@test "alert - a sample that did not read the temperature changes nothing, whatever an earlier one stored" {
  # Arrange
  linux
  notifier_says
  option notify 1
  option temp 91
  option temp_ts 1000000
  reading 40

  # Act
  sample gpu_percentage

  # Assert
  holds notified ""
  run notices
  [[ -z "${output}" ]]
}

@test "alert - a temperature that could not be read keeps the notified state and sends nothing" {
  # Arrange
  linux
  notifier_says
  option notify 1
  episode 91
  rm -f "${FAKE}/nvidia.temperature_gpu"

  # Act
  sample

  # Assert
  [[ "${output}" == "stored=1" ]]
  holds temp ""
  holds notified 1
  run notices
  [[ "${#lines[@]}" -eq 1 ]]
}

@test "alert - without a notifier the crossing is still remembered and nothing fails" {
  # Arrange
  linux
  option notify 1
  reading 91

  # Act
  sample

  # Assert
  [[ "${output}" == "stored=1" ]]
  holds notified 1
}
