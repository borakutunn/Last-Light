# The Last Light: Game Vision

## Why this project exists

The Last Light is an independent, code-first game intended for commercial release on Steam. An earlier project, Microfactory, demonstrated that AI-assisted development can produce sophisticated systems quickly, but its gameplay did not resonate with me. Subsequent experiments with Nordic folklore, ASCII and topographic rendering put too much emphasis on visual differentiation before finding a compelling game. I now want to prioritize gameplay, immersion and a distinctive core mechanic, supported by a coherent low-poly art style.

The project should be feasible for a solo developer with a minimal budget. I want to document development publicly, showing interesting working mechanics, inviting feedback and experimenting rather than promising features prematurely.

## The game

The Last Light is a compact, open-world survival crafting game in a world where the sun has disappeared. Light is not merely illumination: it is a scarce resource that can influence safety, exploration, combat, agriculture and territorial expansion. Darkness is dangerous but also valuable. Some organisms thrive in light; others require darkness.

The intended experience is immersive, mechanically deep and approachable, without requiring an enormous map, expensive graphical assets or high-end hardware.

### Single-player: Rebuild the Sun

This is the initial development priority. The player journeys through a dark world, starting from a small refuge and progressively restoring outposts and settlements. The overarching story objective is to restore the sun. The details of why the world went dark, how it can be restored and what happens to darkness-dependent ecosystems are open creative questions.

Potential gameplay loop: prepare at a settlement, travel into the wilderness, gather resources, encounter creatures, allocate light between immediate survival and other uses, restore an outpost, discover something new and continue the journey. The world should visibly change as the player progresses.

### Competitive multiplayer: The Light Wars

A future PvP mode, with rival players or teams competing over scarce light, resources and territory. Base building, defence and offensive resource allocation could share many of the campaign's underlying rules. Team sizes, victory conditions, persistence and match structure are undecided. Do not implement networking or multiplayer in the initial phase.

## Mechanics to explore, not committed features

- Light collection, storage, transfer and consumption. Spending light offensively might reduce personal protection; depositing it might establish a safe outpost.
- Crops and organisms with different illumination requirements. Darkness should not be uniformly bad.
- Creatures with distinct responses to light, including attraction, avoidance, mimicry or consumption.
- Equipment that manipulates light in different ways, rather than simply increasing numerical damage.
- Exploration, gathering, crafting, construction and settlement restoration that reinforce the central mechanic.

The aim is a small number of understandable rules with meaningful interactions. Avoid adding systems merely because other survival games have them. Tune actual gameplay through playtesting rather than fixing arbitrary balance values or designing the whole campaign in advance.

## Visual direction and scope

Stylized low-poly 3D, clear silhouettes, atmospheric environments and readable interactions. Art direction is not yet final. Nordic folklore is a possible influence, not a fixed setting or a requirement. Camera, controls, combat style, character designs and world geography remain open to experimentation.

Build small pieces of the actual game incrementally. Do not make the playable experience a disposable prototype or deliberately use throwaway assets. Production-oriented does not mean final: mechanics and assets can be improved or replaced as evidence warrants. Simple, intentional low-poly assets and isolated automated test fixtures are acceptable. Do not spend weeks polishing content before testing its gameplay.

This document is creative context, not a task list. Implement only the milestone explicitly requested in the current session. Record material design decisions and open questions as development progresses.
