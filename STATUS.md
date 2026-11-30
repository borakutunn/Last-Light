# Status

## Checkpoint

`development` is the canonical working branch. Milestone 02 starts from `f6ca36c88806460f6803f41bcadfbdea6ec99434`, where the pinned Godot foundation and Git identity handoff were already integrated. The milestone is on `milestone-02-first-light` for review into `development`. `main` remains reserved for approved milestones.

## Milestone 02

- The game starts on South Ridge, above a loop of woodland trails, three timber cabins, a woodshed, a stone well, and the jetty at Stillwater Pond.
- The traveler has an original skinned mesh and a reusable skeleton with looping idle, walk, and sprint actions. The Blender source and Godot import are both checked in.
- Keyboard movement uses acceleration, slope snapping, and a collision capsule. The elevated mouse camera follows a spring arm that retracts around solid scenery. The HUD names the current area, shows the bindings, and offers a pause menu.
- The pinned Godot 4.7.2 toolchain, Windows export preset, and CI workflow carry forward from the foundation.

## Design decisions

- The ridge reveals an amber window and the trail below it. A second route loops along the pond and rejoins the hamlet so the player can explore and return without a map or objective marker.
- The missing sun is conveyed through a star field, cool slate-and-spruce materials, and distance fog. The watchhouse window and two wayfinding lanterns create small pockets of warmth. Light is a presentation layer at this milestone.
- The traveler wears an ochre coat and carries a teal scarf and canvas pack as part of the model. The contrasting silhouette keeps the traveler readable against the terrain. The rig and animations can be edited independently of movement rules.
- Terrain triangles drive both the render mesh and ground collision. Repeated vegetation and stone are instanced in spatial batches, with simplified colliders for substantial scenery. Cabins are exterior landmarks, and the woodshed and jetty are traversable.
- Settlement assets, scenery, sky and water shaders, and the wind loop were made for the project. The standard Godot export remains self-contained.

## Verification

| Check | Result |
| --- | --- |
| Pinned engine and export template | Official archives verified against the tracked SHA-512 digests. |
| `bash tools/test.sh` | Clean import, main-scene boot, and smoke checks for physical W and Shift input, looping animations, wall collision, camera retraction, jetty access, and Escape pause and resume. |
| Graphical run | Linux Godot Compatibility window on X11. The ridge-to-hamlet-to-pond route was played through using scripted keyboard and mouse input. PNG stills and a gameplay clip were captured. |
| `bash tools/build.sh` | Embedded Windows x86-64 export produced and packaged. |
| Git identity | Repository-local author and committer resolve to `Bora Kutun <bora.kutun02@gmail.com>`, matching the previous personal identity handoff. |

The graphical run used Mesa llvmpipe. Native Windows launch and integrated-GPU performance remain unverified. The saved Cursor environment still needs to point at the checked-in environment configuration if it is used for future tasks.

## Next bounded task

Playtest the route and camera on the target Windows hardware. Choose the next single gameplay mechanic after reviewing the milestone.
