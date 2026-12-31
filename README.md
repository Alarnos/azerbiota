# Azerbiota

A World of Warcraft: Forever addon that shows the official biomes you are in
under the minimap and the type of enemies, such as `Elemental, Plant`, in
the tooltip.

## Installation

Put this repository in `Interface/AddOns` inside your WoW Forever folder. The
folder must be named `Azerbiota`, matching `Azerbiota.toc`.

## Commands

| Command | Effect |
| --- | --- |
| `/azbio` | List the commands |
| `/azbio test` | Check which data about your target is readable |
| `/azbio raid` | Show or hide the enemies of each raid boss |
| `/azbio dungeon` | Show or hide the enemies of each dungeon |
| `/azbio options` | Change text size, outline, background, colors and what is shown |
| `/azbio damage` | Show what the last fight says about your target's family |
| `/azbio list` | List the saved damage checks |
| `/azbio export` | Copy your damage checks to share them |
| `/azbio import` | Add damage checks from someone else |
| `/azbio unlock` | Drag the biome text to a new position |
| `/azbio lock` | Lock the biome text in place |
| `/azbio reset` | Move the biome text back under the minimap |

## Status

- [x] Biome text
- [x] Target data test
- [x] Enemy type in the tooltip
- [x] Gear bonuses that work on an enemy
- [x] Raid bosses in the tooltip
- [ ] Dungeon bosses in the tooltip (needs testing in game)
- [ ] Species groups learned from damage (needs testing in game)
- [ ] Command to teach the addon a missing species

## Biomes

Forever items can be stronger in some biomes, such as "doubled in Snowy areas".
`Data/Zones.lua` lists the biomes of each area, taken from the game data. An
area can have several, and all of them are shown.

## Gear bonuses

Bonuses of your worn gear that work on an enemy are shown in its tooltip and
above the target frame, such as `+30 Attack Power` on an Elemental. Bonuses
against a species group carry a question mark while the group is only likely.
`Data/Gear.lua` lists the bonuses that are not part of the item stats.

## Raids and dungeons

Inside instances the game hides everything about enemies from addons, even their
names, so the tooltip can't tell which enemy you point at. It shows what the start
and end of boss fights reveal: the bosses of the current fight, its adds if there is
only one kind, and the next boss where raids follow a fixed order.

An option lists all possible enemies with their names instead. `/azbio raid` and
`/azbio dungeon` open a window with the full lists and the bonuses of your worn gear.

- **Raids:** one page per boss in Hyjal Summit, Barrow Deeps and Onyxia's Lair, and
  one for the other enemies. In `Data/Raids.lua`, bosses and their adds come from
  [measurements by WoWSims
  contributors](https://github.com/wowsims/forever/issues/1722), the others from
  public Warcraft Logs.
- **Dungeons:** `Data/Dungeons.lua` combines the types from Wowhead with the damage
  in public Warcraft Logs.

## Species groups

Some effects hit a group of species harder, such as "3 times as much damage to
Plants", but the game data doesn't say which creatures belong to it. The tooltip
shows the group next to the creature type, such as `Family: Elemental, Plant`:

- **Green check mark:** measured from the damage done to that very creature.
- **Question mark in parentheses:** likely, because of a check on the same species or a
  guess from the model or English name. `Data/Groups.lua` holds the guesses.

After each fight the addon compares the damage of those effects, listed in
`Data/Effects.lua`, with their normal damage. It then confirms or corrects the group
and says so in chat. An effect against several groups, such as Naga and Satyrs,
confirms the one that was already guessed.

This needs a weapon or trinket with such an effect and a solo fight against one
enemy, targeted before combat starts. It doesn't work inside instances, where the
game hides the enemies from addons. Mountain Giant, Serpentine, Ogre and Dwarf have
no effect that can be checked.

The results are saved per creature. `/azbio export` turns them into a text that
others can add with `/azbio import`. Imported checks are kept apart, and your own
always win when they disagree.

## Adding a species

Species are recognized by their 3D model. Models are listed in
`Data/Models.lua`, names in `Locale.lua`. `/azbio test` prints your target's
model file.
