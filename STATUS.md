# Status

## Branch and checkpoint

- Working branch for the project: `development`.
- `origin/development` is `f6ca36c88806460f6803f41bcadfbdea6ec99434`. It contains the Godot 4.7.2 foundation.
- `main` is still `eab9f065cf80eff0e11971b42161f077a0cf9ccf`, the initial commit. It does not contain the foundation.
- Nothing was force-pushed. `main` was not updated. Published history was not rewritten.

## Completed

- Godot 4.7.2 stable, standard non-.NET, is pinned in `tools/godot-pin.env`. Editor version string: `4.7.2.stable.official.ed1daf0bf`.
- Matching export templates are the official `Godot_v4.7.2-stable_export_templates.tpz`. Setup installs `windows_release_x86_64.exe` and `version.txt` (`4.7.2.stable`).
- The project uses the Compatibility renderer and treats untyped GDScript declarations as errors.
- The runnable entry point is the temporary boot fixture at `tests/smoke_fixture.tscn`. It is not gameplay.
- `tools/setup.sh`, `tools/test.sh`, and `tools/build.sh` are the shared commands.
- `.github/workflows/validate.yml` runs those commands and uploads `build/TheLastLight.exe` for 7 days.
- `.cursor/environment.json` runs `bash tools/setup.sh`. If `tools/setup.sh` is missing, that install exits 1. `tools/setup.sh` also exits 1 when the editor archive or the export-template archive required for installation is missing.

## Verification

Reviewed GitHub on 2026-11-30. `git ls-remote` showed `cursor/godot-foundation-5df0` at `ed7458754b8fd453840cbb2326dece260749072d`, matching the local branch before the install fix. A fresh `git clone` of that commit from `https://github.com/borakutunn/Last-Light.git` was tested with empty `XDG_CACHE_HOME` and `XDG_DATA_HOME`, and with `PATH` limited to `/usr/bin:/bin`.

| Check | Result |
| --- | --- |
| Official `SHA512-SUMS.txt` for 4.7.2-stable | Both pinned digests match the editor zip and the export-templates archive. |
| `bash tools/setup.sh` on the fresh clone | Downloaded both archives, SHA-512 matched the pin, installed editor `4.7.2.stable.official.ed1daf0bf` and the Windows x86-64 release template. |
| `bash tools/setup.sh` again | Cache hit after another SHA-512 check. |
| `bash tools/test.sh` | `SMOKE_OK name=The Last Light renderer=gl_compatibility title=The Last Light`, after a headless import and a one-frame headless boot. |
| `bash tools/build.sh` | `TheLastLight.exe`, 109142224 bytes, PE32+ x86-64. |
| GitHub Actions artifact `last-light-windows-x86_64` | Present and not expired on run https://github.com/borakutunn/Last-Light/actions/runs/46485926788 (38935991 archived bytes). |
| Install command with no `tools/setup.sh` | Exit 1: `tools/setup.sh is missing from <directory>. Refusing to continue without the pinned Godot install.` |
| `tools/setup.sh` with no editor archive | Exit 1: `required editor archive is missing: <path>`. |
| Setup, test, and build after re-extracting the verified archives | Passed again. Editor version remained `4.7.2.stable.official.ed1daf0bf`. Export remained 109142224 bytes, PE32+ x86-64. |
| GitHub Actions `Validate` on `07a91262719a1a0934b00baadf622e11eef2b39e` | Passed: https://github.com/borakutunn/Last-Light/actions/runs/46490268606. |

Headless import is not a gameplay test. `development` contains that foundation. `main` does not.

## Git identity

The committed identity is `Bora Kutun <bora.kutun02@gmail.com>` in `tools/git-identity.env`. `bash tools/setup.sh` writes it to repository-local Git config and runs `bash tools/check-git-identity.sh`. A fresh checkout and the Cursor Cloud install both get it by running that setup. No separate manual `git config` step is required.

The check fails when repository-local `user.name` or `user.email` is different, when `GIT_AUTHOR_NAME`, `GIT_AUTHOR_EMAIL`, `GIT_COMMITTER_NAME`, or `GIT_COMMITTER_EMAIL` is set to a different value, or when the effective author or committer a new commit would use is different. The Validate workflow runs the same comparison on pull-request commits and on non-merge commits pushed to `development`.

The cloud image has its own global Git identity. Setup writes the repository-local identity, and the check stops a commit when that local identity is absent. Setup does not change `core.hooksPath`. Platform commit hooks can still append a `Co-authored-by` trailer, and replacing the hook path would disable the platform secret scan.

## Unresolved

- The saved Cursor environment `4dd21a64-ece6-11f1-a83f-1254d1a6b4db` still has no repository environment file (`environmentJsonPath` is null). A config-change snapshot, `bld-20261130-dc4ad974-18b2-4d1f-8e0e-87eb2c41ca6e`, succeeded after cloning `development` and running setup. This agent booted from the older snapshot `bld-20261130-a0653b21-e002-4379-8320-edb440397d54`, which cloned `main` and did not install Godot.
- Builds of the repository default branch use `main`, which does not contain `.cursor/environment.json` or `tools/setup.sh`.
- Codex Cloud was not configured or run. The UI steps are in `README.md`.
- The Windows executable was not launched. No Windows machine was available, and Wine was not used.
- The drawn frame and integrated-GPU performance were not verified. An earlier graphical process on this pod reported Mesa llvmpipe, not a hardware GPU, and no frame was captured.

## Decisions

- 4.7.2-stable remains the pin. Godot 4.8 was at rc1 on 2026-11-30 and was not used.
- A missing `tools/setup.sh`, editor archive, or export-template archive is an installation failure. Setup does not continue without the pinned engine.
- The foundation reached `development` through pull request #1. `main` stays unchanged until a milestone is explicitly approved for it.

## Next bounded task

Point the saved Cursor environment at `.cursor/environment.json`, or start a new agent from the succeeded config-change snapshot, and confirm that agent boots with the pinned editor. Leave `main` unchanged until a milestone is explicitly approved for it. Gameplay remains out of scope.
