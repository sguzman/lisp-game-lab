# Campaign 2 — autonomous graphics showcase

Approved direction (2026-11-29): impressive, self-running 3D demonstrations, not input-heavy miniature games. Preserve campaign 1 as a regression baseline. Linux native first; do not require browser deployment or a backend rewrite to begin. Evaluate other backends only through small comparative experiments. Maintain the pinned Nix environment.

## Demo zoo

| ID | Demo / visual goal | Capability and measurable gate |
| --- | --- | --- |
| G00 | Capture harness | Fixed-step time, seed, resolution, frame count, deterministic camera path; bounded exit, PNG capture, manifest, pixel sanity checks and timing output; CI uploads artifacts even on failure where available |
| G01 | Neon monoliths | A cinematic orbit through bold magenta/cyan architectural forms, animated lighting, depth and perspective; original geometry, timed camera, visible occlusion |
| G02 | Material atelier | Rotating metal, ceramic, glass-like and matte objects; compare roughness, metallic and lighting response; label approximations rather than claiming PBR prematurely |
| G03 | Light and shadow cathedral | Animated directional light through colonnades, shadow maps and bias test fixtures |
| G04 | Endless neon city | Procedural buildings, traffic-like light streams, flythrough and mesh instancing; count instances and draw calls when observable |
| G05 | Alpine flyover | Seeded terrain mesh, slope coloring, fog, water and cinematic camera; height bounds and mesh invariants |
| G06 | Ocean at sunset | Animated waves, Fresnel response, reflection approximation and foam; bounded finite shader output |
| G07 | Particle nebula | Swirling luminous particles, GPU-friendly batches and additive compositing; count, deterministic seed and frame timings |
| G08 | Liquid sculpture | Original signed-distance-field raymarcher with moving metaballs and surface normals; fixed ray-step cap and captured frames |
| G09 | Atmospheric worlds | Procedural clouds, sky and volumetric light approximation; bounded shader workloads and low/high quality profiles |
| G10 | Model and animation gallery | Licensed glTF assets, animated model turntables, skeletal animation where supported; verify license, load, animation and cleanup |
| G11 | Physics ballet | Scripted rigid-body or spring simulation, cascading structures; finite states and reproducible initial conditions |
| G12 | Post-processing gallery | Bloom, tone mapping, depth/fog, stylized outlines; demonstrate each pass with baseline comparisons |
| G13 | Live shader laboratory | Scripted valid/invalid/repaired shader edits; keep last good shader and prove frame-boundary replacement without user edits |
| G14 | Backend comparison | Small identical scene across baseline and a viable alternate native backend (Trial/CEPL or Vulkan/WebGPU FFI as justified); compare functionality and cost; browser experiment is explicitly conditional, not a migration promise |
| G15 | Showcase reel | Unified unattended playlist; capture representative stills and short clips; aggregate gallery, reproducible commands, recorded hardware/software limitations |

## Acceptance contract

- No required inputs or multi-terminal human procedures. Optional escape/close is fine; unattended mode must finish by itself.
- All demo behavior, scene generation, animation and orchestration are Common Lisp; shaders may use GLSL or WGSL. Existing native shim stays restricted to platform/ABI adaptation. Revisit binding decision before expanding it significantly.
- Use an explicitly seeded generator (do not rely on implementation-specific random-state seeding), fixed simulation time by frame index, fixed camera paths and a configurable frame budget. Interactive viewing may use real time, but capture mode uses fixed time. No wall-clock-driven simulation in capture mode.
- CI: headless math/state checks, bounded graphics execution using existing software Mesa environment, timeout, exit status, screenshot existence and decoded image dimensions/nonuniformity, resource cleanup and selected reference frames. Nonuniform images alone are not proof of correct appearance; cross-driver pixel equality is not required. Add tolerance-based comparisons where a stable baseline exists.
- Capture under ignored build directory; upload PNGs, small manifest and logs as CI artifacts. Capture a short sequence or encoded clip only when justified; do not commit large media or add new dependencies casually. Gallery previews may be committed selectively with provenance.
- Record backend/renderer, resolution, frame count, seed, capture frame indices, elapsed timing and errors. Do not equate software FPS with GPU FPS. Hardware driver issue from campaign 1 remains separate; do not modify the host driver or lockfile.
- Each demo must have a distinct art direction, deliberate composition, coherent palette and motion; prefer polished scenes to primitive test grids. Visual review is batched, preferably via CI captures; reserve user QA for subjective appearance or actual hardware behavior. No individual gameplay tests.
- Preserve all campaign 1 sources and gates; build isolated demo systems and a shared capture runner. No production game migration or mandatory WASM work.
- Start G00, then G01; continue in order where practical. Do not mark visual acceptance without inspecting actual rendered output or explicitly documenting that it is pending.

## Reference collections

- [Raylib examples](https://www.raylib.com/examples.html): native implementation references for 3D models, shaders, raymarching, instancing and shadow maps.
- [Three.js examples](https://threejs.org/examples/): visual and feature targets, including ocean, terrain, particles and physical materials. Not a dependency.
- [Khronos glTF Sample Assets](https://github.khronos.org/glTF-Assets/): standards-oriented asset and material tests. Verify the individual model license and attribution before using it.
- [Shadertoy](https://www.shadertoy.com/): visual inspiration for original procedural shader scenes; do not copy shader code without compatible permission.

## Resume

G00 accepted in Linux software-rendering CI. G01 and G02 implementations are present; their later acceptance evidence must be recovered before claiming completion in this ledger. G03 is implemented with separate depth and receiver passes, mesh-based geometry, packed depth, PCF, and a dedicated CI workflow. Latest known G03 implementation/CI checkpoint: `5ea6d36`. Compilation, runtime captures and shadow correctness remain unverified. Next: obtain actual G03 CI logs and captures, fix failures, and record evidence before advancing to G04. See [status](status.md). Campaign 1 remains complete; do not reopen its manual gates.
