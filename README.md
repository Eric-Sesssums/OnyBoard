# OnyBoard

**0.5.3 beta · WoW Forever 1.60.1**

Coordinate Onyxia and Blackwing Lair head turn-ins with players on your faction. Install the OnyBoard folder under Interface/AddOns, replacing the previous folder while WoW is closed. Restart and enable it. Use the same version across your group to see dated plans.

## Try it without a head

- /onyb prompt previews finding the Head of Onyxia.
- /onyb prompt bwl previews finding the Head of Nefarian.
- Choose date and time opens the planner. Preview mode disables Post drop.
- /onyb plan and /onyb bwl open the corresponding calendar previews directly.
- /onyb preview shows a local countdown for 60 seconds unless a live event takes priority.

## Schedule a real drop

1. Open /onyb and click Enable to opt in on this character. If channel joining fails, type /join OnyBoard. Click Find peers to post one visible discovery request. Other participating 0.5 clients can reply through addon whispers.
2. Carry a head in your bags or have its qualifying follow-up quest. After combat, a prompt asks when you plan to drop it. Decide later dismisses the prompt. Use Plan Ony or Plan BWL to return. The addon never turns in a quest.
3. Select a day up to 30 days ahead. Scroll over the hour or minute, or use + and -. Click AM or PM to switch. +5 min and +15 min count from now. Check the realm and local times and click Post drop. The timestamp counts down to one instant. Verify the time across daylight saving changes.
4. Check the board for your entry. Reposting replaces your plan for that boss. Cancel Ony and Cancel BWL work independently. Cancel early turn-ins manually. Allow a few seconds between posts.

## Minimap

Left-click the dragon clock to open the board. Right-click for settings. Drag to move. Hover for the next plan and recent buff. The movable timer appears 15 minutes before a plan. The icon glows for the last five minutes. Alerts run at 15, 5 and 1 minute and at the scheduled time. Use /onyb settings, /onyb minimap or /onyb reset to manage display preferences.

## Sharing and limits

The addon starts in local mode. Enable turns on receiving, sharing and relaying schedules for this character. Stop clears peer connections and the outgoing queue. This leaves your local schedule intact. Use /leave OnyBoard to leave the chat channel. Cancel any active plans before disconnecting if you no longer intend to drop.

Only clicks on Find peers, Post drop or a cancellation button send visible channel messages. Find peers is limited to once a minute. Peer discovery resets on reload or login. If no peers appear, check the channel and try again later. The count shows recent contacts. It is not a live server population.

Connected clients check one peer at randomized 5–10 minute intervals, using addon whispers. Each exchange compares one small page of character names, bosses, revision times and cancellation flags. Only missing or newer details are requested. The queue sends at most one addon packet every two seconds. Larger schedules may need multiple exchanges. No external service is used.

The local schedule is shared across characters on this account, realm and faction. Log into each existing character to migrate its former schedule. Head prompts, preferences and local buff history remain per character. Only schedule information is exchanged. A plan is identified by its realm, faction, character and boss. Newer revisions replace older versions. Cancellation records expire after 31 days. An asterisk marks a community copy. Relays may be stale or inaccurate. A peer cannot independently check inventory or guarantee that a reported plan is authentic. New players need an online peer with a copy. Use the same version to exchange cancellations.

Local Watch listens for English NPC announcements and readable new Rallying Cry events outside combat. Restricted events, full updates and refreshes may be missed. The buff by itself cannot identify the boss. Estimates use recent local Ony intervals. Timing and layer coverage are never guaranteed. Nefarian support uses known item and follow-up IDs. Live BWL dialogue and quest behavior remain unverified. Tested with simulated WoW APIs only.

Click X, right-click the banner or type /onyb dismiss to hide the current banner. Local announcements clear on readable buff receipt or after five seconds. The scheduled countdown clears five seconds after its due time.
