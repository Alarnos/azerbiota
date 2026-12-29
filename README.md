# Azerbiota

A World of Warcraft: Forever addon that shows the biome you are in under the
minimap. Showing your target's species in the tooltip is planned.

## Installation

Put this repository in `Interface/AddOns` inside your WoW Forever folder. The
folder must be named `Azerbiota`, matching `Azerbiota.toc`.

## Commands

| Command | Effect |
| --- | --- |
| `/azbio` | List the commands |
| `/azbio test` | Check which data about your target is readable |
| `/azbio unlock` | Drag the biome text to a new position |
| `/azbio lock` | Lock the biome text in place |
| `/azbio reset` | Move the biome text back under the minimap |

## Status

- [x] Biome text
- [x] Target data test
- [ ] Biomes for the zones added in Forever
- [ ] Target species in the tooltip and near the target frame

## Adding a biome

Zones and subzones are listed in `Data/Zones.lua`, names in `Locale.lua`.
`/azbio test` prints the ID of the map you are on.
