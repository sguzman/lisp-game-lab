# Lisp Game Lab

A reproducible Common Lisp / SBCL / Raylib laboratory for interactive game development and scalable game architecture. Independent of any production game.

## Active campaign: autonomous 3D graphics

The original interactive experiments are complete and retained as a baseline. The new [graphics showcase roadmap](docs/graphics-roadmap.md) prioritizes cinematic self-running demos, scripted cameras, deterministic capture and CI artifacts, with no required player input. The first milestone is the capture harness (G00); verified in Linux software-rendering CI. Run `nix develop -c make showcase` for a bounded autonomous calibration scene, or `make showcase-smoke` inside the development shell for 60 uncapped frames. Captures and the manifest are written to `build/showcase/g00/`. On the previously verified Linux software path use `nix develop .#ci -c env XDG_SESSION_TYPE=x11 make showcase`. G00 is a calibration fixture. `nix develop -c make monoliths` runs the first architectural shader demo (G01), which passed hosted rendering CI alongside Material Atelier (G02). The next unfinished demo is G03 (shadow cathedral), pending runtime verification. All showcase demos are intended to exit automatically without input. For autonomous local development, start with the [local Codex handoff](docs/local-codex-handoff.md).

## Original laboratory commands

On Linux with Nix flakes enabled:

```sh
nix develop -c make check
nix develop -c make run
```

The first playground is a small window with a movable square. Arrow keys move it; Escape closes the window. No external art is needed.

| Command | Purpose |
| --- | --- |
| `make test` | Headless Lisp unit tests |
| `make style` | Lisp whitespace and structural checks |
| `make format` | Emacs Lisp-mode indentation and whitespace cleanup |
| `make check` | Style, headless tests, native bridge build and ABI probe |
| `make run` | Interactive playground |
| `make render` | Layered texture and camera playground |
| `make render-smoke` | Bounded texture rendering smoke |
| `make live` | Live behavior replacement playground |
| `make live-smoke` | Automated live reload demonstration |
| `make assets` | Live texture, sound and data replacement |
| `make assets-smoke` | Automated live asset demonstration |
| `make console` | Opt-in local terminal Lisp REPL |
| `make console-smoke` | Queued evaluation and shutdown smoke |
| `make objects` | Mouse-driven object placement playground |
| `make objects-smoke` | Scripted drag/rotate/stack smoke |
| `make rooms` | Live declarative room playground |
| `make rooms-smoke` | Scene migration and rejection smoke |
| `make audio` | Effects and looping ambience playground |
| `make audio-smoke` | Automated audio playback and loop checks |
| `make bench-build` | Three cold/warm ASDF load trials |
| `make bench-headless` | Reload and migration latency benchmarks |
| `make bench-graphics` | Capped and uncapped frame timings |
| `make release` | Build standalone executable and assets |
| `make smoke` | Open a window, render three frames and exit (display required) |

Run these from the repository root inside the Nix shell. Linux is the primary development platform; macOS and Windows are planned targets, not yet validated releases.

## Laboratory map

- [Architecture](docs/architecture.md): system boundaries, state, resources and reload design.
- [Conventions](docs/conventions.md): Lisp style, testing and tools.
- [Roadmap](docs/roadmap.md): experiments and acceptance criteria.
- [Current state](docs/status.md): evidence and next unfinished step.
- [Distribution](docs/distribution.md): native executable build and portability.
- [Conclusions](docs/conclusions.md): completed experiment ledger and language viability decision.

The initial Raylib adapter uses a deliberately small C ABI shim and SBCL's native FFI. All gameplay is Lisp. The shim is an experiment, not a commitment to writing a game in C. Established Lisp bindings will be evaluated before expanding the adapter.
