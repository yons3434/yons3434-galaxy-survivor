# Galaxy Defender — Roblox / Rojo

This branch contains a Rojo-ready Roblox client port based on the repository's
`Galaxy-Defender-Roblox-Expanded.lua` source.

## Project layout

- `default.project.json` — maps the client folder into StarterPlayerScripts.
- `src/client/GalaxyDefenderClient.client.lua` — the 2D ScreenGui game.
- The game hides the Roblox avatar and renders the playfield in 2D GUI.
- The current build is single-player and does not require paid services, Robux,
  Supabase, external websites, or a server script.

## Run

1. Keep the Rojo server running from this project folder.
2. Open the place in Roblox Studio.
3. In the Rojo plugin, connect to localhost:34872.
4. Press Play.

This is a port baseline, not a claim of full feature parity with the browser game.
It still needs an in-Studio test pass and follow-up fixes for any runtime errors.
