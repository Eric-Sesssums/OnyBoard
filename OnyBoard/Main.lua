local _,B=...
local channel,prefix="OnyBoard","OnyBoard1"
local ask="Upcoming Ony drops? [OB1]"
local db,me,horde,city,ready,registered
local page,nextSend,nextAsk,nextReply=1,0,0,0
local function say(s) print("|cffffb555OnyBoard|r  "..s) end
local function key(n)
 local short,realm=n:match("^([^%-]+)%-(.+)$")
 if realm and realm==GetNormalizedRealmName() then return short end
 return n
end
local function eligible()
 local count=C_Item and C_Item.GetItemCount or GetItemCount
 return B.eligible(horde,function(id) return count(id,false) end,function(id)
  if C_QuestLog and C_QuestLog.IsOnQuest then return C_QuestLog.IsOnQuest(id) end
  return IsOnQuest and IsOnQuest(id)
 end)
end
local f=CreateFrame("Frame","OnyBoardPanel",UIParent,"BackdropTemplate")
f:Hide()
f:SetSize(550,582)
f:SetPoint("CENTER")
f:SetFrameStrata("DIALOG")
f:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8",edgeFile="Interface/Tooltips/UI-Tooltip-Border",edgeSize=16})
f:SetBackdropColor(.045,.032,.03,.98)
f:SetBackdropBorderColor(.95,.75,.44,1)
f:EnableMouse(true)
f:SetMovable(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart",f.StartMoving)
f:SetScript("OnDragStop",f.StopMovingOrSizing)
table.insert(UISpecialFrames,"OnyBoardPanel")
local function label(x,y,str,font)
 local t=f:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
 t:SetPoint("TOPLEFT",x,-y)
 t:SetText(str)
 return t
end
local function button(x,y,w,str,fn)
 local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate")
 b:SetSize(w,24)
 b:SetPoint("TOPLEFT",x,-y)
 b:SetText(str)
 b:SetScript("OnClick",fn)
 return b
end
local function field(x,width,max)
 local b=CreateFrame("EditBox",nil,f,"InputBoxTemplate")
 b:SetPoint("TOPLEFT",x,-345)
 b:SetSize(width,24)
 b:SetMaxLetters(max)
 b:SetAutoFocus(false)
 b:SetScript("OnEscapePressed",b.ClearFocus)
 b:SetScript("OnEnterPressed",b.ClearFocus)
 return b
end
local function strip(y,height,r,g,b)
 local t=f:CreateTexture(nil,"ARTWORK")
 t:SetPoint("TOPLEFT",9,-y)
 t:SetSize(532,height)
 t:SetColorTexture(r,g,b,.48)
end
strip(9,40,.31,.065,.035)
local icon=f:CreateTexture(nil,"OVERLAY")
icon:SetTexture("Interface/AddOns/OnyBoard/Emblem")
icon:SetSize(32,32)
icon:SetPoint("TOPLEFT",16,-13)
label(56,20,"Onyxia Drops","GameFontNormalLarge")
strip(88,21,.26,.18,.08)
for i=0,3 do strip(110+i*44,22,.15,.115,.09) end
strip(300,125,.115,.08,.065)
strip(435,22,.26,.18,.08)
label(21,441,"LOCAL WATCH","GameFontNormalSmall")
local trend=label(169,441,"","GameFontHighlightSmall")
local live=label(21,465,"","GameFontNormal")
local log={}
for i=1,3 do log[i]=label(22,472+i*21,"","GameFontHighlightSmall") end
label(22,557,"Local sightings only. A nearby schedule does not confirm the dropper.","GameFontDisableSmall")
local server=label(221,22,"")
button(487,12,34,"X",function() f:Hide() end)
local status=label(20,61,"")
local cols={20,130,342,428}
local lines={}
for j,title in ipairs({"SERVER","PLAYER","DAY","DUE"}) do
 label(cols[j],94,title,"GameFontNormalSmall")
end
for i=1,7 do
 local y=112+(i-1)*22
 lines[i]={}
 for j,x in ipairs(cols) do
  local t=label(x,y,"")
  t:SetWidth(({96,210,80,95})[j])
  t:SetJustifyH("LEFT")
  t:SetWordWrap(false)
  lines[i][j]=t
 end
end
local pages=label(20,273,"")
local gate=label(20,303,"","GameFontNormal")
label(20,330,"SERVER  HH:MM","GameFontNormalSmall")
label(153,330,"DAY","GameFontNormalSmall")
local clock=field(26,96,5)
local feedback=label(20,383,"","GameFontHighlightSmall")
local function id() return GetChannelName(channel) or 0 end
local function stamp() return GetServerTime() end
local post,cancel,join,request,alerts
local function draw()
 if not db or not f:IsShown() then return end
 local h,m=GetGameTime()
 server:SetText(("%s   /   %02d:%02d server"):format(city,h,m))
 local now=stamp()
 local rows=B.list(db.entries,now)
 local latest=db.history[1]
 local age=latest and now-latest.time or 999
 local state="Listening for Onyxia announcements and Rallying Cry"
 if age<90 and latest.buff then state="|cff73edb1Rallying Cry received|r"
 elseif age<45 and latest.yell then state="|cffffae49Onyxia announced! Buff likely soon.|r"
 elseif rows[1] then state="Next planned drop   /   "..rows[1].event.clock.."   /   "..rows[1].name end
 live:SetText(state)
 trend:SetText(B.trend(db.history,now))
 for i,t in ipairs(log) do
  local e=db.history[i]
  if e then
   local ago=math.floor((now-e.time)/60)
   local what=e.yell and (e.buff and "Ony + buff received" or "Ony announced") or "Rallying Cry (source unknown)"
   t:SetText(e.clock.."   /   "..(ago<1 and "just now" or ago.."m ago").."   /   "..what.."   /   "..(e.near and "Near plan" or "No matching plan"))
  else t:SetText(i==1 and "No local sightings yet" or "") end
 end
 local online=id()>0
 status:SetText(online and "|cff64e6acOnyBoard channel joined|r" or "Join to share and receive drops")
 join:SetEnabled(not online)
 request:SetEnabled(online and registered)
 local total=math.max(1,math.ceil(#rows/7))
 page=math.min(total,math.max(1,page))
 pages:SetText(("%d scheduled    /    Page %d of %d"):format(#rows,page,total))
 for i,line in ipairs(lines) do
  local r=rows[(page-1)*7+i]
  local v={}
  if r then
   local e=r.event
   v={e.clock,(r.name==me and "|cff64e6acYou|r" or r.name),(e.clock<("%02d:%02d"):format(h,m) and r.left>0) and "Tomorrow" or "Today",r.left==0 and "Now" or r.left.." min"}
  elseif i==1 then v[2]="No upcoming drops" end
  for j,t in ipairs(line) do t:SetText(v[j] or "") end
 end
 local ok=eligible()
 gate:SetText(ok and (ok.."   /   "..(db.entries[me] and "Posting replaces your drop" or "Ready to schedule")) or "Viewing only   /   Carry the head or accept the follow-up to post")
 post:SetEnabled(online and ok~=nil)
 cancel:SetEnabled(online and db.entries[me]~=nil)
 alerts:SetText(db.mute and "Alerts: off" or "Alerts: on")
end
local function send(text)
 if id()==0 then feedback:SetText("Join the channel first.") return end
 if GetTime()<nextSend then feedback:SetText("Wait a few seconds and try again.") return end
 local fn=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
 local ok=pcall(fn,text,"CHANNEL",nil,id())
 if not ok then feedback:SetText("Chat blocked. Check channel access.") return end
 nextSend=GetTime()+4
 feedback:SetText("Sent request. Check chat for errors and the board for your entry.")
end
join=button(302,55,80,"Join",function()
 local fn=C_ChatInfo and C_ChatInfo.JoinPermanentChannel or JoinPermanentChannel
 if fn then pcall(fn,channel,nil,DEFAULT_CHAT_FRAME:GetID(),true) end
 feedback:SetText("If still disconnected, type /join OnyBoard in chat.")
end)
request=button(386,55,135,"Request drops",function()
 if GetTime()<nextAsk then feedback:SetText("Requests are limited to once per minute.") return end
 nextAsk=GetTime()+60
 send(ask)
end)
button(397,266,60,"Prev",function() page=page-1 draw() end)
button(460,266,61,"Next",function() page=page+1 draw() end)
post=button(245,345,134,"Post / update",function()
 if not eligible() then draw() return end
 local h,m=GetGameTime()
 local e=B.plan(clock:GetText(),h,m,stamp())
 if not e then feedback:SetText("Use 24-hour time (18:30). Pick a different minute.") return end
 send(B.encode(e))
end)
cancel=button(386,345,135,"Cancel mine",function() send("Ony cancelled [OB1]") end)
alerts=button(394,405,127,"Alerts",function() db.mute=not db.mute draw() end)
label(20,412,"Next occurrence within 24h. Earlier times mean tomorrow.","GameFontHighlightSmall")
local function alert(msg)
 if db.mute then return end

 say(msg)
 UIErrorsFrame:AddMessage("Ony  -  "..msg,1,.74,.25)
 if SOUNDKIT and SOUNDKIT.RAID_WARNING then PlaySound(SOUNDKIT.RAID_WARNING) end
end
local function notify(name,e,left)
 alert(city.."  /  "..name.."  /  "..(left==0 and "scheduled now" or left.." min"))
end
local function check()
 local ok=eligible()
 if ok and not ready and not db.entries[me] then say(ok..". Type /onyboard to schedule a drop.") end
 ready=ok
 draw()
end
local events=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","BAG_UPDATE_DELAYED","QUEST_LOG_UPDATE","CHAT_MSG_CHANNEL","CHAT_MSG_ADDON","QUEST_TURNED_IN"}) do events:RegisterEvent(event) end
events:SetScript("OnEvent",function(_,ev,...)
 if ev=="PLAYER_LOGIN" then
  OnyBoardDB=OnyBoardDB or {entries={}}
  db=OnyBoardDB
  db.history=db.history or {}
  me=UnitName("player")
  horde=UnitFactionGroup("player")=="Horde"
  city=horde and "Orgrimmar" or "Stormwind"
  registered=C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix and C_ChatInfo.RegisterAddonMessagePrefix(prefix)
  say("/onyboard opens the schedule. Join the OnyBoard channel to share.")
  B.watcher=B.watch(db,horde,alert,draw)
  B.startWidgets(db,f,draw)
  check()
  C_Timer.NewTicker(2,function() B.list(db.entries,stamp(),notify) draw() end)
  return
 end
 if not db then return end
 if ev=="QUEST_TURNED_IN" then
  local quest=...
  if quest==(horde and 7491 or 7496) and db.entries[me] then
   say("Turn-in complete. Click Cancel mine if you dropped early.")
  end
  return
 end
 if ev=="BAG_UPDATE_DELAYED" or ev=="QUEST_LOG_UPDATE" then check() return end
 local msg,sender,kind,from=...
 if ev=="CHAT_MSG_CHANNEL" then
  local base=select(9,...)
  if not base or base:lower()~=channel:lower() then return end
  if msg==ask then
   local mine=db.entries[me]
   if registered and mine and mine.stamp>stamp() and eligible() and key(sender)~=me and GetTime()>=nextReply then
    nextReply=GetTime()+5
    C_ChatInfo.SendAddonMessage(prefix,B.encode(mine),"WHISPER",sender)
   end
   return
  end
 else
  if msg~=prefix or kind~="WHISPER" or id()==0 or GetTime()>nextAsk-45 then return end
  msg,sender=sender,from
  if not msg:match("^Ony at ") then return end
 end
 if not sender or not sender:match("^[^%s|]+$") then return end
 local name=key(sender)
 local h,m=GetGameTime()
 B.receive(db.entries,name,msg,h,m,stamp())
 if name==me and ev=="CHAT_MSG_CHANNEL" then
  if msg=="Ony cancelled [OB1]" then feedback:SetText("Your drop was cancelled.")
  elseif db.entries[me] and B.encode(db.entries[me])==msg then feedback:SetText("Posted to OnyBoard.") end
 end
 draw()
end)
SLASH_ONYBOARD1="/onyboard"
SLASH_ONYBOARD2="/onyb"
SlashCmdList.ONYBOARD=function(msg)
 local cmd=(msg or ""):lower():match("^%s*(%S+)")
 if B.widgetCommand and B.widgetCommand(cmd) then return end
 if f:IsShown() then f:Hide() else f:Show() draw() end
end
