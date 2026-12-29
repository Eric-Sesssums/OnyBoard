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
local function eligible(raid)
 local count=C_Item and C_Item.GetItemCount or GetItemCount
 return B.eligible(horde,function(id) return count(id,false) end,function(id)
  if C_QuestLog and C_QuestLog.IsOnQuest then return C_QuestLog.IsOnQuest(id) end
  return IsOnQuest and IsOnQuest(id)
 end,raid)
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
label(56,20,"OnyBoard","GameFontNormalLarge")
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
local planner,promptCheck,simulate
local function mine(r)
 local e=db.entries[B.slot(me,r)]
 if e and e.stamp+60>GetServerTime() then return e end
end
local controls={}
local feedback=label(20,383,"","GameFontHighlightSmall")
local function id() return GetChannelName(channel) or 0 end
local function stamp() return GetServerTime() end
local join,request,alerts
local function draw()
 if not db or not f:IsShown() then return end
 local h,m=GetGameTime()
 server:SetText(city.."  /  "..B.clock(h,m).." server")
 local now=stamp()
 local rows=B.list(db.entries,now)
 local latest=db.history[1]
 local age=latest and now-latest.time or 999
 local state="Listening for head announcements and Rallying Cry"
 if age<90 and latest.buff then state="|cff73edb1Rallying Cry received|r"
 elseif age<45 and latest.yell then state="|cffffae49"..(latest.raid or "Ony").." announced! Buff likely soon.|r"
 elseif rows[1] then state="Next planned drop   /   "..B.time(rows[1].event.stamp).."   /   "..rows[1].name end
 live:SetText(state)
 trend:SetText(B.trend(db.history,now))
 for i,t in ipairs(log) do
  local e=db.history[i]
  if e then
   local ago=math.floor((now-e.time)/60)
   local what=e.yell and ((e.raid or "Ony")..(e.buff and " + buff received" or " announced")) or "Rallying Cry (source unknown)"
   t:SetText(B.time(e.time).."   /   "..(ago<1 and "just now" or ago.."m ago").."   /   "..what.."   /   "..(e.near and "Near plan" or "No matching plan"))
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
   local owner=r.name:gsub(" %[BWL%]$","")
   local who=(owner==me and "|cff64e6acYou|r" or owner)
   local due=r.left==0 and "Now" or r.left.." min"
   if r.left>=1440 then due=math.floor(r.left/1440).."d "..math.floor(r.left%1440/60).."h"
   elseif r.left>=60 then due=math.floor(r.left/60).."h "..r.left%60 .."m" end
   v={B.time(e.stamp),(e.raid or "Ony").." / "..who..(e.cached and " *" or ""),B.day(e.stamp),due}
  elseif i==1 then v[2]="No upcoming drops" end
  for j,t in ipairs(line) do t:SetText(v[j] or "") end
 end
 gate:SetText("Onyxia: "..(eligible("Ony") or "No head").."     /     Nefarian: "..(eligible("BWL") or "No head"))
 for r,c in pairs(controls) do
  c[1]:SetEnabled(eligible(r)~=nil)
  c[2]:SetEnabled(online and mine(r)~=nil)
 end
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
for i,r in ipairs({"Ony","BWL"}) do
 local x=18+260*(i-1)
 local action=button(x,338,134,"Plan "..r,function() planner(false,r) end)
 local cancel=button(x+137,338,115,"Cancel "..r,function()
  if mine(r) then send(r=="Ony" and "Ony cancelled [OB1]" or "BWL cancelled [OB4]") end
 end)
 controls[r]={action,cancel}
end
alerts=button(394,405,127,"Alerts",function() db.mute=not db.mute draw() end)
label(20,412,"* Cached plan from another player. Times are server time.","GameFontHighlightSmall")
local function alert(msg)
 if db.mute then return end

 say(msg)
 UIErrorsFrame:AddMessage("Ony  -  "..msg,1,.74,.25)
 if SOUNDKIT and SOUNDKIT.RAID_WARNING then PlaySound(SOUNDKIT.RAID_WARNING) end
end
local function notify(name,e,left)
 alert(city.."  /  "..name.."  /  "..B.time(e.stamp).."  /  "..(left==0 and "scheduled now" or left.." min"))
end
local function check()
 if promptCheck then promptCheck() end
 draw()
end
local events=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_REGEN_ENABLED","BAG_UPDATE_DELAYED","QUEST_LOG_UPDATE","CHAT_MSG_CHANNEL","CHAT_MSG_ADDON","QUEST_TURNED_IN"}) do events:RegisterEvent(event) end
events:SetScript("OnEvent",function(_,ev,...)
 if ev=="PLAYER_LOGIN" then
  OnyBoardDB=OnyBoardDB or {entries={}}
  db=OnyBoardDB
  db.history=db.history or {}
  for _,e in pairs(db.entries) do if not e.raid then e.raid="Ony" e.revision=math.min(stamp(),e.stamp) end end
  me=UnitName("player")
  horde=UnitFactionGroup("player")=="Horde"
  city=horde and "Orgrimmar" or "Stormwind"
  registered=C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix and C_ChatInfo.RegisterAddonMessagePrefix(prefix)
  say("/onyboard opens the schedule. Join the OnyBoard channel to share.")
  B.watcher=B.watch(db,horde,alert,draw)
  B.startWidgets(db,f,draw)
  db.cancelled=db.cancelled or {}
  for k,v in pairs(db.cancelled) do if stamp()-v>31*86400 then db.cancelled[k]=nil end end
  planner,promptCheck,simulate=B.createPlanner(db,eligible,mine,function() f:Show() draw() end,function(e)
   e.revision=stamp()
   send(B.encode(e))
  end,function() return id()>0 end)
  check()
  C_Timer.NewTicker(2,function() B.list(db.entries,stamp(),notify) draw() end)
  return
 end
 if not db then return end
 if ev=="QUEST_TURNED_IN" then
  local quest=...
  if (quest==(horde and 7491 or 7496) and mine("Ony")) or (quest==(horde and 7784 or 7782) and mine("BWL")) then
   say("Turn-in complete. Cancel the matching plan if you dropped early.")
  end
  return
 end
 if ev=="PLAYER_REGEN_ENABLED" or ev=="BAG_UPDATE_DELAYED" or ev=="QUEST_LOG_UPDATE" then check() return end
 local msg,sender,kind,from=...
 if ev=="CHAT_MSG_CHANNEL" then
  local base=select(9,...)
  if not base or base:lower()~=channel:lower() then return end
  if msg==ask and sender then
   if registered and key(sender)~=me and GetTime()>=nextReply then
    nextReply=GetTime()+8
    for _,r in ipairs({"Ony","BWL"}) do
     local e=mine(r)
     if e and e.stamp>stamp() and eligible(r) then
      C_ChatInfo.SendAddonMessage(prefix,B.encode(e),"WHISPER",sender)
     end
    end
    B.share(db,me,sender,prefix)
   end
   return
  end
 else
  if msg~=prefix or kind~="WHISPER" or id()==0 or nextAsk==0 or GetTime()>nextAsk-45 then return end
  msg,sender=sender,from
  if msg:match("^CACHE ") and nextAsk>0 then B.cache(db,me,msg) draw() return end
  if not msg:match("^Ony at ") and not msg:match("^BWL at ") then return end
 end
 if not sender or not sender:match("^[^%s|]+$") then return end
 local name=key(sender)
 local h,m=GetGameTime()
 local slot=B.slot(name,msg:match("^(%a+)"))
 local cancelled=msg=="Ony cancelled [OB1]" or msg=="BWL cancelled [OB4]"
 if cancelled then db.cancelled[slot]=stamp() end
 B.receive(db.entries,name,msg,h,m,stamp())
 if name==me and ev=="CHAT_MSG_CHANNEL" then
  if cancelled then feedback:SetText("Your drop was cancelled.")
  elseif db.entries[slot] and B.encode(db.entries[slot])==msg then feedback:SetText("Posted to OnyBoard.") end
 end
 draw()
end)
SLASH_ONYBOARD1="/onyboard"
SLASH_ONYBOARD2="/onyb"
SlashCmdList.ONYBOARD=function(msg)
 local cmd=(msg or ""):lower():match("^%s*(%S+)")
 if cmd=="prompt" then simulate(msg:lower():find("bwl",1,true) and "BWL" or "Ony") return end
 if cmd=="plan" or cmd=="bwl" then planner(true,cmd=="bwl" and "BWL" or "Ony") return end
 if B.widgetCommand and B.widgetCommand(cmd) then return end
 if f:IsShown() then f:Hide() else f:Show() draw() end
end
