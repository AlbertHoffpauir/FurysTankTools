# Fury's Tank Tools

**AI disclosure:** This addon's code was written with the assistance of an AI coding assistant (Claude by Anthropic), working from my designs and instructions. I test every release in game on my own characters before it goes up, and I maintain it. Please report any problem in the comments.

Tools for tanks in The Elder Scrolls Online. Everything starts turned off. Current version: **1.0.22**.

Download: [ESOUI](https://www.esoui.com/downloads/info5134-FurysTankTools.html), or in Minion search for **Fury's Tank Tools**.

**Video tutorial:** new to Tank Tools? See how everything works in my video. [Watch it on YouTube](https://youtube.com/live/JoKIYP2f_t8).

Requires: LibAddonMenu-2.0 (in Minion, search for LibAddonMenu-2.0; Minion 3 does not install libraries for you). Optional: Fury's Command Center (a "Resist over cap" tile).

- **Tank page.** Type `/ftank`: your mitigation with the gear you wear now, not blocking and blocking, what a 100,000 hit becomes, the caps (33,100 resistance, 90% block) with anything past them marked wasted, effective health, block sustain, your defensive champion stars, defensive buffs, target debuffs with uptime and a gear compare. Pin it to keep it on screen.
- **Your last fight.** Every fight number, taunt uptime, drops and immunity per mob, missed blocks, and a **taunt drops** list: each time your taunt fell off a mob before you taunted it again, with the fight time, the mob and how long it stayed down.
- **Fight details.** A fight graph (health, stamina, magicka, boss health, damage taken) with a taunt strip under it; hits split by kind; damage by attack and by enemy; big hits; deaths and the last hit before each; who healed you; resources spent and got back; taunts a minute and casts (light and heavy attacks, bashes, roll dodges); kill or wipe at x%; your sets' effects read from your gear; Major and Minor buffs on your group. Name a fight, or post a summary to chat.
- **Saving fights.** Save a fight by hand (up to 50, kept until you delete them), with the boss, zone, date and every number. Optional: hold your last boss fight, and keep your last few fights (boss fights only or all).
- **Mini box.** Live fight numbers in a small box: fight time, taunt and block uptime, average health/stamina/magicka, damage taken and healing in (total and per second), shielded, hits blocked, biggest hit, "If base only", and optional debuff uptimes on your target. Each line can be turned on or off; show it only in combat (or only in boss fights) or only while your group role is Tank.
- **Missed blocks.** Counts the big hits you took without blocking (you pick what counts as big, as a % of your max health), including late blocks.
- **Crosshair warning.** An icon near your crosshair when the enemy you look at is in the fight (aggroed on anyone) but not taunted. A mob another tank has taunted counts as taunted; a taunt-immune mob shows nothing. Shape, size, color, and "only when my group finder role is Tank".
- **Taunt list.** One row per mob you taunted, with the time left (orange in the last 5 seconds), the taunt counter and Immune with its time, and an optional sound at 5 seconds left. A dropped or stolen taunt flashes red; a mob that dies just leaves the list.
- **Tank meter.** Physical and spell resistance colored against the 33,100 cap, max health, crit resistance, block mitigation (colored against the 90% cap) and cost, damage stopped and the 100,000 hit, and stamina and magicka regen with a red Stopped at 0. Can also show on the inventory screen, only in combat, or only while your group role is Tank.
- **After a fight.** When the meter or the mini box shows only in combat, keep them up after the fight for 1 to 10 minutes or until you close them (the X above each box, `/ftank close`, or a key). A new fight always brings them back.
- **All characters or one.** Your settings are shared by all your characters, or a character can have its own (starting as a copy of the shared ones), picked under Characters at the top of the settings. "Copy to all characters" hands one character's settings to the rest.

The fight numbers were compared with ESO Logs and the game's own encounter log over several fights until they matched.

Type `/ftank` in game for the tank page, `/ftank start` for the Start here page. `/ftank move` unlocks the pieces so you can drag them.

## Credits

The ideas come from these addons, with thanks to their authors: Branddi's Taunt Helper by Branddi, Dryzler's Taunt Helper by dryzler, Meterskull by bibik92, Resist-O-Meter by Complicative, and Combat Metrics by Solinur (saving your fights, the fight details, and counting roll dodges from your stamina the way its LibCombat does). Fury's Tank Tools is written from scratch: no code, art or data was copied from them. Settings page uses LibAddonMenu-2.0 by Seerah and sirinsidiator.

## License

PolyForm Noncommercial 1.0.0 (see LICENSE). Free to use and share; selling it needs a separate license from the author.
