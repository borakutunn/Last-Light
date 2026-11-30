# Status

## Branch and checkpoint

- Working branch for the project: `development`.
- `development` was created from `main` at `eab9f065cf80eff0e11971b42161f077a0cf9ccf` if it did not already exist. That branch does not contain this milestone until the pull request is merged.
- This milestone is committed on `cursor/godot-foundation-5df0` and opened as a pull request into `development`.
- `main` was not updated. Nothing was force-pushed.

## Completed

- Godot 4.7.2 stable, standard non-.NET, is pinned in `tools/godot-pin.env`. Editor version string: `4.7.2.stable.official.ed1daf0bf`.
- Matching export templates are the official `Godot_v4.7.2-stable_export_templates.tpz` from that same release. Setup installs `windows_release_x86_64.exe` and `version.txt` (`4.7.2.stable`).
- The project uses the Compatibility renderer and treats untyped GDScript declarations as errors.
- The runnable entry point is the temporary boot fixture at `tests/smoke_fixture.tscn`. It is not gameplay.
- `tools/setup.sh`, `tools/test.sh`, and `tools/build.sh` are the shared commands.
- `.github/workflows/validate.yml` runs those commands and uploads `build/TheLastLight.exe` for 7 days.
- `.cursor/environment.json` holds the Cursor install command. Codex setup is documented in `README.md` and was not executed.

## Verification

Clean tree: the staged project files were archived to an empty directory. `XDG_CACHE_HOME` and `XDG_DATA_HOME` pointed at empty directories, so setup could not reuse an existing engine.

| Command | Result |
| --- | --- |
| `bash tools/setup.sh` (empty cache) | Downloaded both official archives, SHA-512 matched `tools/godot-pin.env`, installed editor `4.7.2.stable.official.ed1daf0bf` and the Windows x86-64 release template. |
| `bash tools/setup.sh` (second run) | Used the cached archives after another SHA-512 check. Did not download again. |
| `bash tools/test.sh` | Headless import finished, then `SMOKE_OK name=The Last Light renderer=gl_compatibility title=The Last Light`, then the main scene booted for one headless frame. |
| `bash tools/build.sh` | Wrote `build/TheLastLight.exe`, 109142224 bytes, Windows MZ / PE32+ x86-64 header. |

An untyped temporary script (`var value = 1`) failed to load with `Variable "value" has no static type. (Warning treated as error.)` The probe file was deleted.

A graphical launch on this pod stayed running for 5 seconds. Godot reported `OpenGL API 4.5 (Core Profile) Mesa 25.2.8 - Compatibility - Using Device: Mesa - llvmpipe`. Audio fell back to the dummy driver because no sound device was present. The frame was not captured.

Headless import is not a gameplay test.

## Unresolved

- `development` does not contain this milestone until the pull request is merged. This session did not merge it.
- The saved Cursor environment `4dd21a64-ece6-11f1-a83f-1254d1a6b4db` does not point at `.cursor/environment.json`. This session could not change that saved setting.
- Cursor builds use the repository default branch, which is `main`. `main` does not contain `tools/setup.sh`.
- Codex Cloud was not configured or run. The UI steps are in `README.md`.
- The Windows executable was not launched. No Windows machine was available, and Wine was not used.
- The drawn frame and integrated-GPU performance were not verified. The only graphics device observed was llvmpipe.
- GitHub Actions has not been observed yet at the time of this checkpoint. The workflow is `Validate`.

## Decisions

- 4.7.2-stable was the current official stable release on 2026-11-30. Godot 4.8 was at rc1 and was not pinned.
- The Linux editor archive is the standard x86-64 build. The .NET archive was not used.
- SHA-512 digests were copied from the official `SHA512-SUMS.txt` on the 4.7.2-stable GitHub release and checked against the downloaded bytes.
- There is no automatic upgrade path. Changing Godot means editing `tools/godot-pin.env` to a new official release and its digests.
- Setup keeps the full template archive only long enough to verify it, then installs the Windows x86-64 release template required by the current export preset.
- The cloud task branch is the branch that was pushed. `development` is the PR base, not a branch this milestone was committed onto.

## Next bounded task

Review and merge the foundation pull request into `development`. Leave `main` unchanged until a milestone is explicitly approved for it. Gameplay remains out of scope until a later requested milestone.
