local B={}
assert(loadfile("OnyBoard/History.lua"))("OnyBoard",B)
date=os.date
local combat=false
function InCombatLockdown() return combat end
assert(loadfile("OnyBoard/Schedule.lua"))("OnyBoard",B)
assert(loadfile("OnyBoard/Board.lua"))("OnyBoard",B)
local now=1800000000
local e=B.plan("00:05",23,50,now)
assert(e.stamp==now+900 and e.tomorrow)
assert(not B.plan("25:11",23,50,now))
assert(not B.plan("12:61",23,50,now))
local d={}
local function recv(n,s) B.receive(d,n,s,23,50,now) end
recv("Eric",B.encode(e))
recv("Jane",B.encode(e))
assert(#B.list(d,now)==2)
recv("Jane","Ony cancelled [OB1]")
assert(d.Eric and not d.Jane)
local log={}
for _,t in ipairs({0,1,600,840,900,960}) do
 B.list(d,now+t,function(n,r,left) table.insert(log,left) end)
end
assert(table.concat(log,",")=="15,5,1,0" and not next(d))
local frames,fields={},{}
local function noop() end
function CreateFrame(kind)
 local t=setmetatable({},{__index=function() return noop end})
 function t:SetText(x) self.text=x end
 function t:GetText() return self.text end
 function t:IsShown() return true end
 function t:SetScript(k,v) self[k]=v end
 function t:CreateTexture() return setmetatable({},{__index=function() return noop end}) end
 function t:CreateFontString() return CreateFrame("text") end
 function t:SetEnabled(v) self.enabled=v end
 if kind=="Button" then frames[t]=true elseif kind=="EditBox" then table.insert(fields,t) elseif kind=="Frame" then bus=t end
 return t
end
function button(s) for b in pairs(frames) do if b.text==s then return b end end error(s) end
UISpecialFrames={} SlashCmdList={}
C_Timer={NewTicker=noop}
local head,quest,posted
local objects={}
local base=CreateFrame
function CreateFrame(kind,name,...)
 local t=base(kind,name,...)
 if name then objects[name]=t end
 t.shown=true
 function t:Show() self.shown=true end
 function t:Hide() self.shown=false end
 function t:IsShown() return self.shown end
 function t:SetShown(v) self.shown=v end
 function t:GetCenter() return 10,10 end
 function t:GetWidth() return 140 end
 function t:GetHeight() return 140 end
 function t:GetFrameLevel() return 1 end
 function t:GetEffectiveScale() return 1 end
 function t:CreateTexture()
  local texture=CreateFrame("texture")
  function texture:SetTexture(path)
   self.path=path
   if path=="Interface/AddOns/OnyBoard/EmblemRound" then objects.roundLogo=self end
  end
  function texture:SetSize(w,h) self.width,self.height=w,h end
  return texture
 end
 function t:CreateMaskTexture() error("Minimap artwork must not depend on client masks") end
 function t:AddMaskTexture() error("Minimap artwork must use its own alpha channel") end
 return t
end
Minimap=CreateFrame("map")
UIParent=CreateFrame("screen")
GameTooltip=CreateFrame("tooltip")
function GameTooltip:IsOwned(p) return self.owner==p end
function GameTooltip:SetOwner(p) self.owner=p end
function GetCursorPosition() return 10,80 end
assert(loadfile("OnyBoard/Widgets.lua"))("OnyBoard",B)
C_ChatInfo={RegisterAddonMessagePrefix=function() return true end,SendChatMessage=function(s) posted=s end,SendAddonMessage=function(p,s,c,n) assert(n=="Bob" and c=="WHISPER") posted=s end}
C_Item={GetItemCount=function(id) return head==id and 1 or 0 end}
C_QuestLog={IsOnQuest=function(id) return id==quest end}
function GetTime() return 100 end
function GetServerTime() return now end
function GetGameTime() return 23,50 end
function UnitName() return "Eric" end
function UnitFactionGroup() return "Alliance" end
function GetChannelName(channel)
 if type(channel)=="number" then
  if channel<=6 then return channel,"Existing channel "..channel end
  return 0
 end
 return 7,"OnyBoard"
end
function GetNormalizedRealmName() return "Test" end
assert(loadfile("OnyBoard/Watch.lua"))("OnyBoard",B)
local aura
local reads=0
local function forbidden()
 reads=reads+1
 error("Auras cannot be accessed when secret")
end
C_UnitAuras={GetAuraDataByIndex=forbidden}
UnitBuff=forbidden
local secret={}
function issecretvalue(v) return rawequal(v,secret) end
UIErrorsFrame={AddMessage=noop}
assert(loadfile("OnyBoard/Network.lua"))("OnyBoard",B)
assert(loadfile("OnyBoard/Background.lua"))("OnyBoard",B)
local filters={}
function ChatFrame_AddMessageEventFilter(event,fn) filters[event]=fn end
assert(loadfile("OnyBoard/Main.lua"))("OnyBoard",B)
local bus=bus
local makeNetwork,mainNet=B.network
function B.network(...)
 mainNet=makeNetwork(...)
 return mainNet
end
bus:OnEvent("PLAYER_LOGIN")
B.network=makeNetwork
SlashCmdList.ONYBOARD("")
for _,event in ipairs({"CHAT_MSG_CHANNEL_JOIN","CHAT_MSG_CHANNEL_LEAVE"}) do
 local function hidden(display,base)
  return filters[event](nil,event,"","Player",nil,display,nil,nil,nil,6,base)
 end
 assert(hidden("6. OnyBoard","onyboard") and hidden("12. OnyBoard"))
 assert(not hidden("6. Trade","Trade") and not hidden("6. OnyBoardExtra"))
 assert(not hidden(nil,secret) and not hidden(nil,nil))
 OnyBoardDB.showRosterNotices=true
 assert(not hidden("6. OnyBoard","OnyBoard"))
 OnyBoardDB.showRosterNotices=false
end
assert(not filters.CHAT_MSG_CHANNEL and not filters.CHAT_MSG_ADDON)
print("channel notice filters and opt-in PASS")
local shared=OnyBoardAccount["Test:Alliance"]
assert(OnyBoardDB.networkEnabled and not posted)
button("Stop"):OnClick()
assert(not OnyBoardDB.networkEnabled and not posted)
button("Enable"):OnClick()
assert(OnyBoardDB.networkEnabled and not posted)
local post=button("Plan Ony")
assert(not post.enabled)
local pop=objects.OnyBoardHeadPrompt
local plan=objects.OnyBoardPlanner
assert(not pop.shown)
combat=true
head=18423 bus:OnEvent("BAG_UPDATE_DELAYED")
assert(not pop.shown)
combat=false bus:OnEvent("PLAYER_REGEN_ENABLED")
assert(pop.shown and post.enabled)
button("Decide later"):OnClick()
bus:OnEvent("BAG_UPDATE_DELAYED")
assert(not pop.shown)
post:OnClick()
assert(plan.shown and not posted)
button("+7 days"):OnClick()
button("Post drop"):OnClick()
print(posted)
assert(posted:find("12:05 AM") and posted:find("OB4"))
local planMsg=posted
local function chat(n,s) bus:OnEvent("CHAT_MSG_CHANNEL",s,n,nil,nil,nil,nil,nil,4,"OnyBoard") end
chat("Eric-Test",posted)
assert(shared.entries.Eric)
head=nil quest=7496 bus:OnEvent("QUEST_LOG_UPDATE")
assert(post.enabled)
posted=nil chat("Bob","Upcoming Ony drops? [OB1]")
assert(not posted)
quest=nil bus:OnEvent("QUEST_LOG_UPDATE")
assert(not post.enabled)
print("PASS")
local w=B.watcher
function GetTime() return 110 end
local function yell() w:OnEvent("CHAT_MSG_MONSTER_YELL","Onyxia","Major Mattingly") end
local history=OnyBoardDB.history
w:OnEvent("CHAT_MSG_MONSTER_YELL","Onyxia","Random")
assert(#history==0)
yell() yell()
assert(B.community(shared,now)[1].count==1)
button("Local Watch"):OnClick() button("Community"):OnClick()
assert(#history==1 and not history[1].near)
aura={spellId=22888,expirationTime=8000}
combat=true
for i=1,1023 do w:OnEvent("UNIT_AURA","player",{addedAuras={aura}}) end
combat=false
w:OnEvent("UNIT_AURA","player")
w:OnEvent("UNIT_AURA","player",secret)
w:OnEvent("UNIT_AURA","player",{addedAuras=secret})
w:OnEvent("UNIT_AURA","player",{addedAuras={{spellId=secret},secret}})
w:OnEvent("UNIT_AURA","player",{isFullUpdate=true,addedAuras={aura}})
w:OnEvent("UNIT_AURA","player",{addedAuras={setmetatable({},{__index=function() error("unreadable") end})}})
w:OnEvent("UNIT_AURA","player",{addedAuras={{spellId=42}}})
assert(reads==0 and not history[1].buff)
w:OnEvent("UNIT_AURA","player",{addedAuras={aura}})
assert(reads==0)
print("restricted aura regression PASS")
assert(history[1].buff and #history==1)
for i=1,3 do now=now+600 yell() end
assert(B.trend(history,now):find("~10m"))
assert(B.trend(history,now+650):find("unknown"))
print("watch pass")
local pin,bar,opts=objects.OnyBoardMinimapButton,objects.OnyBoardCountdown,objects.OnyBoardOptions
local cmd=SlashCmdList.ONYBOARD
for k in pairs(shared.entries) do shared.entries[k]=nil end
OnyBoardDB.history={}
posted=nil
cmd("preview")
assert(bar.shown and not posted and not next(shared.entries))
now=now+61 B.refreshWidgets() assert(not bar.shown)
pin:OnClick("RightButton") assert(opts.shown)
pin:OnClick("LeftButton") assert(objects.OnyBoardPanel.shown)
pin:OnDragStart() pin:OnUpdate() pin:OnDragStop()
assert(math.abs(OnyBoardDB.angle-math.pi/2)<0.01)
assert(objects.roundLogo and objects.roundLogo.width==22 and objects.roundLogo.height==22)
do
 local cursor=GetCursorPosition
 local px,py
 function pin:SetPoint(_,anchor,_,x,y) assert(anchor==Minimap) px,py=x,y end
 function Minimap:GetEffectiveScale() return .75 end
 for i=0,15 do
  local a=i*math.pi/8
  function GetCursorPosition() return .75*(10+90*math.cos(a)),.75*(10+90*math.sin(a)) end
  pin:OnDragStart() pin:OnUpdate() pin:OnDragStop()
  assert(math.abs(px-70*math.cos(a))<.001 and math.abs(py-70*math.sin(a))<.001)
 end
 local saved=OnyBoardDB.angle
 function GetMinimapShape() return "SQUARE" end
 function Minimap:GetWidth() return 180 end
 B.refreshWidgets()
 assert(math.abs(px-90)<.001 and py<0 and OnyBoardDB.angle==saved)
 GetMinimapShape=nil
 function Minimap:GetWidth() return 140 end
 function Minimap:GetEffectiveScale() return 1 end
 GetCursorPosition=cursor
 B.refreshWidgets()
 assert(math.abs(px*px+py*py-4900)<.01 and OnyBoardDB.angle==saved)
 print("bundled round icon, scaled drag, square edge and resize PASS")
end
cmd("minimap") assert(not pin.shown)
cmd("reset") assert(pin.shown and not OnyBoardDB.angle)
shared.entries.Eric={stamp=now+901,clock="00:05"}
B.refreshWidgets() assert(not bar.shown)
now=now+1 B.refreshWidgets() assert(bar.shown)
pin:OnEnter() pin:OnLeave()
now=now+960 B.refreshWidgets() assert(not bar.shown)
yell() B.refreshWidgets() assert(bar.shown)
objects.OnyBoardDismiss:OnClick()
B.refreshWidgets() assert(not bar.shown)
now=now+100 yell() assert(bar.shown)
now=now+5 B.refreshWidgets() assert(not bar.shown)
now=now+100 yell() assert(bar.shown)
w:OnEvent("UNIT_AURA","player",{addedAuras={aura}})
assert(not bar.shown)
now=now+100 yell() assert(bar.shown)
bar:OnMouseUp("RightButton") B.refreshWidgets() assert(not bar.shown)
cmd("preview") assert(bar.shown)
cmd("dismiss") B.refreshWidgets() assert(not bar.shown)
print("close, timeout, next alert and instant buff dismissal PASS")

assert(B.clock(0,0)=="12:00 AM" and B.clock(12,0)=="12:00 PM" and B.clock(23,59)=="11:59 PM")
local live=shared
head=19003 bus:OnEvent("BAG_UPDATE_DELAYED")
assert(pop.shown)
button("Choose date and time"):OnClick()
assert(plan.shown)
button("AM"):OnClick()

button("Post drop"):OnClick()
-- the earlier send may be throttled in the same simulated client frame
local msg=B.encode({raid="BWL",revision=now,stamp=math.floor(now/60)*60+1200})
chat("Jane",msg)
chat("Jane",planMsg)
assert(live.entries.Jane and live.entries["Jane [BWL]"])
chat("Jane","BWL cancelled [OB4]")
assert(not B.merge(shared,"Jane","BWL",now+400,now-1,false))
assert(not live.entries["Jane [BWL]"] and live.entries.Jane)
assert(B.eligible(true,function(id) return id==19002 and 1 or 0 end,function() return false end,"BWL"))
assert(B.eligible(false,function(id) return 0 end,function(q) return q==7782 end,"BWL"))
assert(B.eligible(true,function(id) return 0 end,function(q) return q==7784 end,"BWL"))
posted=nil
cmd("bwl")
assert(plan.shown and not button("Post drop").enabled)
button("Post drop"):OnClick()
assert(not posted)
print("dual heads, AM/PM, preview, cache, cancellations PASS")
cmd("prompt bwl")
assert(pop.shown and not plan.shown)
button("Choose date and time"):OnClick()
assert(plan.shown and not button("Post drop").enabled)
button("05"):OnMouseWheel(1)
assert(button("06"))
button("Post drop"):OnClick()
assert(not posted)
print("safe demo and wheel PASS")
now=os.time({year=2026,month=12,day=29,hour=18,min=26,sec=0})
function GetGameTime() return 18,26 end
C_DateAndTime={GetCurrentCalendarTime=function() return {monthDay=29,month=12} end}
cmd("plan")
button("+7 days"):OnClick()
assert(button("|cff77ffad[5]|r").enabled)
assert(B.day(now+7*86400):find("Tue"))
assert(B.time(now+7*86400)=="6:26 PM")
assert(not button("Post drop").enabled)
print("year crossing PASS")

-- Same-account migration and isolation
local acct={}
local old={entries={Jon={raid="Ony",stamp=now+3600,revision=now-2}},cancelled={}}
local account=B.account(acct,"West","Alliance","Ada",old)
assert(account.entries.Jon and old.entries==nil)
assert(B.account(acct,"West","Alliance","Bea",{})==account)
assert(not B.account(acct,"East","Alliance","Bea",{}).entries.Jon)
assert(not B.account(acct,"West","Horde","Bea",{}).entries.Jon)
assert(not B.merge(account,"Ada","Ony",now+1200,now,false))
assert(not B.merge(account,"Bea","BWL",0,now,false))
print("migration and isolation PASS")
-- Simulate separate clients and a channel used only by user click.
local tick=100
function GetTime() return tick end
local nodes,packets,lastSend={},{},{}
local function client(n)
 local s=B.account({},"Realm","Alliance",n,{})
 local c={s=s,on=true}
 nodes[n]=c
 c.net=B.network(s,n,function() return c.on end,function(to,msg)
  assert(#msg<=232 and tick-(lastSend[n] or 0)>=2 and c.on)
  lastSend[n]=tick
  packets[#packets+1]=msg
  nodes[to].net:receive(n,msg)
 end)
 return c
end
local a,b,c=client("Alpha"),client("Beta"),client("Charlie")
local function run(t)
 for i=1,t do
  tick=tick+1
  for _,node in pairs(nodes) do node.net:tick() end
 end
end
local function exchange(src,dst)
 local tag=tostring(tick)
 nodes[dst].net:discover(tag)
 nodes[src].net:answer(dst,tag,3)
 run(25)
end
assert(B.merge(a.s,"Dora","Ony",now+3600,now-10,true))
assert(B.merge(a.s,"Dora","BWL",now+7200,now-10,true))
exchange("Alpha","Beta")
assert(b.s.entries.Dora.cached and b.net.last)
exchange("Beta","Charlie")
assert(c.s.entries.Dora.cached and c.s.entries["Dora [BWL]"].cached)
local num=#packets
exchange("Alpha","Beta")
assert(#packets==num+3) -- hello, query and inventory, no data
assert(B.merge(a.s,"Dora","Ony",now+400*60,now-5,true))
assert(B.merge(a.s,"Dora","BWL",0,now-2,true))
exchange("Alpha","Beta")
exchange("Beta","Charlie")
assert(c.s.entries.Dora.stamp==now+400*60 and not c.s.entries["Dora [BWL]"])
assert(not B.merge(c.s,"Dora","BWL",now+3600,now-3,false))
assert(not B.merge(c.s,"Dora","Ony",now+3600,now+600,false))
assert(not B.merge(a.s,"A|B","Ony",now+3600,now,false))
assert(not B.merge(a.s,"Alice","Other",now+3600,now,false))
local before=#packets
a.net:receive("Fake","Q 999 1")
a.net:receive("Beta","D 99 1,0;")
run(2)
assert(#packets==before)
assert(B.merge(a.s,"Dora","Ony",now+60,now,true))
b.net.nextPoll=tick+1
b.net.peers.Charlie=nil
run(20)
assert(b.s.entries.Dora.stamp==now+60)
local limit=#packets
a.on=false b.on=false c.on=false
run(650)
assert(#packets==limit and not next(b.net.peers))
print("multi-hop, deltas, cancellation, throttling, background sync, opt-out PASS")

-- Configurable reminders, including a delayed tick and explicit opt-out.
local prefs={networkEnabled=false,entries={Alice={stamp=now+3600}}}
B.initPreferences(prefs)
assert(not prefs.networkEnabled and prefs.reminders[0] and not prefs.reminders[30])
local fired={}
local check=B.reminderClock(prefs,function(_,_,s) fired[#fired+1]=s end)
for _,s in ipairs(B.intervals) do prefs.reminders[s]=true end
for t=0,3604,2 do check(now+t) check(now+t) end
assert(table.concat(fired,",")=="3600,1800,900,600,300,180,60,30,10,0")
prefs.entries.Alice.stamp=now+7200
prefs.reminders[30]=false
check(now+7169) check(now+7170) check(now+7189) check(now+7191)
assert(#fired==11 and fired[11]==10)
print("reminders and deduplication PASS")

local peer=client("Scout")
local host=client("Host")
assert(B.merge(host.s,"Host","Ony",now+600,now,true))
local ch,attempts=0,0
local opts={}
B.initPreferences(opts)
C_ChatInfo.JoinTemporaryChannel=function(name)
 attempts=attempts+1
 if attempts>1 and name=="OnyBoard" then ch=7 end
end
function GetNumDisplayChannels() return 2 end
function GetChannelDisplayInfo(i) return i==1 and "Trade" or "OnyBoard",false,false,6,2 end
function C_ChatInfo.GetChannelRosterInfo(i,j)
 assert(i==2)
 return j==1 and "Scout" or "Host"
end
local bg=B.background(opts,peer.net,"OnyBoard","Scout",function(n) return n end,
 function() return ch end,function() return ch>0 end)
local function advance(n)
 for i=1,n do tick=tick+1 bg() host.net:tick() end
end
local initial=posted
advance(19) assert(attempts==0)
advance(1) assert(attempts==1)
advance(40) assert(attempts==2 and peer.s.entries.Host and peer.net.last and posted==initial)
assert(B.networkStatus(3):find("In channel: 2   /   Upcoming: 3",1,true))
local oldInfo=GetChannelDisplayInfo
GetChannelDisplayInfo=nil
advance(6)
assert(not B.networkStatus(0):find("In channel") and B.networkStatus(0):find("Upcoming: 0"))
GetChannelDisplayInfo=oldInfo
ch=0 advance(9) assert(attempts==3)
B.sharing(false)
ch=0 advance(80) assert(attempts==3 and not next(peer.net.peers))
opts.noSync=true
B.sharing(true)
local sent=#packets
advance(130) assert(#packets==sent)
opts.noReconnect=true ch=0 advance(150) assert(attempts==4)
print("silent discovery, retries, reconnect and Stop PASS")

-- Recent community announcements are independent of personal alerts and plans.
local u,v,z=client("Uma"),client("Val"),client("Zoe")
local function add(node,raid,ago,id)
 return B.report(node.s,raid,now-ago,("%08x"):format(id))
end
assert(add(u,"Ony",1,1) and add(v,"Ony",4,2) and add(u,"BWL",1,3))
assert(not add(u,"Ony",1,1) and not add(u,"Ony",86400,4))
assert(not add(u,"BWL",-30,5) and not add(u,"Fake",12,6))
for i=1,25 do assert(add(u,"Ony",i*300,10+i)) end
local personal=#OnyBoardDB.history
exchange("Uma","Val")
local function verifyReports(node)
 local g=B.community(node.s,now)
 assert(#g==27,#g)
 assert(g[1].raid=="BWL" and g[2].count==2 and g[2].raid=="Ony")
end
verifyReports(u) verifyReports(v)
exchange("Val","Zoe")
verifyReports(z)
exchange("Zoe","Uma")
verifyReports(u)
assert(#OnyBoardDB.history==personal and not next(z.s.entries))
z.net:receive("Val","V 000 1-O"..now.."abababab")
assert(not z.s.reports.abababab)
local fresh={}
local one=B.account(fresh,"Test","Alliance","Uno",{})
B.witness(one,"Ony",now)
assert(#B.community(B.account(fresh,"Test","Alliance","Dos",{}),now)==1)
assert(#B.community(B.account(fresh,"Test","Horde","Dos",{}),now)==0)
assert(#B.community(B.account(fresh,"Other","Alliance","Dos",{}),now)==0)
assert(#B.community(one,now+86400)==0 and not next(one.reports))
u.on=false
run(1)
assert(not next(u.net.queue) and not next(u.net.peers))
print("history: pagination, bidirectional relay, deduplication, expiry, isolation, stop PASS")
local full,empty=client("Full"),client("Empty")
for i=1,405 do assert(add(full,"Ony",406-i,1000+i)) end
assert(not full.s.reports[("%08x"):format(1005)])
assert(B.merge(full.s,"Amy","Ony",now+600,now,true))
exchange("Full","Empty")
assert(empty.s.entries.Amy)
run(220)
local count=0
for id in pairs(empty.s.reports) do assert(full.s.reports[id]) count=count+1 end
assert(count==400,count)
print("400-report catch-up with concurrent schedule PASS")

-- Forever character names can contain spaces, including both peers and owners.
local april,lips,relay=client("April Lightborn"),client("Lips Mabroni"),client("Relay Tester")
local planned=now-now%60+1800
assert(B.merge(april.s,"April Lightborn","Ony",planned,now,true))
assert(B.merge(april.s,"April Lightborn","BWL",planned+600,now,true))
exchange("April Lightborn","Lips Mabroni")
assert(lips.net.peers["April Lightborn"] and april.net.peers["Lips Mabroni"])
assert(lips.net.last and lips.s.entries["April Lightborn"].stamp==planned)
assert(lips.s.entries["April Lightborn [BWL]"].stamp==planned+600)
exchange("Lips Mabroni","Relay Tester")
assert(relay.s.entries["April Lightborn"].stamp==planned)
now=now+1
assert(B.merge(april.s,"April Lightborn","Ony",0,now,true))
exchange("April Lightborn","Lips Mabroni")
exchange("Lips Mabroni","Relay Tester")
assert(not relay.s.entries["April Lightborn"] and relay.s.entries["April Lightborn [BWL]"])
local migrated=B.account({},"Realm","Alliance","New Character",{
 cancelled={["April Lightborn"]=now,["April Lightborn [BWL]"]=now}})
assert(migrated.cancelled["April Lightborn"]==now)
assert(migrated.cancelled["April Lightborn [BWL]"]==now)
for _,bad in ipairs({" Leading","Trailing ","Bad\tName","Bad\nName","Bad,Name","Bad;Name","Bad|Name","Bad[Name]","Name1",string.rep("A",49)}) do
 assert(not B.merge(april.s,bad,"Ony",planned,now,true),bad)
end
mainNet:stop()
chat("Lips Mabroni-Test","OnyBoard schedule sync requested [OB5 456789]")
assert(#mainNet.queue==1 and mainNet.queue[1].n=="Lips Mabroni")
chat("Lips Mabroni",B.encode({raid="Ony",stamp=planned,revision=now}))
assert(shared.entries["Lips Mabroni"].stamp==planned)
mainNet:discover("654321")
bus:OnEvent("CHAT_MSG_ADDON","OnyBoard5","H 654321","WHISPER","Lips Mabroni-Test")
assert(mainNet.peers["Lips Mabroni"])

-- Automatic roster discovery must accept the same names as manual discovery.
local rosterClient=client("Roster Tester")
local rosterPrefs={}
B.initPreferences(rosterPrefs)
C_ChatInfo.GetChannelRosterInfo=function(_,j) return j==1 and "Roster Tester" or "April Lightborn" end
local discover=B.background(rosterPrefs,rosterClient.net,"OnyBoard","Roster Tester",function(n) return n end,
 function() return 7 end,function() return true end)
for i=1,30 do tick=tick+1 discover() april.net:tick(false) end
assert(rosterClient.net.peers["April Lightborn"] and rosterClient.net.last)
print("Forever spaced names: manual discovery, addon replies, automatic discovery, plans, relay, cancellations, migration and invalid-name rejection PASS")

-- Channel numbers are assigned by WoW, not by elapsed startup time.
do
 local oldName,oldJoin,oldLeave=GetChannelName,C_ChatInfo.JoinTemporaryChannel,C_ChatInfo.LeaveChannelByName
 local slots,assigned,joins,leaves={},0,0,0
 local labels={"General","Trade","LocalDefense","LookingForGroup"}
 function GetChannelName(number)
  assert(type(number)=="number")
  if assigned==number then return assigned,"OnyBoard" end
  return slots[number] and number or 0,slots[number]
 end
 C_ChatInfo.JoinTemporaryChannel=function(name)
  assert(name=="OnyBoard")
  for i=1,4 do assert(slots[i]==labels[i]) end
  joins=joins+1
  assigned=1
  while slots[assigned] do assigned=assigned+1 end
  assert(assigned>=5)
 end
 C_ChatInfo.LeaveChannelByName=function(name)
  assert(name=="OnyBoard")
  leaves=leaves+1 assigned=0
 end
 local prefs={}
 B.initPreferences(prefs)
 local stopped,ticks=0,0
 local fake={peers={},stop=function() stopped=stopped+1 end,tick=function() ticks=ticks+1 end,status=function() return "Online" end,probe=noop}
 local guard=B.background(prefs,fake,"OnyBoard","Test Player",function(n) return n end,
  function() return assigned end,function() return B.channelAllowed(assigned) end)
 local function step(n) for i=1,n do tick=tick+1 guard() end end
 step(120)
 assert(joins==0 and B.networkStatus():find("Preserving normal chat",1,true))
 B.sharing(true) assert(joins==0)
 for i=1,3 do slots[i]=labels[i] end
 step(60) B.sharing(true) assert(joins==0) -- /4 is also protected.
 slots[4]=labels[4] step(1) assert(joins==1 and assigned==5)
 -- Losing /2 does not interrupt an existing safe connection on /5.
 slots[2]=nil step(3) assert(assigned==5 and leaves==0)
 assigned=0 step(120) assert(joins==1 and stopped>0)
 slots[2]=labels[2] step(1) assert(joins==2 and assigned==5)
 -- Restored memberships on any protected slot are released, never reordered.
 prefs.networkEnabled=false
 for slot=1,4 do
  assigned=slot slots[slot]=nil
  local before=leaves
  step(11) assert(leaves==before+1 and assigned==0)
  slots[slot]=labels[slot]
 end
 -- Safe existing channels are kept even above /9; no fixed /7-/9 gate.
 prefs.networkEnabled=true
 for _,slot in ipairs({5,6,7,8,9,10}) do
  local before=leaves
  assigned=slot step(2)
  assert(assigned==slot and leaves==before and B.networkStatus()=="Online")
 end
 assigned=0
 slots[5],slots[6]="Other channel A","Other channel B"
 B.sharing(true) assert(joins==3 and assigned==7)
 for i=1,4 do assert(slots[i]==labels[i]) end
 assert(slots[5]=="Other channel A" and slots[6]=="Other channel B")
 assigned=0
 local savedName=GetChannelName
 GetChannelName=nil step(30) B.sharing(true) assert(joins==3)
 GetChannelName=savedName
 combat=true B.sharing(true) step(25) assert(joins==3)
 combat=false step(1) assert(joins==4 and assigned==7)
 -- If leaving fails, traffic stays paused and retries are throttled.
 C_ChatInfo.LeaveChannelByName=function(name) assert(name=="OnyBoard") leaves=leaves+1 end
 assigned=2
 local beforeLeaves,beforeTicks=leaves,ticks
 step(30)
 assert(leaves-beforeLeaves<=3 and leaves>beforeLeaves and ticks==beforeTicks)
 assert(B.networkStatus():find("protect /1-/4",1,true))
 for i=1,4 do assert(slots[i]==labels[i]) end
 -- Closed API failures cannot trigger a join or alter another channel.
 assigned=0
 GetChannelName=function() error("unavailable") end
 B.sharing(true) step(30) assert(joins==4)
 GetChannelName,C_ChatInfo.JoinTemporaryChannel,C_ChatInfo.LeaveChannelByName=oldName,oldJoin,oldLeave
 print("channel /1-/4 protection: startup, manual Enable, reconnect, restored membership, safe /5+ connections, unrelated channels, combat and failed APIs PASS")
end
