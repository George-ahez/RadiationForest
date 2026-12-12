# Radiation Forest seed planner

Open [the Abandoned Pump Works planner](previews/radiation-forest-seed-planner.html) by downloading the HTML or opening the local file from a clone. The RF7 preview runs in a browser with JavaScript enabled. It draws the cave layout, buried facility remnants, optional excavation, and animal rescue cages. Switch between **Casual** and **Horror** on the same replay.

## Compare the finish on the same seed

Both planners start with **Level 25 finish** checked. Expand **Build notes · Buried Supermarket Preview** for the selected theme, its landmarks and the [Studio comparison views](visual-style-guide.md#buried-supermarket-preview). The drawings and notes work offline. The link to GitHub needs a connection.

1. In Obsidian, set seed **4**, **Full concept**, **Supermarket**, with **Side room** off. Look at the freezer and checkout footprints. Switch **Level 25 finish** off and back on. Compare the bedrock shapes, tile edge and fixtures. Try **Bare cave** to check the same open space without venue dressing.
2. In Pump Works, keep **RF7-4-1-Scout**. Toggle the finish to see the broken foundations and pipes using the same landmark positions. Compare Casual and Horror separately with the finish fixed.
3. Record the finish with the seed and theme for screenshots. It is a drawing setting, independent of the replay ID, difficulty, routes, hazard placement, digging and sightline mask. The colors are simplified for legibility. Verify floor relief, lighting and pickup visibility in Studio.

## Try the Obsidian Caves study

Open the [Obsidian Caves planner](previews/obsidian-caves.html) or use the link above the Pump Works map. Both HTML files run offline. Keep them together for the links between them. Obsidian uses the base seed only. Its **Next seed** increments that number. Pump Works keeps its existing run and tier rules.

Start on seed 4. In **Sightlines**, select **Fork approach** and switch between **Original** and **Fork test**. Then choose **Full concept** and **Outbound**. Switch **Scene dressing** with **Side room** off to compare footprints. Turn the room on to test one new loop. The [reusable cave brief](obsidian-cave-brief.md) covers the design, evidence and Studio checks.

Use Switchback Excavation Maze (level 22) as the default Digger and HUD setup when a cave study becomes a playable expedition. Reuse the rig and chase controller with patrol points that fit the new layout. In Studio, verify the full underground equipment HUD and confirm the legacy flashlight control and EU fuel readout stay hidden. New cave runs use the no-fuel setting.

## Reproduce the Scout baseline

Set **Relic extractions on this map** to `0`, **Current automatic tier** to **Scout**, and **Recent results** to **No qualifying streak**. Leave **Expert challenge** off. Set **Base seed** to `4` and **Run number** to `1`. Use **Base layout** for asset variation, **Seed decides** for dig bays, staggered sections and truck routes, and **Default for tier** for burrow width. Click **Apply settings**. Use **Next seed** to advance the run number while keeping base seed `4`.

| Replay | Truck approach | Entrance dig bay | Staggered sections |
| --- | --- | --- | --- |
| `RF7-4-1-Scout` | V-shaped, two branches | Neither | D–E, F–G, G–H |
| `RF7-4-2-Scout` | Straight branches, two branches | South at B4 | B–C, C–D, E–F, F–G, G–H |
| `RF7-4-3-Scout` | Offset, three branches | Neither | B–C, F–G, G–H |

## What RF7 draws

- The truck has one door at **A3** and a short shared stem. The two normal branches reach **B2** and **B4**. A seed can add **B3** as a third branch on Scout. V-shaped, straight, and offset branches can be chosen by the seed or set manually.
- Three connected middle lanes cross at **C**, **E**, and **G**, then rejoin at **I3**. At least one section between **B–C** and **G–H** gets staggered turns and a solid rock sightline break. The planner reserves one lane from its added hazards.
- North and south entrance dig bays are independent of the truck branches. RF7 shows two side digs and one or two secret middle links, even when both entrance bays are absent. The open route to the relic and back still works with the digs sealed. Every entrance, side, and secret dig has multiple separate sections to clear. Scout uses two. Standard uses two or three, Veteran three or four, and Expert four or five. Longer tunnels and additional bends appear at higher tiers.
- The single burrow approach from **I3** to **J3** defaults to **Wide** on Scout and **Wider** on Standard, with a manual override. The Base layout places the relic at **J2**, where the return ledge leads back toward **H2**. The **Burrow chambers** variation can place the relic at **J2**, **I4**, or **J4**.
- The automatic tier cap comes from the crew's lowest lifetime relic extraction count for this map. The cap starts at Scout, reaches Standard at one extraction and Veteran at three. Three consecutive successes raise the automatic tier within that cap. Two consecutive failures lower it. Count each streak once. Expert can be selected at six extractions. The count carries through rebirth.

## Caverns, structures, and rescue

Cave rock, natural connections, and the burrows define the map. Pump Works survives in fragments, with exposed foundations and broken walls swallowed by the surrounding rock. Keep the split pump hall as a landmark. Seed the two smaller facility remnants separately from the route network so dressing changes preserve the truck, routes, and relic.

Fuel cells do not recharge the truck. The run objective stays the relic return. Optional trinkets remain, and animal finds are live animals in rescue cages. Both modes show the same cage behind the southern side dig. On RF7-4-1-Scout that is G5. Species, rescue interaction, and extraction rules are separate Studio decisions.

## Casual and Horror comparison

The documented design direction is **Casual intensity 1–3** and **Horror intensity 4–6**. Both modes keep the Digger and the relic return. Higher Digger pressure and terrain risk are Horror design goals. Specific tier settings are still open, including patrol behavior, terrain changes, unlocks, lighting, and rewards. The RF7 generator continues to use Scout, Standard, Veteran, and Expert for the cave layout.

| Preview | What the builder shows |
| --- | --- |
| Casual | The shared RF7 layout with its open routes, optional side digs, rescue cage, and generated hazards. |
| Horror | The same layout. On the default **RF7-4-1-Scout** replay, the existing proposal adds a visual overlay for the exposed D3 catwalk, a standing Digger patrol, the lower covered bypass, and the D3–D4 crawl link after mining. |

### Generate another Scout replay

Keep **Base seed** at `4` and click **Next seed** once from run `1`. The resulting **RF7-4-2-Scout** has two straight branches and a south entrance dig at B4. You can also append `?seed=4&run=2` to the local builder URL to start on that replay. Switching tabs keeps the truck, routes and rejoins, optional digs, relic, and return ledge in place. Mode-specific Digger routing on this replay awaits design.

For a Studio pass, verify the round trip with all optional digs sealed, the route and rejoin widths, the high one-way return, and the multi-section route to the animal cage. On the D3 Horror study, check catwalk sightlines, standing Digger clearance, and the mined link with the crawling Digger.

For live underground builds and the Switchback reference, see the [underground map guide](underground-map-guide.md) and [collaborator handoff](collaborator-handoff.md).
