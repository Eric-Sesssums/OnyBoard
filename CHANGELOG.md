# Changelog

## OnyBoard 0.6.3 Live — Community Drop History

- See the latest Onyxia and Nefarian announcements and browse up to 24 hours of history with Older and Newer.
- Sync recent reports automatically when you connect to another 0.6.3 player and during background sync. Catching up stays silent.
- Group reports for the same boss within 90 seconds. Relaying the same report through multiple players counts it once.
- Share history across your characters on the same realm and faction.
- Switch to Local Watch for personal buff receipts and local timing estimates. Scheduled plans stay separate.

History starts with reports collected by 0.6.3. Coverage depends on connected players. Counts represent reports, not verified unique players. Reports may span layers and do not guarantee a buff on yours. The newest 400 reports are kept for up to 24 hours.

## 0.6.2 Live

- Clip the minimap emblem to a circle and use a round alert glow.
- Keep the button on the edge of round and square minimaps when dragging or resizing. Existing character positions are preserved.

## 0.6.1 Live

- Hide OnyBoard channel joins and leaves by default. Restore them per character in /onyb settings. Other channels, normal chat and alerts are unchanged.
- Show upcoming plans and available channel membership alongside recent peers and last sync.

## 0.6.0 Beta — Automatic sharing and customizable reminders

- Automatically attempts to join OnyBoard at login and reconnect after disconnects. Existing opt-outs are preserved.
- Looks for peers through addon whispers when the channel roster is available. Automatic discovery posts no ordinary chat messages.
- Keeps Find peers as a manual fallback that posts one visible request in OnyBoard.
- Shows connection status, recent peers and last sync on the board. Removed the login chat reminder.
- Adds separate controls for sound, chat, on-screen messages, unscheduled drops and the countdown banner.
- Choose reminders at 60, 30, 15, 10, 5, 3 or 1 minute, 30 or 10 seconds, and drop time.
- Open /onyb settings to customize alerts, auto-join, reconnect and sync. Stop disables sharing for this character.

Beta note: Automatic discovery depends on the client exposing the channel roster. If needed, use /join OnyBoard and click Find peers.

## 0.5.3 beta — Notification controls

- Dismiss the current banner with X, right-click or `/onyb dismiss` without disabling future alerts.
- Clear local announcements when the buff is detected or after five seconds.
- Hide scheduled countdowns five seconds after the planned time.

## 0.5.2 beta — 1.60.1 hotfix

- Removed the indexed aura scan that repeatedly failed on restricted auras.
- Detect Rallying Cry from readable new player aura events outside combat. Restricted gains and refreshes may be missed. NPC announcements and schedules remain active.

## 0.5.0 beta

- Opt in per character and use Find peers to discover other users. Stop clears queued traffic.
- Share scheduled drops across characters on the same realm and faction.
- Relay updates and cancellations through other peers, including when the poster is offline.
- Compare revisions before requesting data. Space out replies and limit network traffic.
- Show recent peer count, last sync and next check. Public posts require clicks.

## 0.4.0 beta

- Added combat-aware head prompts and separate Onyxia and Nefarian schedules.
- Added a 30-day calendar, mouse-wheel hour and minute selectors, AM/PM and local time preview.
- Added one-hop cached plans on request and safe /onyb prompt previews.
- Update everyone to 0.4.0 to exchange dated plans. BWL support awaits live verification.

## 0.3.0 beta

- Added a draggable dragon-clock minimap button, tooltip and settings.
- Added a movable countdown, five-minute glow and local announcement indicator.
- Added per-character display preferences, preview and position reset.
- Retains compatibility with 0.2.0 schedules.

## 0.2.0 beta

- Removed the layer field and added quick scheduling for five or fifteen minutes ahead.
- Added local alerts for Onyxia announcements and Rallying Cry.
- Added recent sightings and a timing estimate from observed gaps.
- Updated the schedule layout and server-time display.

## 0.1.0 beta

- Introduced head detection, shared scheduling, owner updates and cancellations.
- Added reminders and requests for active plans.
