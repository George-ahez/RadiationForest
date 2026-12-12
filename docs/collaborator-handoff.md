# Radiation Forest collaborator handoff

## 1. Get access

Anyone can read the [GitHub repository](https://github.com/George-ahez/RadiationForest). Ask the owner for write access if you need to commit changes. For Studio work, ask for **Edit** access to the [Radiation Forest Roblox place](https://www.roblox.com/games/128517635229608/RADIATIONFOREST). Sign in to Studio on your own account and open the shared place from Creator Dashboard. The place ID is `128517635229608`.

## 2. Open both places where the project lives

Clone the repository to your computer.

```sh
git clone https://github.com/George-ahez/RadiationForest.git
```

Open that `RadiationForest` folder as a project in Codex Desktop and start a new chat. If you already have a clone, pull the latest `main` before starting. Keep the Roblox place open in Studio in **Edit** mode. Enable Studio as an MCP server in Studio's Assistant settings so your Codex chat can inspect and work on the place. Ask Codex to confirm the place ID before editing.

GitHub contains the design guides, the browser seed planner, and selected backups. Inspect the shared Studio place for current map scripts, models and the actual place version. The older version number in the repository's map catalog is a published snapshot.

## 3. Start the chat with the current task

Use the [map creation guide](map-creation-guide.md) for a new route, seed or scene placement. Use the [visual style and prompt guide](visual-style-guide.md) for art direction, prop creation and cave treatments. The [Studio draft handoff](studio-draft-1171.md) lists the latest work recorded here and where to find it.

For seeded map planning, start with the [RF7 seed planner guide](seed-planner.md) and open the local [Pump Works HTML preview](previews/radiation-forest-seed-planner.html). Use `RF7-4-1-Scout` for the same-seed Casual and Horror preview and `RF7-4-2-Scout` to replay another layout. The guide records the proposed six-tier direction and which rules are still open. A browser preview can be reviewed without opening Studio.

For a new cave or themed scene, start with the [Obsidian Caves brief](obsidian-cave-brief.md) and [offline preview](previews/obsidian-caves.html). Seed 4 compares the original fork, the split ridge and the extended hall. The brief includes a prompt you can reuse and the checks to run in Studio.

```text
I'm collaborating on Radiation Forest. Read AGENTS.md and docs/seed-planner.md.
Use docs/previews/radiation-forest-seed-planner.html as the current RF7 builder.
Reproduce RF7-4-1-Scout and compare the Casual and Horror tabs on the same map.
Keep this pass preview-only. Flag routes, jumps, and Digger behavior for Studio testing.
```

For live underground map work, read [AGENTS.md](../AGENTS.md) and the [underground map guide](underground-map-guide.md). Copy this prompt into the new chat and fill in the last line:

```text
I'm collaborating on Radiation Forest. Read AGENTS.md, docs/collaborator-handoff.md,
and docs/underground-map-guide.md in this repo. Connect to Roblox Studio and confirm
the open Radiation Forest place is 128517635229608 in Edit mode. Inspect the live
Studio scripts and assets relevant to the task before editing, since the repo
contains selected backups. Use Switchback Excavation Maze (level 22) as the
gameplay reference. Use Buried Supermarket Preview (level 25) and the Studio
views in docs/visual-style-guide.md as the art reference. Preserve existing maps when building a new variant.
Playtest the result in Studio at player height and report what was verified and the
saved place version. Publish only if I explicitly ask.

Current task: [what to change, the target map, and the expected result]
```

For an in-flight task, add the last saved draft version, the exact thing another person was working on, steps to reproduce it, and any asset IDs or references. Upload reference images into the new chat or commit copies approved for public sharing to the repository.

## Baseline for underground map work

Use [Buried Supermarket Preview, level 25](visual-style-guide.md#buried-supermarket-preview) for art. The player-height screenshots show the warm checkout and the cooler rock bypass. Use the shallow folds introduced in draft 1173. Both browser planners default to **Level 25 finish**. Toggle it to compare the earlier schematic on the same layout.

Use **Switchback Excavation Maze, level 22** as the gameplay reference. Keep the excavator pocket protected, retain multiple routes with rejoin points, keep excavation on the early and middle outskirts, and preserve the three-room burrow finale with its high return exit. The map guide has reference dimensions, seed examples and the scene catalog.

Studio draft **1148** introduced the charcoal cave floor, hanging fluorescent fixtures, damaged ivory tile inserts, loot chests, and breakable coin crate. The [draft 1171 handoff](studio-draft-1171.md) covers the Buried Supermarket Preview and lobby fast travel. Check the current Studio version before starting work.
