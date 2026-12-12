# Radiation Forest map creation guide

Start with a top-down preview. Use Switchback Excavation Maze (level 22) for route pacing and RF7 Abandoned Pump Works for reproducible seeds. The [underground map guide](underground-map-guide.md) has the measurements and scene catalog. The [map planner instructions](../.agents/skills/radiation-forest-map-planner/SKILL.md) and [RF7 seed planner](seed-planner.md) show how to reproduce and compare a layout.

The [Obsidian Caves brief](obsidian-cave-brief.md) shows how to lay out a bare cave, break long sightlines with one rock formation and test a two-door themed scene on the same seed. Use its top-down diagrams and capture steps when documenting a new map.

Use Switchback Excavation Maze for route and gameplay decisions. Use the [Buried Supermarket Preview walkthrough](visual-style-guide.md#buried-supermarket-preview) for the finish. Record one focal object, one place where rock breaks through, and the route players can see around it. Carry those decisions into the build alongside the seed and theme.

## 1. Plan the route before placing scenery

| Zone | Default plan |
| --- | --- |
| Excavator and entrance | Keep the ramp and staging pocket safe, with closed sides and back. Give players a short shared approach and a visible choice between two routes. Preserve room to run straight and keep early dead ends rare. |
| Middle | Use intersecting lanes and loops with real rejoins. Mix readable straight stretches with staggered turns and one or two breathing spaces. A checkout bay, office, ruined entrance, or open rock chamber can serve as a landmark. |
| Early and middle outskirts | Put optional mineable seams along the edges of the main route. Behind a seam, use several connected mineable pieces and a hallway, cache, or rejoin. Give the crawling Digger clearance where it is meant to follow. The relic and excavator must stay reachable with all optional seams sealed. |
| Burrows and return | Preserve front-only access, the chamber layout, and the high one-way exit from inside the burrows. Test that a player cannot bypass the front approach by jumping up the return exit. |
| Hazards | Place a slab, collapsed ceiling, hole, or other obstacle where it creates a decision. Show its walkable bypass. Place fatal holes only in slots meant for that risk and make their edges legible. |

For a pure Obsidian Cave, use open, tall chambers as landmarks and connect them with tighter cave passages. Try an offset ridge with a side lane, a diagonal slab with routes around it, or a ceiling collapse that keeps a visible rejoin. The layout can keep a Switchback rhythm while the scale and silhouettes make the cave feel different. Save denser themed sets for the maps where finding a buried place should feel like a discovery.

## 2. Organize seeds and reusable pieces

- **Map family and layout revision.** Record the map, revision, base seed, run number, and tier. Use [RF7-4-1-Scout](seed-planner.md) as the worked example. Record the mode and the sealed/open state of optional links so a collaborator can replay the comparison.
- **Route and scene slots.** Describe each slot by its footprint, entrances and exits, player and Digger clearance, floor height, and any interaction points. Give each piece a name from the catalog. Example pieces include a 90-degree rock wall, offset ridge, diagonal slab, ceiling collapse, dig seam, and checkout bay.
- **Theme pack.** Define materials, walls, fixtures, scene props, salvage, container finishes, and optional creature visuals. Preserve collision, hinge or break-state alignment, loot spawn locations, and path connections for a reskin. A checkout bay can become a sorting bay if both support the same route and interactions. See the [visual style and prompt guide](visual-style-guide.md).
- **Intensity.** Keep the family, landmarks, Digger, and relic return objective recognizable across modes. The proposed **Casual** tiers 1–3 and **Horror** tiers 4–6 can tune patrol pressure, recovery room, and terrain risk. Record these as proposed settings until Studio confirms the implementation. The browser planner now labels its preview tabs Casual and Horror. The four RF7 layout tiers continue to generate the cave independently of the six proposed intensity tiers.

## 3. Compare one change on the same seed

Show original and proposed plans with matching bounds and orientation. Mark the excavator, main lanes, rejoins, scenes, mineable seams, hazards, relic, and the high burrow return. Draw player, standing Digger, and crawling Digger routes separately. Mark uncertain clearances and show which links are optional, gated, sealed, or one-way.

**Example.** Start with an existing Obsidian seed. Compare one straight middle lane with an offset ridge that opens a side passage and rejoins farther ahead. The player gains a choice between visibility on the main route and cover on the side route. Check whether the standing Digger can round the ridge, whether the rejoin works in both directions, and whether the landmark remains visible at player height.

## 4. Build and verify in Studio

1. Review the preview and agree on the smallest layout or scene worth building. Keep planning read-only in Studio. Label previews based on notes alone as schematic.
2. For an authorized build, confirm the shared place ID and Edit mode. Keep the reference map available and add experimental geometry to the approved test map or Beta entry.
3. Run from the excavator to the relic and back with optional seams sealed. Then open the seams and test the new routes, standing and crawling Digger movement, hazards, high exit, item visibility, and basic phone readability. Confirm that any conditional shortcuts work on the return.
4. Record the seed, placement or clearance changes, what was tested, and saved draft version. Publishing follows the separate workflow in [AGENTS.md](../AGENTS.md).

## Starter prompt for a collaborator

```text
Plan [map and seed] for Radiation Forest. Read AGENTS.md, the underground map
guide, the map creation guide and the level 25 visual reference in
docs/visual-style-guide.md. Reuse the layout and scene catalog. Keep Level 25
finish enabled and identify the landmark, rock break and visible rejoin.

Start with a top-down original and proposal on the same seed. Compare one
change: [new obstacle, open cave chamber, or mineable side route]. Mark the
excavator, lanes, rejoins, scenes, mineable seams, hazards, relic, and high
burrow return. Show player and Digger paths, and label uncertain clearances.

Keep the early route choice, middle loops, optional outskirts excavation, and
front-only burrow access with high return. Tell me what choice the change adds,
what route it changes, and what to test in Studio. Keep this pass preview-only.
```
