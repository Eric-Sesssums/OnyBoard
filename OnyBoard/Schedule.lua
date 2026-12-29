local _,B=...
-- Calendar days use a UTC-formatted synthetic clock aligned to the realm.
local function offset(now)
 local h,m=GetGameTime()
 local delta=h*60+m-math.floor(now/60)%1440
 local cal=C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime and C_DateAndTime.GetCurrentCalendarTime()
 if cal then
  for i=-1,1 do
   local t=date("!*t",now+delta*60+i*86400)
   if t.day==cal.monthDay and t.month==cal.month then return delta*60+i*86400 end
  end
 end
 return ((delta+720)%1440-720)*60
end
B.offset=offset
function B.realm(t) return date("!*t",t+offset(GetServerTime())) end
function B.day(t)
 local now=GetServerTime()
 local off=offset(now)
 local days=math.floor((t+off)/86400)-math.floor((now+off)/86400)
 if days==0 then return "Today" elseif days==1 then return "Tomorrow" end
 return date("!%a %d",t+off)
end
function B.clock(h,m)
 return ("%d:%02d %s"):format((h+11)%12+1,m,h<12 and "AM" or "PM")
end
function B.time(t)
 local dt=B.realm(t)
 return B.clock(dt.hour,dt.min)
end
function B.createPlanner(db,can,entry,open,submit,connected)
 local raid="Ony"
 local function eligible() return can(raid) end
 local function scheduled() return entry(raid) end
 local function boss() return raid=="BWL" and "Nefarian" or "Onyxia" end
 local function panel(name,w,h)
  local p=CreateFrame("Frame",name,UIParent,"BackdropTemplate")
  p:SetSize(w,h)
  p:SetPoint("CENTER")
  p:SetFrameStrata("FULLSCREEN_DIALOG")
  p:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8",edgeFile="Interface/Tooltips/UI-Tooltip-Border",edgeSize=16})
  p:SetBackdropColor(.08,.045,.035,.99)
  p:SetBackdropBorderColor(1,.73,.34,1)
  p:EnableMouse(true)
  p:Hide()
  table.insert(UISpecialFrames,name)
  return p
 end
 local function text(p,x,y,value,font)
  local t=p:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
  t:SetPoint("TOPLEFT",x,-y)
  t:SetText(value)
  return t
 end
 local function button(p,x,y,w,value,fn)
  local b=CreateFrame("Button",nil,p,"UIPanelButtonTemplate")
  b:SetSize(w,26)
  b:SetPoint("TOPLEFT",x,-y)
  b:SetText(value)
  b:SetScript("OnClick",fn)
  return b
 end
 local prompt=panel("OnyBoardHeadPrompt",403,144)
 local title=text(prompt,20,20,"Head of Onyxia detected","GameFontNormalLarge")
 local question=text(prompt,20,54,"When are you planning to drop the Ony buff?")
 text(prompt,20,76,"Only Post drop shares your plan.","GameFontDisableSmall")
 local p=panel("OnyBoardPlanner",568,428)
 local heading=text(p,20,18,"Schedule an Onyxia drop","GameFontNormalLarge")
 local server=text(p,300,21,"")
 local month=text(p,90,63,"","GameFontNormal")
 local footer=text(p,21,321,"","GameFontNormal")
 local info=text(p,21,348,"","GameFontHighlightSmall")
 local demoPrompt=false
 local anchor,selected,minutes,view,refresh,preview
 local cells={}
 local wheels={}
 local function setTime(stamp)
  local t=stamp+offset(GetServerTime())
  selected=math.floor(t/86400)
  minutes=math.floor(t/60)%1440
  view=selected-date("!*t",t).day+1
 end
 local function quick(n) setTime(GetServerTime()+n*60) refresh() end
 local function move(n)
  if n<0 then view=view-date("!*t",(view-1)*86400).day
  else view=view+32-date("!*t",(view+32)*86400).day+1 end
  refresh()
 end
 local prev=button(p,19,55,37,"<",function() move(-1) end)
 local nxt=button(p,258,55,37,">",function() move(1) end)
 for i,s in ipairs({"Su","Mo","Tu","We","Th","Fr","Sa"}) do text(p,29+(i-1)*40,92,s,"GameFontNormalSmall") end
 for i=1,42 do
  cells[i]=button(p,18+(i-1)%7*40,109+math.floor((i-1)/7)*27,38,"",function(self)
   selected=self.day refresh()
  end)
 end
 for i,n in ipairs({0,1,7}) do
  button(p,18+(i-1)*94,280,91,({"Today","Tomorrow","+7 days"})[i],function()
   selected=anchor+n
   view=selected-date("!*t",selected*86400).day+1
   refresh()
  end)
 end
 text(p,335,62,"Drop time (server)","GameFontNormal")
 for i,step in ipairs({60,1}) do
  local x=326+(i-1)*78
  local function adjust(delta)
   if step==60 then minutes=(minutes+delta*60)%1440
   else minutes=minutes-minutes%60+(minutes+delta)%60 end
   refresh()
  end
  button(p,x,100,70,"+",function() adjust(1) end)
  local w=button(p,x,131,70,"",function() adjust(1) end)
  w:SetHeight(44)
  w:EnableMouseWheel(true)
  w:SetScript("OnMouseWheel",function(_,delta) adjust(delta) end)
  wheels[i]=w
  button(p,x,181,70,"-",function() adjust(-1) end)
 end
 local am=button(p,480,140,66,"",function() minutes=(minutes+720)%1440 refresh() end)
 text(p,326,220,"Scroll over the hour or minute.","GameFontDisableSmall")
 text(p,326,245,"Click AM / PM to switch.","GameFontNormalSmall")
 button(p,326,280,105,"+5 min",function() quick(5) end)
 button(p,438,280,106,"+15 min",function() quick(15) end)
 button(p,315,381,99,"Back",function() p:Hide() open() end)
 local function target()
  return selected*86400+minutes*60-offset(GetServerTime())
 end
 local post=button(p,419,381,128,"Post drop",function()
  refresh()
  local t=target()
  if preview or not connected() or not eligible() or t<=GetServerTime() or selected>anchor+30 then return end
  p:Hide()
  open()
  submit({stamp=t,clock=B.time(t),raid=raid})
 end)
 refresh=function()
  local now=GetServerTime()
  local off=offset(now)
  anchor=math.floor((now+off)/86400)
  local first=date("!*t",view*86400)
  server:SetText(date("!%a %b %d   ",now+off)..B.time(now).." server")
  month:SetText(date("!%B %Y",view*86400))
  prev:SetEnabled(view>anchor)
  nxt:SetEnabled(date("!*t",(anchor+30)*86400).month~=first.month or date("!*t",(anchor+30)*86400).year~=first.year)
  for i,c in ipairs(cells) do
   local day=view+i-first.wday
   c.day=day
   local dt=date("!*t",day*86400)
   c:SetShown(dt.month==first.month)
   c:SetEnabled(day>=anchor and day<=anchor+30)
   c:SetText(day==selected and ("|cff77ffad["..dt.day.."]|r") or tostring(dt.day))
  end
  local h=math.floor(minutes/60)
  wheels[1]:SetText(("%02d"):format((h+11)%12+1))
  wheels[2]:SetText(("%02d"):format(minutes%60))
  am:SetText(h<12 and "AM" or "PM")
  am:Show()

  local t=target()
  local valid=t>now and selected<=anchor+30
  footer:SetText(date("!%a, %b %d, %Y   ",t+off)..B.time(t).." server    /    "..date("%a %I:%M %p local",t))
  info:SetText(preview and "Preview only. No messages will be sent." or not connected() and "Click Back, then Enable sharing before posting." or not valid and "Choose a future time within 30 days." or scheduled() and "Posting replaces your existing plan." or "Check your selected date and time before posting.")
  post:SetEnabled(not preview and connected() and valid and eligible()~=nil)
 end
 local function show(test,which)
  raid=which or raid
  heading:SetText("Schedule "..boss().."  /  "..raid)
  preview=test
  prompt:Hide()
  local e=scheduled()
  setTime(e and e.stamp or GetServerTime()+900)
  refresh()
  p:Show()
  p:Raise()
 end
 button(prompt,20,101,203,"Choose date and time",function() show(demoPrompt) end)
 button(prompt,232,101,150,"Decide later",function() prompt:Hide() end)

 local seen=db.headPrompts or {}
 db.headPrompts=seen
 local absent={}
 local function check()
  if p:IsShown() then refresh() end
  if InCombatLockdown() and prompt:IsShown() and not demoPrompt then prompt:Hide() seen[raid]=nil end
  for _,r in ipairs({"Ony","BWL"}) do
   if not can(r) then
    absent[r]=absent[r] or GetTime()
    if GetTime()-absent[r]>10 then seen[r]=nil end
   else absent[r]=nil end
  end
  if prompt:IsShown() and not demoPrompt and (not eligible() or scheduled()) then prompt:Hide() end
  if prompt:IsShown() or p:IsShown() or InCombatLockdown() then return end
  for _,r in ipairs({"Ony","BWL"}) do
   if can(r) and not entry(r) and not seen[r] then
    demoPrompt=false
    raid=r
    seen[r]=true
    title:SetText(eligible()=="Head in bags" and ("Head of "..boss().." detected") or boss().." turn-in ready")
    question:SetText("When will you drop the "..boss().." buff?")
    prompt:Show()
    prompt:Raise()
    return
   end
  end
 end
 C_Timer.NewTicker(5,check)
 local function simulate(which)
  if prompt:IsShown() and not demoPrompt then return end
  p:Hide()
  raid=which
  demoPrompt=true
  title:SetText("Preview: Head of "..boss())
  question:SetText("When will you drop the "..boss().." buff?")
  prompt:Show()
  prompt:Raise()
 end
 return show,check,simulate
end
