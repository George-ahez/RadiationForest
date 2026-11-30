# Tunnel spawn rollback

This captures the working Studio sources before changing excavator spawn facing. Place ID 128517635229608. The latest named draft in this work was Studio version 995. The Roblox place version history retains the complete place and its assets.

- The three excavator maps are Buried Supermarket (12), Burrow Run Beta (16), and Rootfall Market Beta (17). Their cabin origins are in the archived layout modules.
- ExpeditionTruck builds SafeCabin.Floor, whose transform supplies the spawn support and slot positions. PlayerSpawn places the character above that floor. TruckDeparture and DepartureClient handle arrival readiness. ResearchBackroomsRuntime-excerpts records the connections to the runtime and CharacterAdded.
- The excavator door is on local -X (approximately X = -17 studs from the cabin origin). Before the change, the floor had no SpawnFacing override, so the spawn inherited its forward direction from the floor transform.
- To roll back only the facing change, restore the archived ExpeditionTruck module or remove the excavator-only SpawnFacing override. Preserve newer unrelated changes by removing only the override if the module has since changed.
