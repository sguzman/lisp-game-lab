# Local Codex handoff — 2026-12-03

## Mission and authority

Complete the existing autonomous 3D showcase campaign G03–G15 in [graphics-roadmap.md](graphics-roadmap.md), working primarily in the local checkout. G00–G02 are regression baselines; campaign 1 (experiments 01–10) is accepted and is not to be reopened. This is a graphics/game-development laboratory, not a production game or a language migration. Preserve Common Lisp/SBCL, the pinned Nix environment, Raylib, and the existing architecture. See [architecture.md](architecture.md) and [conventions.md](conventions.md).

The local agent owns routine implementation, testing, visual inspection, profiling, bounded optimization, documentation, and coherent commits. Work through the approved roadmap autonomously. Do not stop after writing a plan or after each successful edit. Escalate only genuine access/host blockers, material architecture or dependency changes, and subjective QA that cannot be done from captures. Do not automate ChatGPT interactions.

## Starting evidence

- G00: accepted, Linux software rendering, [run 46297835479](https://github.com/sguzman/lisp-game-lab/actions/runs/46297835479).
- G01: rendering step passed in [run 46312602582](https://github.com/sguzman/lisp-game-lab/actions/runs/46312602582), job 141502183716. Separate visual acceptance evidence not established in the ledger; include in batch review.
- G02: same run passed compilation and rendering; artifact 15330023652 frame 120 inspected; local user acceptance recorded November 29 in [status.md](status.md). Stylized materials, not full PBR.
- G03: implementation and CI wiring at checkpoint 5ea6d36, but no recovered successful execution or correct shadow image. Do not treat static source checks or a nonuniform PNG as proof of shadows.
- G04–G15: planned; use the roadmap as acceptance contract.

## First local work

1. Inspect branch, HEAD, working tree and any nested agent instructions. Preserve user changes; do not reset or overwrite them. Use a clean checkout or coordinate conflicts.
2. Inspect available Nix/SBCL/Raylib, display and renderer. Prefer already cached dependencies. Do not change flake.lock, drivers, host configuration or GPU power limits without approval.
3. Run baseline headless checks and G03 compilation/rendering. From repository root, existing commands are:

```sh
nix develop .#ci -c make check showcase-test materials-test shadows-test
nix develop .#ci -c env XDG_SESSION_TYPE=x11 make shadows-smoke
```

For unattended headless execution, if Xvfb and xauth are installed and accessible, use:

```sh
nix develop .#ci -c env LIBGL_ALWAYS_SOFTWARE=1 XDG_SESSION_TYPE=x11 xvfb-run -a make shadows-smoke
```

The software X11 route previously worked on the user's Hyprland host. Native hardware rendering is not verified. If a normal local display works, measure it separately using the default Nix shell; identify the actual renderer from logs. Missing display permissions, tools or caches are environment blockers, not evidence of code defects. Use bounded runs and timeouts; do not spawn many expensive builds or windows simultaneously.

4. Inspect G03 capture manifest and PNGs (0, 120, 239 for shadows-smoke); verify actual occlusion, moving shadows, sensible normals/colors and geometry. Inspect GL errors. Investigate matrix consistency, texture unit binding, depth encoding/precision and bias as needed. These are hypotheses to test, not proven defects. Add behavioral or image-based shadow fixtures where feasible (including lit/occluded comparisons at fixed camera, moving light). Fix concrete failures rather than creating more source-string tests instead of runtime evidence.
5. Confirm previous showcase smoke targets and campaign 1 regression gates after shared bridge/runner changes. Then implement G04 onward, recording any dependency that prevents a gate.

## Experiment loop

For each demo, implement a minimal functional scene, verify headless logic and native/shader execution, inspect captures, measure a baseline, optimize meaningful measured bottlenecks, rerun comparable tests and record findings. Use a fixed scene seed, frame count, resolution, camera and quality settings. Compare equivalent workloads on the same renderer; distinguish setup/capture/presentation from steady-state frame time. Prefer repeated trials (at least three when practical), median and p95 frame times, frame/scene counts, allocations or GC evidence, draw calls/instances where observable, and actual renderer/hardware. Record CPU vs native/GPU bottlenecks as hypotheses unless measured. Profile before changing data representations, adding FFI, or rewriting architecture. Keep visual quality and correctness gates intact. Avoid unbounded tuning: stop optimization when meaningful bottlenecks are addressed or further work lacks evidence of worthwhile gains; document the remaining limitations.

For G14, perform the small comparative trial in the roadmap, not a migration. Escalate if choosing a different backend requires material new dependencies or architecture. G15 is the final reel, consolidated findings and bounded acceptance sweep. Do not invent G16 or a production project.

## Durable state and evidence

Update the active checkpoint in docs/status.md after each coherent milestone: demo, implementation status, tested revision, commands, outcomes, evidence location, performance changes, known limitations and exact next action. Keep historical evidence intact. Record detailed per-demo notes in docs/showcase/Gxx.md (create as needed), link them from the status ledger, and keep aggregate benchmark protocol/results in docs/benchmarks.md or linked per-demo notes. Store raw logs/captures under ignored build/; record paths, manifest and commit provenance, and publish selected small references or existing CI artifacts only as appropriate. Do not commit large generated media or secrets. Record unavailable or failed gates, never invent results.

Commit coherent milestones locally. Push through the established authenticated remote workflow when available and authorized; verify the remote ref before claiming publication. If network is down, preserve local commits, record unpublished state, and continue offline when possible. Never force-push, destroy user changes, or alter credentials. Do not wait for remote CI before making useful local progress; distinguish local results from CI results. Keep one active owner of the checkout to prevent conflicting edits.

## Completion

Stop when G03–G15 meet the roadmap's approved acceptance criteria and available verification is recorded, with any inaccessible platform or subjective gates explicitly identified. Batch human QA where needed and provide exact pull/run instructions. If blocked, preserve the current checkpoint, report the smallest necessary human action and avoid indefinite speculative work.
