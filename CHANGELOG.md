# Changelog

## 0.6.9 Live — Protect Normal Chat Channels

- Protect local channel slots /1 through /4 during automatic joins, reconnects and manual Enable.
- Only request a join when all four protected slots are occupied, so the first available slot is /5 or higher.
- Keep existing OnyBoard connections on /5 or higher, including /7, /8 and /9. No fixed upper limit is imposed.
- Pause sharing and leave only OnyBoard if WoW restores its membership in /1 through /4. Retry failed leaves outside combat without sending sync traffic from a protected slot.
- Never create filler channels, join General or Trade, swap channel numbers, or leave unrelated channels.
- Keep the circular artwork, AddOns-list icon and multi-word player-name syncing.

Important: WoW assigns channel numbers locally. All players use the named OnyBoard channel even when its number differs. If any of /1 through /4 is empty, new joins wait and sharing stays offline until the protected slots are occupied. An existing safe connection stays online if a lower slot later becomes empty. This prevents OnyBoard from filling that gap; it does not reserve or repair other channels' numbers.

Older installed copies cannot be changed remotely. Each player must install this update and restart WoW to receive the protection. The addon cannot control another addon or a manual /join command.

Validated with simulated WoW APIs for startup, manual Enable, reconnects, protected-slot restoration, safe higher-slot connections, untouched unrelated channels, combat, API failures, schedules and syncing. Live-client confirmation is still needed.

## 0.6.8 Live — AddOn List Presentation

- Add the bundled dragon-clock icon to WoW's AddOns list, replacing the default question mark.
- Add author credit and a clearer addon description.
- Keep the circular minimap artwork and existing saved settings.
- Include the 0.6.6 player-name sync fix and 0.6.7 channel /1 protection. This release adds no further channel changes.

Installation: close WoW completely, extract the archive, and replace the OnyBoard folder inside Interface/AddOns. Start WoW again to load the updated addon metadata and artwork. Do not delete your WTF folder or saved settings.

Package contents and automated addon checks passed. In-game appearance still needs confirmation.

## 0.6.7 Live — Channel /1 Protection

- Replace reliance on the startup timer alone with a check that channel /1 is occupied by another channel before OnyBoard requests a join.
- Apply the check to automatic joins, reconnects and manual Enable.
- Release OnyBoard's own membership if WoW restores it as /1. Leave other channels and their order alone.
- Show a waiting status when /1 is empty, rather than repeatedly trying to join.
- Include the circular minimap icon and multi-word player-name sync fixes.

If General is already out of order: open /onyb, click Stop, then enter /leave OnyBoard, /leave General and /join General separately. Use /chatlist to confirm General is /1 before clicking Enable. This leaves and rejoins General; it does not alter Trade or other channels.

WoW assigns channel numbers. This update prevents addon join requests while /1 is empty and releases restored OnyBoard membership there; it does not reserve or renumber General. If leaving is blocked or fails, the addon retries outside combat.

Validated with simulated WoW APIs for startup, manual Enable, reconnects, restored membership, missing channel APIs, combat and throttled leave retries. Live-client confirmation is still needed.

## 0.6.6 Live — Forever Player Name Sync Fix

- Fix player names containing spaces being rejected during manual peer discovery, automatic discovery, addon replies and schedule sharing.
- Fix migration of saved Onyxia cancellations for multi-word player names. Only the explicit [BWL] suffix identifies a Nefarian cancellation.
- Preserve checks that reject control characters, protocol delimiters, digits and names longer than 48 bytes.
- Include the 0.6.5 circular minimap artwork fix and the 0.6.4 channel startup delay.

Both players should install 0.6.6, restart WoW, and use Find peers once. Allow about 30 seconds for discovery and a small sync. Larger histories can take longer. Peers counts recent recognized addon contacts, not everyone in the channel.

Validated with simulated WoW APIs, including multi-word names, manual and automatic discovery, schedule relay, cancellations and saved-data migration. Live-client confirmation is still needed.

## 0.6.5 Live — Restore round minimap artwork

- Restore the dragon-clock picture inside the minimap button using bundled 32-bit artwork with transparent corners.
- Remove the client-provided portrait mask introduced in 0.6.2, which can leave the picture invisible on clients where that mask does not render correctly.
- Keep the original board and countdown artwork, circular border, alert glow and saved minimap position.
- Include the 0.6.4 channel startup delay.

## 0.6.4 Live — Chat channel timing

- Wait 20 seconds after first world entry before automatically joining OnyBoard, including on UI reload. Reconnects respect the delay; manual Enable remains immediate.
- WoW assigns channel numbers; this delay cannot reserve General as /1.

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
