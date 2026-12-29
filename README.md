# OnyBoard
A WoW Forever addon for scheduling, sharing, and tracking Onyxia world buff drops. Features automatic head detection, community scheduling, real-time buff alerts, historical drop tracking, and estimated upcoming drops. No guild membership required.

**WoW Forever · 0.3.0 beta**

Plan an Onyxia head turn-in with other players on your faction. Open the board with `/onyboard` or `/onyb` to see upcoming drops in server time. No guild rank or layer number is required.

## Install

Copy the **OnyBoard** folder into the Forever client's **Interface/AddOns** directory. Check that the path ends in `AddOns/OnyBoard/OnyBoard.toc`. Restart the client and enable OnyBoard.

## Use the schedule

1. Click **Join** or type `/join OnyBoard`. Click **Request drops** to ask online head holders for upcoming plans.
2. With the Head of Onyxia in your bags or its follow-up quest active, enter a 24-hour server time. **+5m** and **+15m** fill in the time. Earlier clock times mean tomorrow.
3. Click **Post / update**. Check your entry on the board. Click **Cancel mine** if plans change or you turn in early.

Reminders sound at 15, 5 and 1 minute and at the scheduled time. Use **Alerts** to mute them. To leave, cancel your entry and type `/leave OnyBoard`.

## What the board can see

Posts, requests and cancellations use a visible chat channel. Online owners answer requests through addon whispers. Each character keeps a local cache. You can miss changes while offline. Head checks happen on the posting client, so treat entries as player reports.

Local Watch listens for English NPC announcements and Rallying Cry gains or refreshes. It groups nearby signals and shows a rough estimate after four recent announcements. A buff alone cannot identify the boss. Timing and layer coverage are not guaranteed.

## Beta testing

Simulated Lua tests covered scheduling, reminders and local detection. Live gameplay and multiplayer testing are still needed. See [the in-game guide](OnyBoard/README.txt) for a two-player check. When reporting a bug, include the client build, faction, steps and any Lua error.

## Minimap and countdown

- Left-click the dragon clock for the board. Right-click for settings. Drag it around the minimap.
- Hover for the next plan and last local Rallying Cry. The icon glows for the final five minutes.
- The movable countdown appears in the final 15 minutes. A local Ony announcement has priority over the schedule.
- /onyb settings opens options even if the button is hidden. /onyb minimap toggles the button.
- /onyb preview shows a local 60-second demo when no live countdown is active. Nothing is posted.
- /onyb reset restores positions and shows the button. Display preferences are saved per character.
