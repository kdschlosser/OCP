# PowerShell counterpart of logged.sh: runs one workflow step, showing its output
# as usual and also saving it to $RUNNER_TEMP\build-logs\NN-<LOG_NAME>.log.
#
# Used as a workflow shell:
#   shell: powershell -NoProfile -ExecutionPolicy Bypass -File .github/ci/logged.ps1 {0}
#
# Not routed through logged.sh on purpose: starting PowerShell from Git Bash
# puts Git's Unix tools (find, link, ...) on PATH ahead of the Windows and MSVC
# ones.
param(
    [Parameter(Mandatory = $true)]
    [string]$Script
)

$logDir = Join-Path $env:RUNNER_TEMP 'build-logs'
New-Item -ItemType Directory -Force $logDir | Out-Null

$name = $env:LOG_NAME
if (-not $name) { $name = $env:GITHUB_ACTION }
$number = @(Get-ChildItem $logDir -Filter '*.log').Count + 1
$logFile = Join-Path $logDir ('{0:d2}-{1}.log' -f $number, $name)

$env:LOGGED_SCRIPT = $Script
$writer = New-Object System.IO.StreamWriter($logFile, $false, (New-Object System.Text.UTF8Encoding($false)))
$writer.AutoFlush = $true
try {
    # cmd merges stderr into stdout before this PowerShell sees it. Merging
    # inside PowerShell 5.1 would turn every stderr line into an error record.
    cmd.exe /d /c 'powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ". $env:LOGGED_SCRIPT" 2>&1' |
        ForEach-Object {
            $writer.WriteLine($_)
            $_
        }
    $code = $LASTEXITCODE
}
finally {
    $writer.Dispose()
}
exit $code
