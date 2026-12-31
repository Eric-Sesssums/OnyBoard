local _,B=...
local art="Interface/AddOns/OnyBoard/Emblem"
local function panel(name,width,height)
 local p=CreateFrame("Frame",name,UIParent,"BackdropTemplate")
 p:SetSize(width,height)
 p:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8",edgeFile="Interface/Tooltips/UI-Tooltip-Border",edgeSize=14})
 p:SetBackdropColor(.065,.027,.018,.96)
 p:SetBackdropBorderColor(1,.72,.31,1)
 p:SetClampedToScreen(true)
 p:EnableMouse(true)
 p:Hide()
 return p
end
local function label(parent,x,y,font)
 local t=parent:CreateFontString(nil,"OVERLAY",font)
 t:SetPoint("TOPLEFT",x,-y)
 return t
end
local function duration(s)
 if s<=0 then return "Due now" end
 if s>=86400 then return ("%dd %dh"):format(math.floor(s/86400),math.floor(s/3600)%24) end
 if s>=3600 then return ("%dh %02dm"):format(math.floor(s/3600),math.floor(s/60)%60) end
 return ("%02d:%02d"):format(math.floor(s/60),s%60)
end
function B.startWidgets(db,board,draw)
 local pin=CreateFrame("Button","OnyBoardMinimapButton",Minimap)
 pin:SetSize(32,32)
 pin:SetFrameStrata("MEDIUM")
 pin:SetFrameLevel(Minimap:GetFrameLevel()+8)
 pin:EnableMouse(true)
 pin:RegisterForClicks("LeftButtonUp","RightButtonUp")
 pin:RegisterForDrag("LeftButton")
 local halo=pin:CreateTexture(nil,"BACKGROUND")
 halo:SetTexture("Interface/Minimap/UI-Minimap-ZoomButton-Highlight")
 halo:SetBlendMode("ADD")
 halo:SetVertexColor(1,.55,.08)
 halo:SetSize(42,42)
 halo:SetPoint("CENTER")
 local logo=pin:CreateTexture(nil,"ARTWORK")
 logo:SetTexture(art)
 logo:SetSize(22,22)
 logo:SetPoint("CENTER",1,0)
 -- Clip only this copy of the emblem. The timer uses the original texture.
 if pin.CreateMaskTexture and logo.AddMaskTexture then
  local mask=pin:CreateMaskTexture()
  mask:SetTexture("Interface/CharacterFrame/TempPortraitAlphaMask","CLAMPTOBLACKADDITIVE","CLAMPTOBLACKADDITIVE")
  mask:SetAllPoints(logo)
  logo:AddMaskTexture(mask)
 else
  logo:SetSize(15,15)
 end
 local rim=pin:CreateTexture(nil,"OVERLAY")
 rim:SetTexture("Interface/Minimap/MiniMap-TrackingBorder")
 rim:SetSize(53,53)
 rim:SetPoint("TOPLEFT",0,0)
 pin:SetHighlightTexture("Interface/Minimap/UI-Minimap-ZoomButton-Highlight")
 local width,height,shape
 local function position()
  local angle=db.angle or 2.45
  width,height=Minimap:GetWidth(),Minimap:GetHeight()
  shape=GetMinimapShape and GetMinimapShape() or "ROUND"
  local x,y=math.cos(angle),math.sin(angle)
  if shape=="SQUARE" then
   local extent=math.max(math.abs(x),math.abs(y))
   x,y=x/extent,y/extent
  end
  pin:ClearAllPoints()
  pin:SetPoint("CENTER",Minimap,"CENTER",x*width/2,y*height/2)
 end
 position()
 pin:SetShown(not db.hidePin)
 pin:SetScript("OnDragStart",function(self)
  GameTooltip:Hide()
  self:SetScript("OnUpdate",function()
   local x,y=GetCursorPosition()
   local a,b=Minimap:GetCenter()
   local scale=Minimap:GetEffectiveScale()
   if a and b then
    local dx,dy=x/scale-a,y/scale-b
    if dx*dx+dy*dy>1 and width>0 and height>0 then
     dx,dy=dx/width,dy/height
     local angle=math.acos(math.max(-1,math.min(1,dx/math.sqrt(dx*dx+dy*dy))))
     db.angle=dy<0 and -angle or angle
     position()
    end
   end
  end)
 end)
 local function stopDrag(self) self:SetScript("OnUpdate",nil) end
 pin:SetScript("OnDragStop",stopDrag)
 pin:SetScript("OnHide",stopDrag)

 local bar=panel("OnyBoardCountdown",282,58)
 bar:SetMovable(true)
 bar:RegisterForDrag("LeftButton")
 local function place()
  bar:ClearAllPoints()
  bar:SetPoint("CENTER",UIParent,"CENTER",db.timerX or 0,db.timerY or 185)
 end
 place()
 bar:SetScript("OnDragStart",function(self) if not db.lockTimer then self:StartMoving() end end)
 bar:SetScript("OnDragStop",function(self)
  self:StopMovingOrSizing()
  local x,y=self:GetCenter()
  local a,b=UIParent:GetCenter()
  if x and a then db.timerX,db.timerY=x-a,y-b end
  place()
 end)
 local small=bar:CreateTexture(nil,"ARTWORK")
 small:SetTexture(art)
 small:SetSize(34,34)
 small:SetPoint("LEFT",11,0)
 local top=label(bar,54,11,"GameFontNormalLarge")
 local sub=label(bar,54,33,"GameFontHighlightSmall")
 sub:SetWidth(180)
 sub:SetJustifyH("LEFT")
 sub:SetWordWrap(false)
 local settings=panel("OnyBoardOptions",510,471)
 settings:SetPoint("CENTER")
 settings:SetFrameStrata("DIALOG")
 table.insert(UISpecialFrames,"OnyBoardOptions")
 label(settings,18,15,"GameFontNormalLarge"):SetText("OnyBoard settings")
 local preview=0
 local dismissedYell,dismissedPlan,currentYell,currentPlan
 local function dismiss()
  if currentYell then dismissedYell=currentYell end
  if currentPlan then dismissedPlan=currentPlan end
  preview=0
  bar:Hide()
 end
 local close=CreateFrame("Button","OnyBoardDismiss",bar,"UIPanelCloseButton")
 close:SetSize(29,29)
 close:SetPoint("TOPRIGHT",-3,-3)
 close:SetScript("OnClick",dismiss)
 bar:SetScript("OnMouseUp",function(_,key)
  if key=="RightButton" then dismiss() end
 end)
 local buttons={}
 local function option(y,key,title,fn,x)
  local b=CreateFrame("Button",nil,settings,"UIPanelButtonTemplate")
  b:SetSize(230,25)
  b:SetPoint("TOPLEFT",x or 18,-y)
  b:SetText(title)
  if key then buttons[key]={b,title} end
  b:SetScript("OnClick",function()
   if key then db[key]=not db[key] end
   if fn then fn() end
   B.refreshWidgets()
   draw()
  end)
 end
 local function reset()
  db.timerX,db.timerY,db.angle=nil,nil,nil
  db.hidePin,db.hideTimer,db.lockTimer=false,false,false
  pin:Show()
  position()
  place()
 end
 local function demo()
  preview=GetServerTime()+60
  db.hideTimer=false
  settings:Hide()
  board:Hide()
 end
 local function heading(x,y,title)
  label(settings,x,y,"GameFontNormal"):SetText(title)
 end
 heading(18,46,"Notifications")
 option(65,"mute","Alerts")
 option(94,"noSound","Sound")
 option(123,"noChat","Chat reminders")
 option(152,"noScreen","On-screen messages")
 option(181,"noUnplanned","Unscheduled alerts")
 heading(18,220,"Display")
 option(240,"hidePin","Minimap button",function() pin:SetShown(not db.hidePin) end)
 option(269,"hideTimer","Countdown")
 option(298,"lockTimer","Allow moving timer")
 option(337,nil,"Preview for 60 seconds",demo)
 option(366,nil,"Reset positions",reset)
 heading(262,46,"Countdown reminders")
 local checks={}
 for i,seconds in ipairs(B.intervals) do
  local s=seconds
  local b=CreateFrame("CheckButton",nil,settings,"UICheckButtonTemplate")
  local x=262+(i-1)%2*118
  local y=63+math.floor((i-1)/2)*29
  b:SetSize(26,26)
  b:SetPoint("TOPLEFT",x,-y)
  label(settings,x+28,y+7,"GameFontHighlight"):SetText(B.intervalName(s))
  b:SetScript("OnClick",function(self) db.reminders[s]=not not self:GetChecked() end)
  checks[s]=b
 end
 heading(262,220,"OnyBoard channel")
 local share=CreateFrame("Button",nil,settings,"UIPanelButtonTemplate")
 share:SetSize(230,25)
 share:SetPoint("TOPLEFT",262,-240)
 share:SetScript("OnClick",function()
  B.sharing(not db.networkEnabled)
  B.refreshWidgets()
  draw()
 end)
 option(269,"noJoin","Join on login",nil,262)
 option(298,"noReconnect","Auto reconnect",nil,262)
 option(327,"noSync","Auto sync",nil,262)
 local notices=CreateFrame("CheckButton",nil,settings,"UICheckButtonTemplate")
 notices:SetSize(26,26)
 notices:SetPoint("TOPLEFT",262,-355)
 label(settings,290,362,"GameFontHighlight"):SetText("Show join/leave notices")
 notices:SetScript("OnClick",function(self) db.showRosterNotices=not not self:GetChecked() end)
 local info=label(settings,264,386,"GameFontHighlightSmall")
 info:SetWidth(225)
 info:SetJustifyH("LEFT")
 option(426,nil,"Close",function() settings:Hide() end,140)
 local function options()
  settings:SetShown(not settings:IsShown())
  if settings:IsShown() then settings:Raise() end
 end
 pin:SetScript("OnClick",function(_,mouse)
  if mouse=="RightButton" then options() B.refreshWidgets() else settings:Hide() SlashCmdList.ONYBOARD("") end
 end)
 local function tooltip(row,now)
  GameTooltip:SetOwner(pin,"ANCHOR_LEFT")
  GameTooltip:SetText("OnyBoard",1,.78,.28)
  if row then
   GameTooltip:AddLine("Next: "..B.day(row.event.stamp).." "..B.time(row.event.stamp).." server   "..duration(row.event.stamp-now),1,1,1)
   GameTooltip:AddLine("Player: "..row.name,1,.8,.45)
  else GameTooltip:AddLine("No planned drops",1,1,1) end
  local seen
  for _,e in ipairs(db.history) do if e.buff then seen=e break end end
  GameTooltip:AddLine(seen and ("Last Rallying Cry: "..B.time(seen.time).." ("..math.floor((now-seen.time)/60).."m ago)") or "No buff recorded yet",.5,1,.75)
  GameTooltip:AddLine("Left: board   Right: settings   Drag: move",.85,.85,.85)
  GameTooltip:Show()
 end
 function B.refreshWidgets()
  if width~=Minimap:GetWidth() or height~=Minimap:GetHeight() or
     shape~=(GetMinimapShape and GetMinimapShape() or "ROUND") then position() end
  local now=GetServerTime()
  local best
  for name,e in pairs(db.entries) do
   if e.stamp>now-5 and (not best or e.stamp<best.event.stamp or (e.stamp==best.event.stamp and name<best.name)) then
    best={name=name,event=e}
   end
  end
  local last=db.history[1]
  local incoming=not db.mute and not db.noScreen and last and (last.near or not db.noUnplanned) and last.yell and not last.buff and now>=last.time and now-last.time<5 and dismissedYell~=last
  currentYell=nil
  currentPlan=nil
  local left=best and best.event.stamp-now
  local glow=incoming or (left and left<=300)
  halo:SetShown(not not glow)
  if glow then halo:SetAlpha(now%2==0 and 1 or .56) end
  local show=false
  if incoming then
   currentYell=last
   top:SetText((last.raid or "Ony").." announced")
   sub:SetText("Local yell  /  Buff likely soon")
   show=true
  elseif left and left<=900 and dismissedPlan~=best.event then
   currentPlan=best.event
   top:SetText((best.event.raid or "Ony").."   "..duration(left))
   sub:SetText(B.time(best.event.stamp).." server  /  "..best.name)
   show=true
  elseif preview>now then
   top:SetText("Preview   "..duration(preview-now))
   sub:SetText("Local only  /  Drag to move")
   show=true
  end
  bar:SetShown(show and not db.hideTimer)
  if pin:IsShown() and GameTooltip:IsOwned(pin) then tooltip(best,now) end
  if settings:IsShown() then
   for s,b in pairs(checks) do b:SetChecked(db.reminders[s]) end
   notices:SetChecked(not not db.showRosterNotices)
   share:SetText(db.networkEnabled and "Peer sharing: On" or "Peer sharing: Off")
   info:SetText(B.networkStatus())
   for k,item in pairs(buttons) do item[1]:SetText(item[2]..(db[k] and ": Off" or ": On")) end
  end
 end
 pin:SetScript("OnEnter",function() GameTooltip:SetOwner(pin,"ANCHOR_LEFT") B.refreshWidgets() end)
 pin:SetScript("OnLeave",function() if GameTooltip:IsOwned(pin) then GameTooltip:Hide() end end)
 function B.widgetCommand(cmd)
  if cmd=="dismiss" then dismiss() return true
  elseif cmd=="settings" then options()
  elseif cmd=="minimap" then db.hidePin=not db.hidePin pin:SetShown(not db.hidePin)
  elseif cmd=="preview" then demo()
  elseif cmd=="reset" then reset()
  else return false end
  B.refreshWidgets()
  return true
 end
 B.refreshWidgets()
 C_Timer.NewTicker(1,B.refreshWidgets)
end
