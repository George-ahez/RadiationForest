# Radiation Forest seed planner

Open [the Abandoned Pump Works planner](previews/radiation-forest-seed-planner.html) by downloading the HTML or opening the local file from a clone. The RF7 preview runs in a browser with JavaScript enabled. It draws the route layout and models tier and seed choices. Studio clearance, NPC behavior, rewards, and the proposed Exploration mode require their own implementation or playtests.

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
- North and south entrance dig bays are independent of the truck branches. RF7 shows two side digs and one or two secret middle links, even when both entrance bays are absent. The open route to the relic and back still works with the digs sealed. Longer tunnels and additional bends appear at higher tiers.
- The single burrow approach from **I3** to **J3** defaults to **Wide** on Scout and **Wider** on Standard, with a manual override. The Base layout places the relic at **J2**, where the return ledge leads back toward **H2**. The **Burrow chambers** variation can place the relic at **J2**, **I4**, or **J4**.
- The automatic tier cap comes from the crew's lowest lifetime relic extraction count for this map. The cap starts at Scout, reaches Standard at one extraction and Veteran at three. Three consecutive successes raise the automatic tier within that cap. Two consecutive failures lower it. Count each streak once. Expert can be selected at six extractions. The count carries through rebirth.

## Proposed Horror and Exploration comparison

Use `RF7-4-1-Scout` for the first side-by-side preview. Keep the truck at A3, the three middle lanes and their rejoins, the I3 burrow approach, and the J2 relic and return ledge. Use a short obstacle on one route and keep a walkable option open. Place the first optional side dig at **G5**, one of the baseline's existing dig sites.

| Mode | Proposed crossing and return |
| --- | --- |
| Horror | Dress a middle crossing as an exposed catwalk and give players a covered detour. Use staggered turns and rock screens to make route choice matter during a later Digger test. RF7's Scout baseline itself shows rubble. |
| Exploration | Use the crossing as a short series of low platforms. Give players a wider service-yard loop with a walkable gate they can open from the far side for the return trip. Use the side dig as an optional shortcut or a place to find a trinket or pet clue. |

Returning the relic to the truck is the core objective in both modes. Trinkets and pet finds are optional and contribute to shared collections. The design target is a way to find every pet species through Scout over time.

Preview the two routes on the same grid before building. In Studio, verify the round trip with the optional dig sealed, the walkable detour on mobile, and recovery from a missed jump. Test the Horror route at player height for cover and Digger clearance. Record the replay code and what was actually tested in the handoff.

For live underground builds and the Switchback reference, see the [underground map guide](underground-map-guide.md) and [collaborator handoff](collaborator-handoff.md).
