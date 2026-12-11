#!/bin/sh

[ -n "${GPU_REVAMPED_PLAN_LOADED:-}" ] && return 0
GPU_REVAMPED_PLAN_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/state.sh
. "${REVAMPED_LIB:?}/state.sh"
# shellcheck source=SCRIPTDIR/../lib/platform.sh
. "${REVAMPED_LIB}/platform.sh"
# shellcheck source=SCRIPTDIR/../lib/command.sh
. "${REVAMPED_LIB}/command.sh"
# shellcheck source=SCRIPTDIR/../lib/tmux.sh
. "${REVAMPED_LIB}/tmux.sh"

gpu_revamped_format() {
  printf '%s\n' "${GPU_REVAMPED_SETTINGS}" | awk -F '\t' -v live="${GPU_REVAMPED_LIVE}" '{ printf "%s#{@gpu_revamped_%s}", (NR > 1 ? "\t" : ""), $1 } END { count = split(live, name, " "); for (i = 1; i <= count; i++) { printf "\t#{@gpu_revamped_%s}", name[i] } }'
}

gpu_revamped_resolve() {
  gpu_revamped_resolve_rows="${GPU_REVAMPED_SETTINGS}" gpu_revamped_resolve_values="$1" awk -v live="${GPU_REVAMPED_LIVE}" "${REVAMPED_TMUX_CODEC}"'
    BEGIN {
      count = split(ENVIRON["gpu_revamped_resolve_rows"], rows, "\n")
      split(ENVIRON["gpu_revamped_resolve_values"], given, "\t")
      for (i = 1; i <= count; i++) {
        at = index(rows[i], "\t")
        if (at == 0) { at = length(rows[i]) + 1 }
        name[i] = substr(rows[i], 1, at - 1)
        value[i] = (given[i] != "") ? given[i] : revamped_encode(substr(rows[i], at + 1))
        key = "GPU_REVAMPED_" toupper(name[i])
        if (key in ENVIRON) { value[i] = revamped_encode(ENVIRON[key]) }
      }
      for (i = 1; i <= count; i++) { print name[i] "\t" value[i] }
      extra = split(live, state, " ")
      for (i = 1; i <= extra; i++) { print state[i] "\t" given[count + i] }
    }
  '
}

gpu_revamped_setting_rows() {
  gpu_revamped_setting_rows_format=$(gpu_revamped_format) || return
  gpu_revamped_setting_rows_live=$(revamped_tmux_fields "${gpu_revamped_setting_rows_format}") || return
  gpu_revamped_resolve "${gpu_revamped_setting_rows_live}"
}

gpu_revamped_load() {
  gpu_revamped_load_values=$(gpu_revamped_setting_rows) || return
  while IFS='	' read -r gpu_revamped_load_name gpu_revamped_load_value; do
    revamped_tmux_decode "${gpu_revamped_load_value}" || return
    eval "GPU_REVAMPED_S_${gpu_revamped_load_name}=\${REVAMPED_TMUX_VALUE}"
  done <<EOF
${gpu_revamped_load_values}
EOF
}

gpu_revamped_parse_version() {
  printf '%s\n' "$1" | sed -En 's/^tmux[ -]([a-z]+-)?([0-9]+\.[0-9]+).*/\2/p'
}

gpu_revamped_version_ge() {
  case "$1:$2" in
  *[!0-9.:]* | :* | *:) return 1 ;;
  *) ;;
  esac
  gpu_revamped_version_ge_have="${1%%.*}"
  gpu_revamped_version_ge_want="${2%%.*}"
  [ "${gpu_revamped_version_ge_have}" -gt "${gpu_revamped_version_ge_want}" ] && return 0
  [ "${gpu_revamped_version_ge_have}" -eq "${gpu_revamped_version_ge_want}" ] || return 1
  gpu_revamped_version_ge_have="${1#*.}"
  gpu_revamped_version_ge_want="${2#*.}"
  [ "${gpu_revamped_version_ge_have%%.*}" -ge "${gpu_revamped_version_ge_want%%.*}" ]
}

gpu_revamped_emit() {
  for gpu_revamped_emit_arg in "$@"; do
    case "${gpu_revamped_emit_arg}" in
    *\;) gpu_revamped_emit_arg="${gpu_revamped_emit_arg%;}\\;" ;;
    *) ;;
    esac
    revamped_tmux_word "${gpu_revamped_emit_arg}"
    GPU_REVAMPED_PLAN="${GPU_REVAMPED_PLAN}${REVAMPED_TMUX_VALUE:-${GPU_REVAMPED_EMPTY}}
"
  done
  GPU_REVAMPED_PLAN="${GPU_REVAMPED_PLAN}
"
}

gpu_revamped_literal() {
  printf '%s\n' "$1" | sed -e "s/'/'\\\\''/g" -e "s/#/'\"\$(printf '%b' '\\\\0043')\"'/g" -e "1s/^/'/" -e "\$s/\$/'/"
}

gpu_revamped_send() {
  set --
  gpu_revamped_send_sep=""
  while IFS= read -r gpu_revamped_send_line; do
    if [ -z "${gpu_revamped_send_line}" ]; then
      [ "$#" -eq 0 ] || gpu_revamped_send_sep=";"
      continue
    fi
    [ -z "${gpu_revamped_send_sep}" ] || set -- "$@" "${gpu_revamped_send_sep}"
    gpu_revamped_send_sep=""
    [ "${gpu_revamped_send_line}" != "${GPU_REVAMPED_EMPTY}" ] || gpu_revamped_send_line=""
    revamped_tmux_unword "${gpu_revamped_send_line}" || return
    set -- "$@" "${REVAMPED_TMUX_VALUE}"
  done <<PLAN
${GPU_REVAMPED_PLAN}
PLAN
  [ "$#" -gt 0 ] || return 0
  tmux "$@" 2>/dev/null
}

gpu_revamped_send_each() {
  gpu_revamped_send_each_status=0
  set --
  while IFS= read -r gpu_revamped_send_each_line; do
    if [ -n "${gpu_revamped_send_each_line}" ]; then
      [ "${gpu_revamped_send_each_line}" != "${GPU_REVAMPED_EMPTY}" ] || gpu_revamped_send_each_line=""
      revamped_tmux_unword "${gpu_revamped_send_each_line}" || return
      set -- "$@" "${REVAMPED_TMUX_VALUE}"
      continue
    fi
    [ "$#" -gt 0 ] || continue
    tmux "$@" || gpu_revamped_send_each_status=1
    set --
  done <<PLAN
${GPU_REVAMPED_PLAN}
PLAN
  return "${gpu_revamped_send_each_status}"
}

gpu_revamped_deliver() {
  ! gpu_revamped_send || return 0
  gpu_revamped_send_each
}

gpu_revamped_lines() {
  printf '%s' "${GPU_REVAMPED_PLAN}" | awk -v lines="${REVAMPED_TMUX_LINES}" -v empty="${GPU_REVAMPED_EMPTY}" 'index($0, lines) == 1 { $0 = substr($0, length(lines) + 1) } $0 == empty { $0 = "\"\"" } $0 == "" && line != "" { print line; line = ""; next } $0 == "" { next } { line = (line == "" ? $0 : line " " $0) } END { if (line != "") { print line } }'
}

gpu_revamped_json() {
  printf '%s' "${GPU_REVAMPED_PLAN}" | awk -v lines="${REVAMPED_TMUX_LINES}" -v empty="${GPU_REVAMPED_EMPTY}" '
    function quote(s, kept,    out, i, c) {
      out = ""
      for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (c == "\\" && !kept) { out = out "\\\\" } else if (c == "\"") { out = out "\\\"" } else { out = out c }
      }
      return "\"" out "\""
    }
    /^$/ { if (args != "") { rows = rows (rows == "" ? "" : ",") "[" args "]" } args = ""; next }
    $0 == empty { $0 = "" }
    { args = args (args == "" ? "" : ",") (index($0, lines) == 1 ? quote(substr($0, length(lines) + 1), 1) : quote($0, 0)) }
    END {
      if (args != "") { rows = rows (rows == "" ? "" : ",") "[" args "]" }
      print "{\"bindings\":[" rows "]}"
    }
  '
}

gpu_revamped_bindings() {
  printf '%s' "${GPU_REVAMPED_PLAN}" | awk 'previous == "" && $0 == "bind-key" { count++ } { previous = $0 } END { print count + 0 }'
}

gpu_revamped_setting_name() {
  gpu_revamped_setting_name_raw=$(printf '%s\n' "${1#--}" | tr '-' '_') || return
  case " ${GPU_REVAMPED_NAMES} " in
  *" ${gpu_revamped_setting_name_raw} "*) printf '%s\n' "${gpu_revamped_setting_name_raw}" ;;
  *) printf '\n' ;;
  esac
}

gpu_revamped_bind() {
  case "$1" in
  "" | off) return 0 ;;
  *) ;;
  esac
  gpu_revamped_bind_key="$1" gpu_revamped_bind_note="$2"
  shift 2
  set -- "${gpu_revamped_bind_key}" "$@"
  [ "${GPU_REVAMPED_NOTES}" != 1 ] || set -- -N "${gpu_revamped_bind_note}" "$@"
  gpu_revamped_emit bind-key "$@"
}

gpu_revamped_job_quote() {
  printf '%s\n' "$1" | sed -e "s/'/'\\\\''/g" -e 's/#/##/g' -e 's/%/%%/g' -e "1s/^/'/" -e "\$s/\$/'/"
}

gpu_revamped_carried() {
  gpu_revamped_carried_env=$(env) || return
  gpu_revamped_carried_set=$(printf '%s\n' "${gpu_revamped_carried_env}" | sed -n 's/^GPU_REVAMPED_\([A-Z_]*\)=\(.*\)$/\1 \2/p') || return
  [ -n "${gpu_revamped_carried_set}" ] || return 0
  printf '%s\n' "${gpu_revamped_carried_set}" | GPU_REVAMPED_WANTED="${GPU_REVAMPED_CARRIED}" awk '
    BEGIN { count = split(ENVIRON["GPU_REVAMPED_WANTED"], name, " "); for (i = 1; i <= count; i++) { wanted[toupper(name[i])] = i } }
    {
      key = $1
      if (!(key in wanted)) { next }
      given[wanted[key]] = 1
      value[wanted[key]] = substr($0, length(key) + 2)
    }
    END {
      for (i = 1; i <= count; i++) {
        if (!given[i]) { continue }
        flag = name[i]
        gsub(/_/, "-", flag)
        print flag "\t" value[i]
      }
    }
  '
}

gpu_revamped_tools() {
  gpu_revamped_tools_path="${REVAMPED_LIB%/lib}/bin/gpu-revamped"
  GPU_REVAMPED_TOOL=$(gpu_revamped_literal "${gpu_revamped_tools_path}") || return
  GPU_REVAMPED_JOB=$(gpu_revamped_job_quote "${gpu_revamped_tools_path}") || return
  gpu_revamped_tools_rows=$(gpu_revamped_carried) || return
  while IFS='	' read -r gpu_revamped_tools_flag gpu_revamped_tools_value; do
    [ -n "${gpu_revamped_tools_flag}" ] || continue
    GPU_REVAMPED_TOOL="${GPU_REVAMPED_TOOL} --${gpu_revamped_tools_flag} $(gpu_revamped_literal "${gpu_revamped_tools_value}")" || return
    GPU_REVAMPED_JOB="${GPU_REVAMPED_JOB} --${gpu_revamped_tools_flag} $(gpu_revamped_job_quote "${gpu_revamped_tools_value}")" || return
  done <<EOF
${gpu_revamped_tools_rows}
EOF
}

gpu_revamped_held() {
  gpu_revamped_held_keys=$(tmux list-keys -T prefix 2>/dev/null) || gpu_revamped_held_keys=""
  printf '%s' "${gpu_revamped_held_keys}" | awk '
    {
      at = 2
      if ($at == "-r") { at++ }
      if ($at == "-T") { at += 2 }
      key = $at
      if (key ~ /^\\./) { key = substr(key, 2) }
      rest = ""
      for (i = at + 1; i <= NF; i++) { rest = rest " " $i }
      if (index(rest, "gpu-revamped") == 0) { printf "%s ", key }
    }
  '
}

gpu_revamped_now() {
  GPU_REVAMPED_NOW=$(date +%s 2>/dev/null) || GPU_REVAMPED_NOW=0
}

gpu_revamped_version() {
  gpu_revamped_version_raw=$(tmux -V 2>/dev/null) || gpu_revamped_version_raw=""
  GPU_REVAMPED_TMUX=$(gpu_revamped_parse_version "${gpu_revamped_version_raw}")
}

gpu_revamped_store() {
  gpu_revamped_emit set-option -gq "@gpu_revamped_$1" "$2"
  IFS= read -r "GPU_REVAMPED_S_$1" <<EOF
$2
EOF
}

gpu_revamped_plan_keys() {
  case "${GPU_REVAMPED_S_popup_key}: ${GPU_REVAMPED_KEYS} " in
  "${GPU_REVAMPED_DEFAULT_POPUP_KEY}:"*" ${GPU_REVAMPED_DEFAULT_POPUP_KEY} "*) GPU_REVAMPED_SKIPPED="${GPU_REVAMPED_SKIPPED}${GPU_REVAMPED_SKIPPED:+ }${GPU_REVAMPED_DEFAULT_POPUP_KEY}" ;;
  *) gpu_revamped_bind "${GPU_REVAMPED_S_popup_key}" "GPU details" run-shell "${GPU_REVAMPED_TOOL} popup" ;;
  esac
}

gpu_revamped_replaced() {
  printf '%s\n' "$1" | GPU_REVAMPED_PUT="${GPU_REVAMPED_JOB}" awk -v mode="${GPU_REVAMPED_S_render}" -v kinds="${GPU_REVAMPED_METRICS}" '
    BEGIN {
      command = ENVIRON["GPU_REVAMPED_PUT"]
      count = split(kinds, kind, " ")
    }
    {
      line = $0
      for (i = 1; i <= count; i++) {
        holder = "#{" kind[i] "}"
        target = (mode == "options") ? "#{E:@gpu_revamped_out_" kind[i] "}" : "#(" command " status " kind[i] ")"
        done = ""
        while ((at = index(line, holder)) > 0) {
          done = done substr(line, 1, at - 1) target
          line = substr(line, at + length(holder))
        }
        line = done line
      }
      print line
    }
  '
}

gpu_revamped_used() {
  printf '%s\n' "$1" | awk -v kinds="${GPU_REVAMPED_METRICS}" '
    BEGIN { count = split(kinds, kind, " ") }
    { text = text $0 " " }
    END {
      out = ""
      for (i = 1; i <= count; i++) {
        if (index(text, "#{" kind[i] "}") > 0 || index(text, "@gpu_revamped_out_" kind[i] "}") > 0 || index(text, " status " kind[i] ")") > 0) { out = out (out == "" ? "" : " ") kind[i] }
      }
      print out
    }
  '
}

gpu_revamped_plan_status() {
  gpu_revamped_plan_status_all=""
  for gpu_revamped_plan_status_option in status-left status-right; do
    gpu_revamped_plan_status_now=$(tmux show-option -gqv "${gpu_revamped_plan_status_option}" 2>/dev/null) || gpu_revamped_plan_status_now=""
    gpu_revamped_plan_status_all="${gpu_revamped_plan_status_all} ${gpu_revamped_plan_status_now}"
    case "${gpu_revamped_plan_status_now}" in
    *"#{gpu_"*"}"* | *"#{gram_"*"}"*) gpu_revamped_plan_status_new=$(gpu_revamped_replaced "${gpu_revamped_plan_status_now}") || return ;;
    *) continue ;;
    esac
    [ "${gpu_revamped_plan_status_new}" != "${gpu_revamped_plan_status_now}" ] || continue
    gpu_revamped_emit set-option -gq "${gpu_revamped_plan_status_option}" "${gpu_revamped_plan_status_new}"
  done
  gpu_revamped_plan_status_used=$(gpu_revamped_used "${gpu_revamped_plan_status_all}") || return
  [ "${gpu_revamped_plan_status_used}" = "${GPU_REVAMPED_S_published}" ] || gpu_revamped_emit set-option -gq @gpu_revamped_published "${gpu_revamped_plan_status_used}"
  GPU_REVAMPED_S_published="${gpu_revamped_plan_status_used}"
}

gpu_revamped_plan() {
  gpu_revamped_load || return
  gpu_revamped_version || return
  GPU_REVAMPED_NOTES=0
  ! gpu_revamped_version_ge "${GPU_REVAMPED_TMUX}" "${GPU_REVAMPED_NOTES_SINCE}" || GPU_REVAMPED_NOTES=1
  gpu_revamped_tools || return
  GPU_REVAMPED_KEYS=$(gpu_revamped_held) || return
  GPU_REVAMPED_PLAN="" GPU_REVAMPED_SKIPPED=""
  gpu_revamped_plan_keys
  gpu_revamped_plan_status
}

gpu_revamped_apply() {
  gpu_revamped_plan || return
  gpu_revamped_apply_status=0
  gpu_revamped_deliver || gpu_revamped_apply_status=1
  if [ "${GPU_REVAMPED_S_render}" = options ]; then
    revamped_ticker_start "${REVAMPED_LIB%/lib}/bin/gpu-revamped" || return
  else
    tmux set-option -gqu @gpu_revamped_ticker_pid 2>/dev/null || :
  fi
  return "${gpu_revamped_apply_status}"
}
