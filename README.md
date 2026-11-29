# Fury's Tank Tools

**AI disclosure:** This addon's code was written with the assistance of an AI coding assistant (Claude by Anthropic), working from my designs and instructions. I test every release in game on my own characters before it goes up, and I maintain it. Please report any problem in the comments.

Tools for tanks in The Elder Scrolls Online. Everything starts turned off. Current version: **0.4.10**.

Download: [ESOUI](https://www.esoui.com/downloads/info5134-FurysTankTools.html), or in Minion search for **Fury's Tank Tools**.

Requires: LibAddonMenu-2.0 (in Minion, search for LibAddonMenu-2.0; Minion 3 does not install libraries for you). Optional: Fury's Command Center (a "Resist over cap" tile).

- **Tank page.** Type `/ftank`: your mitigation with the gear you wear now, not blocking and blocking, what a 100,000 hit becomes, the caps (33,100 resistance, 90% block) with anything past them marked wasted, effective health, block sustain, your defensive champion stars, defensive buffs, target debuffs with uptime, a last-fight summary and a gear compare. Pin it to keep it on screen.
- **Crosshair warning.** An icon near your crosshair when the enemy you look at is in the fight (aggroed on anyone) but not taunted. A mob another tank has taunted counts as taunted; a taunt-immune mob shows nothing. Shape, size, color, and "only when my group finder role is Tank".
- **Taunt list.** One row per mob you taunted, with the time left (orange in the last 5 seconds), the taunt counter and Immune with its time. A dropped or stolen taunt flashes red; a mob that dies just leaves the list. Optional filter: only bosses and big adds.
- **Tank meter.** Physical and spell resistance colored against the 33,100 cap, max health, crit resistance, block mitigation (colored against the 90% cap) and cost, damage stopped and the 100,000 hit, and stamina and magicka regen with a red Stopped at 0. Can also show on the inventory screen.

Type `/ftank` in game for the tank page, `/ftank start` for the Start here page. `/ftank move` unlocks the pieces so you can drag them.

## Credits

The ideas come from these addons, with thanks to their authors: Branddi's Taunt Helper by Branddi, Dryzler's Taunt Helper by dryzler, Meterskull by bibik92 and Resist-O-Meter by Complicative. Fury's Tank Tools is written from scratch: no code, art or data was copied from them. Settings page uses LibAddonMenu-2.0 by Seerah and sirinsidiator.

## License

PolyForm Noncommercial 1.0.0 (see LICENSE). Free to use and share; selling it needs a separate license from the author.
