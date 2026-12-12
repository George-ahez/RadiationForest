# Radiation Forest underground map guide

Use **Switchback Excavation Maze** as the reference for pacing and route choice. Preserve it when creating a new map. Build future maps from four pieces of information: the route layout, compatible scene and obstacle slots, the theme, and a seed. Switchback already uses these ideas in its Luau builders. The reusable catalog and seed controls proposed below are a plan for future work.

For a worked example of those rules, open the [Obsidian Caves study](obsidian-cave-brief.md). It compares the first fork on seed 4 and shows how themed scenes fit within the same cave.

Use [Buried Supermarket Preview](visual-style-guide.md#buried-supermarket-preview) for the visual treatment. First choose a route and landmark. Then use broad fractured rock, a continuous shallow-fold floor over level collision, and restrained lighting to make that choice visible at player height.

## The Switchback layout

| Zone | Role | What can vary |
| --- | --- | --- |
| Excavator pocket | Safe start and return point. The ramp faces the route, and the rock closes off the back and sides. | Surrounding walls, lighting and nearby scenery. Keep the ramp, staging space and safe boundary readable. |
| Early approach | A short stretch where players can get their bearings, followed by a visible choice. The ruined storefront and office give players recognizable landmarks. | The first turn, which side opens up, and which scene occupies the early space. Keep early dead ends rare. |
| Middle loops | Two main routes with cross-links, occasional short straight stretches and pockets where players can step out of the chase. This is where the incomplete maze should be most apparent. | Which path bends, where routes reconnect, and whether a scene, a climb, a pit, or another obstacle occupies a compatible slot. |
| Early and middle outskirts | Optional mineable entrances into side hallways. A shortcut can rejoin farther ahead, with a cache at the end of a short spur. | Which seams and side caches are active. Size opened routes for the Digger’s crawl and keep the ordinary route usable. |
| Rear approach and burrows | A low front throat leads to a hub and three rooms. One room holds the relic, the others offer reasons to explore. A higher exit drops into a return hallway. | Which room gets the relic or side loot, and how the rooms are dressed. Keep the rear shell sealed and the high exit out of jumping reach from the main hallway. |
| Return | The crew reaches the excavator through the existing loops, with the burrow exit and mined shortcuts offering different ways back. | Which available route feels safest. Preserve the Digger’s pursuit path and the excavator boundary. |

Think of the map as connected rooms and junctions. Sketch those connections before placing wall pieces. A few turns create pressure. Two routes that meet again give players a decision. A checkout bay, an office or a cave chamber gives players a landmark and a moment to regroup. Leave at least a couple of readable straight runs across the map. Keep one or two optional feature scenes in separate slots so they have room to be noticed.

### Reference measurements

These are planning values from the current Switchback builders. Terrain relief and placed props affect actual clearance in play.

| Feature | Current reference |
| --- | --- |
| Cabin floor and forward direction | Floor Y = −35.44 studs in Studio. The excavator ramp and main run face −X. Use the cabin as the local origin for new layouts. |
| Main tunnel width | Roughly 17.4–18 studs on straight segments before terrain relief. Cross-links are roughly 14.4 studs. |
| Main roof | Nominal roof parameter is 24 studs above the floor. Terrain shaping adds local variation. Use the standing Digger to check the actual clearance. |
| Side excavation seams | Approximately 10.5 studs wide and 10.6 studs tall in Switchback’s added routes. Test the opening and the tunnel beyond it with the crawling Digger. |
| Burrow exit | Climb ends about 10.5 studs above the burrow floor. Test the outside ledge against the highest available jump upgrade. |
| Layout extent | Base terrain region spans X −448 through 48, with the rear section extending to X −512. Side excavation extends one flank from 88 to 144 studs off center and mirrors with the seed. These are build bounds. |

## What a theme can replace

Keep the layout, collision, interaction points and gameplay rules stable for a reskin. Swap the visual assets and a few scene choices around those fixed requirements.

| Component | Reuse | Swap for a theme |
| --- | --- | --- |
| Main cave | Walking surface, excavation logic and clearance rules. Reuse `TunnelFloorStyle` on level rock floors. | Venue walls, ceiling remnants, tiles, fixtures, colors, and set dressing. Use the approved Hills Beta rock textures for cave continuity. |
| Scene | Entrance and exit positions, walkable areas, hide spots, and prop attachment points when used. | A checkout bay can become a parcel sorting bay. An office can become a dispatcher booth. A freezer hide spot can become a supply locker if it preserves the same interaction and clearance. |
| Obstacle | Footprint, bypass, collision, climb or crawl dimensions, and any Digger route. | Rock face, collapsed material, and trim. A diagonal rock obstruction and a fallen structural panel can fill the same slot if they leave the same openings. |
| Loot | Pickup behavior, inventory space, spawn point, reward tier and deposit flow. | Loose salvage mesh, name when appropriate, and themed loot pool. Keep ordinary loose salvage visible on the floor alongside containers. |
| Chests and crates | Hinge pivot or intact/broken swap alignment, hit target, and loot placement. | Chest shell, color, trim, and crate skin. Scale the two states together and keep the reward visible through the opening. |
| Digger | Rig attachment points, standing and crawling clearances, reach, pursuit and attack timing. | Materials, visual mesh and audio inside the same gameplay envelope. Check mobile visibility, headlamp response, hand and mouth placement. Treat a size or reach change as a gameplay variant. |

Pure obsidian filler runs can use the same route structure with chambers, rock formations and fewer man-made landmarks. A themed run can use a denser scene pack at the same slots. This lets the venue feel like a discovery without redesigning how mining, pickups or pursuit work each time.

## Starter scene and obstacle catalog

These are catalog entries to extract or wrap over time. Some already have reusable assets. Others still live inside their original map builders.

| Piece | Best use | Placement rules |
| --- | --- | --- |
| Ruined storefront and office | Early orientation or a quiet room off a loop | Keep the entrance visible and the route back into the maze open. |
| Checkout bay | Open pocket between denser turns | Buried Supermarket Preview pairs two registers and a double-lid freezer with a chipped tile edge. Split the direct aisle and rock bypass with one ledge. Keep their entrances and rejoin clear when rotating or mirroring. |
| Cold storage | A side room with cover and freezer hiding | Give each door or prompt room to work. Keep a usable route through the room. |
| Ceiling-height 90-degree wall, offset ridge, diagonal crosscut | Break a sightline or create a route choice | Use selectively. Preserve either a straight lane nearby or a branch with a rejoin. Check the top and sides for climb-around or excavation bypasses. |
| Crawl collapse | Short pinch point and chase decision | Place it on a route with a standing bypass, or pair it with two tested Digger emergence pockets if the Digger cannot fit. Check both approach prompts while walking and sprinting. |
| Sloped obsidian slab and drop | Visible climb with a different landing and mild movement penalty where supported | Reserve takeoff and landing space. Provide a way around or a tested Digger approach. Verify clearance at the highest point. |
| Endless floor shaft | Deliberate hazard on a branch or at a decision point | Make the opening readable with normal lighting. Keep a usable bypass. Use the actual fatal-drop logic. Shallow decorative tile damage is a separate piece. |
| Mineable outer route and cache | Optional alternate lane or a loot spur | Use a breakable mouth, a crawl-sized chase route once open, and a reserved reward point. Prefer a rejoin for longer dig routes. Keep all seams away from the excavator rear and the burrow shell. |
| Three-room burrow finale | Rear search and chase payoff | Preserve the front entrance, room choices, high one-way exit and access restrictions. Move the best reward between rooms. |

When promoting a piece to the reusable catalog, record its **source**, footprint and height, local origin, allowed rotations and mirror behavior, entrance and exit clearances, required bypass or emergence points, and any loot, prompt or patrol anchors. Define a scene slot by the space and connections it needs so a new theme can fill it with a compatible piece. Keep the original geometry and asset references available before replacing copies.

## Organizing seeds

**Today:** Switchback keeps the same main route layout, mirrors it by seed parity, chooses a checkout bay and sometimes a cold-storage room from three anchors, varies the terrain relief, and chooses the relic room. The early and middle excavation networks are authored in fixed slots that mirror with the map. A new seed can feel different while keeping the map recognizable.

**Next:** Start with two or three hand-authored layouts that pass playtests. Give every scene and obstacle slot a stable ID. Within a layout, let the seed choose the mirror, compatible scene placements, selected optional cross-links or excavation routes, dressing, loot and relic room. Once several layouts are working, the seed can choose between them too. Keep separate deterministic random streams for layout, scenes, loot and dressing so adding a prop cannot reshuffle routes or move a relic. Record a layout revision alongside each seed so old reports remain reproducible.

Keep a small seed list with the layout, revision, theme, seed, reason to test, and result. These current examples come from reading the Studio planner, so they cover reproducible selections without implying full playtest coverage.

| Seed | Current selection | Why keep it |
| --- | --- | --- |
| 1 | Mirrored. Late checkout, early cold storage, relic room 1. | Covers the mirrored layout with both kinds of feature scene. |
| 4 | Unmirrored. Early checkout, relic room 2. | Checks the low-scene-count version and another relic placement. |
| 6 | Unmirrored. Middle checkout, relic room 3. | Checks the remaining relic room and a different checkout anchor. |

Before rendering art, check that every required room is reachable with all mineable plugs closed, that the early route has a real choice, that pits and low gaps have valid routes around them, and that the high exit is one-way. Then check the actual geometry at player height on both mirror orientations, including a Digger chase back to the ramp, a mined rejoin, loot visibility, and one mobile run. Record build and preview time alongside the seed. Reuse imported templates and collision shapes, and avoid stacking look-alike meshes and duplicate lights when a module is repeated.

## Start the next map with this brief

```text
Base layout and revision: Switchback-style, new map
Theme: [plain cave or named setting]
Visual reference: Buried Supermarket Preview · [landmark, rock break, visible rejoin]
Early landmark: [scene and where players first see it]
Middle: [two routes, a connecting corridor, and one open pocket]
Feature scenes: [pick one or two from the catalog]
Obstacles: [piece, location, bypass and Digger route]
Excavation: [entry, rejoin and optional cache]
Finale: [three-room burrow or another explicitly chosen objective]
Reskins: [walls, floor inserts, salvage, containers, monster finish]
Seed coverage: [one seed that exercises each layout branch or special case]
```

For the first reuse test, build a new map with the same route and obstacle dimensions under a different theme. Once the slots fit and the chase plays well, change one layout feature, such as which middle corridor reconnects or where an excavation route rejoins. This makes it easy to tell whether a problem came from the skin or the route.

## Current implementation references

Inspect these modules in `ServerScriptService` in the shared Roblox Studio place. The [collaborator handoff](collaborator-handoff.md) explains how to connect a fresh Codex chat to it.

- `SwitchbackServiceTunnels` has the seeded layout planner, shared tunnels, landmark scenes, shafts and lighting.
- `SwitchbackExcavationMaze` adds the side excavation networks and closed excavator pocket.
- `SwitchbackRootfallBurrows` places the rear rooms, relic, climb, return exit and breakable cargo crate.
- `SeededObsidianCave` has the plain-cave fork, fractured shelf, settled ceiling collapse, and mineable crosscut.
- `TunnelFloorStyle` holds the standard charcoal walking-surface tint.
