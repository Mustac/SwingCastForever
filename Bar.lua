-- Swing & Cast Forever: one bar for everything you do. A cast or channel takes the bar; when it ends, the
-- wait for your next shot (wand, bow, gun) or your next melee swing comes back on it. Swings and shots come
-- from the game's own PLAYER_SWING event (the real swing, already hasted), so the bar follows your weapon.
-- Taken out of Halo's cast and swing bar (Halo 2.79; Halo 2.80 dropped its own), with the look Marijan tuned there.
local ADDON, ns = ...
local S = {}
ns.S = S
SwingCastForever = S

local function secret(v) return issecretvalue and issecretvalue(v) or false end

---------------------------------------------------------------------------
-- settings
---------------------------------------------------------------------------
S.DEFAULTS = {
  on = true, casts = true, shots = true, melee = true, show = "act",
  w = 220, h = 16, x = 0, y = -190,
  tex = "blizz", edge = "bevel", shadow = true, shA = 80, shPx = 4, sideA = 0,
  bgA = 70, bgC = nil, ov = "leather", ovA = 20, ovMode = "light",
  name = "center", time = true, icon = "inL", font = "bar", fontStyle = "outline", textSize = 11,
  spellCol = true, castFlash = true,
  colCast = "amber", colChannel = "sky", colShot = "orange", colMelee = "crimson",
  queueCol = true, colQueue = "gold", latency = true, colLag = "red", gcd = true, offHand = true, colOff = "silver",
  gridShow = true, gridSnap = true, gridSize = 32,
  shine = "none", shineA = 60, edgeC = nil, glowPx = 6,
  hideCast = true, hideSwing = true,
}
function S.DB()
  SwingCastForeverDB = SwingCastForeverDB or {}
  return SwingCastForeverDB
end
function S.Get(k)
  local v = S.DB()[k]
  if v == nil then return S.DEFAULTS[k] end
  return v
end
-- stores nil when the value is the default (so a later change of defaults reaches him)
function S.Set(k, v)
  if v == S.DEFAULTS[k] then S.DB()[k] = nil else S.DB()[k] = v end
end

S.COLORS = {
  white = { 1, 1, 1 }, silver = { .72, .74, .8 }, frost = { .78, .92, 1 }, sky = { .5, .82, 1 }, cyan = { .3, 1, 1 },
  blue = { .3, .6, 1 }, navy = { .12, .28, .8 }, lavender = { .8, .7, 1 }, violet = { .55, .25, .95 }, purple = { .7, .4, 1 },
  magenta = { 1, .2, .75 }, pink = { 1, .45, .85 }, crimson = { .8, .05, .15 }, red = { 1, .2, .2 }, coral = { 1, .5, .4 },
  orange = { 1, .55, .1 }, amber = { 1, .7, 0 }, gold = { 1, .82, .2 }, yellow = { 1, 1, .25 }, lemon = { 1, 1, .6 },
  lime = { .65, 1, .2 }, green = { .3, 1, .35 }, mint = { .6, 1, .8 }, teal = { 0, .72, .62 }, brown = { .62, .4, .2 },
}
S.COLOR_ORDER = { "white", "silver", "frost", "sky", "cyan", "blue", "navy", "lavender", "violet", "purple",
  "magenta", "pink", "crimson", "red", "coral", "orange", "amber", "gold", "yellow", "lemon", "lime", "green", "mint", "teal", "brown" }
-- a colour setting: "#RRGGBB" (picked) or a name above -> { r, g, b }
function S.ColorKey(key)
  if type(key) ~= "string" then return nil end
  if key:match("^#%x%x%x%x%x%x$") then
    return { tonumber(key:sub(2, 3), 16) / 255, tonumber(key:sub(4, 5), 16) / 255, tonumber(key:sub(6, 7), 16) / 255 }
  end
  return S.COLORS[key]
end

local MEDIA = "Interface\\AddOns\\SwingCastForever\\Media\\"
S.TEXTURES = {
  { "blizz", "Blizzard", "Interface\\RaidFrame\\Raid-Bar-Hp-Fill" },
  { "flat", "Flat", "Interface\\Buttons\\WHITE8X8" },
  { "gloss", "Glossy", "Interface\\TargetingFrame\\UI-StatusBar" },
  { "ridged", "Ridged", "Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar" },
}
for _, f in ipairs({ { "smooth", "Smooth" }, { "soft", "Soft" }, { "glass", "Glass" }, { "satin", "Satin" }, { "chrome", "Chrome" },
  { "raised", "Raised" }, { "pressed", "Pressed" }, { "minimal", "Minimal" }, { "tube", "Tube" }, { "neon", "Neon core" },
  { "candy", "Candy stripes" }, { "frosted", "Frosted" } }) do
  S.TEXTURES[#S.TEXTURES + 1] = { f[1], f[2], MEDIA .. "fill\\" .. f[1] }
end
-- a light over the filled part: gloss, glass, a top line ...
S.SHINES = { { "none", "None" } }
for _, f in ipairs({ { "gloss", "Gloss" }, { "glass", "Glass" }, { "wet", "Wet look" }, { "topline", "Top light" }, { "band", "Chrome band" },
  { "glow", "Middle glow" }, { "bottom", "Bottom glow" } }) do
  S.SHINES[#S.SHINES + 1] = { f[1], f[2], MEDIA .. "shine\\" .. f[1] }
end
-- edges: the old bevel and line, and modern ones (pixel lines, double, soft shadow, glow, neon in the bar's colour)
S.EDGES = { { "bevel", "Bronze bevel" }, { "line", "Thin line" }, { "pixel", "Pixel line" }, { "pixel2", "Pixel line, 2 px" },
  { "double", "Double line" }, { "rounded", "Rounded" }, { "gold", "Gold frame" }, { "shadow", "Soft shadow" },
  { "lineshadow", "Line and shadow" }, { "glow", "Glow" }, { "neon", "Neon (bar's colour)" }, { "none", "None" } }
local PATS = MEDIA .. "pat\\"
S.PATTERNS = {
  { "none", "None" },
  { "gloss", "Gloss", "Interface\\TargetingFrame\\UI-StatusBar" },
  { "ridged", "Ridges", "Interface\\PaperDollInfoFrame\\UI-Character-Skills-Bar" },
}
for _, p in ipairs({ { "leather", "Leather" }, { "marble", "Marble" }, { "cracks", "Cracks" }, { "stones", "Stones" }, { "bricks", "Bricks" },
  { "grain", "Grain" }, { "rough", "Rough" }, { "wood", "Wood" }, { "smoke", "Smoke" }, { "frost", "Frost" }, { "scratches", "Scratches" },
  { "sparkles", "Sparkles" }, { "rain", "Rain" }, { "cells", "Cells" }, { "static", "Static" }, { "stripes", "Stripes" }, { "dots", "Dots" },
  { "hexes", "Hexes" }, { "scales", "Scales" }, { "weave", "Weave" }, { "carbon", "Carbon" }, { "plate", "Tread plate" }, { "mesh", "Mesh" },
  { "chevrons", "Chevrons" }, { "waves", "Waves" }, { "circuit", "Circuit" },
  { "brushed", "Brushed metal" }, { "knurl", "Knurl" }, { "scanlines", "Scan lines" }, { "diagonal", "Diagonal lines" },
  { "crosshatch", "Crosshatch" }, { "grid", "Grid" }, { "diamonds", "Diamonds" }, { "triangles", "Triangles" }, { "zigzag", "Zigzag" },
  { "plaid", "Plaid" }, { "twill", "Twill" }, { "pixels", "Pixels" }, { "bubbles", "Bubbles" }, { "stars", "Stars" },
  { "glitter", "Glitter" }, { "ripple", "Ripple" }, { "topo", "Contour lines" }, { "camo", "Camo" }, { "lava", "Lava" },
  { "aurora", "Aurora" } }) do
  S.PATTERNS[#S.PATTERNS + 1] = { p[1], p[2], PATS .. p[1], true }
end
function S.PatternOf(key)
  for _, t in ipairs(S.PATTERNS) do if t[1] == key and t[3] then return t end end
end
-- ready-made styles: the look in one go (colours, size and words stay his)
S.PRESET_KEYS = { "tex", "edge", "edgeC", "ov", "ovA", "ovMode", "shine", "shineA", "shadow", "shA", "shPx", "sideA", "bgA", "bgC", "glowPx" }
S.PRESETS = {
  { "halo", "Halo (yours)", {} },
  { "glass", "Glass", { tex = "glass", shine = "glass", shineA = 55, edge = "pixel", ov = "none", shA = 60, bgA = 55 } },
  { "modern", "Modern flat", { tex = "flat", edge = "pixel", ov = "none", shadow = false, bgA = 60, shine = "topline", shineA = 35 } },
  { "neon", "Neon", { tex = "neon", edge = "neon", ov = "scanlines", ovA = 15, shadow = false, bgA = 85, glowPx = 8 } },
  { "chrome", "Chrome", { tex = "chrome", edge = "double", ov = "brushed", ovA = 25, shine = "band", shineA = 40 } },
  { "steel", "Dark steel", { tex = "tube", edge = "double", edgeC = "silver", ov = "knurl", ovA = 15, shine = "topline", shineA = 45 } },
  { "candy", "Candy", { tex = "candy", edge = "rounded", edgeC = "white", ov = "none", shine = "gloss", shineA = 50 } },
  { "minimal", "Minimal", { tex = "minimal", edge = "none", ov = "none", shadow = false, bgA = 40 } },
  { "shadowed", "Floating", { tex = "smooth", edge = "shadow", ov = "none", shine = "gloss", shineA = 35, glowPx = 8, bgA = 60 } },
  { "classic", "Classic", { tex = "gloss", edge = "bevel", ov = "none", shadow = false } },
  { "royal", "Royal", { tex = "satin", edge = "gold", ov = "weave", ovA = 15, shine = "wet", shineA = 40 } },
  { "arcane", "Arcane", { tex = "soft", edge = "glow", edgeC = "violet", ov = "stars", ovA = 35, shine = "glow", shineA = 35, glowPx = 7 } },
}
function S.ApplyPreset(key)
  for _, p in ipairs(S.PRESETS) do
    if p[1] == key then
      for _, k in ipairs(S.PRESET_KEYS) do S.DB()[k] = nil end
      for k, v in pairs(p[3]) do S.Set(k, v) end
      return true
    end
  end
end
-- which ready-made style the look is now (nil: his own mix)
function S.PresetNow()
  for _, p in ipairs(S.PRESETS) do
    local same = true
    for _, k in ipairs(S.PRESET_KEYS) do
      local want = p[3][k]
      if want == nil then want = S.DEFAULTS[k] end
      if S.Get(k) ~= want then same = false break end
    end
    if same then return p[1] end
  end
end
S.FONTS = {
  { "bar", "Bar font (the game's)" },
  { "friz", "Friz Quadrata", "Fonts\\FRIZQT__.TTF" },
  { "arial", "Arial Narrow", "Fonts\\ARIALN.TTF" },
  { "morpheus", "Morpheus", "Fonts\\MORPHEUS.TTF" },
  { "skurri", "Skurri", "Fonts\\SKURRI.TTF" },
}
S.STYLES = { { "outline", "Outline" }, { "thick", "Thick outline" }, { "mono", "Sharp outline" }, { "shadow", "Shadow" }, { "none", "Plain" } }
local STYLE_FLAGS = { outline = "OUTLINE", thick = "THICKOUTLINE", mono = "OUTLINE, MONOCHROME", shadow = "", none = "" }
function S.FontFile(key)
  for _, f in ipairs(S.FONTS) do if f[1] == key and f[3] then return f[3] end end
  local ref = _G.TextStatusBarText
  if ref and ref.GetFont then
    local ok, f = pcall(ref.GetFont, ref)
    if ok and type(f) == "string" then return f end
  end
  return STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
end
function S.SetFont(fs, file, size, style)
  style = STYLE_FLAGS[style or ""] and style or "outline"
  if not pcall(fs.SetFont, fs, file, size, STYLE_FLAGS[style]) then
    if not pcall(fs.SetFont, fs, file, size, "OUTLINE") then pcall(fs.SetFontObject, fs, "GameFontHighlightSmall") end
  end
  if fs.SetShadowOffset then
    if style == "shadow" then
      pcall(fs.SetShadowOffset, fs, 1, -1)
      if fs.SetShadowColor then pcall(fs.SetShadowColor, fs, 0, 0, 0, 1) end
    else pcall(fs.SetShadowOffset, fs, 0, 0) end
  end
end

---------------------------------------------------------------------------
-- colours: by kind, and a cast or channel by its spell (heals green, fire orange ...)
---------------------------------------------------------------------------
local DEF = { cast = { 1, 0.78, 0.2 }, channel = { 0.35, 0.8, 1 }, shot = { 0.95, 0.5, 0.2 }, melee = { 0.85, 0.25, 0.2 },
  queue = { 1, 0.82, 0.2 }, lag = { 1, 0.2, 0.2 }, off = { 0.72, 0.74, 0.8 } }
local FIELD = { cast = "colCast", channel = "colChannel", shot = "colShot", melee = "colMelee", test = "colCast",
  queue = "colQueue", lag = "colLag", off = "colOff" }
function S.KindColour(kind)
  return S.ColorKey(S.Get(FIELD[kind] or "colCast")) or DEF[kind] or DEF.cast
end
S.SCHOOLS = {
  { "heal", "Heals", { 0.2, 0.9, 0.3 } }, { "fire", "Fire", { 1, 0.45, 0.1 } }, { "frost", "Frost", { 0.35, 0.75, 1 } },
  { "arcane", "Arcane", { 0.85, 0.45, 1 } }, { "shadow", "Shadow", { 0.55, 0.25, 0.85 } }, { "nature", "Nature", { 0.6, 0.85, 0.15 } },
  { "holy", "Holy", { 1, 0.85, 0.3 } }, { "physical", "Physical", { 0.85, 0.7, 0.5 } }, { "fail", "Interrupted", { 0.9, 0.12, 0.12 } },
}
do
  local L = {}
  local function add(school, names) for n in names:gmatch("[^;]+") do L[n] = school end end
  add("fire", "fireball;fire blast;pyroblast;flamestrike;scorch;blast wave;dragon's breath;living bomb;fire ward;immolate;soul fire;rain of fire;hellfire;searing pain;conflagrate;incinerate;chaos bolt;flame shock;fire nova;fire nova totem;lava burst;lava lash;searing totem;magma totem;flametongue weapon;fire resistance totem;immolation trap;explosive trap;combustion;molten armor;frostfire bolt")
  add("frost", "frostbolt;frost nova;cone of cold;blizzard;ice lance;ice barrier;frost ward;ice block;frost armor;ice armor;frost shock;frostbrand weapon;frost trap;freezing trap;deep freeze;icy veins;cold snap;summon water elemental;howling blast;icy touch;chains of ice;frost resistance totem")
  add("arcane", "arcane missiles;arcane explosion;arcane blast;arcane surge;arcane barrage;evocation;polymorph;arcane intellect;arcane brilliance;mana shield;blink;counterspell;slow;spellsteal;amplify magic;dampen magic;arcane shot;starfire;moonfire;starsurge;starfall;arcane wrath;remove lesser curse;detect magic;mage armor;presence of mind;arcane power;sunfire;force of nature;hearthstone")
  add("shadow", "shadow bolt;corruption;drain life;drain soul;drain mana;fear;howl of terror;death coil;shadowburn;siphon life;shadow word: pain;mind blast;mind flay;mind control;mind vision;mind soothe;vampiric touch;vampiric embrace;shadow word: death;psychic scream;mind sear;haunt;shadowfury;banish;unending breath;life tap;ritual of summoning;ritual of souls;create healthstone;create soulstone;create spellstone;create firestone;enslave demon;eye of kilrogg;demon skin;demon armor;fel armor;shadow ward;shadowform;shadow protection;devouring plague;hex of weakness;touch of weakness;shadowguard;fade;inner fire;void plague;shadow cleave;unstable affliction;dark pact;soul link;sense demons;detect invisibility;demonic sacrifice;metamorphosis;seed of corruption;curse")
  add("nature", "wrath;hurricane;insect swarm;entangling roots;hibernate;faerie fire;lightning bolt;chain lightning;earth shock;lightning shield;purge;thorns;mark of the wild;gift of the wild;barkskin;cyclone;serpent sting;viper sting;scorpid sting;wyvern sting;stormstrike;earthbind totem;grounding totem;nature resistance totem;windfury weapon;rockbiter weapon;water shield;water walking;water breathing;ghost wolf;far sight;astral recall;bloodlust;heroism;thunderstorm;cure poison;abolish poison;remove curse;innervate;soothe animal;teleport: moonglade")
  add("holy", "smite;holy fire;exorcism;hammer of wrath;consecration;holy wrath;divine storm;judgement;judgement of light;judgement of wisdom;hammer of justice;turn undead;holy shield;righteous fury;divine protection;divine shield;power word: fortitude;prayer of fortitude;power word: shield;divine spirit;prayer of spirit;resurrection;redemption;dispel magic;cleanse;purify;abolish disease;cure disease;mass dispel;inner focus;fear ward;shackle undead;mana burn;feedback;starshards;summon warhorse;summon charger;divine intervention;sense undead;avenger's shield;crusader strike;seal;blessing;aura")
  add("heal", "heal;lesser heal;greater heal;flash heal;renew;prayer of healing;prayer of mending;circle of healing;binding heal;holy nova;penance;desperate prayer;holy light;flash of light;lay on hands;holy shock;beacon of light;healing touch;regrowth;rejuvenation;tranquility;lifebloom;nourish;swiftmend;wild growth;healing wave;lesser healing wave;chain heal;healing stream totem;earth shield;riptide;ancestral spirit;rebirth;revive;health funnel;first aid;mend pet;revive pet")
  add("physical", "aimed shot;steady shot;multi-shot;auto shot;shoot;throw;slam;heroic strike;cleave;mortal strike;whirlwind;execute;sinister strike;backstab;eviscerate;mangle;maul;swipe;claw;rake;shred;ravage;pounce;volley;raptor strike;wing clip;mongoose bite;disengage;bandage")
  S.SPELL_SCHOOL = L
end
function S.SchoolColour(k)
  local own = S.ColorKey(S.DB()["colS_" .. k])
  if own then return own end
  for _, t in ipairs(S.SCHOOLS) do if t[1] == k then return t[3] end end
  return DEF.cast
end
function S.SpellSchool(name, id)
  if type(name) == "string" and not secret(name) then
    local n = name:lower()
    local k = S.SPELL_SCHOOL[n]
    if k then return k end
    if n:find("^curse of") then return "shadow" end
    if n:find("^seal of") or n:find("blessing of") or n:find(" aura$") or n:find("^judgement") then return "holy" end
    if n:find("^summon ") then return "shadow" end
    if n:find("^conjure ") or n:find("^teleport") or n:find("^portal") then return "arcane" end
    if n:find("heal$") or n:find("healing") then return "heal" end
  end
  -- (test the secret first: comparing a hidden value throws)
  if C_Spell and C_Spell.IsSpellHelpful and (secret(id) or id ~= nil) then
    local ok, h = pcall(C_Spell.IsSpellHelpful, id)
    if ok and not secret(h) and h == true then return "heal" end
  end
  return nil
end
function S.CastColour(kind, name, id)
  if S.Get("spellCol") and (kind == "cast" or kind == "channel") then
    local k = S.SpellSchool(name, id)
    if k then return S.SchoolColour(k) end
  end
  return S.KindColour(kind)
end

---------------------------------------------------------------------------
-- the bar and its look (as Halo's: fill, a pattern in it, the shading of the game's bars, a bronze edge)
---------------------------------------------------------------------------
local bar, cur
local function noSnap(t)
  if not t then return end
  if t.SetSnapToPixelGrid then pcall(t.SetSnapToPixelGrid, t, false) end
  if t.SetTexelSnappingBias then pcall(t.SetTexelSnappingBias, t, 0) end
end
local BRONZE_LIGHT = { 0.95, 0.8, 0.55 }
-- pixel lines around a bar: { { thickness, gap out from the bar, r, g, b, a }, ... } (nil: none)
function S.Lines(b, list)
  b.lines = b.lines or {}
  for _, t in ipairs(b.lines) do t:Hide() end
  if not list then return end
  local n = 0
  for _, L in ipairs(list) do
    local px, out = L[1], L[2]
    local o = out + px
    for side = 1, 4 do
      n = n + 1
      local t = b.lines[n]
      if not t then
        if not b.edgeF then
          b.edgeF = CreateFrame("Frame", nil, b)
          b.edgeF:SetAllPoints(b)
          b.edgeF:SetFrameLevel(b.sb:GetFrameLevel() + 2)
        end
        t = b.edgeF:CreateTexture(nil, "OVERLAY")
        b.lines[n] = t
      end
      t:ClearAllPoints()
      t:SetColorTexture(L[3], L[4], L[5], L[6])
      noSnap(t)
      if side == 1 then t:SetPoint("TOPLEFT", b, "TOPLEFT", -o, o) t:SetPoint("BOTTOMRIGHT", b, "TOPRIGHT", o, out)
      elseif side == 2 then t:SetPoint("TOPLEFT", b, "BOTTOMLEFT", -o, -out) t:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", o, -o)
      elseif side == 3 then t:SetPoint("TOPLEFT", b, "TOPLEFT", -o, out) t:SetPoint("BOTTOMRIGHT", b, "BOTTOMLEFT", -out, -out)
      else t:SetPoint("TOPLEFT", b, "TOPRIGHT", out, out) t:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", o, -out) end
      t:Show()
    end
  end
end
-- a soft shadow or glow outside the bar (four corners and four sides); col nil: none
local EDGE = MEDIA .. "edge\\"
function S.Glow(b, col, alpha, gap)
  if not b.glow then
    b.glow = {}
    for i = 1, 8 do b.glow[i] = b:CreateTexture(nil, "BACKGROUND", nil, -7) end
  end
  for _, t in ipairs(b.glow) do t:Hide() end
  b.glowA = alpha
  if not col then b.glowOn = nil return end
  b.glowOn = true
  local s, g = S.Get("glowPx"), gap or 0
  local G = b.glow
  local function corner(t, point, rel, dx, dy, l, r, tp, bt)
    t:SetTexture(EDGE .. "corner")
    t:SetTexCoord(l, r, tp, bt)
    t:SetSize(s, s)
    t:SetPoint(point, b, rel, dx, dy)
  end
  for _, t in ipairs(G) do t:ClearAllPoints() end
  corner(G[1], "BOTTOMRIGHT", "TOPLEFT", -g, g, 0, 1, 0, 1)
  corner(G[2], "BOTTOMLEFT", "TOPRIGHT", g, g, 1, 0, 0, 1)
  corner(G[3], "TOPRIGHT", "BOTTOMLEFT", -g, -g, 0, 1, 1, 0)
  corner(G[4], "TOPLEFT", "BOTTOMRIGHT", g, -g, 1, 0, 1, 0)
  G[5]:SetTexture(EDGE .. "striph") G[5]:SetTexCoord(0, 1, 0, 1)
  G[5]:SetPoint("BOTTOMLEFT", b, "TOPLEFT", -g, g) G[5]:SetPoint("BOTTOMRIGHT", b, "TOPRIGHT", g, g) G[5]:SetHeight(s)
  G[6]:SetTexture(EDGE .. "striph") G[6]:SetTexCoord(0, 1, 1, 0)
  G[6]:SetPoint("TOPLEFT", b, "BOTTOMLEFT", -g, -g) G[6]:SetPoint("TOPRIGHT", b, "BOTTOMRIGHT", g, -g) G[6]:SetHeight(s)
  G[7]:SetTexture(EDGE .. "stripv") G[7]:SetTexCoord(0, 1, 0, 1)
  G[7]:SetPoint("TOPRIGHT", b, "TOPLEFT", -g, g) G[7]:SetPoint("BOTTOMRIGHT", b, "BOTTOMLEFT", -g, -g) G[7]:SetWidth(s)
  G[8]:SetTexture(EDGE .. "stripv") G[8]:SetTexCoord(1, 0, 0, 1)
  G[8]:SetPoint("TOPLEFT", b, "TOPRIGHT", g, g) G[8]:SetPoint("BOTTOMLEFT", b, "BOTTOMRIGHT", g, -g) G[8]:SetWidth(s)
  S.TintGlow(b, col)
end
function S.TintGlow(b, c)
  if not (b.glowOn and b.glow and c) then return end
  for _, t in ipairs(b.glow) do t:SetVertexColor(c[1], c[2], c[3], b.glowA or 0.8) t:Show() end
end
-- the fill's colour (and a neon edge following it)
function S.SetCol(b, c)
  b.curCol = c
  b.sb:SetStatusBarColor(c[1], c[2], c[3], 1)
  if S.Get("edge") == "neon" then S.TintGlow(b, c) end
end
local function look(b, h)
  local G = S.Get
  local SK, SPX = G("shA") / 100, G("shPx")
  local bc = S.ColorKey(G("bgC")) or { 0, 0, 0 }
  b.bg:SetColorTexture(bc[1], bc[2], bc[3], G("bgA") / 100)
  local w = b:GetWidth() or G("w")
  -- the pattern inside the fill
  local pat = S.PatternOf(G("ov"))
  if pat then
    b.ov:ClearAllPoints()
    b.ov:SetAllPoints(b.sb)
    local tw, th
    if pat[4] then tw, th = 4 * h, h else tw, th = w, h end
    b.ov:SetTexture(pat[3], "REPEAT", "REPEAT")
    b.ov:SetTexCoord(0, w / tw, 0, 1)
    local a = G("ovA") / 100
    if G("ovMode") == "dark" then b.ov:SetBlendMode("BLEND") b.ov:SetVertexColor(0, 0, 0, a)
    else b.ov:SetBlendMode("ADD") b.ov:SetVertexColor(1, 1, 1, a) end
    b.ov:Show()
  else b.ov:Hide() end
  -- the fill
  local file = S.TEXTURES[1][3]
  for _, t in ipairs(S.TEXTURES) do if t[1] == G("tex") then file = t[3] end end
  b.sb:SetStatusBarTexture(file)
  local st = b.sb:GetStatusBarTexture()
  for _, t in ipairs({ st, b.ov, b.shTop, b.shBot, b.shSide, b.shL, b.shR }) do noSnap(t) end
  -- the pattern and shading only over the filled part: a mask from the left end to the fill's end
  -- (the textures never move, only the mask's edge does, so nothing shakes)
  b.clip:ClearAllPoints()
  b.clip:SetAllPoints(b.sb)
  if b.clip.CreateMaskTexture then
    if not b.mask then
      b.mask = b.clip:CreateMaskTexture()
      b.mask:SetTexture("Interface\\Buttons\\WHITE8X8", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
      for _, t in ipairs({ b.ov, b.shine, b.shTop, b.shBot, b.shSide, b.shL, b.shR }) do if t.AddMaskTexture then pcall(t.AddMaskTexture, t, b.mask) end end
    end
    b.mask:ClearAllPoints()
    b.mask:SetPoint("TOPLEFT", b.sb, "TOPLEFT", 0, 0)
    if not (st and pcall(b.mask.SetPoint, b.mask, "BOTTOMRIGHT", st, "BOTTOMRIGHT", 0, 0)) then
      b.mask:SetPoint("BOTTOMRIGHT", b.sb, "BOTTOMRIGHT", 0, 0)
    end
    noSnap(b.mask)
  end
  -- the inner shadow of the game's bars: soft along each edge, and a left-to-right shade
  local shadow = G("shadow") and true or false
  local function vert(tex, point, part, low, high)
    tex:ClearAllPoints()
    tex:SetPoint(point .. "LEFT", b.sb, point .. "LEFT", 0, 0)
    tex:SetPoint(point .. "RIGHT", b.sb, point .. "RIGHT", 0, 0)
    tex:SetHeight(math.max(1, h * part))
    tex:SetTexture("Interface\\Buttons\\WHITE8X8")
    local ok = CreateColor and pcall(tex.SetGradient, tex, "VERTICAL", CreateColor(0, 0, 0, low), CreateColor(0, 0, 0, high))
    tex:SetShown(ok and shadow)
  end
  vert(b.shTop, "TOP", math.min(0.5, SPX / h), 0, math.min(1, 0.6 * SK))
  vert(b.shBot, "BOTTOM", math.min(0.4, math.max(1, SPX - 1) / h), math.min(1, 0.5 * SK), 0)
  local function horiz(tex, side, px, left, right)
    tex:ClearAllPoints()
    tex:SetPoint("TOP" .. side, b.sb, "TOP" .. side, 0, 0)
    tex:SetPoint("BOTTOM" .. side, b.sb, "BOTTOM" .. side, 0, 0)
    tex:SetWidth(px)
    tex:SetTexture("Interface\\Buttons\\WHITE8X8")
    local ok = CreateColor and pcall(tex.SetGradient, tex, "HORIZONTAL", CreateColor(0, 0, 0, left), CreateColor(0, 0, 0, right))
    tex:SetShown(ok and shadow)
  end
  horiz(b.shL, "LEFT", math.max(1, SPX - 1), math.min(1, 0.4 * SK), 0)
  horiz(b.shR, "RIGHT", math.max(1, SPX), 0, math.min(1, 0.55 * SK))
  b.shSide:ClearAllPoints()
  b.shSide:SetAllPoints(b.sb)
  b.shSide:SetTexture("Interface\\Buttons\\WHITE8X8")
  local okG = CreateColor and pcall(b.shSide.SetGradient, b.shSide, "HORIZONTAL", CreateColor(0, 0, 0, G("sideA") / 100), CreateColor(0, 0, 0, 0))
  b.shSide:SetShown(okG and shadow and G("sideA") > 0)
  -- the shine over the filled part
  local sh
  for _, t in ipairs(S.SHINES) do if t[1] == G("shine") and t[3] then sh = t[3] end end
  if sh then
    b.shine:ClearAllPoints()
    b.shine:SetAllPoints(b.sb)
    b.shine:SetTexture(sh)
    b.shine:SetBlendMode("ADD")
    b.shine:SetVertexColor(1, 1, 1, G("shineA") / 100)
    noSnap(b.shine)
    b.shine:Show()
  else b.shine:Hide() end
  -- the edge
  local edge = G("edge")
  local ec = S.ColorKey(G("edgeC"))
  S.Lines(b, nil)
  S.Glow(b, nil)
  b.border:SetShown(edge == "bevel" or edge == "line" or edge == "rounded" or edge == "gold")
  if edge == "pixel" or edge == "pixel2" then
    local c = ec or { 0, 0, 0 }
    S.Lines(b, { { edge == "pixel2" and 2 or 1, 0, c[1], c[2], c[3], 1 } })
  elseif edge == "double" then
    local c = ec or BRONZE_LIGHT
    S.Lines(b, { { 1, 0, c[1], c[2], c[3], 0.9 }, { 1, 1, 0, 0, 0, 1 } })
  elseif edge == "shadow" then
    S.Glow(b, { 0, 0, 0 }, 0.75)
  elseif edge == "lineshadow" then
    local c = ec or { 0, 0, 0 }
    S.Lines(b, { { 1, 0, c[1], c[2], c[3], 1 } })
    S.Glow(b, { 0, 0, 0 }, 0.7, 1)
  elseif edge == "glow" then
    S.Glow(b, ec or S.COLORS.gold, 0.85)
  elseif edge == "neon" then
    local c = b.curCol or S.KindColour("cast")
    S.Lines(b, { { 1, 0, 1, 1, 1, 0.55 } })
    S.Glow(b, c, 0.95)
  end
  if b.border.SetBackdrop then
    if edge == "bevel" then
      b.border:ClearAllPoints()
      b.border:SetPoint("TOPLEFT", -3, 3)
      b.border:SetPoint("BOTTOMRIGHT", 3, -3)
      local es = 12
      if h < 12 then es = math.max(4, math.floor((h + 6) / 2)) end
      b.border:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = es })
      local c = ec or { 0.82, 0.68, 0.45 }
      b.border:SetBackdropBorderColor(c[1], c[2], c[3], 1)
    elseif edge == "rounded" then
      b.border:ClearAllPoints()
      b.border:SetPoint("TOPLEFT", -4, 4)
      b.border:SetPoint("BOTTOMRIGHT", 4, -4)
      local es = math.max(8, math.min(16, h))
      b.border:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = es })
      local c = ec or { 0.9, 0.9, 0.9 }
      b.border:SetBackdropBorderColor(c[1], c[2], c[3], 1)
    elseif edge == "gold" then
      local es = math.max(12, math.min(24, h + 8))
      local o = math.floor(es / 3)
      b.border:ClearAllPoints()
      b.border:SetPoint("TOPLEFT", -o, o)
      b.border:SetPoint("BOTTOMRIGHT", o, -o)
      b.border:SetBackdrop({ edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = es })
      local c = ec or { 1, 1, 1 }
      b.border:SetBackdropBorderColor(c[1], c[2], c[3], 1)
    elseif edge == "line" then
      b.border:ClearAllPoints()
      b.border:SetPoint("TOPLEFT", -1, 1)
      b.border:SetPoint("BOTTOMRIGHT", 1, -1)
      b.border:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
      local c = ec or { 0, 0, 0 }
      b.border:SetBackdropBorderColor(c[1], c[2], c[3], 1)
    end
  end
  -- the words
  local ffile = S.FontFile(G("font"))
  local size = G("textSize") or math.max(9, math.min(18, math.floor(h * 0.6 + 2.5)))
  for _, fs in ipairs({ b.name, b.time }) do
    S.SetFont(fs, ffile, size, G("fontStyle"))
    fs:SetTextColor(1, 1, 1)
  end
end
-- where the icon goes: inside the frame at the left or right end (the fill makes room), outside, or none
function S.IconPos()
  local v = S.Get("icon")
  return (v == "inL" or v == "inR" or v == "outL" or v == "outR") and v or nil
end
local function inset(b, on)
  local pos, h = S.IconPos(), S.Get("h")
  b.sb:ClearAllPoints()
  b.sb:SetPoint("TOPLEFT", (on and pos == "inL") and h or 0, 0)
  b.sb:SetPoint("BOTTOMRIGHT", (on and pos == "inR") and -h or 0, 0)
  b.icon:ClearAllPoints()
  if pos == "inR" then b.icon:SetPoint("RIGHT", b, "RIGHT", 0, 0)
  elseif pos == "outL" then b.icon:SetPoint("RIGHT", b, "LEFT", -6, 0)
  elseif pos == "outR" then b.icon:SetPoint("LEFT", b, "RIGHT", 6, 0)
  else b.icon:SetPoint("LEFT", b, "LEFT", 0, 0) end
end
S.Inset = inset
function S.Place()
  if not bar then return end
  bar:ClearAllPoints()
  bar:SetPoint("CENTER", UIParent, "CENTER", S.Get("x"), S.Get("y"))
  S.Layout(bar)
  S.ShowGrid()
end
-- size, look, words, icon, the extras' sizes: for the bar and the settings window's preview
function S.Layout(bar)
  local w, h = S.Get("w"), S.Get("h")
  bar:SetSize(w, h)
  look(bar, h)
  bar.name:ClearAllPoints()
  bar.time:ClearAllPoints()
  local nm = S.Get("name")
  if nm == "center" then bar.name:SetPoint("CENTER", bar.sb, "CENTER", 0, 0)
  elseif nm == "right" then bar.name:SetPoint("RIGHT", bar.sb, "RIGHT", -4, 0)
  else bar.name:SetPoint("LEFT", bar.sb, "LEFT", 4, 0) end
  if nm == "right" then bar.time:SetPoint("LEFT", bar.sb, "LEFT", 4, 0) else bar.time:SetPoint("RIGHT", bar.sb, "RIGHT", -4, 0) end
  bar.name:SetShown(nm ~= "none")
  bar.time:SetShown(S.Get("time") and true or false)
  bar.icon:SetSize(h, h)
  inset(bar, bar.icon:IsShown())
  -- the off-hand line along the bottom, the GCD spark, the latency zone's colour
  bar.oh:ClearAllPoints()
  bar.oh:SetPoint("BOTTOMLEFT", bar.sb, "BOTTOMLEFT", 0, 0)
  bar.oh:SetPoint("BOTTOMRIGHT", bar.sb, "BOTTOMRIGHT", 0, 0)
  bar.oh:SetHeight(math.max(2, math.floor(h / 5)))
  local oc = S.KindColour("off")
  bar.oh:SetStatusBarColor(oc[1], oc[2], oc[3], 1)
  bar.spark:SetSize(math.max(8, math.floor(h * 0.8)), h * 2)
  local lc = S.KindColour("lag")
  bar.lag:SetColorTexture(lc[1], lc[2], lc[3], 0.55)
end
-- the width of the fill (the bar less an icon inside it)
local function sbWidth(b)
  b = b or bar
  local w, pos = S.Get("w"), S.IconPos()
  if b.icon:IsShown() and (pos == "inL" or pos == "inR") then w = w - S.Get("h") end
  return math.max(1, w)
end
-- latency: the end of a cast that's already on its way to the server (red), so you can start the next one there
S.SbWidth = sbWidth
local function showLag(kind, dur)
  bar.lag:Hide()
  if kind ~= "cast" or not S.Get("latency") or type(dur) ~= "number" or dur <= 0 then return end
  local ok, _, _, home, world = pcall(GetNetStats)
  local ms = ok and world or nil
  if type(ms) ~= "number" or secret(ms) or ms <= 0 then ms = ok and home or nil end
  if type(ms) ~= "number" or secret(ms) or ms <= 0 then return end
  local frac = math.min(0.5, ms / 1000 / dur)
  bar.lag:ClearAllPoints()
  bar.lag:SetPoint("TOPRIGHT", bar.sb, "TOPRIGHT", 0, 0)
  bar.lag:SetPoint("BOTTOMRIGHT", bar.sb, "BOTTOMRIGHT", 0, 0)
  bar.lag:SetWidth(math.max(1, sbWidth() * frac))
  bar.lag:Show()
end

---------------------------------------------------------------------------
-- icons for swings and shots: by what he holds (one-hand, two-hand, dual wield, wand, bow, gun, crossbow,
-- thrown). Per kind: the addon's own icon (default), "weapon" = the held weapon's icon, "none", or one he
-- picked from the game's icons (a file id or path).
---------------------------------------------------------------------------
local ICONDIR = MEDIA .. "icons\\"
S.ICONDIR = ICONDIR
S.ICON_KINDS = { { "onehand", "One-hand" }, { "twohand", "Two-hand" }, { "dualwield", "Dual wield" }, { "wand", "Wand" },
  { "bow", "Bow" }, { "gun", "Gun" }, { "crossbow", "Crossbow" }, { "thrown", "Thrown" } }
local MELEE_KIND = { onehand = true, twohand = true, dualwield = true }
local RANGED_SUB = { [2] = "bow", [3] = "gun", [18] = "crossbow", [19] = "wand", [16] = "thrown" }
local SHOT_KIND = { [5019] = "wand", [2480] = "bow", [7918] = "gun", [7919] = "crossbow", [2764] = "thrown" }
local function itemInfo(id)
  local f = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
  if not f or id == nil then return end
  local ok, _, _, _, loc, _, cls, sub = pcall(f, id)
  if not ok then return end
  if secret(loc) then loc = nil end
  if secret(cls) then cls = nil end
  if secret(sub) then sub = nil end
  return loc, cls, sub
end
local function slotItem(slot)
  if not GetInventoryItemID then return end
  local ok, id = pcall(GetInventoryItemID, "player", slot)
  if ok and type(id) == "number" and not secret(id) then return id end
end
-- what he holds now (cached until his gear changes): melee kind, ranged kind (nil: none)
function S.WeaponKinds()
  if S.wk then return S.wk[1], S.wk[2] end
  local melee, ranged = "onehand", nil
  local m, o, r = slotItem(16), slotItem(17), slotItem(18)
  if m then
    local loc = itemInfo(m)
    if loc == "INVTYPE_2HWEAPON" then melee = "twohand" end
  end
  if o then
    local loc, cls = itemInfo(o)
    if cls == 2 or loc == "INVTYPE_WEAPON" or loc == "INVTYPE_WEAPONOFFHAND" then melee = "dualwield" end
  end
  if r then
    local _, cls, sub = itemInfo(r)
    if cls == 2 and type(sub) == "number" then ranged = RANGED_SUB[sub] end
  end
  S.wk = { melee, ranged }
  return melee, ranged
end
function S.KindIcon(kind)
  local v = S.DB()["icon_" .. kind]
  if v == "none" then return nil end
  if v == "weapon" then
    if GetInventoryItemTexture then
      local ok, tex = pcall(GetInventoryItemTexture, "player", MELEE_KIND[kind] and 16 or 18)
      if ok and tex ~= nil and not secret(tex) then return tex end
    end
    return ICONDIR .. kind
  end
  if v ~= nil then return v end
  return ICONDIR .. kind
end
function S.MeleeIcon()
  local m = S.WeaponKinds()
  return S.KindIcon(m)
end
function S.ShotKind()
  local _, r = S.WeaponKinds()
  if not r and S.shotID and not secret(S.shotID) then r = SHOT_KIND[S.shotID] end
  return r or "bow"
end
function S.ShotIcon() return S.KindIcon(S.ShotKind()) end
local function setIcon(icon)
  local show = S.IconPos() and icon ~= nil
  if show then show = pcall(bar.icon.SetTexture, bar.icon, icon) end
  bar.icon:SetShown(show and true or false)
  inset(bar, show and true or false)
end
local function paint(kind, name, icon, col)
  local c = col or S.KindColour(kind)
  if cur then cur.col = c end
  bar.flash:SetAlpha(0)
  bar.lag:Hide()
  S.SetCol(bar, c)
  pcall(bar.name.SetText, bar.name, name or "")
  bar.time:SetText("")
  setIcon(icon)
  bar:Show()
end
-- nothing going on: gone, or (set to stay in combat / always, or unlocked) the empty bar
function S.Refresh()
  if not bar then return end
  if cur then return end
  local show = S.Get("show")
  local inCombat = InCombatLockdown() or UnitAffectingCombat("player")
  local stay = S.Get("on") and (S.unlocked or show == "always" or (show == "combat" and inCombat))
  if stay then
    bar.sb:SetMinMaxValues(0, 1)
    bar.sb:SetValue(S.unlocked and 0.6 or 0)
    bar.name:SetText(S.unlocked and "Swing & Cast: drag me, right-click for settings" or "")
    bar.time:SetText("")
    bar.icon:Hide()
    inset(bar, false)
    local c = S.KindColour("cast")
    S.SetCol(bar, c)
    bar:Show()
  else
    bar:Hide()
  end
end
local function hide()
  cur = nil
  S.Refresh()
end

-- a queued on-next-swing attack (Heroic Strike, Cleave, Maul, Raptor Strike): the swing in its own colour
S.QUEUE_IDS = { 78, 845, 6807, 2973 }
local function spellName(id)
  if C_Spell and C_Spell.GetSpellName then
    local ok, n = pcall(C_Spell.GetSpellName, id)
    if ok and type(n) == "string" and not secret(n) then return n end
  end
  if GetSpellInfo then
    local ok, n = pcall(GetSpellInfo, id)
    if ok and type(n) == "string" and not secret(n) then return n end
  end
end
function S.QueuedSwing()
  if not S.Get("queueCol") then return nil end
  local fns = {}
  if IsCurrentSpell then fns[#fns + 1] = IsCurrentSpell end
  if C_Spell and C_Spell.IsCurrentSpell then fns[#fns + 1] = C_Spell.IsCurrentSpell end
  for _, id in ipairs(S.QUEUE_IDS) do
    local name = spellName(id)
    for _, fn in ipairs(fns) do
      for _, arg in ipairs({ name or id, id }) do
        local ok, v = pcall(fn, arg)
        if ok and not secret(v) and v then return name or "Queued", id end
      end
    end
  end
  return nil
end
function S.SpellIcon(id)
  if id == nil then return nil end
  if C_Spell and C_Spell.GetSpellTexture then
    local ok, t = pcall(C_Spell.GetSpellTexture, id)
    if ok and t ~= nil and not secret(t) then return t end
  end
  if GetSpellTexture then
    local ok, t = pcall(GetSpellTexture, id)
    if ok and t ~= nil and not secret(t) then return t end
  end
end
local function checkQueue(now, force)
  if not cur or cur.kind ~= "melee" then return end
  if not force and cur.qAt and now - cur.qAt < 0.1 then return end
  cur.qAt = now
  local q, qid = S.QueuedSwing()
  if q ~= cur.queued then
    cur.queued = q
    local c = S.KindColour(q and "queue" or "melee")
    cur.col = c
    S.SetCol(bar, c)
    bar.name:SetText(q or "Melee")
    setIcon(q and S.SpellIcon(qid) or S.MeleeIcon())
  end
end
-- the global cooldown: the game's GCD spell (61304), or a just-cast spell's own cooldown when it's GCD-long
local function spellCD(id)
  if C_Spell and C_Spell.GetSpellCooldown then
    local ok, info = pcall(C_Spell.GetSpellCooldown, id)
    if ok and type(info) == "table" then return info.startTime, info.duration end
  end
  if GetSpellCooldown then
    local ok, st, d = pcall(GetSpellCooldown, id)
    if ok then return st, d end
  end
end
local function gcdFrom(id)
  local st, d = spellCD(id)
  if secret(st) or secret(d) or type(st) ~= "number" or type(d) ~= "number" then return false end
  if st > 0 and d > 0.5 and d <= 1.6 then S.gcdS, S.gcdD = st, d return true end
  return false
end
function S.ReadGCD(spellID)
  if not S.Get("gcd") then return end
  if gcdFrom(61304) then return end
  if spellID ~= nil and not secret(spellID) then gcdFrom(spellID) end
end
local function extras(now)
  -- GCD spark
  local sparkOn = false
  if S.gcdS and S.Get("gcd") then
    local v = (now - S.gcdS) / S.gcdD
    if v >= 0 and v < 1 then
      bar.spark:ClearAllPoints()
      bar.spark:SetPoint("CENTER", bar.sb, "LEFT", sbWidth() * v, 0)
      sparkOn = true
    elseif v >= 1 then S.gcdS = nil end
  end
  bar.spark:SetShown(sparkOn)
  -- off-hand line
  local ohOn = false
  if S.ohT0 and S.Get("offHand") and S.Get("melee") then
    local v = (now - S.ohT0) / S.ohDur
    if v <= 1 then bar.oh:SetValue(v) ohOn = true
    elseif S.melee and now - S.ohT0 <= S.ohDur + 5 then bar.oh:SetValue(1) ohOn = true
    else S.ohT0 = nil end
  end
  bar.oh:SetShown(ohOn)
end

-- melee without the game's swing event: an estimate (a swing when you start, then one every weapon speed)
local function meleeSpeed()
  if S.hasSwing and S.mspeed then return S.mspeed end
  local okS, sp = pcall(UnitAttackSpeed, "player")
  if okS and type(sp) == "number" and not secret(sp) and sp > 0.3 and sp < 8 then S.mspeed = sp end
  return S.mspeed or 2
end
local function startMelee()
  local now = GetTime()
  local dur = meleeSpeed()
  local t0 = S.meleeT0 or now
  if S.hasSwing then
    if not S.meleeT0 or now - t0 > dur + 5 then hide() return end
  else
    while now - t0 > dur do t0 = t0 + dur end
    S.meleeT0 = t0
  end
  cur = { kind = "melee", t0 = t0, dur = dur }
  paint("melee", "Melee", S.MeleeIcon())
end
-- after a cast: the wait for the next shot, the next swing, or nothing
local function afterCast()
  if S.Get("shots") and S.auto and S.lastShot and S.interval then
    cur = { kind = "shot", t0 = S.lastShot, dur = S.interval }
    paint("shot", S.shotName or "Shoot", S.ShotIcon())
  elseif S.Get("melee") and S.melee then
    startMelee()
  else
    hide()
  end
end

local function startCast(channel, spellID)
  if not bar or not S.Get("casts") then return end
  local name, icon
  pcall(function() name, _, icon = (channel and UnitChannelInfo or UnitCastingInfo)("player") end)
  if spellID == nil then
    pcall(function()
      if channel then spellID = select(8, UnitChannelInfo("player")) else spellID = select(9, UnitCastingInfo("player")) end
    end)
  end
  cur = { kind = channel and "channel" or "cast" }
  -- the game's own clock for this cast, handed to the bar (it runs by itself, hidden values and all)
  local fn = channel and UnitChannelDuration or UnitCastingDuration
  if fn and bar.sb.SetTimerDuration then
    local okD, obj = pcall(fn, "player")
    if okD and obj then
      local E = Enum or {}
      local dir = E.StatusBarTimerDirection and (channel and E.StatusBarTimerDirection.RemainingTime or E.StatusBarTimerDirection.ElapsedTime)
      local interp = E.StatusBarInterpolation and E.StatusBarInterpolation.Immediate
      if pcall(bar.sb.SetTimerDuration, bar.sb, obj, interp, dir) then cur.obj = obj end
    end
  end
  if not cur.obj then
    local okI, _, _, _, s, e = pcall(channel and UnitChannelInfo or UnitCastingInfo, "player")
    if okI and type(s) == "number" and type(e) == "number" and not secret(s) and not secret(e) and e > s then
      cur.t0, cur.dur = s / 1000, (e - s) / 1000
    else
      cur.t0, cur.dur = GetTime(), 1.5
    end
    bar.sb:SetMinMaxValues(0, 1)
  end
  paint(cur.kind, name, icon, S.CastColour(cur.kind, name, spellID))
  local dur = cur.dur
  if not dur then
    local okI, _, _, _, s, e = pcall(UnitCastingInfo, "player")
    if okI and type(s) == "number" and type(e) == "number" and not secret(s) and not secret(e) and e > s then dur = (e - s) / 1000 end
  end
  if not dur and cur.obj and cur.obj.GetTotalDuration then
    local okT, d = pcall(cur.obj.GetTotalDuration, cur.obj)
    if okT and type(d) == "number" and not secret(d) then dur = d end
  end
  showLag(cur.kind, dur)
end
-- the end of a cast: full and a quick flash when it went off, red "Interrupted" when it didn't
function S.CastEnd(failed)
  if not bar then return end
  if not S.Get("castFlash") then afterCast() return end
  local now = GetTime()
  if failed then cur = { kind = "fail", t0 = now, dur = 0.8 }
  else cur = { kind = "done", t0 = now, dur = 0.3, col = cur and cur.col } end
  S.castEndAt = now
  if bar.sb.ClearTimerDuration then pcall(bar.sb.ClearTimerDuration, bar.sb) end
  bar.sb:SetMinMaxValues(0, 1)
  bar.sb:SetValue(1)
  bar.time:SetText("")
  bar.lag:Hide()
  if failed then
    local c = S.SchoolColour("fail")
    S.SetCol(bar, c)
    bar.name:SetText(INTERRUPTED or "Interrupted")
    bar.flash:SetAlpha(0)
  else
    bar.flash:SetAlpha(0.6)
  end
  bar:Show()
end

local function onUpdate()
  local now = GetTime()
  extras(now)
  if not cur then return end
  if cur.kind == "done" or cur.kind == "fail" then
    local v = (now - cur.t0) / cur.dur
    bar.flash:SetAlpha(cur.kind == "done" and math.max(0, 0.6 * (1 - v)) or 0)
    if v >= 1 then
      bar.flash:SetAlpha(0)
      cur = nil
      afterCast()
    end
    return
  end
  if cur.obj then
    pcall(function() bar.time:SetFormattedText("%.1f", cur.obj:GetRemainingDuration()) end)
    return
  end
  local v = math.max(0, math.min(1, (now - cur.t0) / math.max(0.05, cur.dur)))
  bar.sb:SetMinMaxValues(0, 1)
  bar.sb:SetValue((cur.kind == "channel" or cur.chan) and (1 - v) or v)
  bar.time:SetFormattedText("%.1f", math.max(0, cur.t0 + cur.dur - now))
  if cur.kind == "test" then
    if cur.tmelee and v >= 0.5 and not cur.tq and S.Get("queueCol") then
      cur.tq = true
      local c = S.KindColour("queue")
      S.SetCol(bar, c)
      bar.name:SetText(spellName(78) or "Heroic Strike")
      setIcon(S.SpellIcon(78) or 132282)
    end
    if v >= 1 then
      cur.step = (cur.step or 1) + 1
      if cur.step > #S.TESTS then hide() else S.TestStep(cur.step) end
    end
  elseif cur.kind == "melee" then
    checkQueue(now)
    if v >= 1 then
      if not S.melee then afterCast()
      elseif S.hasSwing then
        -- full = your swing is due; the next real swing restarts it; none for 5 s and it goes
        if now - cur.t0 > cur.dur + 5 then hide() end
      else
        cur.t0, cur.dur = cur.t0 + cur.dur, meleeSpeed()
        S.meleeT0 = cur.t0
      end
    end
  elseif cur.kind == "shot" then
    -- stopped, or no shot came: in melee one missed shot is enough, else three
    local limit = S.melee and (cur.dur * 2 + 0.2) or (cur.dur * 3 + 1)
    if (not S.auto and now - cur.t0 >= cur.dur + 0.1) or now - cur.t0 > limit then
      S.auto = false
      afterCast()
    end
  elseif v >= 1 and now - cur.t0 > cur.dur + 0.5 then
    hide()
  end
end

-- a few made-up runs to see the look: a cast, a channel, a heal, a shot, a melee swing
S.TESTS = {
  { "cast", "Frostbolt", 135846, 2 }, { "channel", "Arcane Missiles", 136096, 2 }, { "cast", "Flash Heal", 135907, 1.5 },
  { "shot", "Shoot", 135474, 1.6 }, { "melee", "Melee", nil, 2.2 },
}
function S.TestStep(i)
  local t = S.TESTS[i]
  cur = { kind = "test", t0 = GetTime(), dur = t[4], step = i }
  local col = (t[1] == "cast" or t[1] == "channel") and S.CastColour(t[1], t[2]) or S.KindColour(t[1])
  if bar.sb.ClearTimerDuration then pcall(bar.sb.ClearTimerDuration, bar.sb) end
  local ic = t[3]
  if t[1] == "shot" then ic = S.ShotIcon() elseif t[1] == "melee" then ic = S.MeleeIcon() end
  paint(t[1], t[2], ic, col)
  cur.kind, cur.chan, cur.tmelee = "test", t[1] == "channel", t[1] == "melee"
  showLag(t[1], t[4])
  local now = GetTime()
  if i == 1 and S.Get("gcd") then S.gcdS, S.gcdD = now, 1.5 end
  if t[1] == "melee" and S.Get("offHand") and S.Get("melee") then S.ohT0, S.ohDur = now, 1.6 end
end
function S.Test()
  if not bar then return end
  S.TestStep(1)
end

function S.NewBar(parent, name)
  local f = CreateFrame("Frame", name, parent)
  f:SetFrameStrata("MEDIUM")
  f.bg = f:CreateTexture(nil, "BACKGROUND")
  f.bg:SetAllPoints()
  local sb = CreateFrame("StatusBar", nil, f)
  sb:SetAllPoints()
  sb:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
  sb:SetMinMaxValues(0, 1)
  sb:SetValue(0)
  f.sb = sb
  f.clip = CreateFrame("Frame", nil, f)
  f.clip:SetFrameLevel(sb:GetFrameLevel() + 1)
  f.ov = f.clip:CreateTexture(nil, "ARTWORK", nil, -1)
  for _, k in ipairs({ "shTop", "shBot", "shSide", "shL", "shR" }) do f[k] = f.clip:CreateTexture(nil, "ARTWORK") end
  f.shine = f.clip:CreateTexture(nil, "ARTWORK", nil, 1)
  f.shine:Hide()
  f.border = CreateFrame("Frame", nil, f, BackdropTemplateMixin and "BackdropTemplate" or nil)
  f.border:SetFrameLevel(sb:GetFrameLevel() + 2)
  local over = CreateFrame("Frame", nil, f)
  over:SetAllPoints()
  over:SetFrameLevel(sb:GetFrameLevel() + 3)
  f.flash = over:CreateTexture(nil, "ARTWORK")
  f.flash:SetAllPoints(sb)
  f.flash:SetColorTexture(1, 1, 1, 1)
  f.flash:SetBlendMode("ADD")
  f.flash:SetAlpha(0)
  f.lag = f.clip:CreateTexture(nil, "ARTWORK", nil, 2)
  f.lag:SetColorTexture(1, 0.2, 0.2, 0.55)
  f.lag:Hide()
  f.oh = CreateFrame("StatusBar", nil, over)
  f.oh:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
  f.oh:SetMinMaxValues(0, 1)
  f.oh:SetValue(0)
  f.oh:Hide()
  f.spark = over:CreateTexture(nil, "OVERLAY")
  f.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
  f.spark:SetBlendMode("ADD")
  f.spark:Hide()
  f.name = over:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.time = over:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  f.icon = over:CreateTexture(nil, "BORDER")
  f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  f.icon:Hide()
  return f
end
local function build()
  if bar then return end
  local f = S.NewBar(UIParent, "SwingCastForeverBar")
  -- click-through, unless unlocked: then drag it, right-click for the settings
  f:EnableMouse(false)
  f:SetMovable(true)
  f:SetClampedToScreen(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) if S.unlocked then self:StartMoving() end end)
  f:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    if self.SetUserPlaced then pcall(self.SetUserPlaced, self, false) end
    local cx, cy = self:GetCenter()
    local ux, uy = UIParent:GetCenter()
    if cx and ux then
      local x, y = math.floor(cx - ux + 0.5), math.floor(cy - uy + 0.5)
      -- the screen's middle line pulls within 10 px (Shift: free)
      if not IsShiftKeyDown() then
        if S.Get("gridSnap") then
          local g = math.max(4, S.Get("gridSize"))
          x, y = math.floor(x / g + 0.5) * g, math.floor(y / g + 0.5) * g
        end
        if math.abs(x) <= 10 then x = 0 end
      end
      S.Set("x", x) S.Set("y", y)
    end
    S.Place()
  end)
  f:SetScript("OnMouseUp", function(_, btn) if S.unlocked and btn == "RightButton" and S.OpenOptions then S.OpenOptions() end end)
  f:SetScript("OnUpdate", onUpdate)
  f:Hide()
  bar = f
  S.bar = bar
end

---------------------------------------------------------------------------
-- the grid: over the whole screen while the bar is unlocked (or /scf grid), lines out from the middle
---------------------------------------------------------------------------
local grid
local function line(vertical, off, mid, sw, sh)
  local t = grid.pool[grid.used + 1]
  if not t then t = grid:CreateTexture(nil, "BACKGROUND") grid.pool[grid.used + 1] = t end
  grid.used = grid.used + 1
  t:ClearAllPoints()
  if mid then t:SetColorTexture(1, 0.82, 0.3, 0.55) else t:SetColorTexture(1, 1, 1, 0.12) end
  if vertical then t:SetSize(1, sh) t:SetPoint("CENTER", grid, "CENTER", off, 0)
  else t:SetSize(sw, 1) t:SetPoint("CENTER", grid, "CENTER", 0, off) end
  t:Show()
end
function S.ShowGrid()
  local want = S.Get("on") and (S.gridOn or (S.unlocked and S.Get("gridShow")))
  if not want then if grid then grid:Hide() end return end
  if not grid then
    grid = CreateFrame("Frame", "SwingCastForeverGrid", UIParent)
    grid:SetAllPoints(UIParent)
    grid:SetFrameStrata("BACKGROUND")
    grid:EnableMouse(false)
    grid.pool = {}
  end
  local g = math.max(4, S.Get("gridSize"))
  local sw, sh = UIParent:GetWidth() or 0, UIParent:GetHeight() or 0
  if sw < 100 then sw = 1920 end
  if sh < 100 then sh = 1080 end
  if grid.g ~= g or grid.sw ~= sw or grid.sh ~= sh then
    grid.g, grid.sw, grid.sh, grid.used = g, sw, sh, 0
    for _, t in ipairs(grid.pool) do t:Hide() end
    line(true, 0, true, sw, sh)
    line(false, 0, true, sw, sh)
    for k = 1, math.ceil(sw / 2 / g) do line(true, k * g, false, sw, sh) line(true, -k * g, false, sw, sh) end
    for k = 1, math.ceil(sh / 2 / g) do line(false, k * g, false, sw, sh) line(false, -k * g, false, sw, sh) end
  end
  grid:Show()
end
function S.ToggleGrid()
  S.gridOn = not S.gridOn or nil
  S.ShowGrid()
end

---------------------------------------------------------------------------
-- Blizzard's cast bar and the game's own swing timer: off while this bar is on (so you don't see two)
---------------------------------------------------------------------------
S.castAnims, S.castHooked = {}, {}
local function castAnims(v, name, hide)
  local saved = S.castAnims[name]
  if (hide and saved) or (not hide and not saved) then return end
  if not hide then
    for _, e in ipairs(saved) do pcall(e[1].SetFromAlpha, e[1], e[2]) pcall(e[1].SetToAlpha, e[1], e[3]) end
    S.castAnims[name] = nil
    return
  end
  saved = {}
  for _, gk in ipairs({ "FadeOutAnim", "HoldFadeOutAnim" }) do
    local g = v[gk]
    if type(g) == "table" and type(g.GetAnimations) == "function" then
      local okL, list = pcall(function() return { g:GetAnimations() } end)
      for _, an in ipairs(okL and list or {}) do
        if type(an) == "table" and type(an.GetFromAlpha) == "function" then
          local okF, fa = pcall(an.GetFromAlpha, an)
          local okT, ta = pcall(an.GetToAlpha, an)
          if okF and okT and type(fa) == "number" and type(ta) == "number" and pcall(an.SetFromAlpha, an, 0) and pcall(an.SetToAlpha, an, 0) then
            saved[#saved + 1] = { an, fa, ta }
          end
        end
      end
    end
  end
  S.castAnims[name] = saved
end
function S.WantCastHidden()
  if not (S.Get("on") and S.Get("casts") and S.Get("hideCast")) then return false end
  local em = _G.EditModeManagerFrame
  if em and em.IsShown and em:IsShown() then return false end
  return true
end
function S.HideBlizzCast()
  local hide = S.WantCastHidden()
  for _, name in ipairs({ "PlayerCastingBarFrame", "CastingBarFrame" }) do
    local v = _G[name]
    if type(v) == "table" and v.SetAlpha then
      if not S.castHooked[name] and hooksecurefunc then
        S.castHooked[name] = true
        hooksecurefunc(v, "SetAlpha", function(self)
          if S.castHiding and not S.inSet then S.inSet = true pcall(self.SetAlpha, self, 0) S.inSet = nil end
        end)
      end
      S.castHiding = hide
      S.inSet = true
      pcall(v.SetAlpha, v, hide and 0 or 1)
      S.inSet = nil
      pcall(castAnims, v, name, hide)
    end
  end
end
function S.HideBlizzSwing()
  if not (C_CVar and C_CVar.GetCVar) or InCombatLockdown() then S.swingWaiting = true return end
  local ok, cv = pcall(C_CVar.GetCVar, "showSwingTimer")
  if not ok or cv == nil then return end -- (no such setting in this game version)
  local db = S.DB()
  local want = S.Get("on") and S.Get("hideSwing")
  if want then
    if cv ~= "0" then db.oldSwing = cv pcall(C_CVar.SetCVar, "showSwingTimer", "0") end
  elseif db.oldSwing then
    pcall(C_CVar.SetCVar, "showSwingTimer", db.oldSwing)
    db.oldSwing = nil
  end
end

---------------------------------------------------------------------------
-- events
---------------------------------------------------------------------------
local SHOTS = { [5019] = true, [75] = true, [2480] = true, [7918] = true, [7919] = true } -- Shoot (wand), Auto Shot, bow, gun, crossbow
local ev = CreateFrame("Frame")
local function onEvent(_, e, unit, a2, spellID)
  if e == "PLAYER_LOGIN" then
    build()
    S.Apply()
    return
  end
  if e == "PLAYER_REGEN_ENABLED" and S.swingWaiting then S.swingWaiting = nil S.HideBlizzSwing() end
  if not bar or not S.Get("on") then return end
  if e == "PLAYER_REGEN_DISABLED" or e == "PLAYER_REGEN_ENABLED" then
    C_Timer.After(0.1, S.Refresh)
    return
  end
  if e == "PLAYER_SWING" then
    local dur, t = unit, a2
    if secret(dur) or secret(t) or type(dur) ~= "number" or dur <= 0 then return end
    local E = Enum and Enum.PlayerSwingType
    local now = GetTime()
    -- (a cast, its flash or red "Interrupted", or a test run keeps the bar; the swing comes back after)
    local busy = cur and (cur.kind == "cast" or cur.kind == "channel" or cur.kind == "test" or cur.kind == "done" or cur.kind == "fail")
    local RANGED = (E and type(E.Ranged) == "number") and E.Ranged or 2
    local MAIN = (E and type(E.MainHand) == "number") and E.MainHand or 0
    local OFF = (E and type(E.OffHand) == "number") and E.OffHand or 1
    if t == RANGED then
      if not S.Get("shots") then return end
      S.swingRanged = true
      S.lastShot, S.interval, S.auto = now, dur, true
      if not busy then
        cur = { kind = "shot", t0 = now, dur = dur }
        paint("shot", S.shotName or "Shoot", S.ShotIcon())
      end
    elseif t == MAIN then
      if not S.Get("melee") then return end
      S.melee, S.meleeT0, S.mspeed = true, now, dur
      local liveShot = cur and cur.kind == "shot" and now - cur.t0 < cur.dur + 0.3
      if not busy and not liveShot then
        if cur and cur.kind == "shot" then S.auto = false end
        cur = { kind = "melee", t0 = now, dur = dur }
        paint("melee", "Melee", S.MeleeIcon())
        checkQueue(now, true)
      end
    elseif t == OFF then
      if not S.Get("melee") or not S.Get("offHand") then return end
      S.ohT0, S.ohDur = now, dur
    end
    return
  end
  if e == "CURRENT_SPELL_CAST_CHANGED" or e == "ACTIONBAR_UPDATE_STATE" then
    checkQueue(GetTime(), true)
    return
  end
  if e == "SPELL_UPDATE_COOLDOWN" then S.ReadGCD(S.lastSpell) return end
  if e == "PLAYER_ENTER_COMBAT" then
    S.melee = true
    if not S.hasSwing then
      S.meleeT0 = GetTime()
      if S.Get("melee") and (not cur or cur.kind == "melee") then startMelee() end
    end
    return
  end
  if e == "PLAYER_LEAVE_COMBAT" then S.melee = false checkQueue(GetTime(), true) return end
  if e == "PLAYER_EQUIPMENT_CHANGED" then
    S.wk = nil
    if cur and cur.kind == "melee" and not cur.queued then setIcon(S.MeleeIcon())
    elseif cur and cur.kind == "shot" then setIcon(S.ShotIcon()) end
    return
  end
  if e == "START_AUTOREPEAT_SPELL" then S.auto = true return end
  if e == "STOP_AUTOREPEAT_SPELL" then S.auto, S.lastShot = false, nil return end
  if unit ~= "player" then return end
  if e == "UNIT_SPELLCAST_START" or e == "UNIT_SPELLCAST_SUCCEEDED" then
    S.lastSpell = spellID
    S.ReadGCD(spellID)
  end
  if e == "UNIT_SPELLCAST_START" then startCast(false, spellID)
  elseif e == "UNIT_SPELLCAST_DELAYED" then startCast(false)
  elseif e == "UNIT_SPELLCAST_CHANNEL_START" then startCast(true, spellID)
  elseif e == "UNIT_SPELLCAST_CHANNEL_UPDATE" then startCast(true)
  elseif e == "UNIT_SPELLCAST_INTERRUPTED" then
    local k = cur and cur.kind
    if k == "cast" or k == "channel" or k == "done" or (S.castEndAt and GetTime() - S.castEndAt < 0.3 and k ~= "fail") then S.CastEnd(true) end
  elseif e == "UNIT_SPELLCAST_STOP" then
    if cur and cur.kind == "cast" then S.CastEnd(false) end
  elseif e == "UNIT_SPELLCAST_CHANNEL_STOP" then
    if cur and cur.kind == "channel" then S.CastEnd(false) end
  elseif e == "UNIT_SPELLCAST_SUCCEEDED" then
    if secret(spellID) or not SHOTS[spellID] or not S.Get("shots") then return end
    S.shotID = spellID
    local okN, n = pcall(C_Spell.GetSpellName, spellID)
    local okT, tex = pcall(C_Spell.GetSpellTexture, spellID)
    if S.swingRanged then -- (the game reports the shots: only the name and icon from here)
      if okN and type(n) == "string" and not secret(n) then S.shotName = n end
      if okT and tex then S.shotIcon = tex end
      return
    end
    -- no swing event: the gap since the last shot is the wait for the next
    local now = GetTime()
    local gap = S.lastShot and (now - S.lastShot) or nil
    if gap and gap > 0.4 and gap < 6 then S.interval = gap
    elseif not S.interval then
      local okS, speed = pcall(UnitRangedDamage, "player")
      S.interval = (okS and type(speed) == "number" and not secret(speed) and speed > 0.3 and speed < 6) and speed or 1.5
    end
    S.lastShot, S.auto = now, true
    S.shotName = (okN and type(n) == "string" and not secret(n)) and n or "Shoot"
    S.shotIcon = okT and tex or nil
    if not cur or cur.kind == "shot" or cur.kind == "melee" then
      cur = { kind = "shot", t0 = now, dur = S.interval }
      paint("shot", S.shotName, S.ShotIcon())
    end
  end
end
ev:SetScript("OnEvent", onEvent)
ev:RegisterEvent("PLAYER_LOGIN")
for _, e in ipairs({ "START_AUTOREPEAT_SPELL", "STOP_AUTOREPEAT_SPELL", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
  "PLAYER_ENTER_COMBAT", "PLAYER_LEAVE_COMBAT", "CURRENT_SPELL_CAST_CHANGED", "ACTIONBAR_UPDATE_STATE", "SPELL_UPDATE_COOLDOWN", "PLAYER_EQUIPMENT_CHANGED" }) do pcall(ev.RegisterEvent, ev, e) end
for _, e in ipairs({ "UNIT_SPELLCAST_START", "UNIT_SPELLCAST_STOP", "UNIT_SPELLCAST_INTERRUPTED", "UNIT_SPELLCAST_DELAYED",
  "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP", "UNIT_SPELLCAST_CHANNEL_UPDATE", "UNIT_SPELLCAST_SUCCEEDED" }) do
  if not pcall(ev.RegisterUnitEvent, ev, e, "player") then pcall(ev.RegisterEvent, ev, e) end
end
S.hasSwing = pcall(ev.RegisterEvent, ev, "PLAYER_SWING") and true or false
S.OnEvent = onEvent -- (for the tests)

-- every setting change comes through here
function S.Apply()
  build()
  S.Place()
  bar:EnableMouse(S.unlocked and true or false)
  if not S.Get("on") then cur = nil end
  S.Refresh()
  S.HideBlizzCast()
  S.HideBlizzSwing()
end
function S.SetUnlocked(on)
  S.unlocked = on and true or nil
  S.Apply()
end
function S.Reset()
  local db = S.DB()
  local keep = db.oldSwing
  for k in pairs(db) do db[k] = nil end
  db.oldSwing = keep
  S.Apply()
end
-- Edit Mode open: Blizzard's cast bar shows again, so it can be placed there
C_Timer.After(1, function()
  local em = _G.EditModeManagerFrame
  if em and em.HookScript then
    em:HookScript("OnShow", function() S.HideBlizzCast() end)
    em:HookScript("OnHide", function() S.HideBlizzCast() end)
  end
end)
