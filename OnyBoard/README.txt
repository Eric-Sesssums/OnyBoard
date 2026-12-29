ONYBOARD 0.3.0  |  WoW Forever 1.60.1  |  beta

Exit WoW. Extract the OnyBoard folder into your Forever client's Interface/AddOns.
Check that Interface/AddOns/OnyBoard/OnyBoard.toc exists without an extra folder.
Enable OnyBoard on the character screen. Open with /onyboard or /onyb.
Drag the panel to move it. Escape closes it.

1. Each player clicks Join or types /join OnyBoard. This is a normal chat
   channel. Click Request drops for replies from online owners. The request,
   posts and cancellations are visible in that channel. No guild is required.
2. Carry the faction's Head of Onyxia in your bags (bank excluded) or have
   Celebrating Good Times / For All To See active. The addon prompts in chat.
   Enter 24-hour SERVER time, then Post / update.
   Example: 18:30. Earlier times mean tomorrow. One slot per character.
   Post the intended buff time. The addon never turns in quests for you.
3. Check the board for your entry after posting. Post again to change the time.
   Click Cancel mine if plans change or you turn in early. Alerts are local
   at 15, 5 and 1 minute and at the scheduled time. Toggle with Alerts.
   Remove expired listings automatically one minute after the planned time.
4. To stop sharing, cancel first and type /leave OnyBoard.

Scope: same faction and channel on your realm, subject to WoW channel limits.
No central server. Each character saves its own schedule. Offline players may
miss edits and cancellations. Request drops asks online owners for their own
current plans via addon whispers. It cannot recover offline owners' posts.
One shared schedule. Buff availability may vary by layer.
Ownership checks are local. Manual channel messages can imitate posts.
All times are plans, never guarantees. Only schedule a turn-in you can make.
Tested with simulated game APIs. Live chat and UI behavior need in-game testing.

Two-player check: join on both characters. A carrier posts a time 6 minutes
ahead. Both should see the entry and a 5-minute reminder. Change time and
repost. Verify one updated row, then cancel and check both boards.

UPGRADE
Exit WoW and replace the old OnyBoard folder. Everyone should use 0.3.0.
The schedule can read older posts, but 0.1.0 clients cannot display new posts.
The +5m and +15m buttons fill in a time. Click Post to share it.

LOCAL WATCH
Runs with the window closed. It listens for English Mattingly yells and
Onyxia mentions from Saurfang. It also watches for gaining or refreshing
Rallying Cry. A yell means a buff may be coming. The buff alone cannot
identify the boss and a restored buff may also register. Events within
90 seconds are grouped. No matching plan means no entry within one minute
in your local schedule. Missed chat and other layers can cause gaps.
These observations stay local. No automated public chat or /who polling.
After four recent Ony announcements, the board uses the median interval
over the last two hours (up to 20 records) to estimate the next time.
This is a historical guess only. It expires once the interval passes.
The addon cannot predict a player's decision to turn in a head.

## Minimap and countdown

- Left-click the dragon clock for the board. Right-click for settings. Drag it around the minimap.
- Hover for the next plan and last local Rallying Cry. The icon glows for the final five minutes.
- The movable countdown appears in the final 15 minutes. A local Ony announcement has priority over the schedule.
- /onyb settings opens options even if the button is hidden. /onyb minimap toggles the button.
- /onyb preview shows a local 60-second demo when no live countdown is active. Nothing is posted.
- /onyb reset restores positions and shows the button. Display preferences are saved per character.
