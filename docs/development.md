# Template development and profiling

## Measure rendering and compilation

`benchmarks/render` is an equal-work native workload: each iteration renders an
interpolated page and a nested-loop/include page, then reports an output checksum.
It accepts `compiled` or `dynamic`; the optional `short` argument uses 20 iterations
instead of 100,000 for allocation captures.

From `packages/template/benchmarks/render`, with the native consumer built and the
profiling collectors available (the benchmark's relative runtime roots require this cwd):

```sh
for mode in compiled dynamic; do
  terrane profile record --cpu --embed-sources --retain-arguments \
    -o "../../.trn/profile-$mode-cpu.trnprof" . -- "$mode"
  terrane profile record --allocations --embed-sources --retain-arguments \
    -o "../../.trn/profile-$mode-allocations.trnprof" . -- "$mode" short
done
terrane profile show ../../.trn/profile-compiled-allocations.trnprof \
  --compare ../../.trn/profile-dynamic-allocations.trnprof --limit 10
```

Keep CPU and allocation evidence separate: allocation collection is instrumented.
Compare matching iteration counts and output checksums, and inspect partial/dropped
evidence before interpreting totals. The short workload avoids the current allocation
event bound for this benchmark. CPU attribution may be unavailable even when aggregate
capture timing and native allocation stacks are useful. Captures are ignored build
artifacts under `.trn/`; retain them for subsequent inspection.

To time the edit-build loop, build from the benchmark directory with
`terrane build --release .`, then change rendered text in a template in a
disposable copy and rebuild without clearing `.trn/`. Compare the individual
`preparing declaration consumer` timing with the broader consumer preparation,
semantic analysis, lowering, and native build timings. Measure an unchanged rebuild
separately: the consumer hashes each reachable template's contents before parsing.
When the input and output namespace still match, it follows the saved includes and
returns a renderer reference, not its source. A partial-only edit therefore regenerates
the partial, not its parents. Terrane keeps one `manifest.json` beside the renderers
in `.trn/generated/<consumer>/`; `person.html` produces `render-templates-person-html.trn`.

Upgrading from the whole-unit cache? With no build running, you can remove
`.trn/consumer-state/build/<consumer>/source.json` in the consuming application.
The template tool no longer reads it. Leave other consumers' state alone.

Name, identifier, and dotted-path validation scan borrowed UTF-8 byte views
without allocating encoded buffers or splitting paths. Parsing still retains a
byte buffer for indexed delimiter lookahead and byte-range decoding; expression
splitting only needs that buffer when a pipe is present.

Ahead-of-time rendering removes runtime parsing, not all allocation. Context maps use
copy-on-write storage: read-only fetches share backing storage, but adding iterator and
`loop` bindings copies the map's entries to preserve outer scope. Large contexts in
item-dependent loops therefore still have context-size-dependent costs. Generated empty
and literal-only bodies skip creating a loop context.

Compiled renderers evaluate adjacent text, substitutions, includes and widgets in template order, in bounded groups ending at control-flow boundaries. A short straight-line template returns its string expression directly. Otherwise the renderer appends each group to a moved UTF-8 byte buffer and decodes it once on return. This avoids copying the accumulated prefix on every loop iteration. Dynamic rendering is unchanged.

## Verify

From `packages/template` in the Terrane checkout, with the current checkout compiler
available as `terrane` on `PATH`:

```sh
terrane test
terrane build demo/package.toml
terrane run demo
```

`terrane test` runs the library, compiled-render, and consumer protocol and cache
checks in one suite. It uses the invoking compiler for fixture builds and keeps
the include-invalidation workspace and build caches under `.trn/`. Cases run in
isolated working directories and locate static fixtures through the suite root.
The demo commands build and run the AOT example.

Consumer fixtures live in [`tests/consumer-fixtures`](../tests/consumer-fixtures) (protocol errors), [`tests/invalidation`](../tests/invalidation) (staged for cache tests), and [`tests/compiled/consumer-fixtures/isolated`](../tests/compiled/consumer-fixtures/isolated) (standalone build of the shared static templates).
