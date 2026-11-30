# The Last Light: Development Instructions

## Development workflow

The shared repository is https://github.com/borakutunn/Last-Light. `development` is the canonical working branch. Cursor and Codex work sequentially. Finish the current task before handing the repository to the other agent.

1. Fetch from `origin` and start each task from the latest `origin/development`. Read this file, `GAME_DESIGN.md`, and `STATUS.md`.
2. Implement the requested changes and validate them with the pinned Godot toolchain. Run `bash tools/test.sh` and `bash tools/build.sh` to keep the automated tests and Windows export working.
3. Update `STATUS.md` briefly with the outcome, verification, and any blocker. Commit and push directly to `development` when the platform supports it.

Use a temporary task branch only when the platform requires one or when isolating a risky experiment. Integrate validated work back into `development` and report the actual integration state. Never force-push or rewrite published history. Modifying `main` requires explicit approval.

Keep code, assets, setup instructions, and project decisions in the repository. Cloud builds use the pinned toolchain and keep secrets and credentials out of Git.

## Git identity

The only author and committer is Bora Kutun <bora.kutun02@gmail.com>, recorded in `tools/git-identity.env`. `bash tools/setup.sh` applies it as repository-local `user.name` and `user.email` for a fresh checkout and for the Cursor Cloud install. Do not set `GIT_AUTHOR_NAME`, `GIT_AUTHOR_EMAIL`, `GIT_COMMITTER_NAME`, or `GIT_COMMITTER_EMAIL` to any other value.

Before every commit and before every push, run `bash tools/check-git-identity.sh`. Do not commit or push when it fails. The GitHub Actions workflow checks the same identity on commits this repository can see. Do not add an automated name or email, a work identity, a contributor credit, or a `Co-authored-by` trailer.

Cursor Cloud installs `prepare-commit-msg` and `commit-msg` hooks that can append a `Co-authored-by` trailer. This repository cannot disable those hooks. Setup leaves `core.hooksPath` in place so the platform secret scan still runs. Do not add another trailer.

## Technical foundation

- Godot 4, standard non-.NET build. Verify an official stable release at initialization, pin its exact version, and use matching export templates. No automatic upgrades.
- Typed GDScript for gameplay. Use the Compatibility renderer for lightweight 3D and broad hardware support. Target native Windows x86-64 initially; Steam distribution comes later.
- Use built-in Godot scenes, nodes, resources, physics, input, animation and UI. Prefer straightforward composition, typed configuration resources where justified, and reusable scenes. Do not add a custom engine, Rust, an external backend, a database, ECS framework or networking infrastructure without demonstrated need.
- Separate gameplay rules from presentation where it helps testing and reuse. For example, light exposure should be determined by an explicit gameplay model, not by reading rendered pixel brightness. Do not design a general-purpose simulation framework in advance.
- Start with a minimal project layout. Introduce directories such as scenes/, scripts/, assets/, data/ and tests/ as they acquire real contents. Keep project.godot, export_presets.cfg, AGENTS.md, GAME_DESIGN.md, README.md and STATUS.md discoverable at the root. Do not create empty architecture scaffolding.
- Keep assets lightweight and intentional. Record the origin and applicable license of any third-party asset. Do not copy proprietary game assets or rely on external paid services. Avoid expensive post-processing and excessive dynamic shadows. Profile representative hardware before making performance claims.

## Reproducible cloud workflow

Keep a single pinned Godot version and a small set of shared repository commands for setup, validation and export, for example tools/setup.sh, tools/test.sh and tools/build.sh. Scripts must work in the Linux cloud environment, be repeatable, use trusted official release downloads, verify available checksums or a recorded trusted digest, and fail clearly on errors. Store engine downloads, export templates, .godot caches and generated builds outside version control.

Configure the supported Cursor Cloud environment mechanism and document the Codex Cloud environment setup using the same commands. Check actual platform configuration requirements and permissions; do not fabricate configuration keys, internet access or successful installation. Codex setup may require the user to configure the environment UI. Document precisely what the user must do, if anything.

Use a minimal GitHub Actions workflow for headless import and validation, a smoke test, and a native Windows release export. Publish the build as a downloadable artifact with modest retention. Avoid third-party CI dependencies unless necessary; pin trusted actions. No Steam deployment, hosted multiplayer, container platform or elaborate CI matrix yet.

## Validation and handoffs

For each task, validate the actual changes using the pinned engine. Headless import is not equivalent to a gameplay test. Report what was tested, what passed, and what could not be verified. Native builds should be downloadable without installing the editor. Graphical playtesting and integrated-GPU performance must be verified separately; do not infer them from headless CI.

Keep `README.md` concise. Include prerequisites, setup and validation commands, how to play the export, and Cursor and Codex setup. Record material decisions and the next bounded task in `STATUS.md` when they change.

## Scope control

GAME_DESIGN.md describes the intended game, not the work authorized for every session. Implement the current milestone only. Keep changes small and cumulative, with production-oriented systems rather than disposable gameplay code. A temporary smoke-test fixture is fine; it must not become the game's main experience. No speculative gameplay frameworks or broad feature implementation before the relevant milestone is approved. Stop at the requested boundary and report evidence of completion.
