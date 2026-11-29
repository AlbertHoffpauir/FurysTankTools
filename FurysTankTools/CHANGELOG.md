# Fury's Tank Tools changelog

## 0.3.1 (test build, not released)
- Taunt list: a mob that dies just leaves the list; it no longer flashes Lost. A taunt that ends now waits 0.7 s for the death before it counts as lost, and killing blows count as deaths too.

## 0.3.0 (test build, not released)
- Meter: new "Health and crit resistance" part (max health, critical resistance).
- Meter: "Show it in the inventory too", so the numbers change as you swap gear.
- Fury's Command Center tile "Resist over cap" (optional): lights up out of combat when a resistance is more than 1,000 past the 33,100 cap.

## 0.2.0 (test build, not released)
- Taunt list: one row per mob you taunted, a bar with the time left (orange in the last 5 seconds), a red "Lost" flash when your taunt drops, dead mobs leave at once, the list empties after the fight.
- Taunt counter (x3) and "Immune" with the time left on each row, read from the game.
- "Only bosses and big adds" filter and "Most rows" slider. The list moves with Move them.
- Thanks section (Start here and README) crediting the addons the ideas came from.

## 0.1.4 (test build, not released)
- "Only when my group role is Tank" now reads the role picked in the group finder, so it also works solo (it hid the warning before).

## 0.1.3 (test build, not released)
- /ftank target watch also says whether you are in combat, the warning switch, the role check and whether the icon is actually drawn.

## 0.1.2 (test build, not released)
- /ftank target is now a watch: turn it on, close chat, look at mobs; chat reports what the game says about each one (typing in chat hid the target before).
- The meter can no longer sit partly off the screen.

## 0.1.1 (test build, not released)
- Crosshair warning: shows only on mobs that are in the fight (aggroed) and not taunted.
- Taunt check now also counts any "set target" effect (what every taunt skill applies), so the icon goes away when you taunt.
- /ftank target prints what the game reports about the mob under the crosshair, for testing.

## 0.1.0 (test build, not released)
- First build. Everything starts turned off.
- Crosshair warning: an icon near the crosshair, in combat, when the enemy you look at is not taunted (by anyone). Taunt-immune mobs, players and friendly characters show nothing. Shape, size, color, "only when my role is Tank".
- Tank meter: physical and spell resistance colored against the 33,100 cap, block mitigation and block cost, stamina and magicka regen (red "Stopped" at 0, optional "also watch the bar").
- Move them / Reset places, Start here page, /ftank commands, /ftank debug for regen testing.
