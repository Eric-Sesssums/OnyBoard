local _,B=...
local function aura()
 for i=1,80 do
  local name,expires,id
  if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then
   local a=C_UnitAuras.GetAuraDataByIndex("player",i,"HELPFUL")
   if not a then break end
   name,expires,id=a.name,a.expirationTime,a.spellId
  elseif UnitBuff then
   local n,_,_,_,_,exp,_,_,_,spell=UnitBuff("player",i)
   if not n then break end
   name,expires,id=n,exp,spell
  else break end
  if id==22888 or id==355363 or name=="Rallying Cry of the Dragonslayer" then return expires or 1 end
 end
 return 0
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
 if #gaps<3 then return "Trend needs 4 recent Ony announcements" end
 table.sort(gaps)
 local mid=(gaps[math.ceil(#gaps/2)]+gaps[math.floor(#gaps/2)+1])/2
 local last
 for _,e in ipairs(history) do if e.yell and e.raid~="BWL" then last=e break end end
 local remaining=math.ceil((last.time+mid-now)/60)
 local s=("Typical gap %.0fm"):format(mid/60)
 if remaining<=0 then return s.."   /   Next unknown" end
 return s.."   /   Rough estimate ~"..remaining.."m"
end
function B.watch(db,horde,alert,draw)
 local w=CreateFrame("Frame")
 local previous=aura()
 local quiet=GetTime()+4
 for _,ev in ipairs({"UNIT_AURA","PLAYER_ENTERING_WORLD","CHAT_MSG_MONSTER_YELL"}) do
  if ev=="UNIT_AURA" then w:RegisterUnitEvent(ev,"player") else w:RegisterEvent(ev) end
 end
 w:SetScript("OnEvent",function(_,ev,msg,npc)
  local kind,raid
  if ev=="PLAYER_ENTERING_WORLD" then previous=aura() quiet=GetTime()+4 return end
  if ev=="UNIT_AURA" then
   local current=aura()
   if GetTime()>quiet and current>previous+0.5 then kind="buff" end
   previous=current
  elseif msg and npc then
   local speaker=npc:lower()
   if msg:lower():find("nefarian",1,true) and (speaker:find("runthak",1,true) or speaker:find("field marshal",1,true) or speaker:find("saurfang",1,true) or speaker:find("mattingly",1,true)) then
    kind,raid="yell","BWL"
   elseif (not horde and speaker:find("mattingly",1,true)) or
     (msg:lower():find("onyxia",1,true) and (speaker:find("saurfang",1,true))) then
    kind,raid="yell","Ony"
   end
  end
  if kind then
   local message=B.signal(db,GetServerTime(),kind,raid)
   if message then alert(message) draw() end
  end
 end)
 return w
end
