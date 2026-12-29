local _, B = ...
function B.eligible(horde,count,active,raid)
 if raid=="BWL" then
  if count(horde and 19002 or 19003)>0 then return "Head in bags" end
  if active(horde and 7784 or 7782) then return "Follow-up quest active" end
  return
 end
 if count(horde and 18422 or 18423)>0 then return "Head in bags" end
 if active(horde and 7491 or 7496) then return "Follow-up quest active" end
end
function B.plan(clock,h,m,now)
 local a,b=clock:match("^(%d%d?):(%d%d)$")
 a,b=tonumber(a),tonumber(b)
 if not a or a>23 or b>59 then return end
 local diff=((a-h)*60+b-m)%1440
 if diff==0 then return end
 return {stamp=now-now%60+diff*60,clock=string.format("%02d:%02d",a,b),tomorrow=a*60+b<h*60+m}
end
function B.slot(name,raid)
 return raid=="BWL" and name.." [BWL]" or name
end
function B.encode(e)
 if e.raid then
  return ("%s at %s %s server [OB4 %d %d]"):format(e.raid,date("!%b %d",e.stamp+B.offset(GetServerTime())),B.time(e.stamp),e.stamp,e.revision)
 end
 return ("Ony at %s server [OB2 %d]"):format(e.clock,e.stamp)
end
function B.receive(db,name,msg,h,m,now)
 local raid,t,rev=msg:match("^(%a+) at .- server %[OB4 (%d+) (%d+)%]$")
 if raid=="Ony" or raid=="BWL" then
  t,rev=tonumber(t),tonumber(rev)
  if t<=now-60 or t>now+31*86400 or t%60~=0 or rev>now+30 or rev<now-31*86400 then return end
  local slot=B.slot(name,raid)
  if db[slot] and (db[slot].revision or 0)>=rev and not db[slot].cached then return end
  db[slot]={clock=B.time(t),stamp=t,revision=rev,raid=raid}
  return
 end
 if msg=="BWL cancelled [OB4]" then db[B.slot(name,"BWL")]=nil return end
 if msg=="Ony cancelled [OB1]" then db[name]=nil return end
 local clock,layer,t=msg:match("^Ony at (%d%d:%d%d) server, layer (%d%d?%d?) %[OB1 (%d+)%]$")
 if not t then clock,t=msg:match("^Ony at (%d%d:%d%d) server %[OB2 (%d+)%]$") end
 if not t then return end
 local e=B.plan(clock,h,m,now)
 if not e or e.stamp~=tonumber(t) then return end
 if db[name] and db[name].stamp==e.stamp then return end
 db[name]=e
end
function B.list(db,now,notify)
 local rows={}
 for name,e in pairs(db) do
  local left=math.ceil((e.stamp-now)/60)
  if left<0 or now-e.stamp>=60 then db[name]=nil
  else
   if notify and (left==15 or left==5 or left==1 or left==0) and left~=e.last then
    e.last=left
    notify(name,e,left)
   end
   rows[#rows+1]={name=name,event=e,left=left}
  end
 end
 table.sort(rows,function(a,b)
  if a.left==b.left then return a.name<b.name end
  return a.left<b.left
 end)
 return rows
end

-- One-hop replies only. Never forward secondhand entries or replace direct reports.
function B.share(db,me,target,prefix)
 local now=GetServerTime()
 local batch="CACHE "
 for _,row in ipairs(B.list(db.entries,now)) do
  local e=row.event
  local player=row.name:gsub(" %[BWL%]$","")
  if not e.cached and e.revision and player~=me and e.stamp>now then
   local part=("%s,%s,%d,%d;"):format(player,e.raid,e.stamp,e.revision)
   if #batch+#part>230 then break end
   batch=batch..part
  end
 end
 if #batch>6 then C_ChatInfo.SendAddonMessage(prefix,batch,"WHISPER",target) end
end
function B.cache(db,me,msg)
 local now=GetServerTime()
 for player,r,t,rev in msg:gmatch("([^,; %c|]+),(%a+),(%d+),(%d+);") do
  t,rev=tonumber(t),tonumber(rev)
  local key=B.slot(player,r)
  local old=db.entries[key]
  if (r=="Ony" or r=="BWL") and #player<=50 and player~=me and
    t>now and t<=now+31*86400 and t%60==0 and rev>now-31*86400 and rev<=now
    and rev>(db.cancelled[key] or 0) and (not old or (old.cached and old.revision<rev)) then
   db.entries[key]={stamp=t,clock=B.time(t),revision=rev,raid=r,cached=true}
  end
 end
end
