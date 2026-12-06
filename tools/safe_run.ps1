param([string]$Script, [string]$Out, [int]$MaxMB = 1024, [int]$MaxSec = 30, [string]$Flags = '')
# Runs luau.exe on $Script (env vars inherited), killing it if it uses more than
# $MaxMB of memory or runs longer than $MaxSec. Prints the exit code (or KILLED).
# $Flags: extra luau.exe arguments before the script (for example --no-codegen).
$ErrorActionPreference = 'Stop'
$exe = if ($env:LUAU_BIN) { $env:LUAU_BIN } else { Join-Path $PSScriptRoot '../target/release/luau.exe' }
$p = Start-Process -FilePath $exe -ArgumentList (("$Flags `"$Script`"").Trim()) -WindowStyle Hidden -PassThru -RedirectStandardOutput $Out -RedirectStandardError "$Out.err"
try { $p.PriorityClass = 'Idle' } catch { if (-not $p.HasExited) { throw } }
# (reading the handle now makes ExitCode available after the process ends)
$null = $p.Handle
$sw = [Diagnostics.Stopwatch]::StartNew()
while (-not $p.HasExited) {
    Start-Sleep -Milliseconds 100
    try { $p.Refresh() } catch {}
    if (-not $p.HasExited -and ($p.WorkingSet64 / 1MB -gt $MaxMB -or $sw.Elapsed.TotalSeconds -gt $MaxSec)) {
        Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
        Write-Output ("KILLED mem={0}MB t={1:N1}s" -f [int]($p.WorkingSet64 / 1MB), $sw.Elapsed.TotalSeconds)
        exit 0
    }
}
Write-Output ("exit {0}" -f $p.ExitCode)
