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

### Rock walls, ceilings, and floors

Keep the established terrain source for matching existing maps. [AGENTS.md](../AGENTS.md) identifies the approved Hills Beta ridge cells and legacy rock maps. New level rock walking surfaces use `TunnelFloorStyle`, `TunnelObsidianFloor`, and charcoal RGB (75, 76, 78) by default.

For a separate Beta style experiment, build visual depth with a few broad facets rather than a strong rock texture. Give the ceiling and walls the largest planes and silhouettes. Use restrained tonal shifts across the floor, with thin visual facets over a solid walkable surface. Keep the floor through tiles and rock even enough to move smoothly and leave enough separation for coins and small salvage. Mark any intentional pits in the layout. Use the [Buried Supermarket Preview](studio-draft-1171.md) as the starting example for testing this treatment in isolation.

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
