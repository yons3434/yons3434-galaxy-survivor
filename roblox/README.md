# Galaxy Defender — Roblox port

This is the first playable Roblox/Luau port baseline, based only on source bundle commit
`ac265ee2610eac88cf2abc6bde235f0fce1dccba`.

## Rojo layout

- `default.project.json` — Rojo project mapping.
- `src/shared/GameConfig.lua` — translated difficulty, weapon and upgrade configuration.
- `src/server/GalaxyDefenderServer.server.lua` — server setup and run-stat validation.
- `src/client/GalaxyDefenderClient.client.lua` — 2D ScreenGui menu, HUD, player movement, enemies,
  automatic weapon fire, XP, level-up cards, pause and game-over flow.

## Run locally

From this folder run `rojo serve default.project.json`, then connect Roblox Studio using the Rojo
plugin. The game is screen-space 2D; the avatar is hidden and the camera is Scriptable.

## Porting status

This commit establishes a playable foundation and the original visual direction. It is not yet a
feature-complete translation of all browser-game systems. The original source includes a much
larger gameplay system (bosses, achievements, profile persistence, collections, special enemies,
all upgrade/card rules, Ultra systems, status effects, daily missions, and detailed effects); these
must be ported in follow-up passes and verified in Studio. Menu panels for leaderboard/collection
are placeholders until their source systems and persistent data are connected.
