# Radiation Forest Studio handoff

**Last verified draft in this handoff: 1171.** Open the shared Radiation Forest place (ID `128517635229608`) to check its current version. Use [the collaborator handoff](collaborator-handoff.md) to get set up.

## Buried Supermarket Preview

> **Later floor revision** — Draft 1173 replaced the floor sample listed below with `CheckoutShallowBedrock` and `FaintRockGrain`. For new work, see the [Buried Supermarket Preview screenshots and material settings](visual-style-guide.md#buried-supermarket-preview). The rest of this section describes draft 1171.

Open **Tunnels → Beta → Buried Supermarket Preview**. This small, monster-free style test uses sample props to evaluate the cave and supermarket art. The entrance opens to a checkout bay with two counters, a double-lid ice chest, and hanging linear lights. A straight lane and a rock bypass rejoin beyond the checkout. Return to the excavator and select **Finish Preview**.

The Beta uses a faceted wall and ceiling shell, muted broad floor faces, and a chipped ivory tile edge. Floor details sit over a solid walking surface. The earlier playtest checked walking clearance and visibility of the coin and pickle jar. The existing supermarket maps retain their own treatments.

- Builder: `ServerScriptService.BuriedSupermarketPreview`
- Reusable geometry: `ServerStorage.SupermarketPreviewBedrock` (`Wall`, `Ledge`, `Ceiling`, `Fracture`, and `CheckoutFloorFacets`)
- Art direction and how to recreate the style: [visual style and prompt guide](visual-style-guide.md)

## Lobby fast travel

Open **Fast Travel** at the upper left of the lobby HUD. The compact two-column menu lists Camp Spawn, Expedition Maps, Tunnels, The Fixers, Pet Park, Pet Management, Egg Management, and Essence Shop. Selecting a stop takes the player to the corresponding lobby location. Players still choose whether to enter a map or use a station.

The draft playtest covered all eight stops, closing the menu, invalid or repeat requests, and entering and returning from a run. The server restricts travel during active expeditions and queued departures. Egg Management is a lobby stop. Pump Works cave encounters use caged animals.

- Stops: `ReplicatedStorage.Shared.LobbyTravelDestinations`
- Server and UI: `ServerScriptService.LobbyFastTravel` and `StarterPlayer.StarterPlayerScripts.LobbyFastTravelMenu`
- Runtime integration: `ServerScriptService.ResearchBackroomsRuntime`

## Seeded map follow-up

Reproduce Pump Works Scout as `RF7-4-1-Scout`. The prior Horror and Obstacle prototypes used the same Digger and major landmarks. Keep the facility visibly embedded in the cave, give excavation pockets multiple pieces to mine, and use real cave animals in cages. Fuel cells are outside the Pump Works refueling loop.

Use the [map creation guide](map-creation-guide.md) for the next layout comparison. Casual and Horror with six intensity tiers are a proposed direction. Check the Studio selectors and run settings before reporting the current in-game labels or behavior.
