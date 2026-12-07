# Radiation Forest collaborator handoff

## 1. Get access

Ask the owner for access to the [private GitHub repository](https://github.com/George-ahez/RadiationForest) and **Edit** access to the [Radiation Forest Roblox place](https://www.roblox.com/games/128517635229608/RADIATIONFOREST). Accept the GitHub invitation from your own account. Sign in to Roblox Studio on your own account and open the shared place from Creator Dashboard. The place ID is `128517635229608`.

## 2. Open both places where the project lives

Clone the private repository to your computer:

```sh
git clone https://github.com/George-ahez/RadiationForest.git
```

Open that `RadiationForest` folder as a project in Codex Desktop and start a new chat. If you already have a clone, pull the latest `main` before starting. Keep the Roblox place open in Studio in **Edit** mode. Enable Studio as an MCP server in Studio's Assistant settings so your Codex chat can inspect and work on the place. Ask Codex to confirm the place ID before editing.

GitHub contains the design guides and selected backups. Inspect the shared Studio place for current map scripts, models and the actual place version. The older version number in the repository's map catalog is a published snapshot.

## 3. Start the chat with the current task

Read [AGENTS.md](../AGENTS.md) and the [underground map guide](underground-map-guide.md). Copy this prompt into the new chat and fill in the last line:

```text
I'm collaborating on Radiation Forest. Read AGENTS.md, docs/collaborator-handoff.md,
and docs/underground-map-guide.md in this repo. Connect to Roblox Studio and confirm
the open Radiation Forest place is 128517635229608 in Edit mode. Inspect the live
Studio scripts and assets relevant to the task before editing, since the repo
contains selected backups. Use Switchback Excavation Maze (level 22) as the
underground design reference. Preserve existing maps when building a new variant.
Playtest the result in Studio at player height and report what was verified and the
saved place version. Publish only if I explicitly ask.

Current task: [what to change, the target map, and the expected result]
```

For an in-flight task, add the last saved draft version, the exact thing another person was working on, steps to reproduce it, and any asset IDs or references. Upload reference images into the new chat or put approved copies in the private repository so everyone can access them from their own machine.

## Baseline for underground map work

Use **Switchback Excavation Maze, level 22** as the design reference. Keep the excavator pocket protected, retain multiple routes with rejoin points, keep excavation on the early and middle outskirts, and preserve the three-room burrow finale with its high return exit. The map guide has reference dimensions, seed examples and the scene catalog.

The most recent milestone recorded in this handoff was Studio draft **1148**. It included the charcoal cave floor, hanging fluorescent fixtures, damaged ivory tile inserts, and the existing loot chests and breakable coin crate. Check the current Studio version first, since later work may have moved it on.
