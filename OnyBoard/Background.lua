local _,B=...
B.intervals={3600,1800,900,600,300,180,60,30,10,0}
local defaults={[900]=true,[300]=true,[60]=true,[0]=true}
function B.initPreferences(db)
 if db.networkEnabled==nil then db.networkEnabled=true end
 db.reminders=db.reminders or {}
 for _,s in ipairs(B.intervals) do
  if db.reminders[s]==nil then db.reminders[s]=defaults[s] or false end
 end
end
function B.intervalName(s)
 if s==0 then return "Drop time" end
 if s<60 then return s.." sec" end
 return math.floor(s/60).." min"
end
-- Session-local state avoids changing another character's reminder choices.
function B.reminderClock(db,notify)
 local seen={}
 return function(now)
  for k,state in pairs(seen) do
   if not db.entries[k] or now-state.stamp>=60 then seen[k]=nil end
  end
  for k,e in pairs(db.entries) do
   local left=e.stamp-now
   local state=seen[k]
   if not state or state.stamp~=e.stamp then
    state={stamp=e.stamp,previous=left+1}
    seen[k]=state
   end
   -- At most one timely notification after a delayed tick.
   local due
   for _,s in ipairs(B.intervals) do
    if left<=s and state.previous>s and s-left<=4 and db.reminders[s] then due=s end
   end
   state.previous=math.min(state.previous,left)
   if due then notify(k,e,due) end
  end
 end
end

-- Read only the dedicated channel, without changing the selected chat pane.
local function roster(channel)
 local api=C_ChatInfo or {}
 local count=api.GetNumDisplayChannels or GetNumDisplayChannels
 local info=api.GetChannelDisplayInfo or GetChannelDisplayInfo
 if not (count and info) then return end
 for i=1,count() do
  local name,header,_,_,total=info(i)
  if not header and name and name:lower()==channel:lower() and type(total)=="number" and total>0 then
   return i,total
  end
 end
end
local function candidate(channel,me,key)
 local member=(C_ChatInfo or {}).GetChannelRosterInfo or GetChannelRosterInfo
 if not member then return end
 local i,total=roster(channel)
 if total and total>1 then
   local start=math.random(total)
   for j=0,math.min(total,8)-1 do
    local n=key(member(i,(start+j-1)%total+1))
    if n~=me and B.validName(n) then return n end
   end
 end
end

function B.background(db,net,channel,me,key,id,active)
 -- PLAYER_LOGIN can precede a long loading screen. Give WoW time to
 -- restore its channels after the first world entry, including on reload.
 local readyAt=GetTime()+20
 local nextJoin,delay,wasJoined,attempted=readyAt,10,false,false
 if CreateFrame then
  local startup=CreateFrame("Frame")
  startup:RegisterEvent("PLAYER_ENTERING_WORLD")
  startup:SetScript("OnEvent",function(self)
   self:UnregisterEvent("PLAYER_ENTERING_WORLD")
   readyAt=GetTime()+20
   nextJoin=math.max(nextJoin,readyAt)
  end)
 end
 local nextProbe=0
 -- A timer cannot reserve a channel number. Never request a join while /1
 -- is vacant, even from Enable or a reconnect. Do not join/reorder General.
 local function firstSlotReady()
  if type(GetChannelName)~="function" then return false end
  local ok,number,name=pcall(GetChannelName,1)
  if not ok then return false end
  if issecretvalue and (issecretvalue(number) or issecretvalue(name)) then return false end
  return number==1 and type(name)=="string" and name~="" and name:lower()~=channel:lower()
 end
 local nextLeave=0
 local function releaseFirstSlot()
  if id()~=1 then return false end
  net:stop()
  wasJoined,attempted=false,true
  local now=GetTime()
  nextJoin=math.max(readyAt,now+5)
  -- WoW can restore old channel membership without an addon join request.
  -- Release only our own channel and throttle retries if leaving fails.
  if now>=nextLeave and not InCombatLockdown() then
   nextLeave=now+10
   local fn=(C_ChatInfo or {}).LeaveChannelByName or LeaveChannelByName
   if fn then pcall(fn,channel) end
  end
  return true
 end
 local function join()
  if not firstSlotReady() then return end
  local api=C_ChatInfo or {}
  local fn=api.JoinTemporaryChannel or JoinTemporaryChannel or api.JoinPermanentChannel or JoinPermanentChannel
  if fn then pcall(fn,channel,nil,nil,false) end
  attempted=true
  nextJoin=GetTime()+delay
  delay=math.min(delay*2,300)
 end
 function B.sharing(on)
  db.networkEnabled=on
  net:stop()
  wasJoined,attempted,delay,nextProbe=false,false,10,0
  if releaseFirstSlot() then return end
  if on and id()==0 and not InCombatLockdown() then join() end
 end
 local nextCount,members=0
 function B.networkStatus(summary)
  if id()==1 then return "Paused: OnyBoard is /1. Restore General first." end
  if not db.networkEnabled then return "Local only" end
  if id()==0 then
   nextCount,members=0,nil
   if not firstSlotReady() then return "Waiting for /1. Join General first, then Enable." end
   if (attempted and not db.noReconnect) or (not attempted and not db.noJoin) then
    return "Retry in "..math.max(0,math.ceil(nextJoin-GetTime())).."s"
   end
   return "Offline  /  Check sharing settings in /onyb"
  end
  if not active() then return "Peer sync unavailable" end
  if summary then
   if GetTime()>=nextCount then
    local ok,_,total=pcall(roster,channel)
    members=ok and total or nil
    nextCount=GetTime()+5
   end
   return net:status().."\n"..(members and ("In channel: "..members.."   /   ") or "").."Upcoming: "..summary
  end
  return net:status()
 end
 return function()
  if releaseFirstSlot() then return end
  if not db.networkEnabled then return end
  local now=GetTime()
  if id()==0 then
   if wasJoined then
    net:stop()
    wasJoined,attempted,nextJoin=false,true,math.max(readyAt,now+5)
   end
   if now>=nextJoin and not InCombatLockdown() and
     ((not attempted and not db.noJoin) or (attempted and not db.noReconnect)) then join() end
   return
  end
  if not wasJoined then
   wasJoined,delay,nextProbe=true,10,now+math.random(4,10)
  end
  if not active() then return end
  if not db.noSync and now>=nextProbe and not next(net.peers) and
    (not net.window or net.window.untilTime<now) then
   nextProbe=now+math.random(60,120)
   local ok,n=pcall(candidate,channel,me,key)
   if ok and n then net:probe(n) end
  end
  net:tick(not db.noSync)
 end
end
