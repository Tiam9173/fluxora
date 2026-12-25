# Isolated client performance checks

These commands collect client-only evidence. They do not start the production
application, initialize Core, request network access, or modify host settings.
Keep outputs outside the repository.

## Node processing AOT baseline

From the repository root:

```powershell
$out = '<outside-repo>\fluxora-performance'
New-Item -ItemType Directory -Force $out | Out-Null
dart compile exe tool/performance/node_parse_aot.dart -o "$out\node-parse-aot.exe"
& "$out\node-parse-aot.exe" "$out\node-parse-aot.json" 30
```

This measures the production `decodeNodeConfig` pure computation with synthetic
100, 1,000, and 5,000-node YAML. It excludes subscription I/O, Core work, model
rendering, and Flutter frame timing.

## Windows Profile fixture

```powershell
tool\performance\run_profile.ps1 `
  -OutputDirectory '<outside-repo>\fluxora-profile' `
  -Measure -Launches 5 -Rounds 30 -Trace -Visual
```

Repeat page entry and exit in five independent processes with per-operation
frame attribution:

```powershell
tool\performance\run_profile.ps1 `
  -OutputDirectory '<outside-repo>\fluxora-traffic-lazy' `
  -Measure -MeasureEachLaunch -Launches 5 -Rounds 2 -Scenarios navigation
```

Each navigation operation records enter/exit phase, page, round, provider
notifications, monotonic timeline boundaries, and frames attributed by engine
`FrameTiming.buildStart` (not timing-callback arrival). The fixed fixture
settling delay is included in operation duration, so use per-operation frame
summaries when judging UI work. Repeating with `-EagerTraffic` is a fixture-only
ablation for synthetic traffic seed/decode work, not a production behavior.

The command creates a disposable standard Flutter shell marked with
`.fluxora-profile-shell`, uses a process-scoped temporary directory, and injects
synthetic state plus a fail-closed read-only Core. The VM-service driver refuses
unmarked executables and output paths inside the repository. It records
process-cold fixture startup, first framework and rasterized frames, overlay
removal, page transitions, scrolling, frames, `ProviderObserver.didUpdateProvider`
counts by provider instance, CPU, RSS,
Dart heap, and GC. Instrumented widget/layout traces are saved separately
because instrumentation adds overhead. “Hidden” means the fixture page is
unmounted; it is not an OS background or minimized-window test.

The runner sets `FLUTTER_TEST=true`, `FLUXORA_PERF_REPOSITORY`, `TEMP`, and
`TMP` for each child process. Fixture support, temporary, and download
directories all live below that child's unique output directory. Startup
fails closed if the safety marker or repository boundary is missing, or if the
output path is inside the repository; path-provider is overridden before any
application path is awaited, so no APPDATA fallback is used.

The default scenarios are `nodes,import,warm,navigation,scroll,idle,hidden`.
Use `-Scenarios navigation,scroll` for a targeted repeat, or pass
`--scenarios=navigation,scroll` directly to `profile_driver.dart` after building.
`-Trace` opts into a separate one-round instrumented navigation run.
`-Visual` captures the synthetic pages at 320/390/1180/1480 logical pixels in
both themes (320 also uses 1.6 text scaling). Each capture records its requested
and actual render-boundary dimensions in `viewport_samples`; this makes a
desktop width such as 1480 auditable even when the host window is narrower.
Neither option changes normal application builds. The fixture blocks pointer
and keyboard actions, while programmatic scrolling uses the production scroll
positions.

The `import` scenario alternates the order of synchronous
`ManualProxyHelper.parseMultipleLinks` and asynchronous
`parseMultipleLinksAsync` for synthetic 100/1,000/5,000-node YAML. It records
each parser duration and the lateness of a 1 ms Dart timer scheduled just
before parsing. Small inputs may intentionally take the async helper's
synchronous fast path, so inspect the parser implementation and raw rows before
attributing a main-isolate benefit.

The startup clock starts in Dart `main`; `host_observed_ready_us` additionally
includes process launch and the host handshake. First framework frame, first
engine-rasterized frame, and overlay removal are separate fields. They do not
measure the display's physical presentation time or Core readiness. `warm`
only remounts the fixture reveal five times; it is not a full-application warm
startup measurement. Navigation step durations include fixed settling waits
and must not be reported as user-ready latency. Frame summaries include the
page transition and the return to blank; they are not per-page isolated frame
distributions.

Each scenario exports total and per-provider-instance observer event counts, raw frame
times with measured refresh rates, bounded in-flight memory sampling, RSS
samples, process CPU time, and heap usage/capacity. Explicit GC brackets each
scenario, allowing comparison of live-after-GC heap independently from VM
capacity and RSS. CPU/GC sampling and forced collections add measurement
overhead; run instrumented traces separately from frame comparisons.
The eight pages are production widgets with synthetic state; configuration
apply, service controls, external links, and native permission actions are
disabled. Full application startup, real navigation actions, OS background/
minimize, real subscription I/O, and physical-device power remain separate
validation tasks.

Windows Profile building needs the Visual Studio ATL headers used by the
Windows secure-storage plugin. The harness reports a native build failure when
ATL is absent; it does not remove the plugin or weaken the build.

Fixtures intentionally omit `Application` and `AppController.init`, Core
startup, VPN/TUN, real user configuration, external links, host actions, and
network requests. These results measure the production widgets against
synthetic local data, not full-app startup or physical-device power use.

## Compare exported runs

Use the same host, build mode, data, refresh rate and options, with alternating
before/after runs where possible:

```powershell
dart run tool/performance/profile_driver.dart `
  '--compare=<outside-repo>\before\summary.json' `
  '--against=<outside-repo>\after\summary.json' `
  '--out=<outside-repo>\comparison.json'
```

The comparison preserves unavailable data as null and leaves percentage change
undefined when the baseline is zero. It reports numbers, not a pass/fail
performance conclusion; inspect the raw samples and timing boundaries.

Android Profile uses the same Dart entry point in a standard disposable shell,
with an app-private absolute output directory passed through
`--dart-define=FLUXORA_PERF_OUTPUT=...`. Build success is not device validation.
The included host automation currently targets the marked Windows executable;
an attached Android device and VM-service forwarding are still required for
Android frame, CPU and lifecycle measurements.
