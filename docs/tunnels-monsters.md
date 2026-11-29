# Tunnels Monsters

Current as of Roblox Studio draft **935**. This records the two rigged Tunnels monsters and their playtest status.

## Digger · Buried Supermarket

- The Digger patrols the market and tunnels on level 12. It walks in open areas and drops to a crawl under low ceilings or during pursuit. Its spotlight was removed.
- It detects players in line of sight up to 36 studs away and follows their last known position after losing sight. If it sees a player enter a freezer, it investigates the freezer.
- The patrol includes the burrow behind seafood. The entrance is 12 studs wide and 8¼ studs high, sized from the Digger’s crawl pose. Players have to crouch to enter.
- Studio checks confirmed that the Digger patrols with no lights and that the entrance blocks standing players. A full Digger crawl through the burrow still needs a playtest.

## Backward Bow · Carnival Tunnels Beta

- The two-faced clown appears in Carnival Tunnels Beta (level 15). Carnival Field Test (level 14) is the standalone practice map.
- In the maze, the clown stands about 11.6 studs tall beneath 12-stud ceilings. It lowers into a crawl through the tunnels and stays below the surface.
- Its collar bells jingle during pursuit. When it spots a player in the maze, it plays a slowed laugh with a short echo. A catch in this practice encounter is nonlethal.
- Studio checks confirmed that the taller clown crawls and that its laugh triggers. The maze has two connected loops, with the carousel and boarded-up funhouse in dead ends.

## Studio implementation

The Digger uses `TunnelCreatureRig` and `TunnelCreatureClips`. Backward Bow uses `BackwardBowRig` and `BackwardBowClips`. Both use `TunnelCreatureMotion` for movement and pursuit, with `TunnelCreatureAnimator` applying their poses on the client.
