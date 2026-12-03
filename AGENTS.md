# Working agreement

This repository is a standalone Common Lisp game-development laboratory. Follow the scope in docs/roadmap.md; do not import production game assets or invent extra milestones.

- Read docs/status.md and docs/architecture.md before resuming. Continue the first unfinished approved experiment.
- Use ASDF, SBCL and explicit packages. Keep platform/FFI code outside game state.
- Use a stable Nixpkgs release branch (currently nixos-26.05) and keep the committed lockfile unchanged during ordinary work. Coordinate deliberate updates to reuse the user's existing Nix store where possible.
- Keep dependencies pinned; no Quicklisp bootstrap from a floating URL, no npm, no Python tooling.
- Run make check and applicable smoke tests. Record actual commands/results and distinguish static review, automated execution and visual QA.
- Do not expose any remote Lisp evaluator; future interactive tooling must bind loopback by default, be opt-in and never ship in releases.
- Commit coherent changes and verify the remote ref. Preserve the user's existing files and batch visual QA.
- Keep README concise; maintain status and findings in docs, not in the README.
- If CI is pending or unavailable, report that rather than claiming green. Stop when the agreed experiment criteria are satisfied.

- For human QA, explicitly state whether a pull is required and provide the exact command. Prefer text confirmation over screenshots/log uploads when the user's connection is constrained.

- Minimize human QA: automate deterministic behavior, migration, rejection and cleanup in CI. Reserve brief batched human checks for actual gameplay feel, audible output or otherwise inaccessible host behavior. Do not repeat automated gates manually merely for completeness.

## Campaign 2 override (2026-11-29)

Follow docs/graphics-roadmap.md for the active campaign. All new showcase demos must run without user input, support bounded deterministic capture, and generate CI evidence. No repeated manual input sequences, multi-terminal QA or requests to manually reproduce automated gates. Prefer batched inspection of rendered artifacts; preserve the original experiments as regressions. Keep visual quality and honest renderer/backend reporting explicit. Do not automate interactions with ChatGPT or require such automation for lab work.

## Local execution handoff (2026-12-03)

The active mission is G03–G15. Read [docs/local-codex-handoff.md](docs/local-codex-handoff.md) for the exact resume point, local commands, autonomy boundaries, profiling protocol and stop conditions. Follow it together with the graphics roadmap; it supersedes stale historical resume/stop instructions for campaign 1. Work locally and validate real execution before claiming success. Keep notes and coherent commits as you proceed; do not require remote CI to iterate. Preserve local user changes, the pinned environment and the working software-rendering fallback. No unauthorized host configuration changes.
