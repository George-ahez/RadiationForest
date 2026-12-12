---
name: radiation-forest-map-planner
description: Preview and compare Radiation Forest underground map layouts, seeds, scene swaps, or obstacle placements from above. Use for planning player choices, Digger traversal, excavation shortcuts, and burrow access.
---

# Plan a Radiation Forest map

Read the repo's `AGENTS.md` and [underground map guide](../../../docs/underground-map-guide.md). Use the guide's Switchback Excavation Maze (level 22) layout, measurements, and scene catalog as the reference. Planning and comparisons are read-only in Studio. Run builds or change the place only when the user explicitly asks for implementation.

## Apply the visual reference

Read the [level 25 Studio views and settings](../../../docs/visual-style-guide.md#buried-supermarket-preview) before planning a new theme, scene or reskin. Use **Buried Supermarket Preview** for art and **Switchback Excavation Maze** for gameplay. Keep the Digger and expedition controls in playable maps. The preview itself is a monster-free art study.

- Leave **Level 25 finish** enabled in the browser planners. For an art comparison, toggle only that setting. Keep the same seed, mode, layout, theme, seams, camera and route overlays. The toggle changes the drawing only.
- In a scene proposal, identify the main landmark, where bedrock interrupts it and how players see the bypass or rejoin. Keep open ground around the choice. Transfer the proportions, rock treatment and light placement across themes. Keep store fixtures in the store theme.
- For an approved build, fit the shallow-fold finish and subtle grain over flat collision. Keep holes open and test the chipped transition, small pickups and both approaches at player height. Compare lighting before adjusting haze or darkness.

## Prepare the preview

1. Reuse the target layout's existing plan. For Switchback, its base is `SwitchbackServiceTunnels.Plan(seed)`, with the outer routes in `SwitchbackExcavationMaze` and the finale in `SwitchbackRootfallBurrows`. When Studio is connected, inspect the matching place's modules in `ServerScriptService`. Read source and use a planner function only if it is read-only. When only the guide or a copy is available, label the preview schematic and mark unknown placements. Use the user's seed or choose and label a representative seed from the guide.
2. Start the result with a top-down preview. Mark the excavator, main lanes, rejoins, scene footprints, mineable seams, hazards, and the one-way burrow exit. Distinguish the player, standing Digger, and crawling Digger routes. Use an existing preview if available. Otherwise draw a simple plan, with interactive layer or seam toggles when they help the comparison. Use shared bounds and orientation between views. Label the layout, seed, and source revision if known.
3. Compare one meaningful change at a time. For a layout edit, show the original and proposal on the same seed. For a seed comparison, keep the layout revision, theme, and gate assumptions fixed. Show the relevant seam sealed and opened, and keep choices unrelated to the change fixed where possible.

For Pump Works, open the [RF7 builder](../../../docs/previews/radiation-forest-seed-planner.html) and read its [seed guide](../../../docs/seed-planner.md). Generate one replay and compare Casual and Horror on that layout. The proposed ranges are Casual 1–3 and Horror 4–6. Use the existing Scout through Expert rules for RF7 layout generation and show any documented route overlays as proposals. Check the latest project evidence before assigning any mode-specific patrol, terrain, reward, or unlock behavior. Report missing rules explicitly.

For Obsidian Caves and new cave-based themes, use the [seed 4 design brief and diagrams](../../../docs/obsidian-cave-brief.md) and the [Obsidian planner](../../../docs/previews/obsidian-caves.html). Compare the bare cave and one change on the same seed. Use a common viewpoint and scale for screenshots. Show when a scene changes the route, and carry forward the capture settings so collaborators can reproduce the comparison.

When a preview is approved for implementation, use [the cave expedition defaults](../../../AGENTS.md#cave-expedition-defaults). Carry forward Switchback Excavation Maze's Digger and full expedition HUD. Treat patrol routes as part of the layout. Include a launch check for the bag, equipment buttons, objective, and no-fuel presentation before calling the build ready.

## Check the decision

- Follow connections from the excavator to the required rooms and back. Check that optional plugs can stay sealed, loop rejoins offer a choice, and hazards have a viable approach or bypass. Keep the early approach safe with a real choice and some straight stretches. Use denser loops and breathing rooms in the middle, with optional excavation on the early and middle outskirts.
- Preserve front-only burrow access and the high, one-way return exit unless the user asks to redesign them. Treat the drop as directional. Keep the back and sides of the excavator closed to excavation.
- Mark edges as open, gated, one-way, blocked, or **needs Studio check**. Use evidence from the plan to show intended connections. Confirm real clearance, sightlines, Digger movement, and player jumps in Studio before calling those edges verified. Opened excavation routes should fit the crawling Digger. Show emergence points only where the layout provides them or label them as part of the proposal.
- After the preview, summarize **what choice it adds**, **what route changes**, and **what to test in Studio**. Prefer the smallest useful comparison and reference catalog pieces by name.
