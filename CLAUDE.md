# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

SqueakSmalltalkInteropServer (SIS) is a web API server, built on Squeak's `WebServer`, that exposes a Squeak image's introspection and manipulation capabilities (eval code, list/search classes and methods, get source, run tests, import/export Tonel packages, install Metacello projects, read the screen) over HTTP/JSON. It is a Squeak port (subset) of [PharoSmalltalkInteropServer](https://github.com/mumez/PharoSmalltalkInteropServer), intended to let AI-driven tools (e.g. an MCP server) talk to a Squeak image the same way they talk to Pharo.

Source lives in `src/` as Tonel-format packages (`.class.st` / `package.st`), loaded via `BaselineOfSqueakSmalltalkInteropServer`.

### Squeak vs. Pharo API differences

Because this is a subset port, the API cannot be fully identical to the Pharo original:

- **No Traits** — trait-related endpoints (`search-traits-like`) always return empty results.
- **No Roassal, no Spec UI** — Squeak only has Morphic. `read-screen` with `target_type=roassal` or `spec` returns an empty structure with a `suggestion` explaining the feature isn't supported.
- **No Announcement framework** — announcement-based features are not available in Squeak; do not assume `subscribeOnRequest:`/`SisRequestAnnouncement`-style hooks exist unless verified in the current code.
- Uses Squeak's `WebServer` micro framework (not Teapot), `WebRequest`/`WebResponse` (not ZincHttpComponents), and the `Json` package (not NeoJSON).

## Development Workflow

**MCP-based tooling against a live Squeak image (`st-import`, `st-reload`, `st-test`, `st-export`, `full-dev-cycle`, etc.) does not work yet for this project** — enabling that tooling is itself a goal of this project, not an assumption to build on. Until it works, Claude's role is limited to:

1. Editing `.class.st` / `package.st` files under `src/`.
2. Validating the Tonel syntax (`st-validate` / `mcp__smalltalk-validator__validate_tonel_smalltalk_from_file` or `lint_tonel_smalltalk_from_file`).

Loading the changed packages into the running Squeak image and running tests is done **manually by the user through the Squeak UI** — do not attempt `import-package`, `st-import`, `st-reload`, `st-test`, or similar live-image steps, and do not report tests as passing/failing unless the user shares actual results from the image.

**Completion criterion for this port**: all tests in `Sis-Tests` pass.

## Architecture

### Packages (`src/`)

- **`BaselineOfSqueakSmalltalkInteropServer`** — Metacello baseline. Defines package load order/groups (`Core` = `Sis-Core`; `Tests` = `Sis-Tests` + `Sis-Tests-Dummy`) and a `postload:package:` hook that starts `SisServer current` after loading.
- **`Sis-Core`** — the server itself:
  - `SisServer` (subclass of `WebServer`) — registers all HTTP routes in `setupHandlers`, with one `handle*:` method per route implementing the endpoint logic. Every handler is wrapped by `returnResultDo:`, which builds the `{success, result}` / `{success, error}` JSON envelope and turns any `Error` into a structured error response (description, stack trace, receiver state) via `returnError:by:`. `SisServer class >> current` is a lazily-created singleton restarted on image startup (`startUp:`).
  - `SisSettings` — a dictionary-backed settings object with typed accessors (`port`, `stackSize`, `screenshotDir`, ...). Values fall back to OS environment variables (via `OSProcess`) when not explicitly set, and `defaultCopied` snapshots the class-side `default` instance for a new server. `apply-settings`/`get-settings` endpoints read/write this object; keys are normalized from `snake_case` to `camelCase`.
- **`Sis-Tests`** — `SisTest` (SUnit `TestCase`) drives the server end-to-end over real HTTP (`ZnEasy get:`/`post:` against `SisServer current`'s port), one test method per endpoint/behavior. `SisFixtureClassForTest` is a fixture class whose known methods/instVars/comment are asserted against by source/comment/search-related tests — treat it as test data, not production code.
- **`Sis-Tests-Dummy`** — a minimal package (`SisDummyTest`, `SisDummyTest2`) used purely as a target for exercising `export-package`/`import-package`/`run-package-test`; keep it trivial.

### Request handling pattern

All endpoints follow the same shape: `SisServer >> handleXxx: request` reads params off the `request` (query params for GET, JSON body via `NeoJSONReader` for POST), does the work, and returns the raw result from inside a `returnResultDo:` block. New endpoints should follow this pattern — add a route in `setupHandlers`, add one `handleXxx:` method, wrap the body in `returnResultDo:` — rather than introducing a different error-handling style.

## General Rules

- Act based on facts. If you're unsure, verify the information.
state your assumptions. ask when unsure. never guess.

- Simplicity first
write the minimum code that solves the problem.
no abstractions nobody asked for.

- Surgical changes
don't touch code unrelated to the request.
every changed line must trace back to what was asked.

- Goal-driven execution
turn vague instructions into verifiable success criteria
before writing a single line.

## Implementation Rules

- Always write documentation in English.
- Follow TDD.
- Do not make grand, too-deep plans. Just proceed step by step with user feedback.

## Code Review Rules

- Name is important. Always check class/method/variable names are intentional revealing. (We do not care long name)
- Always Keep DRY principal to make the code simple and clean
- In adding a new feature, it is essential to verify that it has already been tested by unit tests.
