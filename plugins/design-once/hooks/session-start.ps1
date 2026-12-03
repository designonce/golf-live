# Copyright (C) 2026 Admix Pty. Ltd.
# SPDX-License-Identifier: MIT OR Apache-2.0

$ErrorActionPreference = 'Stop'
$skill = 'For designing, changing, checking or reviewing mechanical parts, assemblies or STEP files, use the golf skill.'

try {
    $inputJson = [Console]::In.ReadToEnd() | ConvertFrom-Json
    if ($inputJson -and $inputJson.agent_id -is [string] -and $inputJson.agent_id.Length -gt 0) {
        exit 0
    }
} catch {
    # Malformed input must not interrupt the session.
}

[Console]::Out.WriteLine($skill)
exit 0
