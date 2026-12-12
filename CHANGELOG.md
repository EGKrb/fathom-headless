# Changelog

## [1.7.1] - 2026-12-12

Built from [Fathom](https://github.com/EGKrb/Fathom) 1.14.1 (commit `62a266a0`).

### Fixed
- **ExtraCmds x64** is in the package again, with all its commands: the emulator (`emu.*`), the analysis tools
  (`novmp`, `remill.lift`, `vmpeel.*`, `angr.*`, `miasm.*`, `binja`), Sextant (`sextant.*`) and DiE-Helper (`die.*`)
  now work with the 64-bit engine too. Up to Fathom 1.14.0 the plugin linked Qt and was left out of the package unless
  a commands-only build was given with `-ExtraCmdsX64`; since Fathom 1.14.1 its HvKdFusion and Time Travel tabs are in
  `ExtraCmdsGui.dll`, which `make-headless.ps1` leaves out (as every Qt-linked DLL of the plugins folders).

### Changed
- `tests\smoke.ps1` fails when pybridge or ExtraCmds is not loaded (`-AllowMissingPlugins` only warns, as before);
  the CI runs the emulator, the tools, Sextant and DiE-Helper on x64 as well as x32.

## [1.7.0] - 2026-12-09

Built from [Fathom](https://github.com/EGKrb/Fathom) 1.14.0 (commit `9669b792`).

### Added
- **DiE-Helper** ([EGKrb/DiE-Helper](https://github.com/EGKrb/DiE-Helper)): the `die.scan`, `die.packing`, `die.open`
  and `die.update` commands of ExtraCmds (Detect It Easy's detections; the packing analysis: verdict, ranked
  indicators, original-entry-point candidates translated to the debuggee's addresses and commented there, unpacking
  hint; on the module's file, or with `memory` on its image read from memory). DiE-Helper's build (Qt 6, 110 MB) is
  in its own archive, `fathom-headless_<version>_die.zip`, to extract over the package (`die\`); `make-headless.ps1`
  writes it when the Fathom release folder holds `die\`.
- `tests\smoke.ps1 -Die` ([`tests/smoke-die.txt`](tests/smoke-die.txt)): the target's compiler named by DiE, the
  packing analysis of its file and of its image read from memory; the CI downloads Fathom's DiE-Helper archive too.

## [1.6.0] - 2026-12-09

Built from [Fathom](https://github.com/EGKrb/Fathom) 1.13.0 (commit `a81ead6e`).

### Added
- **Sextant** ([EGKrb/sextant](https://github.com/EGKrb/sextant)): the `sextant.decompile`, `sextant.refine`,
  `sextant.names`, `sextant.open` and `sextant.setup` commands of ExtraCmds (Sextant's C of a function, the
  structures of its pointers recovered, its library signatures turned into labels, its window at an address).
  Sextant's portable build (135 MB) is in its own archive, `fathom-headless_<version>_sextant.zip`, to extract over
  the package (`sextant\`); `make-headless.ps1` writes it when the Fathom release folder holds `sextant\`.
- `tests\smoke.ps1 -Sextant` ([`tests/smoke-sextant.txt`](tests/smoke-sextant.txt)): the entry point decompiled by
  Sextant and the target's C runtime labelled from its signatures; the CI downloads Fathom's Sextant archive too.

## [1.5.1] - 2026-12-04

Built from [Fathom](https://github.com/EGKrb/Fathom) 1.12.1 (commit `0f3c9ffb`).

- No user path in the package: the executables and DLLs (x64dbg engine, TitanEngine, headless, NoVmp,
  the HvKdFusion bundle's MemProcFS builds) are built from paths that name no user.

## [1.5.0] - 2026-12-03

Built from [Fathom](https://github.com/EGKrb/Fathom) 1.12.0 (commit `597a916e`).

- **vmpeel** ([EGKrb/vmpeel](https://github.com/EGKrb/vmpeel)) in `vmpeel\`: the
  `vmpeel.scan`, `vmpeel.devirt`, `vmpeel.identify` and `vmpeel.peel` commands
  (VMProtect 3.0 - 3.11 devirtualization by several engines, packers and
  obfuscators peeled off; `vmpeel.setup` installs its Python packages).
- NoVmp32 lifts VMProtect 3.0.9 x86; VTIL's 32-bit pointer distances fixed
  (NoVmp32 lost a memory trace in about one run in ten).
- remill-lift-17.exe built without the builder's user path.
- `tests\smoke.ps1 -Tools` also runs `vmpeel.scan` on the target.

## [1.4.1] - 2026-11-27

Built from [Fathom](https://github.com/EGKrb/Fathom) 1.11.1 (commit `1dd09ec4`).

- **TitanEngine fix**: the debug loop kept the continue code of the previous
  event; after an exception deferred with `DBG_REPLY_LATER`, the next thread
  creation was replied the same and Windows delivered it again and again, so
  `TraceSetThreads all` could hang (x32). Every event now starts with
  `DBG_CONTINUE`.
- NoVmp reports a VMProtect 3.6 - 3.11 VM entry clearly instead of asserting
  (it devirtualizes VMProtect 3.0 - 3.5); `NOVMP_DEBUG_VMENTER=1` dumps it.

## [1.4.0] - 2026-11-27

Built from [Fathom](https://github.com/EGKrb/Fathom) 1.11.0 (commit `21b031bb`).

- **Analysis tools** (Fathom 1.10 and 1.11): the package ships `novmp\`
  (NoVmp and NoVmp32 with vtildump: VMProtect 3.0 - 3.5 devirtualized to VTIL,
  x64 and x86), `remill\` (remill-lift-17 and its semantics: `remill.lift`),
  `analysis\` (angr and miasm: `angr.*`, `miasm.*`, Python 3.10+) and
  `binja\` (the `binja` command, the Binary Ninja plugin); the Triton and
  Decompiler (Ghidra) plugins are in `x64\plugins` and `x32\plugins`. Each tool
  also has a repository of its own (fathom-novmp, fathom-remill,
  fathom-analysis, fathom-binja).
- rev.ng (`revng.decompile`, 500 MB) is left out; `make-headless.ps1
  -IncludeRevng` adds it from `Fathom_<version>_revng.zip`.
- Tests: `tests/smoke-tools.txt` (`smoke.ps1 -Tools`: NoVmp on the target,
  remill on its entry point), run by the CI.
- Download: 60 MB (the tools: NoVmp 68 MB and remill 27 MB unpacked).

## [1.3.0] - 2026-11-25

Built from [Fathom](https://github.com/EGKrb/Fathom) 1.9.0 (commit `4965e46b`).

- **Emulator**: the package ships Fathom's emulator (`emulator\`, dumpulator):
  the `emu.*` commands of ExtraCmds call a function of the debuggee
  (`emu.call`) or run its thread on (`emu.run`) from a minidump of its state,
  the debuggee not moving; whole programs run with their threads, child
  processes, windows (their images saved), simulated network, registry and
  files, GDI+, OpenGL and Direct3D 9 to 12 (shaders of every stage, ray
  tracing, mesh shaders, work graphs). Needs Python 3.9+ (`emu.setup`).
- Template `emulate-program`: runs the target to its exit in the emulator.
- Tracing (Fathom 1.4): `TraceSetSkip` (calls run untraced) and
  `TraceSetThreads all` (every thread recorded).
- Tests: `tests/smoke-emu.txt` (`smoke.ps1 -Emulator`), run by the CI.

## [1.2.0] - 2026-11-05

Built from [Fathom](https://github.com/EGKrb/Fathom) 1.3.0 (commit `b62a819d`).

- **Faster trace recording**: about 2.5 times faster (x64 with recording:
  4,840 -> 12,300 instructions per second; x32: 1,900 -> 5,000). The engine
  caches the thread contexts while a debug event is handled; `settingset
  Engine, ContextCache, 0` disables it.
- **Thread order of a trace**: the recorder samples every thread (CPU time and
  user-mode registers); `tt.info` and `tt.seek` tell whether the order of the
  instructions of several threads is exact or approximate, the JSON export has
  a `cpu` member and `TraceExport` sets `$result1` / `$result2`.

## [1.1.0] - 2026-11-04

Built from [Fathom](https://github.com/EGKrb/Fathom) 1.2.0 (commit `a4c99038`).

- **Time Travel**: `TraceExport` writes and reads the `.ftt` format (indexed,
  compressed, one timeline per thread, extended registers with `regs=`), and
  ExtraCmds brings the `tt.*` commands (`tt.open`, `tt.seek`, `tt.prev`,
  `tt.regs`, `tt.mem`, `tt.find`, `tt.write`...) on x64 and x32.
- **wineye 1.2.1**: 32-bit code of WoW64 processes unwound, crash-dump
  debugger, MemProcFS and hvlib bundled in `hvkdfusion\` (ntoseye and the
  Dokany installer stay in the full Fathom release).
- `trace-export` template and smoke test: `.ftt` export too.
- CI: downloads only `Fathom_<version>.zip` from the Fathom release (not the
  symbols and sources archives).

## [1.0.0] - 2026-10-29

First release of Fathom headless, the command-line edition of
[Fathom](https://github.com/EGKrb/Fathom) 1.1.0 (commit `ca87bb14`).

- `headless.exe` and the full Fathom debug engine for x64 and x32, without the
  Qt GUI (13 MB instead of 37 MB), including `TraceExport` (JSON, CSV, Tenet,
  Frinet).
- Plugins: pybridge, ExtraCmds (commands-only build on x64), ScyllaHide,
  xAnalyzer; PE-sieve and the HvKdFusion / wineye scripts.
- `run-headless.ps1` launcher (uses the package's own `headless.exe`) and
  twelve script templates; `trace-export` and `run-trace` now also stop when
  the target exits, so short-lived programs can still be exported.
- `tools/make-headless.ps1` builds the package from a Fathom release;
  `tests/smoke.ps1` checks it.

[1.7.1]: https://github.com/EGKrb/fathom-headless/releases/tag/v1.7.1
[1.7.0]: https://github.com/EGKrb/fathom-headless/releases/tag/v1.7.0
[1.6.0]: https://github.com/EGKrb/fathom-headless/releases/tag/v1.6.0
[1.5.1]: https://github.com/EGKrb/fathom-headless/releases/tag/v1.5.1
[1.5.0]: https://github.com/EGKrb/fathom-headless/releases/tag/v1.5.0
[1.4.1]: https://github.com/EGKrb/fathom-headless/releases/tag/v1.4.1
[1.4.0]: https://github.com/EGKrb/fathom-headless/releases/tag/v1.4.0
[1.3.0]: https://github.com/EGKrb/fathom-headless/releases/tag/v1.3.0
[1.2.0]: https://github.com/EGKrb/fathom-headless/releases/tag/v1.2.0
[1.1.0]: https://github.com/EGKrb/fathom-headless/releases/tag/v1.1.0
[1.0.0]: https://github.com/EGKrb/fathom-headless/releases/tag/v1.0.0
