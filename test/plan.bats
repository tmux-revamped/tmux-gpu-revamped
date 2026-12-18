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

settled() {
  local tries=0
  until "$@"; do
    tries=$((tries + 1))
    [[ "${tries}" -lt 200 ]] || return 1
    /bin/sleep 0.05
  done
}

@test "plan - a fresh install binds the detail popup to M-g" {
  # Arrange
  local tool
  tool=$(tool_path)

  # Act
  planned

  # Assert
  [[ "${lines[0]}" == "bind-key -N GPU details M-g run-shell ${tool} popup" ]]
}

@test "plan - a tmux older than 3.1 binds the key without a note" {
  # Arrange
  tmux_is 3.0

  # Act
  planned

  # Assert
  [[ "${lines[0]}" == "bind-key M-g run-shell "*" popup" ]]
}

@test "plan - a key set to off binds nothing" {
  # Arrange
  option popup_key off

  # Act
  planned

  # Assert
  [[ "${#lines[@]}" -eq 0 ]]
}

@test "plan - a default key someone else holds is left out and a key the person names is bound" {
  # Arrange
  printf 'bind-key -T prefix M-g display-message taken\nbind-key -r -T prefix \\; display-message again\n' >"${FAKE}/keys"

  # Act
  planned

  # Assert
  [[ "${#lines[@]}" -eq 0 ]]
}

@test "plan - a key the person names is bound whoever holds it" {
  # Arrange
  printf 'bind-key -T prefix F8 display-message taken\n' >"${FAKE}/keys"
  option popup_key F8

  # Act
  planned

  # Assert
  [[ "${lines[0]}" == "bind-key -N GPU details F8 run-shell "*" popup" ]]
}

@test "plan - in jobs mode each placeholder becomes a status job with the path quoted" {
  # Arrange
  var @revamped_breakpoints off
  var status-right '#{gpu_percentage} #{gram_icon} end'
  var status-left '[#{gpu_temp}]'
  option popup_key off

  # Act
  planned

  # Assert
  [[ "${lines[0]}" == "set-option -gq status-left [#("*"gpu-revamped' status gpu_temp)]" ]]
  [[ "${lines[1]}" == "set-option -gq status-right #("*"gpu-revamped' status gpu_percentage) #("*"gpu-revamped' status gram_icon) end" ]]
  [[ "${lines[2]}" == "set-option -gq @gpu_revamped_published gpu_percentage gpu_temp gram_icon" ]]
}

@test "plan - in options mode each placeholder becomes a read of the option the daemon fills" {
  # Arrange
  option render options
  option popup_key off
  var @revamped_breakpoints off
  var status-right '#{gpu_percentage} #{gram_used}'

  # Act
  planned

  # Assert
  [[ "${lines[0]}" == "set-option -gq status-right #{E:@gpu_revamped_out_gpu_percentage} #{E:@gpu_revamped_out_gram_used}" ]]
  [[ "${lines[1]}" == "set-option -gq @gpu_revamped_published gpu_percentage gram_used" ]]
}

@test "plan - a placeholder with short forms points each tier at its own form, and a tier that drops it draws nothing" {
  # Arrange
  local tool
  tool=$(tool_path)
  option popup_key off
  var status-right '#{gpu_percentage} #{gpu_temp} #{gpu_graph}'

  # Act
  planned

  # Assert
  [[ "${lines[0]}" == "set-option -gq status-right #{?#{e|>=:#{client_width},200},#(${tool} status gpu_percentage),#{?#{e|>=:#{client_width},120},#(${tool} status gpu_percentage medium),#(${tool} status gpu_percentage compact)}} #{?#{e|>=:#{client_width},200},#(${tool} status gpu_temp),#{?#{e|>=:#{client_width},120},#(${tool} status gpu_temp medium),}} #{?#{e|>=:#{client_width},200},#(${tool} status gpu_graph),#{?#{e|>=:#{client_width},120},,}}" ]]
  [[ "${lines[1]}" == "set-option -gq @gpu_revamped_published gpu_percentage gpu_graph gpu_temp" ]]
}

@test "plan - the medium and compact settings and the shared breakpoints replace the defaults" {
  # Arrange
  option popup_key off
  option render options
  option medium all
  option compact gpu_graph
  var @revamped_breakpoints '80 100'
  var status-right '#{gpu_percentage}#{gpu_graph}'

  # Act
  planned

  # Assert
  [[ "${lines[0]}" == "set-option -gq status-right #{?#{e|>=:#{client_width},100},#{E:@gpu_revamped_out_gpu_percentage},#{?#{e|>=:#{client_width},80},#{E:@gpu_revamped_out_gpu_percentage_medium},}}#{?#{e|>=:#{client_width},100},#{E:@gpu_revamped_out_gpu_graph},#{?#{e|>=:#{client_width},80},#{E:@gpu_revamped_out_gpu_graph_medium},#{E:@gpu_revamped_out_gpu_graph_compact}}}" ]]
}

@test "plan - a render value other than options means jobs" {
  # Arrange
  var @revamped_breakpoints off
  option render nonsense
  option popup_key off
  var status-right '#{gpu_percentage}'

  # Act
  planned

  # Assert
  [[ "${lines[0]}" == "set-option -gq status-right #("*" status gpu_percentage)" ]]
}

@test "plan - a status line already rewritten is not written again" {
  # Arrange
  option popup_key off
  option published "gpu_percentage"
  var status-right "#('/x/bin/gpu-revamped' status gpu_percentage) end"

  # Act
  planned

  # Assert
  [[ "${#lines[@]}" -eq 0 ]]
}

@test "plan - the published list names the metrics a status line already reads from an option" {
  # Arrange
  option popup_key off
  var status-right '#{E:@gpu_revamped_out_gpu_fan} #{gpu_percentage}'

  # Act
  planned

  # Assert
  [[ "${lines[1]}" == "set-option -gq @gpu_revamped_published gpu_percentage gpu_fan" ]]
}

@test "plan - a status line that holds no placeholder leaves the published list empty" {
  # Arrange
  option popup_key off
  var status-right 'plain'

  # Act
  planned

  # Assert
  [[ "${#lines[@]}" -eq 0 ]]
}

@test "plan - a setting from the command line or the environment rides on the key and on every job" {
  # Arrange
  var @revamped_breakpoints off
  var status-right '#{gpu_percentage}'

  # Act
  planned 'export GPU_REVAMPED_HIGH_THRESH=90 GPU_REVAMPED_PERCENTAGE_LABEL= GPU_REVAMPED_INTERVAL=3 GPU_REVAMPED_POPUP_KEY=F8 GPU_REVAMPED_POPUP_WIDTH=90%; '

  # Assert
  [[ "${lines[0]}" == "bind-key -N GPU details F8 run-shell "*"gpu-revamped' --popup-width '90%' --interval '3' --high-thresh '90' --percentage-label '' popup" ]]
  [[ "${lines[1]}" == "set-option -gq status-right #('"*"gpu-revamped' --popup-width '90%%' --interval '3' --high-thresh '90' --percentage-label '' status gpu_percentage)" ]]
}

@test "plan - a percent sign and a hash in a carried value are doubled for the job" {
  # Arrange
  var @revamped_breakpoints off
  var status-right '#{gpu_percentage}'
  option popup_key off

  # Act
  planned 'export GPU_REVAMPED_PERCENTAGE_FORMAT="a#b %s%%"; '

  # Assert
  [[ "${lines[0]}" == "set-option -gq status-right #('"*"gpu-revamped' --percentage-format 'a##b %%s%%%%' status gpu_percentage)" ]]
}

@test "plan - apply sends everything in one tmux call and clears a daemon's claim in jobs mode" {
  # Arrange
  var @revamped_breakpoints off
  var status-right '#{gpu_percentage}'

  # Act
  lib_run gpu 'gpu_revamped_apply'

  # Assert
  [[ "${status}" -eq 0 ]]
  run sends
  [[ "${#lines[@]}" -eq 2 ]]
  [[ "${lines[0]}" == "bind-key -N GPU details M-g run-shell "*" popup ; set-option -gq status-right #("*" status gpu_percentage) ; set-option -gq @gpu_revamped_published gpu_percentage" ]]
  [[ "${lines[1]}" == "set-option -gqu @gpu_revamped_ticker_pid" ]]
}

@test "plan - when tmux refuses the batch each command is sent alone, and the bad one fails the run" {
  # Arrange
  var @revamped_breakpoints off
  local tool
  tool=$(tool_path)
  option popup_key F99
  var status-right '#{gpu_percentage}'
  printf '%s\n' "bind-key -N GPU details F99 run-shell ${tool} popup" >"${FAKE}/refused"

  # Act
  lib_run gpu 'gpu_revamped_apply'

  # Assert
  [[ "${status}" -eq 1 ]]
  run sent '^set-option -gq status-right #(.* status gpu_percentage)$'
  [[ "${output}" == "1" ]]
  holds published gpu_percentage
}

@test "plan - in options mode apply starts the daemon, which claims the ticker and publishes until another takes over" {
  # Arrange
  nvidia_host
  option popup_key off
  option render options
  option interval 1
  var status-right '#{gpu_percentage}'
  other_owner

  # Act
  lib_run gpu 'gpu_revamped_apply'

  # Assert
  [[ "${status}" -eq 0 ]]
  settled holds out_gpu_percentage "45%%"
  settled holds ticker_pid someone-else
  run sent '^set-option -gq @gpu_revamped_ticker_pid [0-9][0-9]*$'
  [[ "${output}" == "1" ]]
}

@test "plan - the daemon ends when another process owns the ticker" {
  # Arrange
  nvidia_host
  option published "gpu_fan"
  other_owner

  # Act
  tool daemon

  # Assert
  [[ "${status}" -eq 0 ]]
  holds out_gpu_fan "33%%"
  holds ticker_pid someone-else
}

@test "plan - the daemon publishes the medium and compact forms beside the full one" {
  # Arrange
  nvidia_host
  option published "gpu_temp"
  option temp_label 'T'
  other_owner

  # Act
  tool daemon

  # Assert
  [[ "${status}" -eq 0 ]]
  holds out_gpu_temp "T 62°C"
  holds out_gpu_temp_medium "62°C"
  holds out_gpu_temp_compact "62°"
}

@test "plan - the daemon publishes a figure that is empty as an empty option" {
  # Arrange
  linux
  option published "gpu_fan"
  other_owner

  # Act
  tool daemon

  # Assert
  [[ "${status}" -eq 0 ]]
  holds out_gpu_fan ""
}

@test "plan - the popup opens nvtop when it is installed, at the size the options give" {
  # Arrange
  quiet nvtop ':'
  quiet btop ':'
  option popup_width 90%
  option popup_height 50%

  # Act
  lib_run gpu 'gpu_revamped_popup'

  # Assert
  [[ "${status}" -eq 0 ]]
  logged "display-popup -E -w 90% -h 50% nvtop"
}

@test "plan - the popup watches rocm-smi, then nvidia-smi, then opens btop, then top" {
  # Arrange
  local script
  read -r -d '' script <<'SCRIPT' || :
for tools in "rocm-smi nvidia-smi btop" "nvidia-smi btop" "btop"; do for t in nvtop rocm-smi nvidia-smi btop; do rm -f "${BATS_TEST_TMPDIR}/stubs/${t}"; done; for t in ${tools}; do printf "#!/bin/sh\n" >"${BATS_TEST_TMPDIR}/stubs/${t}"; chmod +x "${BATS_TEST_TMPDIR}/stubs/${t}"; done; hash -r; gpu_revamped_monitor; printf "%s|" "${GPU_REVAMPED_MONITOR}"; done; for t in nvtop rocm-smi nvidia-smi btop; do rm -f "${BATS_TEST_TMPDIR}/stubs/${t}"; done; hash -r; gpu_revamped_monitor; printf "%s" "${GPU_REVAMPED_MONITOR}"
SCRIPT

  # Act
  lib_run gpu "${script}"

  # Assert
  [[ "${output}" == "watch -n 1 rocm-smi|watch -n 1 nvidia-smi|btop|top" ]]
}

@test "plan - the popup command the person sets wins" {
  # Arrange
  quiet nvtop ':'
  quiet glances ':'
  option popup_command "glances -t 2"

  # Act
  lib_run gpu 'gpu_revamped_popup'

  # Assert
  logged "display-popup -E -w 80% -h 80% glances -t 2"
}

@test "plan - a popup command that is not installed is named in a message with its hashes doubled" {
  # Arrange
  option popup_command "radeontop#1 -c"

  # Act
  lib_run gpu 'gpu_revamped_popup'

  # Assert
  [[ "${status}" -eq 0 ]]
  logged "display-message gpu-revamped: radeontop##1 is not installed"
  run sent display-popup
  [[ "${output}" == "0" ]]
}

@test "plan - a tmux older than 3.2 gets a message instead of a popup" {
  # Arrange
  tmux_is 3.1
  quiet nvtop ':'

  # Act
  lib_run gpu 'gpu_revamped_popup'

  # Assert
  [[ "${status}" -eq 0 ]]
  logged "display-message gpu-revamped: tmux 3.2+ is required for the GPU detail popup"
}

@test "plan - the version parser reads release candidates and next builds" {
  # Arrange
  local script
  read -r -d '' script <<'SCRIPT' || :
for text in "tmux 3.6" "tmux 3.3a" "tmux next-3.7" "tmux openbsd-7.4" "garbage"; do printf "[%s]" "$(gpu_revamped_parse_version "${text}")"; done; for pair in "3.6 3.2" "3.2 3.2" "3.1 3.2" "4.0 3.9" "2.9 3.0" "x 3.2" "3.2 x"; do if gpu_revamped_version_ge ${pair}; then printf "y"; else printf "n"; fi; done
SCRIPT

  # Act
  lib_run gpu "${script}"

  # Assert
  [[ "${output}" == "[3.6][3.3][3.7][7.4][]yynynnn" ]]
}
