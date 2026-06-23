# AGENTS.md

Guidance for AI coding agents working in this repository.

## Project Overview

This is a Julia package named `hACP` for Hierarchical Advanced Color Passing and related factor graph, parfactor graph, database, BLOG conversion, visualization, and variable elimination code.

The package entrypoint is `src/hACP.jl`. Most functionality is organized by domain under `src/` and included from that module file.

## Repository Layout

- `src/hACP.jl`: package module and include order.
- `src/fg/`: factor graph types and operations.
- `src/pfg/`: parameterized factor graph types, constraints, grounding.
- `src/color_passing/`: color passing, advanced color passing, hACP, caches, histograms.
- `src/database/`: schema, dataframe/database helpers, learning, clustering.
- `src/BLOG/`: BLOG model/query conversion.
- `src/variable_elimination/`: variable elimination operations.
- `src/visualization/`: Julia visualization glue plus JS/CSS assets.
- `scripts/`: runnable experiment/example scripts. Most have a first-line command comment.
- `test/`: separate Julia test project using `TestItemRunner`.
- `docs/`: separate Julia docs project using Documenter.
- `instances/`: input/generated instances and external inference jar data.
- `results/`: experiment output and plotting scripts.

## Setup Commands

From the repository root:

```bash
julia --project=. -e 'using Pkg; Pkg.instantiate()'
```

The test environment is separate:

```bash
julia --project=test -e 'using Pkg; Pkg.develop(PackageSpec(path = ".")); Pkg.instantiate()'
```

## Test Commands

Run the package tests from the repository root:

```bash
julia --project=test test/runtests.jl
```

CI runs tests with `TestReports` and coverage from inside `test/`:

```bash
cd test
julia --project=. -e 'using Pkg; Pkg.develop(PackageSpec(path = "../")); Pkg.instantiate()'
julia --project=. -e 'using TestReports; TestReports.test("hACP"; coverage = true)'
```

For focused work, add or run `@testitem` tests in the matching file under `test/`. Existing tests use `TestItemRunner` and `@run_package_tests` in `test/runtests.jl`.

## Docs Commands

Build docs from the repository root:

```bash
julia --project=docs docs/make.jl
```

If the docs environment has not been prepared yet, instantiate it first:

```bash
julia --project=docs -e 'using Pkg; Pkg.develop(PackageSpec(path = ".")); Pkg.instantiate()'
```

## Running Scripts

Run scripts from the repository root with the package project, for example:

```bash
julia --project=. scripts/run_example.jl
```

Many scripts write outputs to `results/`, `instances/input/`, `instances/output/`, or `instances/mimic/`. Avoid changing generated outputs unless the task explicitly requires regenerating experiment artifacts.

The external lifted inference algorithm is expected at `instances/ljt-v1.0-jar-with-dependencies.jar` and requires Java/OpenJDK 11 according to the README.

## Coding Guidelines

- Keep changes minimal and localized to the relevant module under `src/` and matching tests under `test/`.
- Preserve the existing Julia naming style: mutating functions use `!`, types are capitalized, and modules/files are organized by domain.
- When adding exported public API, update `src/hACP.jl` exports and include order as needed.
- Be careful with include order in `src/hACP.jl`; many files depend on definitions included earlier.
- Prefer deterministic tests and seed random behavior when adding tests around generated instances, inference, or sampling.
- Avoid broad formatting-only changes; this codebase does not appear to enforce an automatic formatter.
- Do not add compatibility shims or duplicate APIs unless there is an explicit external-compatibility need.

## Artifact And Data Guardrails

- Do not commit or intentionally modify generated coverage files (`*.cov`), `.DS_Store`, `testlog.xml`, generated BLOG files, serialized instances, plots, or docs build output unless explicitly requested.
- The `.gitignore` excludes many generated artifacts, but some generated files may already be present in the working tree. Treat them as data/artifacts, not source.
- Do not replace or remove external datasets or the inference jar unless the user explicitly asks.
- MIMIC data may be sensitive or externally sourced; avoid printing large dataset contents or adding derived data to commits.

## Dependency Changes

- If changing Julia dependencies, update `Project.toml` and the relevant `Manifest.toml` only when intentionally requested or necessary for reproducibility.
- The repository has separate environments for the package root, tests, and docs. Keep dependency changes in the correct environment.

## Review Checklist

Before finishing a code change, verify the smallest relevant scope:

- Run focused tests if the change is localized.
- Run `julia --project=test test/runtests.jl` for package-wide changes when feasible.
- Run `julia --project=docs docs/make.jl` only for docs/public API changes that affect documentation.
- Check that generated artifacts were not unintentionally modified.
