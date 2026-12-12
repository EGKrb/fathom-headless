# Fathom headless

[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-blue.svg)](LICENSE) [![Platform: Windows](https://img.shields.io/badge/Platform-Windows%20x86%2Fx64-0078D6.svg)](#) [![Based on x64dbg](https://img.shields.io/badge/based%20on-x64dbg-444.svg)](https://github.com/x64dbg/x64dbg) [![Smoke test](https://github.com/EGKrb/fathom-headless/actions/workflows/smoke.yml/badge.svg)](https://github.com/EGKrb/fathom-headless/actions/workflows/smoke.yml)

**Fathom headless** is the **command-line edition** of [Fathom](https://github.com/EGKrb/Fathom), the reverse-engineering toolkit built on [x64dbg](https://github.com/x64dbg/x64dbg): `headless.exe` and the full debug engine for **x64 and x32**, without the Qt GUI. It debugs Windows programs from a script, from standard input, from PowerShell templates or from Python — on a server, in a sandbox VM, in CI, over SSH.

🌐 **Website:** <https://egkrb.github.io/fathom-headless/> · 🇫🇷 [Lire en français](README.fr.md) · [⬇ Latest release](https://github.com/EGKrb/fathom-headless/releases/latest)

```
PS> .\x64\headless.exe -cf trace.txt
...
Trace finished after 2000 steps!
Exported 2000 instructions (1 threads, 0 context switches) to C:\work\trace.json
Exported 2000 instructions (1 threads, 0 context switches) to C:\work\trace.log
```

| | Fathom | Fathom headless |
|---|---|---|
| Debug engine, commands, scripts, expressions | ✅ | ✅ (same build) |
| `TraceExport` → JSON / CSV / Tenet / Frinet / `.ftt` (Time Travel) | ✅ | ✅ |
| Time Travel: `tt.*` commands (seek, step back, find, memory at an instant) | ✅ | ✅ (commands; the tab needs the GUI) |
| Trace recording about 2.5x faster, thread order of a trace (exact / approximate, `tt.info`, JSON `cpu`) | ✅ | ✅ |
| Emulator: `emu.*` (a function, or the whole program with its threads, children, windows, network and 3D APIs, in dumpulator) | ✅ | ✅ (needs Python 3.9+) |
| Analysis tools: Triton, Ghidra's decompiler, NoVmp (`novmp`, x64 and x86), vmpeel (`vmpeel.*`), remill (`remill.lift`), angr / miasm (`angr.*`, `miasm.*`), `binja`, Sextant (`sextant.*`), DiE-Helper (`die.*`) | ✅ | ✅ (angr / miasm need Python 3.10+; rev.ng with `-IncludeRevng`; Sextant and DiE-Helper in archives of their own) |
| Plugins: pybridge, ExtraCmds, Triton, Decompiler, ScyllaHide, xAnalyzer | ✅ | ✅ (without the HvKdFusion and Time Travel tabs) |
| Script templates and launcher | ✅ | ✅ |
| Qt GUI (`x64dbg.exe`, `x32dbg.exe`), minidump viewer | ✅ | — |
| Download size | 137 MB | **82 MB** |

---

## Install

1. Download `fathom-headless_<version>.zip` from the [latest release](https://github.com/EGKrb/fathom-headless/releases/latest).
2. Extract it into a folder **you can write to** (e.g. `C:\Tools\fathom-headless`): like x64dbg, the engine keeps its settings and databases next to the executables unless you pass `-userdir`.
3. Use `x64\headless.exe` for 64-bit programs and `x32\headless.exe` for 32-bit programs.
4. Optionally, for the `sextant.*` commands: extract `fathom-headless_<version>_sextant.zip` of the same release into the same place (it adds `fathom-headless\sextant\`, Sextant's portable build, 135 MB); for the `die.*` commands, `fathom-headless_<version>_die.zip` (`fathom-headless\die\`, DiE-Helper with Qt 6, 110 MB).

```
fathom-headless\
  x64\  x32\            headless.exe, the engine (x64dbg.dll / x32dbg.dll, TitanEngine...), plugins\
  templates\            ready-made x64dbg scripts
  run-headless.ps1      runs a template against a target
  pybridge\             Python client and examples (pybridge plugin)
  hvkdfusion\  tools\   HvKdFusion / wineye scripts, PE-sieve
  novmp\  remill\       NoVmp / NoVmp32 + vtildump (novmp), remill-lift-17 + semantics (remill.lift)
  vmpeel\              vmpeel: its engines and Python side (vmpeel.*)
  sextant\             Sextant, portable (sextant.*), from fathom-headless_<version>_sextant.zip
  die\                 DiE-Helper: Detect It Easy + packing analysis (die.*), from fathom-headless_<version>_die.zip
  analysis\  binja\     angr / miasm scripts (angr.*, miasm.*), the Binary Ninja plugin
  licenses\             licenses of x64dbg and of the bundled components
```

## Four ways to use it

### 1. A script

```
// trace.txt
init "C:\samples\target.exe"
StartTraceRecording "C:\work\trace.trace64"
TraceIntoConditional 0, .2000
StopTraceRecording
TraceExport "C:\work\trace.trace64", "C:\work\trace.json"
TraceExport "C:\work\trace.trace64", "C:\work\trace.log", tenet
TraceExport "C:\work\trace.trace64", "C:\work\trace.ftt", ftt
tt.open "C:\work\trace.ftt"
tt.seek .1500
tt.regs
```

```powershell
.\x64\headless.exe -cf C:\work\trace.txt
```

`headless.exe` runs the script, then keeps reading commands from standard input; it exits when standard input is closed (`exit` or Ctrl+Z, Enter).

### 2. Interactive

```
PS> .\x64\headless.exe
init C:\samples\target.exe
bp kernelbase.CreateFileW
run
run
log "file: {utf16@rcx}"
StepOver
exit
```

`init` stops at the system breakpoint, the first `run` at the entry point, the second one in `CreateFileW`, where `rcx` holds the first argument (x64).

Every x64dbg command works: breakpoints (`bp`, `bph`, `bpm`), stepping (`StepInto`, `StepOver`, `StepOut`, `run`), memory (`savedata`, `findallmem`), tracing, `TraceExport`, the plugin commands (`pybridge.start`, `.init`, `scylla_hide.enable`, `xanal`...). Numbers are **hexadecimal** by default (`.100` = 100 decimal). See the [x64dbg command reference](https://help.x64dbg.com/en/latest/commands/).

### 3. Templates

```powershell
.\run-headless.ps1 -Template api-log -Target C:\Windows\System32\whoami.exe
.\run-headless.ps1 -Template trace-export -Target .\program32.exe -Arch x32
```

The launcher fills in `%TARGET%`, `%MODULE%`, `%OUT%` and `%BITS%`, runs `headless.exe -cf` with an **isolated settings folder** and writes everything to `out\<template>-<date>\` (`script.txt`, `headless.log`, produced files). It prints which `headless.exe` it uses: the package's own one, else `-X64dbgDir`, `X64DBG_DIR` or an x64dbg installed with winget.

| Template | Purpose |
|---|---|
| `api-log` | logs API calls with their arguments, without pausing |
| `hook-apis-extended` | wider `api-log` (process/thread control, loader, memory, I/O, registry, crypto) |
| `trace-export` | traces up to 50,000 instructions from the entry point (or until the process exits) and exports JSON, CSV, Tenet and `.ftt` |
| `run-trace` | records up to 100,000 instructions and exports JSON and CSV |
| `dump-module` | saves the main module (`.mem`) and a full minidump at the entry point |
| `dump-at-delay` | lets the target run, then dumps the main module and a minidump (packers that unpack at startup) |
| `hook-unpack` | logs the typical runtime-unpacking APIs (`VirtualAlloc`, `VirtualProtect`, `WriteProcessMemory`, `NtMapViewOfSection`, `CryptDecrypt`...) |
| `unpack-dump` | dumps the last region that `VirtualProtect` flips to PAGE_EXECUTE* |
| `break-on-file` | conditional breakpoint on a file open, then log, stack save and minidump |
| `antidebug` | hides the debugger (`hide`: patched PEB) and logs anti-debug probes |
| `find-pattern` | searches a hex pattern (with wildcards) or an ASCII literal over the whole memory map |
| `emulate-program` | runs the target to its exit in Fathom's emulator (`emu.run`, images of its windows) |
| `emulate-dump` | emulates a `.dmp` with pybridge and serves it on 127.0.0.1:27041 |

### 4. Python (pybridge)

```python
import sys
sys.path.insert(0, r"C:\Tools\fathom-headless\pybridge\python")
from x64dbg_bridge import Debugger

with Debugger.launch(r"C:\Tools\fathom-headless") as dbg:     # starts x64\headless.exe
    dbg.init(r"C:\Windows\System32\whoami.exe")
    dbg.set_breakpoint("kernelbase.CreateFileW")
    if dbg.run(wait=True, timeout=10):
        print(dbg.regs())
```

See [pybridge](https://github.com/EGKrb/pybridge) for the full Python API.

## Command-line options

| Option | Effect |
|---|---|
| `headless.exe <program> [arguments]` | starts debugging a program |
| `-cf <script>` | runs a script file at startup |
| `-c "<command>"` | runs one command at startup |
| `-pid <n>` (`-p`, `-a`) | attaches to a running process |
| `-workingDir <dir>` | working directory of the started process |
| `-userdir <dir>` | settings and databases folder (default: next to `headless.exe`) |
| `-plugin <path>` | loads an extra plugin (repeatable) |
| `-help` | lists the options |

## Notes

- **Emulator** (`emulator\`, used by the `emu.*` commands of ExtraCmds and by pybridge's `Debugger.emulator()`): Fathom's [dumpulator](https://github.com/mrexodia/dumpulator)-based emulator runs a function of the debuggee (`emu.call`) or its thread on (`emu.run`) from a minidump of its current state, the debuggee itself not moving. It needs Python 3.9 or later with its packages: `emu.setup` installs them, or `pip install -r emulator\requirements.txt`. See Fathom's [emulator documentation](https://github.com/EGKrb/Fathom/blob/main/emulator/README.md).

- **Analysis tools** (Fathom 1.10+, run by the commands of ExtraCmds on the debuggee as it is in memory): `novmp` gives the module to NoVmp (x64) or NoVmp32 (x86), which devirtualizes VMProtect 3.0 – 3.5 to VTIL and reports 3.6 – 3.11 VM entries; `remill.lift` lifts code to LLVM IR; `angr.*` and `miasm.*` run angr and miasm on a minidump of the debuggee (`analysis.setup` installs their packages, Python 3.10+); `binja` opens the module in Binary Ninja; `vmpeel.scan`, `vmpeel.devirt`, `vmpeel.identify` and `vmpeel.peel` run [vmpeel](https://github.com/EGKrb/vmpeel) (VMProtect 3.0 – 3.11 devirtualization by several engines, packers and obfuscators peeled off; `vmpeel.setup` installs its Python packages). Triton and Ghidra's decompiler are plugins (`x64\plugins`, `x32\plugins`). rev.ng (`revng.decompile`, 500 MB) is not in the package: extract `Fathom_<version>_revng.zip` of the Fathom release next to `x64\`. `sextant.decompile`, `sextant.refine`, `sextant.names` and `sextant.open` run [Sextant](https://github.com/EGKrb/sextant) on the module's file (its C of a function, the structures of its pointers recovered, its library signatures turned into labels, its window at an address; `sextant.setup` downloads its signature pack), from `sextant\`: extract `fathom-headless_<version>_sextant.zip` over the package. `die.scan`, `die.packing`, `die.open` and `die.update` run [DiE-Helper](https://github.com/EGKrb/DiE-Helper) (Detect It Easy's detections; its packing analysis: verdict, ranked indicators, original-entry-point candidates translated to the debuggee's addresses and commented there, unpacking hint), on the module's file or with `memory` on its image read from memory, from `die\`: extract `fathom-headless_<version>_die.zip` over the package. Each tool also has a repository of its own: [fathom-novmp](https://github.com/EGKrb/fathom-novmp), [fathom-remill](https://github.com/EGKrb/fathom-remill), [fathom-analysis](https://github.com/EGKrb/fathom-analysis), [fathom-binja](https://github.com/EGKrb/fathom-binja).
- **ExtraCmds** has all its commands on x64 and x32: `.init`, `.save`, `scylla_hide.*`, `hvkd*`, `wineye`, the Time Travel commands `tt.*`, the emulator and the analysis tools. The HvKdFusion and Time Travel tabs of Fathom need the GUI: since Fathom 1.14.1 they are in `ExtraCmdsGui.dll`, which is left out of the package.
- **Antivirus:** debuggers write into the memory of the process they debug, which behaviour monitors can take for injection. During testing, Microsoft Defender reported `Behavior:Win32/SuspLummaInj.A` when the 32-bit engine debugged a 32-bit Windows binary (`C:\Windows\SysWOW64\whoami.exe`), killed the debuggee and quarantined `x32\headless.exe`. Debugging other programs (and 64-bit system binaries) was not affected. For malware analysis, work in a VM and add an exclusion for the package folder there.
- Use it on programs you are allowed to analyse (your own software, malware samples in a sandbox, CTF challenges...).

## Building the package

The package is assembled from a Fathom build by [`tools/make-headless.ps1`](tools/make-headless.ps1): it keeps the engine, its DLLs and plugins, drops the Qt GUI, and adds this repository's launcher, templates and docs.

```powershell
# from an extracted Fathom_<version>.zip: -Source is its release folder, the one that holds x64\ and x32\
# (extract Fathom_<version>_sextant.zip and Fathom_<version>_die.zip over it to get the Sextant and DiE-Helper archives)
.\tools\make-headless.ps1 -Source C:\Downloads\Fathom_1.14.1\release -Version 1.7.1

# or from the release folder of a Fathom build (tools\make-release.ps1 in Fathom)
.\tools\make-headless.ps1 -Source C:\src\Fathom\release\release

# Fathom 1.14.0 or older: its ExtraCmds x64 is the Qt build, which headless.exe does not load;
# give a commands-only build, or the 64-bit ExtraCmds is left out
.\tools\make-headless.ps1 -Source C:\Downloads\Fathom_1.14.0\release `
    -ExtraCmdsX64 C:\src\Fathom\extracmds\build-x64-noqt\ExtraCmds.dp64
```

Microsoft WinDbg (`hvkdfusion\windbg64`) is never copied into the package: it is not redistributable, and `hvkdfusion.py setup` installs it. ntoseye and the Dokany installer (`hvkdfusion\ntoseye`, `hvkdfusion\dokany`) are left out too: they are only needed for WSL kernel debugging and for mounting memory as a drive, and ship with the full Fathom release; MemProcFS and hvlib (`hvkdfusion\memprocfs`, `hvkdfusion\hvlib`), used by wineye, are kept. For Fathom 1.14.0 or older, the commands-only ExtraCmds is built in Fathom with `cmake -S extracmds -B extracmds\build-x64-noqt -DCMAKE_DISABLE_FIND_PACKAGE_Qt5=ON ...`.

## Tests

[`tests/smoke.ps1`](tests/smoke.ps1) runs [`tests/smoke.txt`](tests/smoke.txt) against [`tests/target.c`](tests/target.c): start, trace 2,000 instructions, export JSON, Tenet and `.ftt`, check the plugins; with `-Emulator`, [`tests/smoke-emu.txt`](tests/smoke-emu.txt) calls `lstrlenA` in the emulator and runs the target to its exit there; with `-Tools`, [`tests/smoke-tools.txt`](tests/smoke-tools.txt) runs NoVmp on the target's module, lifts its entry point with remill and scans it with vmpeel; with `-Sextant`, [`tests/smoke-sextant.txt`](tests/smoke-sextant.txt) decompiles the entry point with Sextant and labels the target's C runtime from its signatures; with `-Die`, [`tests/smoke-die.txt`](tests/smoke-die.txt) names the target's compiler with DiE-Helper and runs its packing analysis on the file and on the image read from memory. The test fails when pybridge or ExtraCmds is not loaded (`-AllowMissingPlugins` only warns). GitHub Actions builds the package from the latest Fathom release and runs all of it on x64 and x32 on every push.

When the release folder holds `sextant\` (Fathom's `Fathom_<version>_sextant.zip` extracted into it), `make-headless.ps1` also writes `fathom-headless_<version>_sextant.zip`, and with `die\` (Fathom's `Fathom_<version>_die.zip`) `fathom-headless_<version>_die.zip`.

```powershell
.\tests\smoke.ps1 -Package dist\fathom-headless -Target .\target64.exe -Arch x64
```

## License

GPL-3.0-or-later — see [LICENSE](LICENSE). Fathom headless is a modified distribution of [x64dbg](https://github.com/x64dbg/x64dbg) (GPL-3.0); the bundled components keep their own licenses (`licenses\`).
