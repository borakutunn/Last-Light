# The Last Light

Explore a woodland after the sun disappears. Milestone 02 follows the trail from South Ridge through Watchlight Hamlet to Stillwater Pond.

## Play

Download `last-light-windows-x86_64` from a successful Validate run, extract it, and launch `TheLastLight.exe` on 64-bit Windows. [GitHub Actions](https://github.com/borakutunn/Last-Light/actions)

| Input | Action |
| --- | --- |
| W, A, S, D | Move relative to the camera |
| Mouse | Orbit the camera |
| Shift | Sprint |
| Esc | Pause or resume |

## Develop

Use Linux x86-64 with Bash, Git, Python 3, `curl`, `unzip`, `sha512sum`, and CA certificates. From the checkout, run the same commands in Cursor, Codex, or a local shell.

```bash
bash tools/setup.sh
bash tools/test.sh
bash tools/build.sh
```

Use `bash tools/setup.sh` as the environment install command. `.cursor/environment.json` delegates to it for saved Cursor environments that reference the file. Setup verifies and installs the pinned Godot 4.7.2 editor and Windows template, and configures the repository-local Git identity. Release downloads need `github.com` and `release-assets.githubusercontent.com`.

For a graphical run, launch the editor path printed by setup with `--path .`. Tests run a clean headless import and gameplay smoke test. The build writes `build/TheLastLight.exe`. CI retains the Windows artifact for seven days.

## Art

The scenery, traveler, shaders, and wind loop are original. The editable traveler is in `art-source/traveler.blend`. To update it, export a Y-up glTF Binary with skinning and animation actions to `assets/character/traveler.glb`. Godot loops actions ending in `-loop`.
