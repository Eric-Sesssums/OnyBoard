local _,B=...
-- Each detection gets one random report ID. Relays preserve it across hops.
local limit=400
function B.expireReports(s,now)
 s.reports=s.reports or {}
 for id,e in pairs(s.reports) do
  if e.time<=now-86400 or e.time>now+5 then s.reports[id]=nil end
 end
end
function B.report(s,r,t,id)
 local now=GetServerTime()
 if (r~="Ony" and r~="BWL") or type(t)~="number" or t%1~=0 or t<=now-86400 or t>now+5
   or type(id)~="string" or #id~=8 or not id:match("^[a-f0-9]+$") then return false end
 if s.reports[id] then return false end
 local count,oldest=0,nil
 for k,e in pairs(s.reports) do
  count=count+1
  if not oldest or e.time<s.reports[oldest].time or (e.time==s.reports[oldest].time and k<oldest) then oldest=k end
 end
 if count>=limit then
  local floor=s.reports[oldest].time
  if t<floor or (t==floor and id<oldest) then return false end
  s.reports[oldest]=nil
 end
 s.reports[id]={raid=r,time=t}
 return true
end
function B.witness(s,r,t)
 local id=("%04x%04x"):format(math.random(0,65535),math.random(0,65535))
 return B.report(s,r,t,id)
end
local function sorted(s,now)
 B.expireReports(s,now)
 local rows={}
 for id,e in pairs(s.reports) do rows[#rows+1]={time=e.time,raid=e.raid,id=id} end
 table.sort(rows,function(a,b)
  if a.time==b.time then return a.id>b.id end
  return a.time>b.time
 end)
 return rows
end
function B.community(s,now)
 local groups,last={},{}
 for _,e in ipairs(sorted(s,now)) do
  local g=last[e.raid]
  if not g or g.time-e.time>=90 then
   g={time=e.time,raid=e.raid,count=0}
   groups[#groups+1]=g
   last[e.raid]=g
  end
  g.count=g.count+1
 end
 return groups
end

-- One optional stream in each direction per accepted schedule query.
-- Acknowledgements pace continuation pages through the existing send queue.
function B.historyStream(s,enqueue)
 local sessions={}
 local function send(n,x)
  local part={}
  for i=x.sent+1,math.min(x.sent+10,#x.rows) do
   local e=x.rows[i]
   part[#part+1]=(e.raid=="Ony" and "O" or "B")..e.time..e.id
   x.sent=i
  end
  if #part==0 then return end
  x.page=x.page+1
  enqueue(n,"V "..x.tag.." "..x.page..(x.sent<#x.rows and "+" or "-")..table.concat(part))
 end
 local stream={}
 function stream:start(n,tag)
  local key=n..":"..tag
  if sessions[key] then return end
  local x={tag=tag,rows=sorted(s,GetServerTime()),sent=0,page=0,received=0,expires=GetTime()+45}
  sessions[key]=x
  send(n,x)
 end
 function stream:receive(n,op,tag,body)
  local x=sessions[n..":"..tag]
  if not x or x.expires<GetTime() then return end
  if op=="A" then
   if body==tostring(x.page) and x.sent<#x.rows then
    x.expires=GetTime()+45
    send(n,x)
   end
   return
  end
  local page,more,data=body:match("^(%d%d?)([+-])(.+)$")
  if not page or tonumber(page)~=x.received+1 or x.received>=40 or #data%19~=0 or #data>190 then return end
  for i=1,#data,19 do
   local flag,stamp,id=data:sub(i,i+18):match("^([OB])(%d%d%d%d%d%d%d%d%d%d)(%x%x%x%x%x%x%x%x)$")
   if flag then B.report(s,flag=="O" and "Ony" or "BWL",tonumber(stamp),id) end
  end
  x.expires=GetTime()+45
  x.received=x.received+1
  if more=="+" and x.received<40 then enqueue(n,"A "..tag.." "..page)
  else x.received=40 end
 end
 function stream:clean(now)
  for k,v in pairs(sessions) do if not now or v.expires<now then sessions[k]=nil end end
 end
 return stream
end
