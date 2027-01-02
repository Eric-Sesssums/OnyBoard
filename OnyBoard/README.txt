# OnyBoard

**0.6.9 Live · WoW Forever 1.60.1**

Coordinate Onyxia and Blackwing Lair head turn-ins with players on your faction. Install the OnyBoard folder under Interface/AddOns, replacing the previous folder while WoW is closed. Restart and enable it. Use the same version across your group to see dated plans.

## Updating to 0.6.9

OnyBoard protects channel slots /1 through /4. Automatic joins, reconnects and Enable wait until all four are occupied, then request the named OnyBoard channel in the first available higher slot. It can be /5, /6, /7, /8, /9 or higher; the number need not match another player's. If any protected slot is empty, new joins wait rather than taking it. An existing safe higher-slot connection keeps working when a lower slot becomes empty.

If WoW restores OnyBoard in /1 through /4, it pauses sharing and leaves only OnyBoard. It does not join General or Trade, reorder channels, or create filler channels. If your normal channels are already out of order, correct their order yourself before enabling sharing. This update cannot control manual /join commands, other addons or old installed copies. Every player needs to install the update and restart WoW.

The AddOns list uses the bundled dragon-clock icon, with author credit and a clear description. Close WoW completely before replacing the addon folder so the client reloads its metadata and texture files. Saved schedules and settings are preserved.

## Player-name syncing

This update supports Forever player names containing spaces throughout discovery and syncing. Both players should install 0.6.9 and restart WoW. With sharing enabled, click Find peers once and allow about 30 seconds for discovery and a small sync. Larger histories can take longer. Peers counts recent recognized addon contacts, not everyone in the channel. Existing schedules and preferences are preserved.

## Try it without a head

- /onyb prompt previews finding the Head of Onyxia.
- /onyb prompt bwl previews finding the Head of Nefarian.
- Choose date and time opens the planner. Preview mode disables Post drop.
- /onyb plan and /onyb bwl open the corresponding calendar previews directly.
- /onyb preview shows a local countdown for 60 seconds unless a live event takes priority.

## Schedule a real drop

1. Open /onyb. Sharing starts automatically unless previously disabled. If disconnected, check the status and sharing settings on the board. If it is waiting for chat slots, check /chatlist; all of /1 through /4 must be occupied before it will join. If no peers appear, click Find peers to post one visible request in OnyBoard.
2. Carry a head in your bags or have its qualifying follow-up quest. After combat, a prompt asks when you plan to drop it. Decide later dismisses the prompt. Use Plan Ony or Plan BWL to return. The addon never turns in a quest.
3. Select a day up to 30 days ahead. Scroll over the hour or minute, or use + and -. Click AM or PM to switch. +5 min and +15 min count from now. Check the realm and local times and click Post drop. The timestamp counts down to one instant. Verify the time across daylight saving changes.
4. Check the board for your entry. Reposting replaces your plan for that boss. Cancel Ony and Cancel BWL work independently. Cancel early turn-ins manually. Allow a few seconds between posts.

## Minimap

Left-click the dragon clock to open the board. Right-click for settings. Hold the left mouse button and drag around the minimap edge. The position is saved per character and adjusts when the minimap changes size. Hover for the next plan and recent buff. The movable timer appears 15 minutes before a plan. The icon glows for the last five minutes. By default alerts run at 15, 5 and 1 minute and at the scheduled time. Use /onyb settings, /onyb minimap or /onyb reset to manage display preferences.

## Sharing and limits

Open Settings on the board or type /onyb settings. Choose sound, chat, on-screen messages and unscheduled alerts separately. Alerts is the master switch for reminders and local drop alerts. Countdown controls the movable banner separately. Pick any combination of 60, 30, 15, 10, 5, 3 and 1 minute, 30 seconds, 10 seconds and drop time. Earlier warnings do not extend the 15-minute banner.

Sharing uses the custom OnyBoard channel. Stop disables sharing and clears pending exchanges for this character. It preserves saved plans and channel membership. Stop before typing /leave OnyBoard to prevent automatic reconnection. Cancel your plans first if needed. Join on login, Auto reconnect and Auto sync default to on. WoW may restore previous channel membership independently. Auto sync controls outgoing discovery and periodic polling. With sharing enabled you still receive posted plans and answer requests.

After the startup delay or a disconnect, the addon tries to join outside combat only while each of /1 through /4 is occupied by another channel, backing off to five minutes between failures. Automatic discovery samples the channel roster and sends an addon whisper to one candidate at a time. This needs a readable roster and a compatible peer running 0.6.0 or later. When no peers are detected it retries every 1–2 minutes. If the client restricts the roster, use Find peers. This manual option also supports 0.5 peers. OnyBoard hides its channel's join and leave notices by default on clients with chat filters. To see them, enable Show join/leave notices in /onyb settings. The board counts upcoming plans and shows channel membership when available. Peers are recent sync contacts. Membership may include players without the addon.

Only clicks on Find peers, Post drop or a cancellation button send visible channel messages. Find peers is limited to once a minute. Peer discovery resets on reload or login. If no peers appear, check the channel and try again later. The count shows recent contacts. It is not a live server population.

Connected clients check one peer at randomized 5–10 minute intervals, using addon whispers. Each exchange compares one small page of character names, bosses, revision times and cancellation flags. Only missing or newer details are requested. The queue sends at most one addon packet every two seconds. The board shows recent contacts and time since the last incoming inventory sync. Larger schedules may need multiple exchanges. No external service is used.

The local schedule is shared across characters on this account, realm and faction. Log into each existing character to migrate its former schedule. Head prompts, preferences and local buff history remain per character. Community announcement history is also exchanged. A plan is identified by its realm, faction, character and boss. Newer revisions replace older versions. Cancellation records expire after 31 days. An asterisk marks a community copy. Relays may be stale or inaccurate. A peer cannot independently check inventory or guarantee that a reported plan is authentic. New players need an online peer with a copy. Use the same version to exchange cancellations.

## Community history

The board opens on the latest Onyxia and Nefarian announcements. Older and Newer page through the newest 400 reports from the last 24 hours. Local Watch returns to your personal log. A plan or a buff alone never adds a community report. Local history from older versions stays private.

When sharing is enabled, 0.6.3 exchanges reports with compatible peers during discovery and regular sync. Each report carries a boss, timestamp and random ID. Relays keep the ID and do not add to the count. Reports within 90 seconds of the newest announcement in a group count together for that boss. Report counts are unverified and can include different layers. No character names are embedded in history records. Peers can see the sending character. Stop pauses exchange and new report collection on this character. Other characters on the same realm and faction can still share the saved history. Catch-up produces no alerts.

Local Watch listens for English NPC announcements and readable new Rallying Cry events outside combat. Restricted events, full updates and refreshes may be missed. The buff by itself cannot identify the boss. Estimates use recent local Ony intervals. Timing and layer coverage are never guaranteed. Nefarian support uses known item and follow-up IDs. Live BWL dialogue and quest behavior remain unverified. Tested with simulated WoW APIs only.

Click X, right-click the banner or type /onyb dismiss to hide the current banner. Local announcements clear on readable buff receipt or after five seconds. The scheduled countdown clears five seconds after its due time.
