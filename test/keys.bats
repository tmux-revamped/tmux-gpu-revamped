#!/usr/bin/env bats

# shellcheck source=test/server_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/server_helpers.bash"

bats_require_minimum_version 1.5.0

loaded_with_status() {
  tmux set-option -g status-right '#{gpu_percentage} end'
  load_plugin
  wait_for host_shows "30% end"
}

pane_is_plain() {
  local mode
  mode=$(tmux display-message -p -t test:0.0 '#{pane_in_mode}')
  [[ "${mode}" == "0" ]]
}

@test "keys - prefix M-g opens nvtop in a popup when it is installed" {
  # Arrange
  monitor nvtop
  monitor btop
  loaded_with_status

  # Act
  press C-b M-g

  # Assert
  wait_for host_shows "monitor: nvtop"
}

@test "keys - leaving the monitor closes the popup and keeps the status line running" {
  # Arrange
  monitor nvtop
  loaded_with_status
  press C-b M-g
  wait_for host_shows "monitor: nvtop"

  # Act
  press Enter

  # Assert
  wait_for host_lacks "monitor: nvtop"
  wait_for host_shows "30% end"
  pane_is_plain
  run tmux show-messages
  [[ "${output}" != *"returned"* ]]
}

@test "keys - with rocm-smi the popup watches it, ahead of nvidia-smi" {
  # Arrange
  stand_in rocm-smi 'exit 1'
  stand_in watch 'printf "watch stand-in running %s\n" "$*"; read -r monitor_wait'
  loaded_with_status

  # Act
  press C-b M-g

  # Assert
  wait_for host_shows "watch stand-in running -n 1 rocm-smi"
}

@test "keys - with only nvidia-smi the popup watches it" {
  # Arrange
  stand_in watch 'printf "watch stand-in running %s\n" "$*"; read -r monitor_wait'
  loaded_with_status

  # Act
  press C-b M-g

  # Assert
  wait_for host_shows "watch stand-in running -n 1 nvidia-smi"
}

@test "keys - without a GPU tool the popup opens btop when it is installed" {
  # Arrange
  rm -f "${STUBS}/nvidia-smi"
  monitor btop
  load_plugin

  # Act
  press C-b M-g

  # Assert
  wait_for host_shows "monitor: btop"
}

@test "keys - with nothing else the popup runs top until Ctrl-C, which leaves no error" {
  # Arrange
  rm -f "${STUBS}/nvidia-smi"
  load_plugin
  press C-b M-g
  wait_for host_shows "monitor: following"

  # Act
  press C-c

  # Assert
  wait_for host_lacks "monitor: following"
  pane_is_plain
  run tmux show-messages
  [[ "${output}" != *"returned"* ]]
}

@test "keys - a key the person names opens the popup, and the default one then does nothing" {
  # Arrange
  monitor nvtop
  setting popup_key F8
  loaded_with_status
  press C-b M-g
  host_lacks "monitor: nvtop"

  # Act
  press C-b F8

  # Assert
  wait_for host_shows "monitor: nvtop"
}

@test "keys - a popup command the person sets runs with its arguments" {
  # Arrange
  monitor nvtop
  stand_in glances 'printf "arguments: %s\n" "$*"; read -r monitor_wait'
  setting popup_command "glances -t 2"
  loaded_with_status

  # Act
  press C-b M-g

  # Assert
  wait_for host_shows "arguments: -t 2"
  host_lacks "monitor: nvtop"
}

@test "keys - a popup command that is not installed is named in a message, and no popup opens" {
  # Arrange
  setting popup_command "nothing-here --x"
  loaded_with_status

  # Act
  press C-b M-g

  # Assert
  wait_for said "nothing-here is not installed"
  pane_is_plain
}

@test "keys - the popup takes the size the options give" {
  # Arrange
  stand_in nvtop 'stty size; read -r monitor_wait'
  setting popup_width 50
  setting popup_height 10
  loaded_with_status

  # Act
  press C-b M-g

  # Assert
  wait_for host_shows "8 48"
}

@test "keys - in options mode the status line reads options a daemon fills" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  setting render options
  tmux set-option -g status-right '#{gpu_percentage} | #{gram_percentage} end'

  # Act
  load_plugin

  # Assert
  run tmux show-option -gqv status-right
  [[ "${output}" == "#{E:@gpu_revamped_out_gpu_percentage} | #{E:@gpu_revamped_out_gram_percentage} end" ]]
  wait_for host_shows "30% | 25% end"
}

@test "keys - in options mode the popup key still opens the monitor" {
  # Arrange
  monitor nvtop
  setting render options
  tmux set-option -g status-right '#{gpu_percentage} end'
  load_plugin
  wait_for host_shows "30% end"

  # Act
  press C-b M-g

  # Assert
  wait_for host_shows "monitor: nvtop"
}
