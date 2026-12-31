local _,B=...
-- Never enumerate auras. Only consume readable additions supplied by WoW.
local function hidden(value)
 return issecretvalue and issecretvalue(value)
end
local function addedCry(unit,update)
 if hidden(unit) or unit~="player" or hidden(update) or type(update)~="table" then return false end
 local full=update.isFullUpdate
 if hidden(full) or full then return false end
 local added=update.addedAuras
 if hidden(added) or type(added)~="table" then return false end
 for _,a in ipairs(added) do
  if not hidden(a) and type(a)=="table" then
   local id=a.spellId
   if not hidden(id) and (id==22888 or id==355363) then return true end
  end
 end
 return false
end
function B.signal(db,now,kind,raid)
 local history=db.history
 local last=history[1]
 if last and now-last.time<90 and (not raid or not last.raid or raid==last.raid) then
  if last[kind] then return end
 else
  local h,m=GetGameTime()
  local near=false
  for _,e in pairs(db.entries) do if math.abs(e.stamp-now)<=60 then near=true end end
  last={time=now,clock=("%02d:%02d"):format(h,m),near=near}
  table.insert(history,1,last)
  history[21]=nil
 end
 if raid then last.raid=raid end
 last[kind]=true
 if kind=="buff" then return "Rallying Cry received!" end
 if not last.buff then return (raid or "Ony").." announced! Buff likely soon." end
end
function B.trend(history,now)
 local gaps={}
 for i=1,#history-1 do
  local a,b=history[i],history[i+1]
  if now-b.time>7200 then break end
  if a.yell and b.yell and a.raid~="BWL" and b.raid~="BWL" then gaps[#gaps+1]=a.time-b.time end
 end
 if #gaps<3 then return "Trend needs 4 recent Ony calls" end
 table.sort(gaps)
 local mid=(gaps[math.ceil(#gaps/2)]+gaps[math.floor(#gaps/2)+1])/2
 local last
 for _,e in ipairs(history) do if e.yell and e.raid~="BWL" then last=e break end end
 local remaining=math.ceil((last.time+mid-now)/60)
 local s=("Typical gap %.0fm"):format(mid/60)
 if remaining<=0 then return s.."   /   Next unknown" end
 return s.."   /   Rough estimate ~"..remaining.."m"
end
function B.watch(db,horde,alert,draw,shared)
 local w=CreateFrame("Frame")
 local quiet=GetTime()+4
 for _,ev in ipairs({"UNIT_AURA","PLAYER_ENTERING_WORLD","CHAT_MSG_MONSTER_YELL"}) do
  if ev=="UNIT_AURA" then w:RegisterUnitEvent(ev,"player") else w:RegisterEvent(ev) end
 end
 w:SetScript("OnEvent",function(_,ev,msg,npc)
  local kind,raid
  if ev=="PLAYER_ENTERING_WORLD" then quiet=GetTime()+4 return end
  if ev=="UNIT_AURA" then
   if GetTime()<=quiet or InCombatLockdown() then return end
   local ok,received=pcall(addedCry,msg,npc)
   if not ok or not received then return end
   kind="buff"
  elseif ev=="CHAT_MSG_MONSTER_YELL" and not hidden(msg) and not hidden(npc)
     and type(msg)=="string" and type(npc)=="string" then
   local speaker=npc:lower()
   if msg:lower():find("nefarian",1,true) and (speaker:find("runthak",1,true) or speaker:find("field marshal",1,true) or speaker:find("saurfang",1,true) or speaker:find("mattingly",1,true)) then
    kind,raid="yell","BWL"
   elseif (not horde and speaker:find("mattingly",1,true)) or
     (msg:lower():find("onyxia",1,true) and (speaker:find("saurfang",1,true))) then
    kind,raid="yell","Ony"
   end
  end
  if kind then
   local prior=db.history[1]
   local seen=prior and prior.yell
   local message=B.signal(db,GetServerTime(),kind,raid)
   if shared and raid and db.networkEnabled and (prior~=db.history[1] or not seen) then
    B.witness(shared,raid,GetServerTime())
   end
   if message then
    if B.refreshWidgets then B.refreshWidgets() end
    if db.history[1].near or not db.noUnplanned then alert(message) end
    draw()
   end
  end
 end)
 return w
end
