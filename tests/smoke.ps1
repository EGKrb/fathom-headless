<#
.SYNOPSIS
Runs tests\smoke.txt with a Fathom headless package and checks the exported trace.

.EXAMPLE
.\tests\smoke.ps1 -Package dist\fathom-headless -Target .\target64.exe -Arch x64
#>
param(
    [Parameter(Mandatory = $true)]
    [string] $Package,

    [Parameter(Mandatory = $true)]
    [string] $Target,

    [ValidateSet('x64', 'x32')]
    [string] $Arch = 'x64',

    [int] $TimeoutSeconds = 180,

    # also run the emulator (tests\smoke-emu.txt): needs ExtraCmds and Python with the emulator's packages
    [switch] $Emulator,

    # also run NoVmp and remill (tests\smoke-tools.txt): needs ExtraCmds
    [switch] $Tools,

    # also run Sextant (tests\smoke-sextant.txt): needs ExtraCmds and sextant\ in the package
    # (fathom-headless_<version>_sextant.zip extracted over it)
    [switch] $Sextant,

    # also run DiE-Helper (tests\smoke-die.txt): needs ExtraCmds and die\ in the package
    # (fathom-headless_<version>_die.zip extracted over it)
    [switch] $Die,

    # only warn when pybridge or ExtraCmds is not loaded (a package built from Fathom 1.14.0 or older without
    # -ExtraCmdsX64 has no ExtraCmds x64), and skip -Emulator, -Tools, -Sextant and -Die then
    [switch] $AllowMissingPlugins
)

$ErrorActionPreference = 'Stop'
$Package = (Resolve-Path $Package).Path
$out = Join-Path ([IO.Path]::GetTempPath()) ("fathom-headless-smoke-$Arch-" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
& (Join-Path $Package 'run-headless.ps1') -Template (Join-Path $PSScriptRoot 'smoke.txt') -Target $Target -Arch $Arch -OutDir $out -TimeoutSeconds $TimeoutSeconds
$log = Get-Content -Raw (Join-Path $out 'headless.log')
if ($LASTEXITCODE -ne 0 -or $log -notmatch '\[template\] done') { throw "headless run failed, see $out\headless.log" }
foreach ($plugin in 'pybridge', 'ExtraCmds') {
    if ($log -notmatch "\[pluginload\] $plugin") {
        if (-not $AllowMissingPlugins) { throw "plugin $plugin was not loaded, see $out\headless.log" }
        Write-Warning "plugin $plugin was not loaded"
    }
}
$json = Get-Content -Raw (Join-Path $out 'trace.json') | ConvertFrom-Json
$count = $json.instructions.Count
if ($count -lt 100) { throw "trace.json has only $count instructions" }
$lines = (Get-Content (Join-Path $out 'trace.log')).Count
if ($lines -ne $count) { throw "trace.log has $lines lines, trace.json $count instructions" }
# .ftt (Time Travel): header "FTT1", index footer "FTTX" in the last 16 bytes
$ftt = [IO.File]::ReadAllBytes((Join-Path $out 'trace.ftt'))
$ascii = [Text.Encoding]::ASCII
if ($ftt.Length -lt 32 -or $ascii.GetString($ftt, 0, 4) -ne 'FTT1' -or $ascii.GetString($ftt, $ftt.Length - 8, 4) -ne 'FTTX') { throw 'trace.ftt is not a .ftt file' }
"smoke $Arch OK: $count instructions exported (JSON + Tenet + .ftt), output in $out"
$extraCmds = $log -match '\[pluginload\] ExtraCmds'
if (($Emulator -or $Tools -or $Sextant -or $Die) -and -not $extraCmds) { Write-Warning "emulator and tools: ExtraCmds is not in the $Arch package, skipped"; return }
if ($Emulator) {
    $emu = Join-Path ([IO.Path]::GetTempPath()) ("fathom-headless-emu-$Arch-" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
    & (Join-Path $Package 'run-headless.ps1') -Template (Join-Path $PSScriptRoot 'smoke-emu.txt') -Target $Target -Arch $Arch -OutDir $emu -TimeoutSeconds $TimeoutSeconds
    $log = Get-Content -Raw (Join-Path $emu 'headless.log')
    if ($log -notmatch '\[emu\] lstrlenA 5\b') { throw "emu.call failed, see $emu\headless.log" }
    if ($log -notmatch '\[emu\] exit (\d+)') { throw "emu.run did not run the target to its exit, see $emu\headless.log" }
    "smoke $Arch emulator OK: lstrlenA(hello) = 5 in the emulator, the target ran to its exit (code $($Matches[1]))"
}
if ($Tools) {
    $toolsOut = Join-Path ([IO.Path]::GetTempPath()) ("fathom-headless-tools-$Arch-" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
    & (Join-Path $Package 'run-headless.ps1') -Template (Join-Path $PSScriptRoot 'smoke-tools.txt') -Target $Target -Arch $Arch -OutDir $toolsOut -TimeoutSeconds $TimeoutSeconds
    $log = Get-Content -Raw (Join-Path $toolsOut 'headless.log')
    if ($log -notmatch '\[tools\] novmp 0\b') { throw "novmp did not run NoVmp on the target, see $toolsOut\headless.log" }
    if ($log -notmatch '\[tools\] remill (\d+)' -or [int]$Matches[1] -lt 20) { throw "remill.lift did not lift the entry point, see $toolsOut\headless.log" }
    $lines = $Matches[1]
    if ($log -notmatch '\[tools\] vmpeel 0\b') { throw "vmpeel.scan did not scan the target, see $toolsOut\headless.log" }
    "smoke $Arch tools OK: NoVmp ran on the target (no virtual machine), remill lifted the entry point ($lines lines of LLVM IR), vmpeel scanned it (no VM entry)"
}
if ($Sextant) {
    if (-not (Test-Path (Join-Path $Package 'sextant\sextant.exe'))) { throw "no sextant\ in $Package (extract fathom-headless_<version>_sextant.zip over it)" }
    $sextantOut = Join-Path ([IO.Path]::GetTempPath()) ("fathom-headless-sextant-$Arch-" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
    & (Join-Path $Package 'run-headless.ps1') -Template (Join-Path $PSScriptRoot 'smoke-sextant.txt') -Target $Target -Arch $Arch -OutDir $sextantOut -TimeoutSeconds $TimeoutSeconds
    $log = Get-Content -Raw (Join-Path $sextantOut 'headless.log')
    if ($log -notmatch '\[sextant\] decompile 1\b') { throw "sextant.decompile gave no C, see $sextantOut\headless.log" }
    if ($log -notmatch '\[sextant\] names (\d+)') { throw "sextant.names did not run, see $sextantOut\headless.log" }
    "smoke $Arch Sextant OK: the entry point decompiled by Sextant, $($Matches[1]) functions labelled from its signatures"
}
if ($Die) {
    if (-not (Test-Path (Join-Path $Package 'die\diec.exe'))) { throw "no die\ in $Package (extract fathom-headless_<version>_die.zip over it)" }
    $dieOut = Join-Path ([IO.Path]::GetTempPath()) ("fathom-headless-die-$Arch-" + [Guid]::NewGuid().ToString('N').Substring(0, 8))
    & (Join-Path $Package 'run-headless.ps1') -Template (Join-Path $PSScriptRoot 'smoke-die.txt') -Target $Target -Arch $Arch -OutDir $dieOut -TimeoutSeconds $TimeoutSeconds
    $log = Get-Content -Raw (Join-Path $dieOut 'headless.log')
    if ($log -notmatch '\[die\] scan (\d+)' -or [int]$Matches[1] -lt 1) { throw "die.scan detected nothing, see $dieOut\headless.log" }
    $detections = $Matches[1]
    if ($log -notmatch 'Compiler: Microsoft Visual C/C\+\+') { throw "die.scan did not name the compiler, see $dieOut\headless.log" }
    if ($log -notmatch '(?m)^verdict: ' -or $log -notmatch '\[die\] packing (\d+)') { throw "die.packing gave no verdict, see $dieOut\headless.log" }
    $packing = $Matches[1]
    if ($log -notmatch '\[die\] memory (\d+)') { throw "die.packing on the image read from memory did not run, see $dieOut\headless.log" }
    "smoke $Arch DiE-Helper OK: $detections detection(s) (the compiler named), packing $packing/100 in the file and $($Matches[1])/100 in memory"
}
