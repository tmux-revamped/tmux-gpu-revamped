#!/usr/bin/env bats

# shellcheck source=test/server_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/server_helpers.bash"

bats_require_minimum_version 1.5.0

everything() {
  local options
  options=$(tmux show-options -g)
  grep -vE '@gpu_revamped_(util|temp|freq|gram|gram_used|gram_total|power|power_pct|fan|enc|dec|throttle|pstate|top_process|util_history|[a-z_]+_ts|util_lock) ' <<<"${options}"
  tmux list-keys
}

@test "entrypoint - git tracks the entry point and the tool as executable" {
  # Arrange
  local modes

  # Act
  modes=$(git -C "${ROOT}" ls-files --stage -- gpu-revamped.tmux bin/gpu-revamped)

  # Assert
  run awk '$1 != "100755" { bad++ } END { print NR ":" bad + 0 }' <<<"${modes}"
  [[ "${output}" == "2:0" ]]
}

@test "entrypoint - loading binds the popup on M-g and turns the placeholder into its job, which shows the load" {
  # Arrange
  local keys
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{gpu_percentage} #{gram_percentage} #{gpu_icon} end'

  # Act
  load_plugin

  # Assert
  keys=$(prefix_keys)
  run grep -c -x 'M-g' <<<"${keys}"
  [[ "${output}" == "1" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == "#('${ROOT}/bin/gpu-revamped' status gpu_percentage) #('${ROOT}/bin/gpu-revamped' status gram_percentage) #('${ROOT}/bin/gpu-revamped' status gpu_icon) end" ]]
  wait_for host_shows "30% 25% ▰▰▱ end"
}

host_walk() {
  while [[ "$#" -ge 2 ]]; do
    command tmux -S "${HOST}" resize-window -t host -x "$1"
    wait_for host_shows "$2" && printf '%s|' "$1"
    shift 2
  done
}

@test "entrypoint - a client draws the full, medium and compact forms as its width crosses the breakpoints" {
  # Arrange
  tmux set-option -g status-right '[#{gpu_percentage}][#{gram_percentage}][#{gram_used}]'
  load_plugin

  # Act
  run host_walk 250 '[30%][25%][4.0G / 16G]' 150 '[30%][25%][]' 90 '[30%][][]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - a client draws the label at full width, drops it in the shorter forms and shortens the memory at compact width" {
  # Arrange
  tmux set-option -g @gpu_revamped_percentage_label G
  tmux set-option -g @gpu_revamped_medium 'gpu_percentage gram_used'
  tmux set-option -g @gpu_revamped_compact 'gram_used'
  tmux set-option -g status-right '[#{gpu_percentage}][#{gram_used}]'
  load_plugin

  # Act
  run host_walk 250 '[G 30%][4.0G / 16G]' 150 '[30%][4.0G / 16G]' 90 '[][4.0G]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - loading twice changes nothing" {
  # Arrange
  local before after
  tmux set-option -g status-right '#{gpu_percentage} end'
  load_plugin
  before=$(everything)

  # Act
  load_plugin

  # Assert
  after=$(everything)
  [[ "${before}" == "${after}" ]]
}

@test "entrypoint - the graph and the memory in use reach the status line" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{gpu_graph} #{gram_used} end'

  # Act
  load_plugin

  # Assert
  wait_for host_shows $'\xe2\x96\x83 4.0G / 16G end'
}

@test "entrypoint - in the nerd set a label set to nothing on a real server means the default, so every metric keeps its glyph" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g @gpu_revamped_icons nerd
  tmux set-option -g @gpu_revamped_gram_percentage_label ''
  tmux set-option -g status-right '#{gpu_percentage} #{gram_percentage} end'

  # Act
  load_plugin

  # Assert
  wait_for host_shows $'\xf3\xb0\xa2\xae 30% \xf3\xb0\x8d\x9b 25% end'
}

@test "entrypoint - a format given in the environment reaches the status job with its percent signs whole" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  tmux set-environment -g GPU_REVAMPED_PERCENTAGE_FORMAT 'gpu %s%%'
  tmux set-option -g status-right '#{gpu_percentage} end'

  # Act
  load_plugin

  # Assert
  wait_for host_shows "gpu 30% end"
}

@test "entrypoint - a checkout whose path holds a space, a quote, a hash and a percent sign loads, shows the load and takes its key" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  local copy="${BATS_TEST_TMPDIR}/it's #1 50% plug in"
  mkdir -p "${copy}"
  cp -R "${ROOT}/bin" "${ROOT}/lib" "${ROOT}/gpu-revamped.tmux" "${copy}/"
  monitor nvtop
  tmux set-option -g status-right '#{gpu_percentage} end'
  load_plugin "${copy}"
  wait_for host_shows "30% end"

  # Act
  press C-b M-g

  # Assert
  wait_for host_shows "monitor: nvtop"
}

@test "entrypoint - a default key someone else holds is left alone, and one the person names is bound" {
  # Arrange
  local table
  tmux bind-key -T prefix M-g display-message taken
  load_plugin
  table=$(tmux list-keys -T prefix)
  run grep -c 'M-g  *display-message taken' <<<"${table}"
  [[ "${output}" == "1" ]]
  run grep -c 'gpu-revamped' <<<"${table}"
  [[ "${output}" == "0" ]]
  tmux bind-key -T prefix x display-message taken-too
  setting popup_key x

  # Act
  load_plugin

  # Assert
  table=$(tmux list-keys -T prefix)
  run grep -c 'gpu-revamped. popup' <<<"${table}"
  [[ "${output}" == "1" ]]
}

@test "entrypoint - a key set to off binds nothing" {
  # Arrange
  local table
  setting popup_key off

  # Act
  load_plugin

  # Assert
  table=$(tmux list-keys -T prefix)
  run grep -c 'gpu-revamped' <<<"${table}"
  [[ "${output}" == "0" ]]
}

@test "entrypoint - a value of several lines in every option the loader reads keeps apply working and turns the placeholder into its published option" {
  # Arrange
  local loaded loaded_names several=$'/ 8%\n/System/Volumes/VM 3%\n/x 1%'
  loaded_names=$(sh -c '. "$1/lib/state.sh" && printf "%s\n" "${GPU_REVAMPED_SETTINGS}" | cut -f 1 && printf "%s\n" ${GPU_REVAMPED_LIVE:-}' sh "${ROOT}")
  while IFS= read -r loaded; do
    case "${loaded}" in
    '' | *key* | render) continue ;;
    *) tmux set-option -g "@gpu_revamped_${loaded}" "${several}" ;;
    esac
  done <<<"${loaded_names}"
  tmux set-option -g @revamped_breakpoints "${several}"
  tmux set-option -g @gpu_revamped_render options
  tmux set-option -g status-right '#{gpu_percentage} end'

  # Act
  tmux run-shell "'${ROOT}/gpu-revamped.tmux' >'${BATS_TEST_TMPDIR:?}/apply.out' 2>&1; echo \$? >'${BATS_TEST_TMPDIR}/apply.code'"

  # Assert
  run cat "${BATS_TEST_TMPDIR}/apply.code" "${BATS_TEST_TMPDIR}/apply.out"
  [[ "${output}" == "0" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == '#{?#{e|>=:#{client_width},200},#{E:@gpu_revamped_out_gpu_percentage},#{?#{e|>=:#{client_width},120},,}} end' ]]
}

@test "entrypoint - a status line of several lines keeps them and has its placeholder replaced" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g @gpu_revamped_render options
  tmux set-option -g status-right $'a\n#{gpu_percentage} \\n\nb'

  # Act
  tmux run-shell "'${ROOT}/gpu-revamped.tmux' >'${BATS_TEST_TMPDIR}/apply.out' 2>&1; echo \$? >'${BATS_TEST_TMPDIR}/apply.code'"

  # Assert
  run cat "${BATS_TEST_TMPDIR}/apply.code" "${BATS_TEST_TMPDIR}/apply.out"
  [[ "${output}" == "0" ]]
  run tmux -u show-option -gqv status-right
  [[ "${output}" == $'a\n#{E:@gpu_revamped_out_gpu_percentage} \\n\nb' ]]
}

@test "entrypoint - a plan argument of several lines prints on one line and reaches tmux whole" {
  # Arrange
  local -a shell
  read -r -a shell <<<"${REVAMPED_TEST_SHELL:-sh}"
  local value=$'one\n"two" \\n' script="REVAMPED_LIB=\$1/lib; . \"\${REVAMPED_LIB}/gpu.sh\"; GPU_REVAMPED_PLAN=; gpu_revamped_emit set-option -g @several \"\$2\"; gpu_revamped_lines; gpu_revamped_json; gpu_revamped_send; GPU_REVAMPED_PLAN=; gpu_revamped_emit set-option -g @again \"\$2\"; gpu_revamped_send_each"

  # Act
  TMUX="${TMUX_SOCKET},1,0" run "${shell[@]}" -c "${script}" sh "${ROOT}" "${value}"

  # Assert
  [[ "${lines[0]}" == 'set-option -g @several one\n"two" \\n' ]]
  [[ "${lines[1]}" == '{"bindings":[["set-option","-g","@several","one\n\"two\" \\n"]]}' ]]
  run tmux -u show-option -gqv @several
  [[ "${output}" == "${value}" ]]
  run tmux -u show-option -gqv @again
  [[ "${output}" == "${value}" ]]
}
