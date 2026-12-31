local _,B=...
local function size(t)
 local n=0
 for _ in pairs(t) do n=n+1 end
 return n
end
local ttl=31*86400
local function valid(n)
 return type(n)=="string" and #n>0 and #n<=48 and not n:find("[%c%s%p%d]")
end
local function owner(key) return (key:gsub(" %[BWL%]$","")) end
local function revision(s,key)
 return math.max(s.cancelled[key] or 0,s.entries[key] and s.entries[key].revision or 0)
end
local function prune(s,now)
 B.expireReports(s,now)
 for k,v in pairs(s.cancelled) do if now-v>ttl then s.cancelled[k]=nil end end
 for k,e in pairs(s.entries) do if e.stamp<=now-60 then s.entries[k]=nil end end
end
-- Each owner has one independent slot per boss. A cancellation wins ties.
function B.merge(s,n,r,t,v,direct)
 local now=GetServerTime()
 if not valid(n) or (r~="Ony" and r~="BWL") or not v or not t or
  v<now-ttl or v>now+5 or v%1~=0 or (t~=0 and
  (t%60~=0 or t<=now-60 or t>v+ttl)) then return false end
 if not direct and s.mine[n] then return false end
 local k=B.slot(n,r)
 local old=s.entries[k]
 local newest=revision(s,k)
 if newest>v or (newest==v and (s.cancelled[k] or 0)>=v) then return false end
 if t~=0 and newest==v and old and not (direct and old.cached) then return false end
 if newest==0 and not direct and size(s.entries)+size(s.cancelled)>=400 then return false end
 if t==0 then
  s.entries[k]=nil
  s.cancelled[k]=v
 else
  s.cancelled[k]=nil
  s.entries[k]={stamp=t,raid=r,revision=v,cached=not direct,
    last=old and old.stamp==t and old.last or nil}
 end
 return true
end
B.cleanup=prune
function B.account(account,realm,faction,me,db)
 local key=realm..":"..faction
 local s=account[key] or {entries={},cancelled={},mine={}}
 account[key]=s
 prune(s,GetServerTime())
 s.mine[me]=true
 for _,r in ipairs({"Ony","BWL"}) do
  local k=B.slot(me,r)
  if s.entries[k] and s.entries[k].cached then s.entries[k]=nil end
 end
 for k,v in pairs(db.cancelled or {}) do
  B.merge(s,owner(k),k:find(" ",1,true) and "BWL" or "Ony",0,v,true)
 end
 for k,e in pairs(db.entries or {}) do
  B.merge(s,owner(k),e.raid or "Ony",e.stamp,e.revision or math.min(GetServerTime(),e.stamp),not e.cached)
 end
 -- Leave only preferences, prompts and local sightings in character saves.
 db.entries=nil
 db.cancelled=nil
 return s
end

-- Short, scoped inventory offers. Only requested newer records are transferred.
local function records(s)
 local a={}
 local function add(k,v,t)
  local n=owner(k)
  if valid(n) then
   local id=(n==k and "O" or "B")..n
   a[#a+1]={summary=id..","..v..","..(t==0 and "X" or "P")..";",stamp=t,rev=v,id=id}
  end
 end
 for k,e in pairs(s.entries) do if e.stamp>GetServerTime() then add(k,e.revision,e.stamp) end end
 for k,v in pairs(s.cancelled) do add(k,v,0) end
 table.sort(a,function(x,y) if x.rev==y.rev then return x.id<y.id end return x.rev>y.rev end)
 return a
end
local function unpackPage(str)
 local rows={}
 for flag,n,v,mode in str:gmatch("([OB])([^,;]+),(%d+),([XP]);") do
  if valid(n) and #v<=11 then
   rows[#rows+1]={n=n,r=flag=="O" and "Ony" or "BWL",v=tonumber(v),mode=mode}
  end
 end
 return rows
end
function B.network(s,me,active,transport)
 local net={peers={},pending={},offers={},pages={},queue={},nextPoll=0,last=nil}
 local invited={}
 local lock,offerAt,burst,serial=0,0,0,0
 local function remember(n)
  if net.peers[n] or size(net.peers)<64 then net.peers[n]=GetTime() end
 end
 local function enqueue(n,msg,delay)
  local history=msg:match("^[VA] ")
  if not active() or #net.queue>=(history and 5 or 8) or #msg>232 then return end
  local now=GetTime()
  local index=#net.queue+1
  -- Reserve space and give plan traffic priority over history transfers.
  if not history then
   while index>1 and net.queue[index-1].history do index=index-1 end
  end
  table.insert(net.queue,index,{n=n,msg=msg,at=now+(delay or 0),expires=now+18,history=history})
 end
 local stream=B.historyStream(s,enqueue)
 function net:stop()
  stream:clean()
  self.peers,self.pending,self.offers,self.queue,self.pages={},{},{},{},{}
  self.last=nil
  invited={}
  self.window=nil
  self.nextPoll=0
 end
 function net:discover(tag)
  self.window={tag=tag,untilTime=GetTime()+14,chosen=false}
 end
 function net:probe(n)
  if not active() or not valid(n) or n==me then return end
  local tag=tostring(math.random(100000,999999))
  self:discover(tag)
  self.window.target=n
  enqueue(n,"P "..tag)
 end
 function net:answer(n,tag,population)
  local now=GetTime()
  if not active() or not valid(n) or n==me or now<offerAt or #tag>10 then return end
  offerAt=now+20
  -- Sample on crowded channels. An offer contains no schedule data.
  if population and population>8 and math.random()>8/population then return end
  invited[n]=now+45
  enqueue(n,"H "..tag,math.random(1,6))
 end
 function net:poll(n)
  local now=GetTime()
  if not active() or not self.peers[n] or self.pending[n] or now<lock then return end
  lock=now+15
  serial=(serial+1)%1000
  local token=tostring(math.floor(now)%100000*1000+serial)
  self.pending[n]={tag=token,expires=now+40}
  self.nextPoll=now+math.random(300,600)
  enqueue(n,"Q "..token.." "..(self.pages[n] or 1))
  return true
 end
 function net:choose()
  local list={}
  for n in pairs(self.peers) do list[#list+1]=n end
  if #list>0 then return self:poll(list[math.random(#list)]) end
 end
 function net:receive(n,msg)
  if not active() or n==me or not valid(n) or type(msg)~="string" or #msg>232 then return end
  local op,tag,body=msg:match("^([PHQIRDVA]) (%d+)%s?(.*)$")
  if not tag or #tag>10 then return end
  local now=GetTime()
  if op=="P" then
   if body=="" then self:answer(n,tag,1) end
   return
  end
  if op=="H" then
   local w=self.window
   if w and (not w.target or w.target==n) and w.tag==tag and w.untilTime>=now then
    remember(n)
    if not w.chosen then w.chosen=self:poll(n) end
   end
   return
  end
  if not self.peers[n] and not (op=="Q" and (invited[n] or 0)>now) then return end
  if op=="V" or op=="A" then stream:receive(n,op,tag,body) return end
  if op=="Q" then
   if now<burst or not body:match("^%d%d?%d?%d?$") then return end
   burst=now+8
   if self.nextPoll<=now then self.nextPoll=now+math.random(300,600) end
   local a=records(s)
   local j=tonumber(body)
   if j<1 or j>#a then j=1 end
   local page,parts={}, ""
   while a[j] and #parts+#a[j].summary<=196 and #page<8 do
    parts=parts..a[j].summary
    page[#page+1]=a[j]
    j=j+1
   end
   self.offers[n]={tag=tag,rows=page,expires=now+35}
   enqueue(n,"I "..tag.." "..(a[j] and j or 1).." "..parts)
   stream:start(n,tag)
  elseif op=="R" then
   local o=self.offers[n]
   if not o or o.tag~=tag or o.expires<now or not body:match("^[1-8]+$") or #body>8 then return end
   self.offers[n]=nil
   local answer=""
   for i,row in ipairs(o.rows) do
    if body:find(tostring(i),1,true) then answer=answer..i..","..row.stamp..";" end
   end
   enqueue(n,"D "..tag.." "..answer)
  else
   local p=self.pending[n]
   if not p or p.tag~=tag or now>p.expires then return end
   if op=="I" and not p.rows then
    local nextPage,str=body:match("^(%d+) (.*)$")
    if not nextPage or #nextPage>4 then return end
    p.rows=unpackPage(str)
    stream:start(n,tag)
    p.page=tonumber(nextPage)
    local ids=""
    for i,row in ipairs(p.rows) do
     local k=B.slot(row.n,row.r)
     local v=revision(s,k)
     if not s.mine[row.n] and row.v<=GetServerTime()+5 and row.v>=GetServerTime()-ttl and
      (row.v>v or (row.v==v and row.mode=="X" and s.entries[k])) then
      row.need=true
      ids=ids..i
     end
    end
    if ids~="" then enqueue(n,"R "..tag.." "..ids) return end
   elseif op=="D" and p.rows then
    for i,t in body:gmatch("([1-8]),(%d+);") do
     local row=p.rows[tonumber(i)]
     if row and row.need and #t<=11 and ((t=="0")==(row.mode=="X")) then
      B.merge(s,row.n,row.r,tonumber(t),row.v,row.n==n)
      row.need=false
     end
    end
   else return end
   self.pages[n]=p.page
   self.pending[n]=nil
   self.last=now
  end
  remember(n)
 end
 local nextPacket=0
 function net:tick(auto)
  if not active() then self:stop() return end
  local now=GetTime()
  stream:clean(now)
  for n,t in pairs(invited) do if t<now then invited[n]=nil end end
  for n,t in pairs(self.peers) do
   if now-t>1200 or (self.pending[n] and self.pending[n].expires<now) then
    self.peers[n],self.pending[n],self.pages[n]=nil,nil,nil
   end
  end
  for n,o in pairs(self.offers) do if o.expires<now then self.offers[n]=nil end end
  if auto~=false and now>=self.nextPoll and (not self.window or now>self.window.untilTime) then self:choose() end
  if now<nextPacket then return end
  for i,item in ipairs(self.queue) do
   if item.at<=now then
    table.remove(self.queue,i)
    if now<=item.expires then
     nextPacket=now+2
     transport(item.n,item.msg)
    end
    break
   end
  end
 end
 function net:status()
  local now=GetTime()
  local last=self.last and math.floor((now-self.last)/60).."m ago" or "none"
  return ("|cff67df9bOnline|r   /   Peers %d   /   Sync %s"):format(size(self.peers),last)
 end
 return net
end
