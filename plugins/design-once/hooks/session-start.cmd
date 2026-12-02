: # Copyright (C) 2026 Admix Pty. Ltd.
: # SPDX-License-Identifier: MIT OR Apache-2.0
: << 'CMDBLOCK'
@echo off
REM cmd cannot safely parse agent_id from JSON. Print for subagents as well.
REM Do not launch any executable from the project or PATH on Windows.
echo For designing, changing, checking or reviewing mechanical parts, assemblies or STEP files, use the golf skill.
exit /b 0
CMDBLOCK

# Copyright (C) 2026 Admix Pty. Ltd.
# SPDX-License-Identifier: MIT OR Apache-2.0
# Unix and Git Bash: use the shell implementation without requiring Node.
case "$0" in
  */*|*\\*) script_dir="${0%[/\\]*}" ;;
  *) script_dir=. ;;
esac
plugin_root=${CLAUDE_PLUGIN_ROOT:-${script_dir}/..}
case "$plugin_root" in
  [A-Za-z]:[\\/]*)
    # Git Bash may receive a Windows-form plugin root from Claude Code.
    if command -v cygpath >/dev/null 2>&1; then
      plugin_root=$(cygpath -u "$plugin_root")
    fi
    ;;
esac
sh "${plugin_root}/hooks/session-start.sh" || :
exit 0
