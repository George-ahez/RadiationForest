# Pet baseline before rework

Captured from the Radiation Forest Studio edit session on December 2, 2026 (place 128517635229608).

- `scripts/` mirrors Roblox service locations. It includes the pet catalog, progression, follower and interactions, ability scripts, lobby and pet HUD, and the original October 28 Pet HUD backup and prepared version under ServerStorage.
- `models/ServerStorage.rbxm` contains the current Light Bunny, Magma Wolf, Void Bear, Root Clinger, Toasty, Satchel Horse, Pink Satchel Horse, Sewer Rat, and Lemonade Duck templates.
- `models/ReplicatedStorage.rbxm` contains the current CollectionPreviews and PetTopperAssets folders. Meshes, textures, and sounds referenced by Roblox asset IDs continue to depend on those hosted assets and their permissions.

For restoration, open a duplicate of the place and insert the RBXM models into their corresponding services. Compare each imported instance with its namesake before replacing it. Restore the selected Luau sources into scripts of the same class and location. Keep the historical HUD scripts under ServerStorage unless deliberately rolling back the live HUD. This snapshot covers project assets and code rather than player save data.
