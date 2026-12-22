#!/usr/bin/env bash
# PostToolUse(Agent|Task|Skill|Workflow): append an activity line to .forge/activity.log
set -u
. "$(dirname "$0")/lib.sh"
input=$(cat)
root="${CLAUDE_PROJECT_DIR:-$PWD}"
[ -d "$root/.forge" ] || exit 0
tool=$(json_get "$input" "tool_name")
who=$(json_get "$input" "tool_input.subagent_type")
[ -z "$who" ] && who=$(json_get "$input" "tool_input.skill")
[ -z "$who" ] && who=$(json_get "$input" "tool_input.name")
what=$(json_get "$input" "tool_input.description")
printf '%s\t%s\t%s\t%s\n' "$(date -u +%FT%TZ)" "$tool" "${who:--}" "$(printf '%s' "${what:--}" | tr '\t\n' '  ' | cut -c1-120)" >> "$root/.forge/activity.log"
exit 0
