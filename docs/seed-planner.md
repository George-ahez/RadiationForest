# Radiation Forest seed planner

Open [the Abandoned Pump Works planner](previews/radiation-forest-seed-planner.html) by downloading the HTML or opening the local file from a clone. The RF7 preview runs in a browser with JavaScript enabled. It draws the cave layout, buried facility remnants, optional excavation, and animal rescue cages. The Horror and Obstacle tabs compare the same layout on RF7-4-1-Scout.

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

## Horror and Obstacle comparison

Use `RF7-4-1-Scout` for the first same-seed comparison. Keep the truck at A3, the three middle lanes and their rejoins, the I3 burrow approach, and the J2 relic and return ledge. Use a short obstacle on one route and keep a walkable option open. Place the first optional side dig at **G5**, one of the baseline's existing dig sites.

| Mode | Proposed crossing and return |
| --- | --- |
| Horror | Cross the exposed D3 catwalk during a gap in the Digger’s patrol, take the covered lower bypass, or clear the D3–D4 crawl link. |
| Obstacle (Exploration) | Cross the spillway on low platforms or use the walkable service-yard loop. Open the gate from the far side to shorten the return. The same Digger uses the service routes. |

The design target is a way to find every animal species through Scout over time. Both variants keep the same Digger and use bright lighting for route testing.

In Studio, verify the round trip with the optional digs sealed, the walkable detour on mobile, recovery from a missed jump, and the full multi-section route to the rescue cage. Test the Horror route at player height for cover and Digger clearance. Record the replay code and what was actually tested in the handoff.

For live underground builds and the Switchback reference, see the [underground map guide](underground-map-guide.md) and [collaborator handoff](collaborator-handoff.md).
