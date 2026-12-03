#!/bin/sh
# Copyright (C) 2026 Admix Pty. Ltd.
# SPDX-License-Identifier: MIT OR Apache-2.0

# Only a non-empty top-level JSON string agent_id denotes a subagent. Ignore
# invalid input rather than letting it prevent the main session from starting.
if awk '
  {
    for (i = 1; i <= length($0); i++) {
      ch = substr($0, i, 1)
      if (quoted) {
        if (escaped) { escaped = 0; content = 1; continue }
        if (ch == "\\") { escaped = 1; content = 1; continue }
        if (ch == "\"") {
          quoted = 0
          if (checking && content) exit 1
          checking = 0
          if (depth == 1 && key_position) { target = (text == "agent_id"); key_position = 0 }
          continue
        }
        text = text ch
        content = 1
        continue
      }
      if (ch == "{") { depth++; if (depth == 1) key_position = 1 }
      else if (ch == "}") depth--
      else if (depth == 1 && ch == ",") { key_position = 1; target = 0 }
      else if (depth == 1 && ch == ":" && target) value_position = 1
      else if (ch == "\"") {
        quoted = 1; text = ""; content = 0
        checking = (depth == 1 && value_position && target)
        value_position = 0
      } else if (depth == 1 && value_position && ch !~ /[[:space:]]/) value_position = 0
    }
  }
' ; then
  :
else
  exit 0
fi

# A background timer bounds the command even on macOS, which has no `timeout`.
# Save output to a file so a child of a hanging golf process cannot keep a
# command-substitution pipe open after golf is killed.
version='golf is not installed'
# sh does not search the current directory unless PATH contains it. If PATH
# explicitly resolves golf from the project directory (including a directory
# symlink), do not execute that project-supplied program at session start.
golf_exe=$(command -v golf 2>/dev/null) || golf_exe=
case "$golf_exe" in
  */*) golf_dir=${golf_exe%/*}; [ -n "$golf_dir" ] || golf_dir=/ ;;
  *) golf_dir=. ;;
esac
project_dir=$(pwd -P 2>/dev/null) || project_dir=
golf_dir=$(CDPATH= cd -P "$golf_dir" 2>/dev/null && pwd -P) || golf_dir=
if [ -n "$golf_exe" ] && [ -n "$golf_dir" ] && [ "$golf_dir" != "$project_dir" ]; then
  version_file=$(mktemp "${TMPDIR:-${TMP:-/tmp}}/golf-hook.XXXXXXXX" 2>/dev/null)
else
  version_file=
fi
if [ -n "$version_file" ]; then
  "$golf_exe" --version >"$version_file" 2>/dev/null &
  golf_pid=$!
  (sleep 2; kill "$golf_pid" 2>/dev/null) >/dev/null 2>&1 &
  timer_pid=$!
  wait "$golf_pid" 2>/dev/null
  result=$?
  kill "$timer_pid" 2>/dev/null
  wait "$timer_pid" 2>/dev/null
  if [ "$result" -eq 0 ]; then
    IFS= read -r first_line < "$version_file" || :
    if [ -n "$first_line" ]; then version=$first_line; fi
  fi
  rm -f "$version_file"
fi
printf '%s\n' "$version"
printf '%s\n' 'For designing, changing, checking or reviewing mechanical parts, assemblies or STEP files, use the golf skill.'
if [ "${CLAUDE_CODE_REMOTE:-}" = true ]; then
  printf '%s\n' 'Remote Claude session: use the Claude artifact route in the golf skill for a web viewer.'
fi
exit 0
