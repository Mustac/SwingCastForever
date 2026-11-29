-- Swing & Cast Forever: the settings window (/scf), the right-click on the unlocked bar, and its page in
-- Options > AddOns. Its own frames; the only Blizzard window it opens is the colour picker, on a click.
-- Halo look: dark panel, bronze edge, real tabs, a live preview of the bar, sliders, colour swatches.
local ADDON, ns = ...
local S = ns.S

local W, H = 470, 600
local ROWW = W - 56
local win, rows, tabs
local page = "shows"
local BRONZE = { 0.82, 0.68, 0.45 }
local WHITE = "Interface\\Buttons\\WHITE8X8"

---------------------------------------------------------------------------
-- what each page holds
---------------------------------------------------------------------------
local function namedColours(defText)
  local items = { { "__def", defText or "As it comes" } }
  for _, n in ipairs(S.COLOR_ORDER) do items[#items + 1] = { n, n:sub(1, 1):upper() .. n:sub(2) } end
  return items
end
local function listOf(t)
  local items = {}
  for _, x in ipairs(t) do items[#items + 1] = { x[1], x[2] } end
  return items
end
local PAGES = {
  { "shows", "Shows" }, { "look", "Look" }, { "colours", "Colours" }, { "text", "Text" }, { "icons", "Icons" }, { "place", "Placing" },
}
local function build(pg)
  local L = {}
  local function head(t) L[#L + 1] = { kind = "head", text = t } end
  local function tick(label, key, tip) L[#L + 1] = { kind = "tick", label = label, key = key, tip = tip } end
  local function cyc(label, key, items, tip) L[#L + 1] = { kind = "cyc", label = label, key = key, items = items, tip = tip } end
  local function num(label, key, lo, hi, step, tip) L[#L + 1] = { kind = "num", label = label, key = key, min = lo, max = hi, step = step or 1, tip = tip } end
  local function col(label, key, defText, tip) L[#L + 1] = { kind = "col", label = label, key = key, items = namedColours(defText), tip = tip } end
  if pg == "shows" then
    head("On the bar")
    tick("On", "on", "Off: the bar is gone, Blizzard's cast bar and swing timer come back.")
    tick("Casts and channels", "casts")
    tick("Wand and ranged shots", "shots", "The wait for your next shot, from the game's real shot.")
    tick("Melee swings", "melee", "The wait for your next swing, from the game's real swing (it follows your weapon).")
    cyc("It shows", "show", { { "act", "While I cast or attack" }, { "combat", "All the time in combat" }, { "always", "Always" } },
      "When nothing is going on: gone, or the empty bar.")
    tick("Flash when a cast goes off", "castFlash", "Full and a quick white flash when it went off; red \"Interrupted\" when it didn't.")
    head("Extras")
    tick("Colour a queued swing", "queueCol", "Heroic Strike, Cleave, Maul or Raptor Strike waiting for your next swing: the swing turns the Queued swing colour until it lands.")
    tick("Latency on casts", "latency", "A red zone at the end of a cast: that part is your lag, so you can start the next cast there.")
    tick("GCD spark", "gcd", "A spark runs along the bar during the global cooldown.")
    tick("Off-hand swing line", "offHand", "With two weapons: a thin line along the bottom for your off-hand swing.")
    head("Blizzard's")
    tick("Hide Blizzard's cast bar", "hideCast", "While this bar shows casts. It comes back while the game's Edit Mode is open.")
    tick("Turn off the game's swing timer", "hideSwing", "The game's own swing timer bars (Options, Advanced). Turned back on when you untick this.")
  elseif pg == "look" then
    head("Ready-made style")
    L[#L + 1] = { kind = "preset", label = "Style", key = "preset", items = {},
      tip = "The whole look in one go: fill, shine, edge, pattern and shading. Your colours, size and words stay as they are. Change any part after: it shows \"Your own mix\"." }
    head("Size")
    num("Width", "w", 60, 800, 2)
    num("Height", "h", 6, 60, 1)
    head("Fill and edge")
    cyc("Fill", "tex", listOf(S.TEXTURES))
    cyc("Shine", "shine", listOf(S.SHINES), "A light over the filled part: gloss, glass, a top light, a chrome band ...")
    num("Shine strength %", "shineA", 0, 100, 5)
    cyc("Edge", "edge", listOf(S.EDGES), "Bronze bevel is the Halo look. Neon glows in the bar's own colour.")
    col("Edge colour", "edgeC", "Style's own", "For the bevel, lines, rounded, gold frame and glow.")
    num("Glow / shadow size (px)", "glowPx", 2, 24, 1, "For Soft shadow, Line and shadow, Glow and Neon.")
    cyc("Pattern in the fill", "ov", listOf(S.PATTERNS))
    num("Pattern strength %", "ovA", 0, 100, 5)
    cyc("Pattern is", "ovMode", { { "light", "Light" }, { "dark", "Dark" } })
    head("Shading")
    tick("Inner shadow", "shadow", "The soft dark edges of the game's own bars.")
    num("Shadow strength %", "shA", 0, 200, 10)
    num("Shadow size (px)", "shPx", 1, 30, 1)
    num("Left-to-right shade %", "sideA", 0, 100, 5)
    head("Background")
    col("Background", "bgC", "Black")
    num("Background strength %", "bgA", 0, 100, 5, "0: see-through.")
  elseif pg == "colours" then
    head("By kind")
    col("Cast", "colCast", "Amber")
    col("Channel", "colChannel", "Sky")
    col("Shot", "colShot", "Orange")
    col("Melee", "colMelee", "Crimson")
    col("Queued swing", "colQueue", "Gold")
    col("Off-hand line", "colOff", "Silver")
    col("Latency zone", "colLag", "Red")
    head("By spell")
    tick("Casts in their spell's colour", "spellCol", "Heals green, fire orange, frost blue, arcane pink, shadow purple, nature green, holy gold. Spells it doesn't know keep the Cast colour.")
    if S.Get("spellCol") then
      for _, t in ipairs(S.SCHOOLS) do col(t[2], "colS_" .. t[1], "As it comes") end
    end
  elseif pg == "text" then
    head("Words on the bar")
    cyc("Spell name", "name", { { "center", "In the middle" }, { "left", "Left" }, { "right", "Right" }, { "none", "Off" } })
    tick("Time left", "time")
    cyc("Font", "font", listOf(S.FONTS))
    cyc("Style", "fontStyle", listOf(S.STYLES))
    num("Font size", "textSize", 6, 30, 1)
    head("Icon")
    cyc("Spell icon", "icon", { { "inL", "Inside, left" }, { "inR", "Inside, right" }, { "outL", "Outside, left" }, { "outR", "Outside, right" }, { "off", "Off" } })
  elseif pg == "icons" then
    head("Icons for swings and shots")
    local m, r = S.WeaponKinds()
    local names = {}
    for _, k in ipairs(S.ICON_KINDS) do names[k[1]] = k[2] end
    L[#L + 1] = { kind = "note", label = "You hold now: " .. names[m] .. (r and (", " .. names[r]) or ""),
      tip = "It picks the icon by what you have equipped, and changes when you swap weapons." }
    for _, k in ipairs(S.ICON_KINDS) do
      L[#L + 1] = { kind = "icon", label = k[2], key = "icon_" .. k[1], ik = k[1],
        tip = "< > : Swing & Cast's own icon, your weapon's icon, or none. Click the icon or ... to pick any icon of the game." }
    end
    head("Where it shows")
    L[#L + 1] = { kind = "note", label = "Same place as the spell icon (Text tab, Spell icon)." }
  elseif pg == "place" then
    head("Grid")
    tick("Show the grid while unlocked", "gridShow", "Lines over the whole screen while you drag the bar; the middle lines are gold.")
    tick("Snap to the grid", "gridSnap", "The bar's middle lands on a grid point when you let go. Hold Shift to place it freely.")
    num("Grid size (px)", "gridSize", 8, 64, 4)
    head("Where")
    num("Left / right", "x", -1200, 1200, 1, "From the middle of the screen. Shift: 5 times as much.")
    num("Up / down", "y", -800, 800, 1, "From the middle of the screen. Shift: 5 times as much.")
  end
  return L
end

---------------------------------------------------------------------------
-- small pieces
---------------------------------------------------------------------------
local function bevel(f, edge, bg)
  if not f.SetBackdrop then return end
  f:SetBackdrop({ bgFile = WHITE, edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = edge or 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  local b = bg or { 0.05, 0.05, 0.06, 0.92 }
  f:SetBackdropColor(b[1], b[2], b[3], b[4])
  f:SetBackdropBorderColor(BRONZE[1], BRONZE[2], BRONZE[3], 1)
end
local function smallButton(parent, text, w, h)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w or 22, h or 20)
  b:SetText(text)
  return b
end
local function changedLight() S.Apply() if S.UpdatePreview then S.UpdatePreview() end end
local function changed() S.Apply() if win and win:IsShown() then S.FillPage() end end
local ICON_MODES = { { nil, "Swing & Cast" }, { "weapon", "Your weapon" }, { "none", "None" } }
local function iconMode(v)
  if v == nil then return 1 end
  if v == "weapon" then return 2 end
  if v == "none" then return 3 end
  return 0
end
local function valueText(r)
  if r.kind == "icon" then
    local i = iconMode(S.DB()[r.key])
    return i == 0 and "Picked icon" or ICON_MODES[i][2]
  end
  if r.kind == "preset" then
    local now = S.PresetNow()
    for _, p in ipairs(S.PRESETS) do if p[1] == now then return p[2] end end
    return "Your own mix"
  end
  local v = S.Get(r.key)
  if r.kind == "num" then return tostring(v) end
  if r.kind == "col" then
    if v == nil then return r.items[1][2] end
    if type(v) == "string" and v:match("^#") then return "Own colour" end
  end
  for _, it in ipairs(r.items) do if it[1] == v then return it[2] end end
  if r.key == "icon" and (v == nil or v == false) then return "Off" end
  return tostring(v)
end
local function colourOf(r)
  local c = S.ColorKey(S.Get(r.key))
  if c then return c end
  local def = r.items[1][2]:lower()
  if S.COLORS[def] then return S.COLORS[def] end
  if r.key:find("^colS_") then return S.SchoolColour(r.key:sub(6)) end
  return { 0, 0, 0 }
end
local function step(r, dir)
  if r.kind == "icon" then
    local i = iconMode(S.DB()[r.key])
    if i == 0 then i = dir > 0 and 0 or 2 end
    i = (i - 1 + dir) % #ICON_MODES + 1
    S.DB()[r.key] = ICON_MODES[i][1]
  elseif r.kind == "preset" then
    local now, at = S.PresetNow(), 0
    for i, p in ipairs(S.PRESETS) do if p[1] == now then at = i end end
    if at == 0 and dir < 0 then at = 1 end
    at = (at - 1 + dir) % #S.PRESETS + 1
    S.ApplyPreset(S.PRESETS[at][1])
  elseif r.kind == "num" then
    local by = r.step * (IsShiftKeyDown() and 5 or 1)
    local v = math.max(r.min, math.min(r.max, (S.Get(r.key) or r.min) + dir * by))
    S.Set(r.key, v)
  else
    local v = S.Get(r.key)
    if r.kind == "col" and v == nil then v = "__def" end
    if r.key == "icon" and (v == nil or v == false) then v = "off" end
    local at = 1
    for i, it in ipairs(r.items) do if it[1] == v then at = i end end
    at = (at - 1 + dir) % #r.items + 1
    local nv = r.items[at][1]
    if nv == "__def" then S.DB()[r.key] = nil
    elseif r.key == "icon" and nv == "off" then S.DB()[r.key] = false
    else S.Set(r.key, nv) end
  end
  changed()
end
local function pickColour(key)
  local c = S.ColorKey(S.Get(key)) or { 1, 1, 1 }
  local function save()
    local r, g, b = ColorPickerFrame:GetColorRGB()
    S.DB()[key] = ("#%02x%02x%02x"):format(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
    changed()
  end
  local old = S.DB()[key]
  local function cancel() S.DB()[key] = old changed() end
  if ColorPickerFrame and ColorPickerFrame.SetupColorPickerAndShow then
    ColorPickerFrame:SetupColorPickerAndShow({ r = c[1], g = c[2], b = c[3], hasOpacity = false, swatchFunc = save, cancelFunc = cancel })
  elseif ColorPickerFrame then
    ColorPickerFrame.func, ColorPickerFrame.cancelFunc, ColorPickerFrame.hasOpacity = save, cancel, false
    ColorPickerFrame:SetColorRGB(c[1], c[2], c[3])
    ColorPickerFrame:Show()
  end
end

---------------------------------------------------------------------------
-- a row: one of head / tick / cycle / slider / colour
---------------------------------------------------------------------------
local function newRow()
  local r = CreateFrame("Frame", nil, win.content)
  r:SetSize(ROWW, 26)
  r.hl = r:CreateTexture(nil, "BACKGROUND")
  r.hl:SetAllPoints()
  r.hl:SetColorTexture(1, 0.85, 0.5, 0.06)
  r.hl:Hide()
  r.label = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  r.label:SetPoint("LEFT", 6, 0)
  r.label:SetJustifyH("LEFT")
  -- section head: gold words and a thin bronze line
  r.head = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  r.head:SetPoint("BOTTOMLEFT", 2, 7)
  r.rule = r:CreateTexture(nil, "ARTWORK")
  r.rule:SetHeight(1)
  r.rule:SetPoint("BOTTOMLEFT", 0, 3)
  r.rule:SetPoint("BOTTOMRIGHT", 0, 3)
  r.rule:SetColorTexture(BRONZE[1], BRONZE[2], BRONZE[3], 0.45)
  -- tick box on the left, the words after it; the whole row clicks it
  r.check = CreateFrame("CheckButton", nil, r, "UICheckButtonTemplate")
  r.check:SetSize(24, 24)
  r.check:SetPoint("LEFT", 0, 0)
  -- < value >
  r.next = smallButton(r, ">")
  r.value = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  r.value:SetWidth(118)
  r.prev = smallButton(r, "<")
  -- colour swatch and the picker button
  r.pick = smallButton(r, "...", 28)
  r.swatchBox = CreateFrame("Button", nil, r, BackdropTemplateMixin and "BackdropTemplate" or nil)
  r.swatchBox:SetSize(18, 18)
  if r.swatchBox.SetBackdrop then
    r.swatchBox:SetBackdrop({ edgeFile = WHITE, edgeSize = 1 })
    r.swatchBox:SetBackdropBorderColor(BRONZE[1], BRONZE[2], BRONZE[3], 0.9)
  end
  r.swatch = r.swatchBox:CreateTexture(nil, "ARTWORK")
  r.swatch:SetPoint("TOPLEFT", 2, -2)
  r.swatch:SetPoint("BOTTOMRIGHT", -2, 2)
  -- slider with the value next to it (< > for single steps)
  r.slider = CreateFrame("Slider", nil, r, BackdropTemplateMixin and "BackdropTemplate" or nil)
  r.slider:SetOrientation("HORIZONTAL")
  r.slider:SetSize(120, 14)
  r.slider:SetHitRectInsets(0, 0, -6, -6)
  if r.slider.SetBackdrop then
    r.slider:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1, insets = { left = 1, right = 1, top = 1, bottom = 1 } })
    r.slider:SetBackdropColor(0, 0, 0, 0.6)
    r.slider:SetBackdropBorderColor(BRONZE[1], BRONZE[2], BRONZE[3], 0.6)
  end
  r.slider:SetThumbTexture(WHITE)
  local th = r.slider:GetThumbTexture()
  if th then th:SetSize(8, 14) th:SetVertexColor(BRONZE[1], BRONZE[2], BRONZE[3], 1) end
  if r.slider.SetObeyStepOnDrag then pcall(r.slider.SetObeyStepOnDrag, r.slider, true) end
  r.numText = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  r.numText:SetWidth(40)
  r.numText:SetJustifyH("CENTER")
  r:EnableMouse(true)
  r:SetScript("OnEnter", function(self)
    if self.def and self.def.kind ~= "head" then self.hl:Show() end
    if self.tip then GameTooltip:SetOwner(self, "ANCHOR_RIGHT") GameTooltip:SetText(self.tip, 1, 1, 1, 1, true) GameTooltip:Show() end
  end)
  r:SetScript("OnLeave", function(self) self.hl:Hide() GameTooltip:Hide() end)
  r:SetScript("OnMouseUp", function(self)
    if self.def and self.def.kind == "tick" then self.check:SetChecked(not self.check:GetChecked())
      local fn = self.check:GetScript("OnClick")
      if fn then fn(self.check) end
    end
  end)
  return r
end
local PARTS = { "label", "head", "rule", "check", "prev", "next", "value", "pick", "swatchBox", "slider", "numText" }
local function fillRow(row, r)
  row.def, row.tip = r, r.tip
  for _, k in ipairs(PARTS) do row[k]:Hide() end
  if r.kind == "head" then
    row:SetHeight(32)
    row.head:SetText(r.text) row.head:Show() row.rule:Show()
    return 32
  end
  row:SetHeight(26)
  row.label:SetText(r.label) row.label:Show()
  row.label:ClearAllPoints()
  row.label:SetPoint("LEFT", r.kind == "tick" and 28 or 6, 0)
  if r.kind == "note" then
    if row.label.SetTextColor then row.label:SetTextColor(0.75, 0.72, 0.65) end
    return 26
  end
  if row.label.SetTextColor then row.label:SetTextColor(1, 1, 1) end
  if r.kind == "tick" then
    row.check:SetChecked(S.Get(r.key) and true or false)
    row.check:SetScript("OnClick", function(self)
      if self:GetChecked() then S.Set(r.key, true) else S.Set(r.key, false) end
      changed()
    end)
    row.check:Show()
    return 26
  end
  row.prev:SetScript("OnClick", function() step(r, -1) end)
  row.next:SetScript("OnClick", function() step(r, 1) end)
  row.next:ClearAllPoints()
  row.prev:ClearAllPoints()
  row.value:ClearAllPoints()
  if r.kind == "num" then
    row.next:SetPoint("RIGHT", -2, 0)
    row.numText:ClearAllPoints()
    row.numText:SetPoint("RIGHT", row.next, "LEFT", -2, 0)
    row.numText:SetText(tostring(S.Get(r.key)))
    row.prev:SetPoint("RIGHT", row.numText, "LEFT", -2, 0)
    row.slider:ClearAllPoints()
    row.slider:SetPoint("RIGHT", row.prev, "LEFT", -8, 0)
    row.slider.filling = true
    row.slider:SetMinMaxValues(r.min, r.max)
    row.slider:SetValueStep(r.step)
    row.slider:SetValue(S.Get(r.key) or r.min)
    row.slider.filling = nil
    row.slider:SetScript("OnValueChanged", function(self, v)
      if self.filling or type(v) ~= "number" then return end
      v = math.max(r.min, math.min(r.max, math.floor((v - r.min) / r.step + 0.5) * r.step + r.min))
      if v == S.Get(r.key) then return end
      S.Set(r.key, v)
      row.numText:SetText(tostring(v))
      changedLight()
    end)
    row.slider:Show() row.numText:Show() row.prev:Show() row.next:Show()
    return 26
  end
  -- cycle, colour or icon
  if r.kind == "col" or r.kind == "icon" then
    row.pick:ClearAllPoints()
    row.pick:SetPoint("RIGHT", -2, 0)
    row.pick:SetScript("OnClick", function() if r.kind == "icon" then S.OpenIconPicker(r) else pickColour(r.key) end end)
    row.pick:Show()
    row.next:SetPoint("RIGHT", row.pick, "LEFT", -2, 0)
  else
    row.next:SetPoint("RIGHT", -2, 0)
  end
  row.value:SetPoint("RIGHT", row.next, "LEFT", -4, 0)
  row.value:SetText(valueText(r))
  row.prev:SetPoint("RIGHT", row.value, "LEFT", -4, 0)
  row.prev:Show() row.next:Show() row.value:Show()
  if r.kind == "icon" then
    local ic = S.KindIcon(r.ik)
    row.swatch:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    if ic then row.swatch:SetTexture(ic) else row.swatch:SetColorTexture(0, 0, 0, 0.6) end
    row.swatchBox:SetSize(22, 22)
    row.swatchBox:ClearAllPoints()
    row.swatchBox:SetPoint("RIGHT", row.prev, "LEFT", -6, 0)
    row.swatchBox:SetScript("OnClick", function() S.OpenIconPicker(r) end)
    row.swatchBox:Show()
  elseif r.kind == "col" then
    local c = colourOf(r)
    row.swatch:SetTexCoord(0, 1, 0, 1)
    row.swatchBox:SetSize(18, 18)
    row.swatch:SetColorTexture(c[1], c[2], c[3], 1)
    row.swatchBox:ClearAllPoints()
    row.swatchBox:SetPoint("RIGHT", row.prev, "LEFT", -6, 0)
    row.swatchBox:SetScript("OnClick", function() pickColour(r.key) end)
    row.swatchBox:Show()
  end
  return 26
end
function S.FillPage()
  local list = build(page)
  local y = -2
  for i, r in ipairs(list) do
    local row = rows[i] or newRow()
    rows[i] = row
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", win.content, "TOPLEFT", 0, y)
    y = y - fillRow(row, r)
    row:Show()
  end
  for i = #list + 1, #rows do rows[i]:Hide() end
  win.content:SetHeight(-y + 6)
  win.contentH = -y + 6
  for _, t in ipairs(tabs) do t:SetOn(t.key == page) end
  win.lock:SetText(S.unlocked and "Lock" or "Unlock")
  win.grid:SetText(S.gridOn and "Hide grid" or "Show grid")
  S.UpdatePreview()
end

---------------------------------------------------------------------------
-- the live preview: your bar as it looks, running a cast, a channel, a shot, a swing and a queued swing
---------------------------------------------------------------------------
local SAMPLES = {
  { "cast", "Frostbolt", 135846 }, { "channel", "Arcane Missiles", 136096 }, { "shot", "Shoot", 135474 },
  { "melee", "Melee" }, { "queue", "Heroic Strike", 132282 },
}
local function sampleColour(kind, name)
  if kind == "cast" or kind == "channel" then return S.CastColour(kind, name) end
  return S.KindColour(kind)
end
function S.UpdatePreview()
  if not win or not win.prev then return end
  local p = win.prev
  S.Layout(p)
  local w = S.Get("w")
  local room = W - 60
  local outs = S.IconPos() == "outL" or S.IconPos() == "outR"
  local need = w + (outs and S.Get("h") + 6 or 0)
  local sc = need > room and room / need or 1
  p:SetScale(sc)
  p:ClearAllPoints()
  local shift = 0
  if S.IconPos() == "outL" then shift = (S.Get("h") + 6) / 2 elseif S.IconPos() == "outR" then shift = -(S.Get("h") + 6) / 2 end
  p:SetPoint("CENTER", win.prevBox, "CENTER", shift, -6 / sc)
  local smp = SAMPLES[win.sample or 1]
  local c = sampleColour(smp[1], smp[2])
  S.SetCol(p, c)
  p.name:SetText(smp[2])
  local ic = smp[3]
  if smp[1] == "shot" then ic = S.ShotIcon() elseif smp[1] == "melee" then ic = S.MeleeIcon() end
  local showIcon = S.IconPos() and ic ~= nil
  if showIcon then p.icon:SetTexture(ic) end
  p.icon:SetShown(showIcon and true or false)
  S.Inset(p, showIcon and true or false)
  p:Show()
end
local function previewTick(self, elapsed)
  win.sampleT = (win.sampleT or 0) + (elapsed or 0)
  local p, dur = win.prev, 1.8
  if win.sampleT >= dur then
    win.sampleT = 0
    win.sample = (win.sample or 1) % #SAMPLES + 1
    S.UpdatePreview()
  end
  local v = win.sampleT / dur
  local smp = SAMPLES[win.sample or 1]
  p.sb:SetMinMaxValues(0, 1)
  p.sb:SetValue(smp[1] == "channel" and (1 - v) or v)
  p.time:SetFormattedText("%.1f", (1 - v) * dur)
  -- the extras, so you can see them too
  local fw = S.SbWidth(p)
  p.lag:SetShown(smp[1] == "cast" and S.Get("latency") and true or false)
  if p.lag:IsShown() then
    p.lag:ClearAllPoints()
    p.lag:SetPoint("TOPRIGHT", p.sb, "TOPRIGHT", 0, 0)
    p.lag:SetPoint("BOTTOMRIGHT", p.sb, "BOTTOMRIGHT", 0, 0)
    p.lag:SetWidth(math.max(1, fw * 0.06))
  end
  local g = v / 0.83
  p.spark:SetShown(smp[1] == "cast" and S.Get("gcd") and g < 1 and true or false)
  if p.spark:IsShown() then p.spark:ClearAllPoints() p.spark:SetPoint("CENTER", p.sb, "LEFT", fw * g, 0) end
  local mel = smp[1] == "melee" or smp[1] == "queue"
  p.oh:SetShown(mel and S.Get("offHand") and S.Get("melee") and true or false)
  p.oh:SetValue((v * 1.3) % 1)
end

---------------------------------------------------------------------------
-- the icon picker: the addon's own icons, weapon icons of the game, then every icon the macro window has
---------------------------------------------------------------------------
local QUICK = { "Sword_04", "Sword_39", "Sword_27", "Axe_09", "Axe_10", "Mace_01", "Hammer_16", "Weapon_ShortBlade_05",
  "Spear_04", "Staff_08", "Weapon_Bow_07", "Weapon_Rifle_01", "Weapon_Crossbow_01", "Wand_01", "ThrowingKnife_04",
  "Shield_06" }
local QUICK_AB = { "Ability_DualWield", "Ability_MeleeDamage", "Ability_Warrior_Cleave", "Ability_Marksmanship",
  "Ability_ShootWand", "Ability_Warrior_Riposte", "Ability_Parry", "Ability_Warrior_Charge" }
local PCOLS, PROWS, PSIZE = 8, 6, 38
local picker
local function iconList()
  if picker.all then return picker.all end
  local t = {}
  for _, k in ipairs(S.ICON_KINDS) do t[#t + 1] = S.ICONDIR .. k[1] end
  for _, n in ipairs(QUICK) do t[#t + 1] = "Interface\\Icons\\INV_" .. n end
  for _, n in ipairs(QUICK_AB) do t[#t + 1] = "Interface\\Icons\\" .. n end
  for _, fname in ipairs({ "GetMacroIcons", "GetMacroItemIcons" }) do
    local fn = _G[fname]
    if type(fn) == "function" then
      local got = {}
      pcall(fn, got)
      for _, v in ipairs(got) do
        if type(v) == "string" and not v:find("\\") then v = "Interface\\Icons\\" .. v end
        if v ~= nil then t[#t + 1] = v end
      end
    end
  end
  picker.all = t
  return t
end
local function fillPicker()
  local list = iconList()
  local per = PCOLS * PROWS
  local pages = math.max(1, math.ceil(#list / per))
  picker.page = math.max(1, math.min(pages, picker.page or 1))
  for i, b in ipairs(picker.btns) do
    local v = list[(picker.page - 1) * per + i]
    b.value = v
    if v ~= nil then b.tex:SetTexture(v) b:Show() else b:Hide() end
  end
  picker.pageText:SetText(("%d / %d"):format(picker.page, pages))
  picker.title:SetText("Pick an icon: " .. (picker.row and picker.row.label or ""))
end
function S.OpenIconPicker(r)
  if not picker then
    picker = CreateFrame("Frame", "SwingCastForeverIconPicker", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    picker:SetSize(PCOLS * (PSIZE + 4) + 28, PROWS * (PSIZE + 4) + 96)
    picker:SetFrameStrata("DIALOG")
    picker:SetToplevel(true)
    picker:EnableMouse(true)
    picker:SetMovable(true)
    picker:SetClampedToScreen(true)
    picker:RegisterForDrag("LeftButton")
    picker:SetScript("OnDragStart", picker.StartMoving)
    picker:SetScript("OnDragStop", picker.StopMovingOrSizing)
    bevel(picker, 14)
    tinsert(UISpecialFrames, "SwingCastForeverIconPicker")
    picker.title = picker:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    picker.title:SetPoint("TOPLEFT", 14, -14)
    local close = CreateFrame("Button", nil, picker, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -3, -3)
    picker.btns = {}
    for i = 1, PCOLS * PROWS do
      local b = CreateFrame("Button", nil, picker)
      b:SetSize(PSIZE, PSIZE)
      b:SetPoint("TOPLEFT", 14 + ((i - 1) % PCOLS) * (PSIZE + 4), -40 - math.floor((i - 1) / PCOLS) * (PSIZE + 4))
      b.tex = b:CreateTexture(nil, "ARTWORK")
      b.tex:SetAllPoints()
      b.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
      b.hl = b:CreateTexture(nil, "HIGHLIGHT")
      b.hl:SetAllPoints()
      b.hl:SetColorTexture(1, 0.85, 0.5, 0.3)
      b:SetScript("OnClick", function(self)
        if self.value == nil or not picker.row then return end
        S.DB()[picker.row.key] = self.value
        picker:Hide()
        changed()
      end)
      picker.btns[i] = b
    end
    picker.prevB = smallButton(picker, "<", 28, 22)
    picker.prevB:SetPoint("BOTTOMLEFT", 14, 14)
    picker.prevB:SetScript("OnClick", function() picker.page = (picker.page or 1) - 1 fillPicker() end)
    picker.nextB = smallButton(picker, ">", 28, 22)
    picker.nextB:SetPoint("LEFT", picker.prevB, "RIGHT", 70, 0)
    picker.nextB:SetScript("OnClick", function() picker.page = (picker.page or 1) + 1 fillPicker() end)
    picker.pageText = picker:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    picker.pageText:SetPoint("LEFT", picker.prevB, "RIGHT", 4, 0)
    picker.pageText:SetWidth(62)
    picker.pageText:SetJustifyH("CENTER")
    picker:EnableMouseWheel(true)
    picker:SetScript("OnMouseWheel", function(_, d) picker.page = (picker.page or 1) - d fillPicker() end)
    local hint = picker:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("BOTTOMRIGHT", -14, 18)
    hint:SetText("Mouse wheel: more icons")
  end
  picker.row = r
  picker.page = 1
  picker:ClearAllPoints()
  if win and win:IsShown() then picker:SetPoint("TOPLEFT", win, "TOPRIGHT", 6, 0) else picker:SetPoint("CENTER") end
  picker:Show()
  fillPicker()
end

---------------------------------------------------------------------------
-- the window
---------------------------------------------------------------------------
local function makeTab(parent, key, text, w)
  local t = CreateFrame("Button", nil, parent)
  t:SetSize(w, 24)
  t.key = key
  t.bg = t:CreateTexture(nil, "BACKGROUND")
  t.bg:SetAllPoints()
  t.line = t:CreateTexture(nil, "ARTWORK")
  t.line:SetHeight(2)
  t.line:SetPoint("BOTTOMLEFT", 2, 0)
  t.line:SetPoint("BOTTOMRIGHT", -2, 0)
  t.line:SetColorTexture(BRONZE[1], BRONZE[2], BRONZE[3], 1)
  t.label = t:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  t.label:SetPoint("CENTER", 0, 1)
  t.label:SetText(text)
  t.text = text
  function t:SetOn(on)
    self.on = on
    self.bg:SetColorTexture(1, 0.85, 0.5, on and 0.14 or 0.04)
    self.line:SetShown(on)
    if on then self.label:SetTextColor(1, 0.92, 0.6) else self.label:SetTextColor(0.7, 0.66, 0.58) end
  end
  t:SetScript("OnEnter", function(self) if not self.on then self.bg:SetColorTexture(1, 0.85, 0.5, 0.09) end end)
  t:SetScript("OnLeave", function(self) self:SetOn(self.on) end)
  t:SetOn(false)
  return t
end
local function makeWindow()
  if win then return end
  win = CreateFrame("Frame", "SwingCastForeverOptions", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
  win:SetSize(W, H)
  win:SetPoint("CENTER", 0, 40)
  win:SetFrameStrata("DIALOG")
  win:SetMovable(true)
  win:SetClampedToScreen(true)
  win:EnableMouse(true)
  win:RegisterForDrag("LeftButton")
  win:SetScript("OnDragStart", win.StartMoving)
  win:SetScript("OnDragStop", win.StopMovingOrSizing)
  bevel(win, 14)
  tinsert(UISpecialFrames, "SwingCastForeverOptions")
  local title = win:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -14)
  title:SetText("Swing & Cast Forever")
  local sub = win:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  sub:SetPoint("LEFT", title, "RIGHT", 8, -1)
  sub:SetText("casts, shots and swings on one bar")
  local close = CreateFrame("Button", nil, win, "UIPanelCloseButton")
  close:SetPoint("TOPRIGHT", -3, -3)
  -- the preview
  win.prevBox = CreateFrame("Frame", nil, win, BackdropTemplateMixin and "BackdropTemplate" or nil)
  win.prevBox:SetPoint("TOPLEFT", 14, -40)
  win.prevBox:SetPoint("TOPRIGHT", -14, -40)
  win.prevBox:SetHeight(76)
  bevel(win.prevBox, 10, { 0.02, 0.02, 0.025, 0.9 })
  local pl = win.prevBox:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
  pl:SetPoint("TOPLEFT", 8, -6)
  pl:SetText("Preview")
  win.prev = S.NewBar(win.prevBox)
  win.prev:SetFrameStrata("DIALOG")
  win.prev:SetFrameLevel((win.prevBox:GetFrameLevel() or 1) + 2)
  win.prevBox:SetScript("OnUpdate", previewTick)
  -- tabs
  tabs = {}
  local tw = math.floor((W - 28 - 4 * (#PAGES - 1)) / #PAGES)
  for i, p in ipairs(PAGES) do
    local t = makeTab(win, p[1], p[2], tw)
    t:SetPoint("TOPLEFT", 14 + (i - 1) * (tw + 4), -124)
    t:SetScript("OnClick", function() page = p[1] if win.scroll.SetVerticalScroll then win.scroll:SetVerticalScroll(0) end S.FillPage() end)
    tabs[#tabs + 1] = t
  end
  local under = win:CreateTexture(nil, "ARTWORK")
  under:SetHeight(1)
  under:SetPoint("TOPLEFT", 14, -149)
  under:SetPoint("TOPRIGHT", -14, -149)
  under:SetColorTexture(BRONZE[1], BRONZE[2], BRONZE[3], 0.5)
  -- the page, scrolling when long
  win.scroll = CreateFrame("ScrollFrame", "SwingCastForeverOptionsScroll", win, "UIPanelScrollFrameTemplate")
  win.scroll:SetPoint("TOPLEFT", 16, -156)
  win.scroll:SetPoint("BOTTOMRIGHT", -34, 48)
  win.content = CreateFrame("Frame", nil, win.scroll)
  win.content:SetSize(ROWW, 10)
  win.scroll:SetScrollChild(win.content)
  rows = {}
  -- bottom
  local foot = win:CreateTexture(nil, "ARTWORK")
  foot:SetHeight(1)
  foot:SetPoint("BOTTOMLEFT", 14, 42)
  foot:SetPoint("BOTTOMRIGHT", -14, 42)
  foot:SetColorTexture(BRONZE[1], BRONZE[2], BRONZE[3], 0.35)
  win.lock = smallButton(win, "Unlock", 84, 22)
  win.lock:SetPoint("BOTTOMLEFT", 14, 12)
  win.lock:SetScript("OnClick", function() S.SetUnlocked(not S.unlocked) S.FillPage() end)
  win.grid = smallButton(win, "Show grid", 90, 22)
  win.grid:SetPoint("LEFT", win.lock, "RIGHT", 4, 0)
  win.grid:SetScript("OnClick", function() S.ToggleGrid() S.FillPage() end)
  local test = smallButton(win, "Test", 70, 22)
  test:SetPoint("LEFT", win.grid, "RIGHT", 4, 0)
  test:SetScript("OnClick", function() S.Test() end)
  local reset = smallButton(win, "Reset to default", 140, 22)
  reset:SetPoint("BOTTOMRIGHT", -14, 12)
  reset:SetScript("OnClick", function(self)
    if self.armed and GetTime() - self.armed < 4 then
      self.armed = nil self:SetText("Reset to default")
      S.Reset() S.FillPage()
    else
      self.armed = GetTime() self:SetText("Click again to reset")
      C_Timer.After(4, function() if self.armed and GetTime() - self.armed >= 4 then self.armed = nil self:SetText("Reset to default") end end)
    end
  end)
  win:SetScript("OnHide", function()
    if picker then picker:Hide() end
    if S.unlocked then S.SetUnlocked(false) end
    if S.gridOn then S.ToggleGrid() end
  end)
  win:Hide()
end
function S.OpenOptions(pg)
  makeWindow()
  if pg then page = pg end
  win:Show()
  S.FillPage()
end
function S.ToggleOptions()
  makeWindow()
  if win:IsShown() then win:Hide() else S.OpenOptions() end
end

SLASH_SWINGCASTFOREVER1 = "/scf"
SLASH_SWINGCASTFOREVER2 = "/swingcast"
SlashCmdList.SWINGCASTFOREVER = function(msg)
  msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
  if msg == "test" then S.Test()
  elseif msg == "unlock" or msg == "lock" then S.SetUnlocked(msg == "unlock")
  elseif msg == "grid" then S.ToggleGrid()
  elseif msg == "reset" then S.Reset() print("|cffffd100Swing & Cast Forever|r: back to default.")
  else S.ToggleOptions() end
end

-- Options > AddOns: a short page with a button to the window
do
  local panel = CreateFrame("Frame")
  panel.name = "Swing & Cast Forever"
  local t = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  t:SetPoint("TOPLEFT", 16, -16)
  t:SetText("Swing & Cast Forever")
  local d = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  d:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -10)
  d:SetWidth(560)
  d:SetJustifyH("LEFT")
  d:SetText("One bar for everything you do: casts, channels, wand and ranged shots, and melee swings, from the game's real swing. Type /scf, or click below.")
  local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
  b:SetSize(180, 24)
  b:SetPoint("TOPLEFT", d, "BOTTOMLEFT", 0, -14)
  b:SetText("Open settings")
  b:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel.IsShown and SettingsPanel:IsShown() and HideUIPanel then pcall(HideUIPanel, SettingsPanel) end
    S.OpenOptions()
  end)
  if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
    local ok, cat = pcall(Settings.RegisterCanvasLayoutCategory, panel, panel.name)
    if ok and cat then pcall(Settings.RegisterAddOnCategory, cat) end
  elseif InterfaceOptions_AddCategory then
    pcall(InterfaceOptions_AddCategory, panel)
  end
end
