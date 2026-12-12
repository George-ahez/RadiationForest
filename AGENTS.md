# Radiation Forest project preferences

- Use [Buried Supermarket Preview, level 25](docs/visual-style-guide.md#buried-supermarket-preview) as the visual baseline for new cave scenes and reskins. Read the player-height references before building. Keep chunky Roblox proportions, clean mid-poly fixtures, broad fractured bedrock and a continuous shallow-fold finish with faint grain above level collision. Show how rock interrupts one landmark and frames a route. Keep each theme's identity and existing maps intact. Switchback Excavation Maze remains the gameplay reference.

- Use `Survival_Beta_Service_District_Hills.rbxlx` as the source for the approved dark rock. The exposed ridge is saved Roblox Terrain with `Enum.Material.Rock`, color RGB (102, 108, 111), and `MaterialService.Use2022Materials` disabled. The Buried Supermarket tunnel reuses cells sampled from the east ridge and Roblox's official pre-2022 Terrain Rock maps (color `7546659890`, normal `7546660701`, roughness `7547643804`). Its `HillsBetaLegacyTerrainRock` material override is scoped to the supermarket run. Reuse or sample the actual ridge cells for a match. Avoid substituting the 2022 Rock material, generic noise, or tiled wedge panels. Check the material setting and lighting in the destination before claiming a visual match.
- Keep the Hills Beta grass muted and patchy, with the visual grain coming from the terrain material. Add grass blades separately where requested.
- Use `TunnelFloorStyle` for level rock walking surfaces in new underground maps. The standard tint is charcoal gray RGB (75, 76, 78), using the existing `TunnelObsidianFloor` MaterialVariant and its Hills Beta rock maps. Switchback Excavation Maze uses this standard. Preserve the original supermarket and other existing map treatments unless asked to change them.
- Preserve the original map or mode when trying a new visual treatment. Verify the generated environment at player height before presenting the look as finished.
- For new underground maps and reskins, start with [the underground map guide](docs/underground-map-guide.md). Use the Switchback layout, scene catalog and seed examples to plan routes and test reuse.
- For work from a fresh Codex chat or another account, follow the [collaborator handoff](docs/collaborator-handoff.md). Confirm the shared Roblox Studio place before applying changes.

## Cave expedition defaults

- Use Switchback Excavation Maze (level 22) as the gameplay baseline for new cave expeditions. Reuse its Digger rig and pursuit controller, including pre-relic roaming and aisle searches. Set the patrol waypoints and pursuit bounds for the new geometry.
- Use the full Switchback expedition HUD and controls. Verify the bag slots, pickaxe, headlamp, supported Bright control, stamina, sprint, objective and the vending close button in a running game. Keep the legacy standalone flashlight and EU fuel HUD out of new cave expeditions. Use the no-fuel setting for new cave expeditions.

## Publishing Radiation Forest

1. When asked to publish, use `list_roblox_studios` to confirm Radiation Forest (place `128517635229608`) is in Edit mode. Stop any agent-started playtest. Save only if the requested changes need saving.
2. Select the `RADIATIONFOREST - Roblox Studio` window through computer use and press `Alt+P` once. This publishes to the existing place. The Studio save tool only saves a draft.
3. Check the newest Studio log under `C:\Users\jh_an\AppData\Local\Roblox\logs` for a fresh `Publish succeeded for placeId` entry matching `128517635229608`. Use the nearby version entry when available. Check the log before retrying the shortcut.
