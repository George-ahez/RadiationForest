# Radiation Forest visual style and prompt guide

Radiation Forest is a Roblox excavation game where an ordinary place can turn up buried in a cave. Keep the chunky proportions, readable shapes, and simple materials that make a space feel at home in Roblox. Use clean mid-poly models, broad rock faces, and restrained wear. Put the extra detail where players look, pick something up, or decide where to go.

## What to draw from each reference

| Reference | Apply it to Radiation Forest |
| --- | --- |
| Classic Roblox | Build with broad shapes, chunky proportions, and clear gaps. A door, hiding place, or pickup should read quickly at player height. |
| 3008 | Make familiar things look familiar from across a room. Use simple rectangular counters, shelving, and ice chests to communicate the type of place before players see small props. |
| Fortnite | Give manufactured props a clean silhouette with intentional bevels, broad color panels, and wear at contact points. A few well-defined details can make an object feel finished. |
| Deep Rock Galactic | Make each chamber readable through its rock shapes. Use large plates, overhangs, slopes, and fractures to frame landmarks and paths. |

Use these as art-direction references for original assets. [3008](https://www.roblox.com/games/2768379856/3008) · [Fortnite prop examples from Art Bully](https://www.artbully.co/fortnite-props-gallery) · [Deep Rock Galactic](https://store.steampowered.com/app/548430/Deep_Rock_Galactic/)

## How to make it look like Radiation Forest

1. **Block out the space at player scale.** Begin with large rock shapes and one recognizable landmark. Decide where the cave has interrupted the venue. A diagonal slab can cut through the corner of an aisle. A fractured tile edge can show where a checkout bay gives way to a cave lane.
2. **Choose a quiet base and a themed accent.** Use matte charcoal and smoke gray for rock. For the supermarket, use warm ivory tile, faded red trim, and muted steel. Keep hanging linear fluorescent fixtures and enough fill to read the room at player height. Treat darkness and haze as separate passes so roughness, color, and route shape are easy to judge.
3. **Build broad forms and selectively finish them.** Use larger planar rock facets, gentle tonal shifts, and uneven breaks. Use small bevels on the edges of metal and plastic props. Keep surface grain subtle. Let corners, chipped glaze, and scuffed handles show wear where it makes sense.
4. **Put mesh detail where it earns its cost.** Use Studio geometry or shared modules for walls, common shelves, floor layout, counters, and ordinary crates. Use a clean reusable mesh for an ice chest, a distinctive cave slab, or a rare loot container. Reserve finer detail for the Digger’s face and hands, caged animals, favorite salvage, and a few close-up landmarks. Coin and salvage silhouettes should stay readable against the floor.
5. **Assemble and verify at player height.** Reuse an approved reference prop and a known lighting setup for an A/B comparison. Check the entrance view, a turn, a pickup up close, and a phone-sized view. Walk the scene to catch gaps, snags, floating props, buried loot, and overly bright highlights.

## Buried Supermarket Preview

**Use level 25 as the art reference for new cave scenes.** In Studio, open **Tunnels → Beta → Buried Supermarket Preview**. Walk through the checkout aisle, then return along the outside of the rock divider. The two routes reconnect. This is a small, monster-free art walkthrough. [Switchback Excavation Maze](underground-map-guide.md) remains the reference for playable routes, pursuit and controls.

These player-height views come from a Studio playtest of `ServerScriptService.BuriedSupermarketPreview` built directly through `UndergroundWorld.Build` with seed 4 and level 25. They show the geometry and relative material contrast under test lighting. Check lighting and material settings in the destination before matching colors.

![Two registers, a double-lid freezer and a red wall stripe interrupted by an angled slab under hanging bars](previews/images/buried-supermarket-checkout.jpg)

**From the aisle**, two counters and one stocked shelf establish the supermarket. The largest break cuts through the wall stripe beside the ice chest. Leave enough open floor to see the second way around.

![A jar and coin beside chipped ivory tiles at the fork between the counters and the open rock bypass](previews/images/buried-supermarket-bypass.jpg)

**At the split**, the same rock reads as cover. The warm tile ends in uneven chips, the cool lane stays open, and even a small coin is easy to spot. The jar and coin are display samples. Test actual pickups separately.

### Rebuild the finish

| Layer | Level 25 reference | Reuse in a new scene |
| --- | --- | --- |
| Shell | `ServerStorage.SupermarketPreviewBedrock` contains `Wall`, `Ceiling`, `Ledge` and `Fracture`. Large, angled matte faces overlap across the roof and walls. | Frame one landmark with a diagonal break. A ledge or pillar can separate a direct path from a walkable bypass. Leave breathing room at their rejoin. |
| Walking surface | `CharcoalWalkingFloor` is flat, collidable and transparent in the preview. `TunnelFloorStyle` supplies `TunnelObsidianFloor` and RGB (75, 76, 78). | Keep the level collision base. Hide it only where the visible surface covers it. Keep actual shafts open in both layers. |
| Visible rock | The draft 1173 floor pass uses **E · shallow folds**. `CheckoutShallowBedrock` is one continuous, non-colliding, non-queryable SmoothPlastic union in RGB (54, 56, 60). It supersedes the earlier `CheckoutFloorFacets` sample. | Fit broad, shallow irregular folds to each uninterrupted walkable area. Avoid repeated panel seams, sharp ridges and stretching the whole checkout footprint across a map. |
| Grain | `FaintRockGrain` on the top face uses `rbxassetid://7546659890`, 14 × 14 studs per repeat, RGB (105, 108, 113), Transparency 0.88. | Keep the grain just visible up close. Use the geometry for distant shape. Preserve the existing [Hills Beta terrain and scoped material rules](../AGENTS.md). |
| Tile | Warm ivory RGB (192, 180, 154), (183, 170, 145) and (200, 186, 162). Each tile is 3.96 studs square on a 4-stud grid. Height drops from 0.20 to 0.15 studs at the edge. | Vary the last tile in each row. Remove an occasional tile and add low chips where rock breaks through. A missing tile can reveal safe rock. Give a lethal shaft a distinct silhouette. |
| Props | Cream (207, 190, 157), faded red (142, 46, 38), slate blue (81, 112, 141), dark trim (45, 47, 50). | Keep everyday fixtures chunky and simple. Spend detail on the register, freezer lids or held salvage. Let each new venue have its own accent. |
| Light | Two suspended 9-stud housings with frosted bars over the counters. Warm lights use RGB (250, 232, 207), brightness 1.14 and range 27, with cooler fill beyond. | Place practical lights over what matters. Keep the alternate route readable. Hold exposure, haze and headlamp settings steady during comparisons. |

### Apply the reference to a different theme

In the [Obsidian planner](previews/obsidian-caves.html) or [Pump Works planner](previews/radiation-forest-seed-planner.html), keep **Level 25 finish** on for a new study. Turn it off to compare the previous schematic. The drawings show shape and color cues. Studio supplies the actual relief, lighting and materials.

- **Bare cave** — Keep a generous open hall. Use an offset pillar, a sloping shelf or a fracture to give a player two visible lines through it. Leave the floor quiet and the cave free of store props.
- **Pump Works** — Replace the broken stripe with a severed pipe and the checkout with a pump on a partly buried foundation. Keep the path around it, the far rejoin and room to see a pickup.
- **Another theme** — Identify one recognizable prop, one point where rock interrupts the structure, and what players can see or do on each side. Preserve the route graph for a skin comparison.

Before approving a build, compare the same approach and return at player height and phone scale. Check for clear silhouettes, collision snags, buried salvage, visible pit edges, open lanes and a readable rejoin. Check standing and crawling Digger movement separately on a playable map. Preserve the original supermarket, level 25 and other existing maps unless a change is requested.

### Choose the smallest asset workflow

| Need | Workflow |
| --- | --- |
| Compare layout, lighting, or shape | Block out one small Studio scene and take matching player-height views. Existing props are sufficient for this first pass. |
| Establish a look for a scene | Create one concept image from the scene prompt. Use it to agree on composition, palette, and the transition from venue to cave. Build the scene from reusable pieces. |
| Create a distinct prop | Use one isolated reference and a single-prop prompt in Meshy. Generate a low- or mid-poly sample, then inspect its shape and materials before doing the rest of the set. |
| Prepare a model for Studio | Refine unwanted geometry, scale, smoothing, and the pivot in Blender if needed. Export GLB and verify materials and collision in Studio. Keep animated lids and intact/broken crate states aligned to their shared pivot and footprint. |

## Copyable prompts

### Foundation style

```text
Original environment art for Radiation Forest, a stylized Roblox excavation game.
Use Buried Supermarket Preview (level 25) as the finish reference. Keep the
walking surface continuous with shallow folds and just-visible rock grain.
Use chunky, readable shapes, clean mid-poly geometry, broad matte rock planes,
and simple manufactured forms with small rounded bevels. Show the location as
an ordinary place swallowed by a cave. Make the rock change the silhouette,
interrupt the architecture, and frame at least one clear route.

Use a quiet charcoal and smoke-gray cave palette with one muted accent group
from the buried venue. Add light wear at visible edges and contact points.
Show the main shapes at player eye level, with readable lighting, a clear
foreground, and enough detail to identify props from across the room. Reserve
fine detail for the focal prop, landmark, animal, or creature.
```

### Buried supermarket checkout scene

```text
Apply the Radiation Forest foundation style to a small supermarket checkout bay.
Show two chunky checkout counters with faded crimson trim, a warm ivory double-
lid ice chest with muted blue panels, one simple shelf, and two slim suspended
fluorescent fixtures. Leave room to walk around the counters. Let broad matte
charcoal rock plates cut through the room and form a separate bypass. End the
ivory tiles in a chipped, almost flush edge against the low-relief rock floor.
Add a red soda can and a pickle jar as readable props. Show the room at Roblox
player eye level with warm fixture light and a soft cooler fill in the cave.
```

### Standalone ice chest for Meshy

```text
One original supermarket ice chest prop for Radiation Forest. Chunky rectangular
cabinet with two sloped lids, simple hinges, stout short feet, and small clean
bevels. Matte warm ivory body, muted slate-blue lower panels, and subtle wear at
corners. Large unbranded shapes. Closed state, neutral background, three-quarter
view, fully visible footprint, no scene, no floor plane, no printed labels.
```

### Obsidian slab or floor sample

```text
Design one reusable Radiation Forest cave module: [diagonal fractured wall
slab / low-relief walkable floor patch]. Use broad asymmetric facets, a few
readable breaks in silhouette, charcoal gray with restrained tonal variation,
and matte surfaces. For a wall, shape the break to frame the passage. For a
floor, use broad shallow faces with a clean level joining edge. Show scale,
shape, and read at player height. Keep surface grain faint and geometry simple.
```
