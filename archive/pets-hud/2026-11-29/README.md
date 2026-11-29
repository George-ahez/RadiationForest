# Previous Pets HUD and abilities

**Recorded 2026-11-29.** This is the Pet Management layout from before the lobby enamel shortcuts in Studio save 942.

## Previous lobby flow

Players opened Pet Management at the Pet Management Tent terminal. The blue-gray window had cyan selection accents, Attack / Mobility / Carrier tabs, owned-pet cards, and a rotatable preview of the selected pet. The detail pane showed rarity, level, XP and the next unlock. Actions included Equip or Unequip, Feed, Abilities, and Look at Owner. The station panel closed when the player left interaction range or entered a mission. The Pet Park also supported lobby XP activities such as Light Bunny play and headbutt sparring.

## Ability reference

| Pet or class | Unlock | Ability |
| --- | --- | --- |
| Magma Wolf | Level 25 | **Ember Strike** staggers a visible target within 32 studs for 2 seconds. 18-second cooldown. |
| Toasty | Level 25 | **Toasty Punch** staggers a visible target within 24 studs for 1 second. 16-second cooldown. |
| Light Bunny | Level 10 | **Lightning Rush** increases movement speed by 20% for 3 seconds. 20-second cooldown. |
| Light Bunny | Level 25 | **Light Step** reduces sprint stamina use by 15% while equipped. |
| Carrier · Dark and Pink Pixelated Horses, Void Bear | Levels 10 and 45 | First and second equipment pockets. Valid supplies include glowsticks, flare guns and baseball bats. |
| Carrier | Level 25 | **Supply Fetch** retrieves a visible dropped supply within 24 studs into a free pocket. 8-second cooldown. |
| Carrier | Level 70 | **Rescue Carry** carries one downed teammate into the truck for a manual revive. |

**Pet Repel** removes an attached grasslurker with **V** on PC or **Repel** on touch. Pet growth milestones are levels **1, 10, 25, 45, 70, and 100**. Food boosts earned XP. Forest Berries give **+20% for 15 minutes**, and SCP Fruit gives **+50% for 30 minutes**.

## Archived source

The three Luau files here reconstruct the previous UI from the current Studio source and the recorded changes that added the lobby icon, repainted the window, and changed its distance check. They cover the client controller, the Pet Management view, and their shared station UI. They depend on the existing pet catalog, progression, previews, saved inventory, and remotes in Radiation Forest.

Restoring only these files would recover the old look and the terminal-based opening flow. Review the server's equip and facing checks separately if station-only access is wanted again. Any later redesign should preserve server ownership validation and saved companion selection.
