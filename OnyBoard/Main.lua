local _,B=...
local channel,prefix="OnyBoard","OnyBoard5"
local db,me,horde,city,registered,net,shared
-- Suppress only roster churn in chat frames. Leave event delivery intact.
local function hideRoster(_,event,_,_,_,display,_,_,_,_,base)
 if db and db.showRosterNotices then return false end
 if issecretvalue and (issecretvalue(base) or issecretvalue(display)) then return false end
 if type(base)~="string" or base=="" then
  if type(display)~="string" then return false end
  base=display:gsub("^%d+%.%s*","")
 end
 return base:lower()==channel:lower()
end
local addFilter=ChatFrame_AddMessageEventFilter or
 (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter)
if addFilter then
 for _,event in ipairs({"CHAT_MSG_CHANNEL_JOIN","CHAT_MSG_CHANNEL_LEAVE"}) do
  addFilter(event,hideRoster)
 end
end
local page,nextSend,nextAsk=1,0,0
local function say(s) print("|cffffb555OnyBoard|r  "..s) end
local function key(n)
 if type(n)~="string" then return end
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
local historyTitle=label(21,441,"","GameFontNormalSmall")
local localView,historyPage=false,1
local historyNote=label(22,557,"","GameFontDisableSmall")
local historyToggle,older,newer
local trend=label(154,441,"","GameFontHighlightSmall")
trend:SetWidth(265)
trend:SetJustifyH("LEFT")
local live=label(21,465,"","GameFontNormal")
local log={}
for i=1,3 do log[i]=label(22,472+i*21,"","GameFontHighlightSmall") end

local server=label(221,22,"")
button(487,12,34,"X",function() f:Hide() end)
local status=label(20,61,"","GameFontHighlightSmall")
status:SetWidth(277)
status:SetJustifyH("LEFT")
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
local function online() return db and db.networkEnabled and B.channelAllowed(id()) end
local function active() return online() and registered end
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
 elseif age<5 and latest.yell then state="|cffffae49"..(latest.raid or "Ony").." announced! Buff likely soon.|r"
 elseif rows[1] then state="Next planned drop   /   "..B.time(rows[1].event.stamp).."   /   "..rows[1].name end
 live:SetText(state)
 historyToggle:SetText(localView and "Community" or "Local Watch")
 historyTitle:SetText(localView and "LOCAL WATCH" or "COMMUNITY  /  24H")
 older:SetShown(not localView)
 newer:SetShown(not localView)
 if localView then
  trend:SetText(B.trend(db.history,now))
  historyNote:SetText("Personal sightings only. A plan does not confirm who dropped.")
  trend:SetText(B.trend(db.history,now))
  for i,t in ipairs(log) do
   local e=db.history[i]
   if e then
    local ago=math.floor((now-e.time)/60)
    local what=e.yell and ((e.raid or "Ony")..(e.buff and " + buff received" or " announced")) or "Rallying Cry (source unknown)"
    t:SetText(B.time(e.time).."   /   "..(ago<1 and "just now" or ago.."m ago").."   /   "..what.."   /   "..(e.near and "Near plan" or "No matching plan"))
   else t:SetText(i==1 and "No local sightings yet" or "") end
  end
 else
  local groups=B.community(shared,now)
  local function elapsed(e)
   if not e then return "unknown" end
   local m=math.floor((now-e.time)/60)
   if m<1 then return "now" end
   if m<60 then return m.."m ago" end
   return ("%dh %dm ago"):format(math.floor(m/60),m%60)
  end
  local recent={}
  for _,e in ipairs(groups) do recent[e.raid]=recent[e.raid] or e end
  trend:SetText("Ony: "..elapsed(recent.Ony).."   /   Nef: "..elapsed(recent.BWL))
  local pages=math.max(1,math.ceil(#groups/3))
  historyPage=math.min(pages,math.max(1,historyPage))
  newer:SetEnabled(historyPage>1)
  older:SetEnabled(historyPage<pages)
  historyNote:SetText(("%d/%d   Reports may span layers."):format(historyPage,pages))
  for i,t in ipairs(log) do
   local e=groups[(historyPage-1)*3+i]
   if e then
    local count=e.count==1 and "|cffffcb661 report|r" or "|cff73edb1"..e.count.." reports|r"
    t:SetText(B.time(e.time).."   /   "..(e.raid=="Ony" and "Onyxia" or "Nefarian").." announced   /   "..elapsed(e).."   /   "..count)
   else t:SetText(i==1 and "No announcements reported in the last 24 hours." or "") end
  end
 end
 local connected=online()
 status:SetText(B.networkStatus(#rows))
 join:SetText(db.networkEnabled and "Stop" or "Enable")
 request:SetEnabled(active() and GetTime()>=nextAsk)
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
  c[2]:SetEnabled(connected and mine(r)~=nil)
 end
 alerts:SetText(db.mute and "Alerts: off" or "Alerts: on")
end
local function send(text)
 if not online() then feedback:SetText("Click Enable and check connection status above.") return end
 if GetTime()<nextSend then feedback:SetText("Wait a few seconds and try again.") return end
 local fn=C_ChatInfo and C_ChatInfo.SendChatMessage or SendChatMessage
 local ok,result=pcall(fn,text,"CHANNEL",nil,id())
 if not ok or result==false then feedback:SetText("Chat blocked. Check channel access.") return end
 nextSend=GetTime()+4
 feedback:SetText("Sent request. Check chat for errors and the board for your entry.")
 return true
end
join=button(302,55,80,"Enable",function()
 if db.networkEnabled then
  B.sharing(false)
  feedback:SetText("Sharing stopped. Use /leave OnyBoard to exit the channel.")
 else
  B.sharing(true)
  feedback:SetText("Check connection status above. Once online, use Find peers if needed.")
 end
 draw()
end)
request=button(386,55,135,"Find peers",function()
 if GetTime()<nextAsk or not active() then return end
 local tag=tostring(math.random(100000,999999))
 if send("OnyBoard schedule sync requested [OB5 "..tag.."]") then
  nextAsk=GetTime()+60
  net:discover(tag)
  feedback:SetText("Looking for other users. Check peer count in 15 seconds.")
  draw()
 end
end)
local function hint(b,title,body)
 b:SetScript("OnEnter",function(self)
  GameTooltip:SetOwner(self,"ANCHOR_TOP")
  GameTooltip:SetText(title)
  GameTooltip:AddLine(body,1,1,1,true)
  GameTooltip:Show()
 end)
 b:SetScript("OnLeave",function() GameTooltip:Hide() end)
end
hint(join,"Optional community sharing","Enable joins OnyBoard and exchanges plans and recent boss announcements via addon whispers. Stop pauses sharing on this character. Use /leave OnyBoard to leave chat.")
hint(request,"Find peers","Posts one visible request in OnyBoard. Connected peers can exchange updates in the background. The count is recent contacts, not a realm population.")
button(305,266,88,"Settings",function() B.widgetCommand("settings") end)
historyToggle=button(423,434,100,"Local Watch",function() localView=not localView draw() end)
newer=button(395,550,62,"Newer",function() historyPage=historyPage-1 draw() end)
older=button(461,550,62,"Older",function() historyPage=historyPage+1 draw() end)
button(397,266,60,"Prev",function() page=page-1 draw() end)
button(460,266,61,"Next",function() page=page+1 draw() end)
for i,r in ipairs({"Ony","BWL"}) do
 local x=18+260*(i-1)
 local action=button(x,338,134,"Plan "..r,function() planner(false,r) end)
 local cancel=button(x+137,338,115,"Cancel "..r,function()
  if mine(r) then send(r.." cancelled [OB5 "..stamp().."]") end
 end)
 controls[r]={action,cancel}
end
alerts=button(394,405,127,"Alerts",function() db.mute=not db.mute draw() end)
label(20,412,"* Cached plan from another player. Times are server time.","GameFontHighlightSmall")
local function alert(msg)
 if db.mute then return end

 if not db.noChat then say(msg) end
 if not db.noScreen then UIErrorsFrame:AddMessage("OnyBoard  -  "..msg,1,.74,.25) end
 if not db.noSound and SOUNDKIT and SOUNDKIT.RAID_WARNING then PlaySound(SOUNDKIT.RAID_WARNING) end
end
local function notify(name,e,left)
 alert(city.."  /  "..name.."  /  "..B.time(e.stamp).."  /  "..(left==0 and "scheduled now" or B.intervalName(left)))
end
local function check()
 if promptCheck then promptCheck() end
 draw()
end
local events=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_REGEN_ENABLED","BAG_UPDATE_DELAYED","QUEST_LOG_UPDATE","CHAT_MSG_CHANNEL","CHAT_MSG_ADDON","QUEST_TURNED_IN"}) do events:RegisterEvent(event) end
events:SetScript("OnEvent",function(_,ev,...)
 if ev=="PLAYER_LOGIN" then
  OnyBoardDB=OnyBoardDB or {}
  OnyBoardAccount=OnyBoardAccount or {}
  me=UnitName("player")
  local faction=UnitFactionGroup("player")
  horde=faction=="Horde"
  shared=B.account(OnyBoardAccount,GetNormalizedRealmName(),faction,me,OnyBoardDB)
  db=setmetatable({entries=shared.entries,cancelled=shared.cancelled},{__index=OnyBoardDB,__newindex=OnyBoardDB})
  db.history=db.history or {}
  B.initPreferences(db)
  city=horde and "Orgrimmar" or "Stormwind"
  registered=C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix and C_ChatInfo.RegisterAddonMessagePrefix(prefix)
  net=B.network(shared,me,active,function(target,packet)
   pcall(C_ChatInfo.SendAddonMessage,prefix,packet,"WHISPER",target)
  end)
  local background=B.background(db,net,channel,me,key,id,active)
  local remind=B.reminderClock(db,notify)
  C_Timer.NewTicker(1,background)
  C_Timer.NewTicker(1,function() remind(stamp()) end)
  C_Timer.NewTicker(600,function() B.cleanup(shared,stamp()) end)
  B.watcher=B.watch(db,horde,alert,draw,shared)
  B.startWidgets(db,f,draw)
  db.cancelled=db.cancelled or {}
  for k,v in pairs(db.cancelled) do if stamp()-v>31*86400 then db.cancelled[k]=nil end end
  planner,promptCheck,simulate=B.createPlanner(db,eligible,mine,function() f:Show() draw() end,function(e)
   e.revision=stamp()
   send(B.encode(e))
  end,online)
  check()
  C_Timer.NewTicker(2,function() B.list(db.entries,stamp()) draw() end)
  return
 end
 if not db then return end
 if ev=="QUEST_TURNED_IN" then
  local quest=...
  if not db.mute and not db.noChat and ((quest==(horde and 7491 or 7496) and mine("Ony")) or (quest==(horde and 7784 or 7782) and mine("BWL"))) then
   say("Turn-in complete. Cancel the matching plan if you dropped early.")
  end
  return
 end
 if ev=="PLAYER_REGEN_ENABLED" or ev=="BAG_UPDATE_DELAYED" or ev=="QUEST_LOG_UPDATE" then check() return end
 if not online() then return end
 local msg,sender,kind,from=...
 if issecretvalue and (issecretvalue(msg) or issecretvalue(sender) or issecretvalue(kind) or issecretvalue(from)) then return end
 if ev=="CHAT_MSG_ADDON" then
  if active() and msg==prefix and kind=="WHISPER" then net:receive(key(from),sender) end
  return
 end
 local base=select(9,...)
 if (issecretvalue and issecretvalue(base)) or not base or base:lower()~=channel:lower() then return end
 local name=key(sender)
 if not B.validName(name) then return end
 local tag=msg:match("^OnyBoard schedule sync requested %[OB5 (%d+)%]$")
 if tag then
  local population
  if GetNumChannelMembers then
   local ok,n=pcall(GetNumChannelMembers,id())
   if ok and type(n)=="number" then population=n end
  end
  net:answer(name,tag,population)
  return
 end
 local r,v=msg:match("^(%a+) cancelled %[OB5 (%d+)%]$")
 if msg=="Ony cancelled [OB1]" then r,v="Ony",stamp() end
 if msg=="BWL cancelled [OB4]" then r,v="BWL",stamp() end
 if r then
  if B.merge(shared,name,r,0,tonumber(v),true) and name==me then feedback:SetText("Your drop was cancelled.") end
 else
  local tmp={}
  local h,m=GetGameTime()
  B.receive(tmp,name,msg,h,m,stamp())
  for _,e in pairs(tmp) do
   if B.merge(shared,name,e.raid or "Ony",e.stamp,e.revision or stamp(),true) and name==me then
    feedback:SetText("Posted to OnyBoard.")
   end
  end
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
