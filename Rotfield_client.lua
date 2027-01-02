-- ROTFIELD: turn-based survival roguelike. Put in StarterPlayer > StarterPlayerScripts as a LocalScript.
local Players = game:GetService("Players")
local CAS = game:GetService("ContextActionService")
local UIS = game:GetService("UserInputService")

local SIZE, VW, VH = 720, 35, 25
local ZOOMS, zoom = {{21,15}, {35,25}, {55,39}, {81,57}}, 2
local rng = Random.new()
local map, loot, zombies, inv, p, log, over

local ITEMS = {"rotten food","saucepan","arm splint","cane","canned beans","canned soup","crackers","dry rice","pasta","flour","sugar","salt","oats","peanut butter","jam","chocolate","jerky","apple","potato","onion","cooked rice","cooked pasta","porridge","stew","flatbread","baked potato","trail mix","water","dirty water","soda","juice","tea bag","coffee","hot tea","hot coffee","bandage","antibiotics","painkillers","disinfectant","sterile bandage","leg splint","rag","bedsheet","towel","thread","leather scrap","wood","plank","stick","scrap","pipe","wire","nails","duct tape","rope","glue","plastic bottle","tin can","paper","candle","bleach","charcoal","battery","radio part","circuit board","light bulb","broken radio","hammer","saw","sewing kit","lighter","matches","pot","pan","wrench","scissors","needle","jeans","t-shirt","leather belt","backpack","knife","kitchen knife","hatchet","bat","nail bat","crowbar","frying club","screwdriver","spear","knife spear","pitchfork","Alley Scrapping","The Heavy End","Keen Edges","Point First","Sheds and Sundries","Patch Them Up","Close Quarters","Footwork","Wire and Solder","The Patient Stitch","One Pot Meals","Living Off Lots"}
local WEIGHT = {["saucepan"]=0.7, ["arm splint"]=0.3, cane=0.6, ["rotten food"]=0.2, ["canned beans"]=0.5, ["canned soup"]=0.5, ["crackers"]=0.2, ["dry rice"]=1, ["pasta"]=0.5, ["flour"]=1, ["sugar"]=0.5, ["salt"]=0.3, ["oats"]=0.8, ["peanut butter"]=0.5, ["jam"]=0.4, ["chocolate"]=0.1, ["jerky"]=0.2, ["apple"]=0.2, ["potato"]=0.2, ["onion"]=0.1, ["cooked rice"]=0.6, ["cooked pasta"]=0.6, ["porridge"]=0.6, ["stew"]=0.8, ["flatbread"]=0.3, ["baked potato"]=0.2, ["trail mix"]=0.3, ["water"]=1, ["dirty water"]=1, ["soda"]=0.4, ["juice"]=1, ["tea bag"]=0.01, ["coffee"]=0.2, ["hot tea"]=0.4, ["hot coffee"]=0.4, ["bandage"]=0.1, ["antibiotics"]=0.1, ["painkillers"]=0.05, ["disinfectant"]=0.3, ["sterile bandage"]=0.1, ["leg splint"]=0.4, ["rag"]=0.1, ["bedsheet"]=0.8, ["towel"]=0.4, ["thread"]=0.02, ["leather scrap"]=0.2, ["wood"]=2, ["plank"]=1.5, ["stick"]=0.3, ["scrap"]=1, ["pipe"]=1.5, ["wire"]=0.3, ["nails"]=0.2, ["duct tape"]=0.2, ["rope"]=0.8, ["glue"]=0.2, ["plastic bottle"]=0.05, ["tin can"]=0.05, ["paper"]=0.1, ["candle"]=0.2, ["bleach"]=1, ["charcoal"]=0.5, ["battery"]=0.4, ["radio part"]=1.2, ["circuit board"]=0.2, ["light bulb"]=0.1, ["broken radio"]=1, ["hammer"]=0.8, ["saw"]=0.7, ["sewing kit"]=0.2, ["lighter"]=0.05, ["matches"]=0.05, ["pot"]=1, ["pan"]=0.9, ["wrench"]=0.9, ["scissors"]=0.1, ["needle"]=0.01, ["jeans"]=0.6, ["t-shirt"]=0.2, ["leather belt"]=0.3, ["backpack"]=0.9, ["knife"]=0.3, ["kitchen knife"]=0.25, ["hatchet"]=0.9, ["bat"]=1.1, ["nail bat"]=1.3, ["crowbar"]=2, ["frying club"]=1.4, ["screwdriver"]=0.2, ["spear"]=1.8, ["knife spear"]=1.9, ["pitchfork"]=2.2}
local ITEM_GLYPH = {["saucepan"]="(", ["arm splint"]="&", cane="*", ["rotten food"]="%", ["canned beans"]="%", ["canned soup"]="%", ["crackers"]="%", ["dry rice"]="%", ["pasta"]="%", ["flour"]="%", ["sugar"]="%", ["salt"]="%", ["oats"]="%", ["peanut butter"]="%", ["jam"]="%", ["chocolate"]="%", ["jerky"]="%", ["apple"]="%", ["potato"]="%", ["onion"]="%", ["cooked rice"]="%", ["cooked pasta"]="%", ["porridge"]="%", ["stew"]="%", ["flatbread"]="%", ["baked potato"]="%", ["trail mix"]="%", ["water"]="!", ["dirty water"]="!", ["soda"]="!", ["juice"]="!", ["tea bag"]="*", ["coffee"]="*", ["hot tea"]="!", ["hot coffee"]="!", ["bandage"]="&", ["antibiotics"]="&", ["painkillers"]="&", ["disinfectant"]="&", ["sterile bandage"]="&", ["leg splint"]="&", ["rag"]="*", ["bedsheet"]="*", ["towel"]="*", ["thread"]="*", ["leather scrap"]="*", ["wood"]="*", ["plank"]="*", ["stick"]="*", ["scrap"]="*", ["pipe"]="*", ["wire"]="*", ["nails"]="*", ["duct tape"]="*", ["rope"]="*", ["glue"]="*", ["plastic bottle"]="*", ["tin can"]="*", ["paper"]="*", ["candle"]="*", ["bleach"]="*", ["charcoal"]="*", ["battery"]="$", ["radio part"]="$", ["circuit board"]="$", ["light bulb"]="$", ["broken radio"]="$", ["hammer"]="(", ["saw"]="(", ["sewing kit"]="(", ["lighter"]="(", ["matches"]="(", ["pot"]="(", ["pan"]="(", ["wrench"]="(", ["scissors"]="(", ["needle"]="(", ["jeans"]="[", ["t-shirt"]="[", ["leather belt"]="[", ["backpack"]="[", ["knife"]=")", ["kitchen knife"]=")", ["hatchet"]=")", ["bat"]=")", ["nail bat"]=")", ["crowbar"]=")", ["frying club"]=")", ["screwdriver"]=")", ["spear"]=")", ["knife spear"]=")", ["pitchfork"]=")"}
local WEAPONS = {
	["knife"]={damage=3, cost=70, draw=100, reach=1, kind="cutting", smash=2},
	["kitchen knife"]={damage=3, cost=72, draw=100, reach=1, kind="cutting", smash=1},
	["hatchet"]={damage=6, cost=100, draw=150, reach=1, kind="cutting", smash=10},
	["bat"]={damage=5, cost=110, draw=150, reach=1, kind="bashing", smash=16},
	["nail bat"]={damage=7, cost=115, draw=150, reach=1, kind="bashing", smash=16},
	["crowbar"]={damage=6, cost=120, draw=170, reach=1, kind="bashing", smash=24},
	["hammer"]={damage=3, cost=90, draw=120, reach=1, kind="bashing", smash=8},
	["frying club"]={damage=4, cost=110, draw=150, reach=1, kind="bashing", smash=10},
	["screwdriver"]={damage=2, cost=65, draw=90, reach=1, kind="piercing", smash=1},
	["spear"]={damage=6, cost=130, draw=200, reach=2, kind="piercing", smash=6},
	["knife spear"]={damage=8, cost=130, draw=200, reach=2, kind="piercing", smash=6},
	["pitchfork"]={damage=7, cost=140, draw=200, reach=2, kind="piercing", smash=6},
}
local CLOTHES = {
	["t-shirt"]={covers={"torso"}, layer=1, armor=0, enc=3, storage=0, kg=0.2},
	["hoodie"]={covers={"torso","arms"}, layer=2, armor=1, enc=8, storage=1, kg=0.6},
	["leather jacket"]={covers={"torso","arms"}, layer=2, armor=4, enc=12, storage=2, kg=1.5},
	["winter coat"]={covers={"torso","arms"}, layer=3, armor=3, enc=20, storage=4, kg=2},
	["firefighter coat"]={covers={"torso","arms"}, layer=3, armor=5, enc=28, storage=3, kg=4},
	["police vest"]={covers={"torso"}, layer=3, armor=6, enc=14, storage=2, kg=3},
	["jeans"]={covers={"legs"}, layer=1, armor=1, enc=5, storage=2, kg=0.6},
	["cargo pants"]={covers={"legs"}, layer=1, armor=1, enc=6, storage=4, kg=0.7},
	["sweatpants"]={covers={"legs"}, layer=1, armor=0, enc=3, storage=1, kg=0.4},
	["sneakers"]={covers={"legs"}, layer=3, armor=0, enc=2, storage=0, kg=0.6},
	["work boots"]={covers={"legs"}, layer=3, armor=2, enc=8, storage=0, kg=1.4},
	["work gloves"]={covers={"arms"}, layer=3, armor=2, enc=8, storage=0, kg=0.2},
	["beanie"]={covers={"head"}, layer=1, armor=0, enc=0, storage=0, kg=0.1},
	["hard hat"]={covers={"head"}, layer=3, armor=3, enc=5, storage=0, kg=0.5},
	["bike helmet"]={covers={"head"}, layer=3, armor=3, enc=4, storage=0, kg=0.4},
	["riot helmet"]={covers={"head"}, layer=3, armor=7, enc=14, storage=0, kg=1.6},
	["leather belt"]={covers={"torso"}, layer=3, armor=0, enc=1, storage=1, kg=0.3},
	["satchel"]={covers={"torso"}, layer=3, armor=0, enc=5, storage=4, kg=0.5},
	["backpack"]={covers={"torso"}, layer=3, armor=0, enc=12, storage=10, kg=0.9},
}
for name, c in CLOTHES do
	if not WEIGHT[name] then table.insert(ITEMS, name) end
	WEIGHT[name], ITEM_GLYPH[name] = c.kg, "["
end
local FOOD = {["rotten food"]={8, -5}, ["canned beans"]={30, 5}, ["canned soup"]={22, 18}, ["crackers"]={14, -4}, ["oats"]={10, 0}, ["peanut butter"]={25, -6}, ["jam"]={10, 0}, ["chocolate"]={9, 0}, ["jerky"]={18, -6}, ["apple"]={8, 6}, ["potato"]={6, 0}, ["onion"]={4, 2}, ["cooked rice"]={35, 0}, ["cooked pasta"]={35, 0}, ["porridge"]={32, 12}, ["stew"]={48, 20}, ["flatbread"]={22, 0}, ["baked potato"]={18, 0}, ["trail mix"]={28, -4}, ["water"]={0, 35}, ["dirty water"]={0, 30}, ["soda"]={4, 22}, ["juice"]={5, 30}, ["hot tea"]={0, 32}, ["hot coffee"]={0, 25}}
local QUALITY = { -- which items can do which jobs
	cut={"knife","kitchen knife","scissors","hatchet"}, hammer={"hammer","crowbar","wrench"}, saw={"saw","hatchet"},
	sew={"sewing kit","needle"}, fire={"lighter","matches"}, cook={"pot","saucepan","pan"}, boil={"pot","saucepan","tin can"}}
local rgb = Color3.fromRGB
local TILES = { -- glyph, foreground, background
	["."]={".",rgb(120,190,80),rgb(34,62,28)},          -- grass
	[","]={'"',rgb(175,200,70),rgb(44,66,26)},          -- tall brush
	["T"]={"♣",rgb(80,220,90),rgb(18,48,22)},           -- tree
	["~"]={"≈",rgb(150,210,255),rgb(24,70,140)},        -- water
	[":"]={"·",rgb(215,215,205),rgb(118,118,112)},      -- sidewalk
	["a"]={" ",rgb(120,120,125),rgb(48,48,54)},         -- asphalt
	["y"]={"│",rgb(255,210,40),rgb(48,48,54)},          -- centre line
	["f"]={"0",rgb(190,245,255),rgb(92,64,40)},        -- window frame with glass
	["O"]={"0",rgb(150,130,110),rgb(92,64,40)},        -- empty window frame
	["C"]={"▤",rgb(210,200,180),rgb(110,100,90)}, -- counter
	["S"]={"≡",rgb(230,190,130),rgb(100,70,45)}, -- shelves
	["F"]={"▯",rgb(230,245,255),rgb(110,125,135)}, -- fridge
	["D"]={"▦",rgb(220,170,110),rgb(105,68,40)}, -- dresser
	["M"]={"+",rgb(255,120,120),rgb(150,150,150)}, -- medicine cabinet
	["W"]={"π",rgb(220,220,220),rgb(90,75,55)}, -- workbench
	["_"]={"·",rgb(190,150,105),rgb(92,64,40)},         -- wood floor
	["#"]={"#",rgb(235,230,220),rgb(140,128,118)},      -- wall
	["o"]={"=",rgb(190,245,255),rgb(70,120,140)},       -- window
	["+"]={"+",rgb(255,215,140),rgb(140,85,35)},        -- closed door
	["/"]={"'",rgb(255,215,140),rgb(92,64,40)},         -- open door
}

-- Sounds are found by file name: a Sound object beside this script, then SOUND_IDS, then
-- Studio's content/sounds/rotfield folder. Credits are in CREDITS.md inside rotfield_sounds.zip.
local SOUND_IDS = {} -- for publishing, e.g. hit_1 = "rbxassetid://123"
local VARIANTS = {step_grass=6, step_brush=10, step_floor=6, step_road=9, hit=5, hit_blunt=2, hit_sharp=3, hit_pierce=3}
local VOLUME = {step_grass=1, step_brush=1.1, step_floor=0.3, step_road=1, hit=1, hit_blunt=1, hit_sharp=1, hit_pierce=1} -- relative loudness, from the sound pack's config
local sounds, lastPick = {}, {}
local function play(name)
	local file, count = name, VARIANTS[name]
	if count then -- random recording, never the same one twice running
		local i = math.random(1, count)
		if i == lastPick[name] then i = i % count + 1 end
		lastPick[name] = i
		file = name.."_"..i
	end
	local sound = script.Parent:FindFirstChild(file)
	if not (sound and sound:IsA("Sound")) then
		sound = sounds[file]
		if not sound then
			sound = Instance.new("Sound")
			sound.SoundId = SOUND_IDS[file] or "rbxasset://sounds/rotfield/"..file..".ogg"
			sound.Volume = 0.6 * (VOLUME[name] or 0.8)
			sound.Parent = game:GetService("SoundService")
			sounds[file] = sound
		end
	end
	game:GetService("SoundService"):PlayLocalSound(sound)
end
local KIND_SOUND = {bashing="hit_blunt", cutting="hit_sharp", piercing="hit_pierce"}
local STEP_SOUND = {["."]="step_grass", [","]="step_brush", ["_"]="step_floor", ["/"]="step_floor"} -- others: road
local CUES = { -- log text -> sounds
	{"You smash", "smash_glass"}, {"Glass breaks", "smash_glass"}, {"Whack", "smash_fail"},
	{"You open the door", "door_open"}, {"You close the door", "door_close"}, {"A door bursts open", "door_break"},
	{"You hit for", "hit"}, {"It drops", "zombie_death"}, {"claws your", "zombie_attack", "hurt"}, {"YOU DIED", "death"},
}

local function trait(name) return p.traits[name] == true end

local function msg(s)
	for _, cue in CUES do
		if string.find(s, cue[1], 1, true) then
			for i = 2, #cue do
				play(cue[i] == "hit" and WEAPONS[p.wield] and KIND_SOUND[WEAPONS[p.wield].kind] or cue[i])
			end
		end
	end
	table.insert(log, s)
	if #log > 10 then table.remove(log, 1) end
end
local POCKETS = { -- per garment: how many, litres, kg, longest item (cm), moves to reach in
	jeans={4,0.75,2,17,100}, ["cargo pants"]={6,1.2,3,20,100}, sweatpants={2,0.75,1,17,120}, hoodie={1,2,2,30,100},
	["leather jacket"]={2,1.5,3,25,120}, ["winter coat"]={4,2,3,30,150}, ["firefighter coat"]={4,2,4,40,150},
	["police vest"]={4,1,2,30,100}, ["work boots"]={2,0.3,0.5,22,200}, satchel={1,8,8,35,250},
	backpack={1,30,20,60,350}, ["leather belt"]={1,3,4,90,80}}
local BULK = { -- litres, cm (anything unlisted is sized by its weight)
	saucepan={2,28},
	["plastic bottle"]={0.6,17},
	spear={3,150}, ["knife spear"]={3,150}, pitchfork={5,150}, pipe={1.5,90}, plank={3,90}, wood={3,40}, stick={0.5,60},
	bat={1.5,85}, ["nail bat"]={1.7,85}, crowbar={1,75}, saw={1,55}, ["frying club"]={2.5,90}, hammer={0.6,33},
	hatchet={0.8,38}, ["kitchen knife"]={0.2,30}, knife={0.2,22}, wrench={0.4,25}, screwdriver={0.15,20},
	bedsheet={4,25}, towel={2,25}, pot={3,25}, pan={2,45}, backpack={5,45}, jeans={1.5,30}, ["winter coat"]={6,40},
	["firefighter coat"]={7,45}, ["leather jacket"]={4,40}, water={0.6,17}, ["dirty water"]={0.6,17}, bleach={1.2,28}}
local function bulk(item)
	local b = BULK[item]
	if b then return b[1], b[2] end
	return math.max(0.05, WEIGHT[item] * 1.1), 12
end
local function makePockets(garment)
	local list, d = {}, POCKETS[garment]
	if d then
		for _ = 1, d[1] do table.insert(list, {vol=d[2], kg=d[3], len=d[4], cost=d[5], items={}}) end
	end
	return list
end
local function findPocket(item)
	local vol, len = bulk(item)
	local best = nil
	for _, store in p.stores do
		for _, pk in store do
			if len <= pk.len and (not best or pk.cost < best.cost) then
				local v, kg = vol, WEIGHT[item]
				for _, other in pk.items do v += bulk(other) kg += WEIGHT[other] end
				if v <= pk.vol and kg <= pk.kg then best = pk end
			end
		end
	end
	return best
end
local Life = {} -- shared table, to stay under the 200-local limit
-- guns: ammo, magazine, spread, damage, range, moves to fire, moves to reload, recoil, noise radius, skill
Life.GUNS = {
	["9mm pistol"]={"9mm rounds", 15, 8, 14, 20, 60, 200, 35, 35, "handguns", kg=0.9, len=20},
	[".22 rifle"]={".22 rounds", 10, 4, 10, 30, 90, 300, 12, 20, "rifles", kg=2.5, len=100},
	["hunting rifle"]={".308 rounds", 5, 2, 30, 45, 110, 400, 60, 55, "rifles", kg=3.8, len=112},
	["pump shotgun"]={"shotgun shells", 6, 6, 28, 12, 100, 600, 55, 45, "shotguns", kg=3.4, len=100},
	["submachine gun"]={"9mm rounds", 30, 10, 14, 18, 80, 300, 25, 40, "submachine guns", kg=2.9, len=60, burst=3},
	["hunting bow"]={"arrows", 1, 7, 12, 18, 130, 80, 10, 4, "archery", kg=1.2, len=130},
}
Life.AMMO = {["9mm rounds"]=0.012, [".22 rounds"]=0.004, [".308 rounds"]=0.025, ["shotgun shells"]=0.045, arrows=0.05}
for name, g in Life.GUNS do
	table.insert(ITEMS, name) WEIGHT[name], ITEM_GLYPH[name], BULK[name] = g.kg, ")", {g.kg, g.len}
end
for name, kg in Life.AMMO do
	table.insert(ITEMS, name) WEIGHT[name], ITEM_GLYPH[name], BULK[name] = kg, "=", {kg*2, name == "arrows" and 60 or 4}
end
for name, c in {holster={0.1, {"legs"}, 1,2,3,24,80}, ["gun sling"]={0.2, {"torso"}, 1,6,5,130,120}} do
	table.insert(ITEMS, name) WEIGHT[name], ITEM_GLYPH[name] = c[1], "["
	CLOTHES[name] = {covers=c[2], layer=3, armor=0, enc=2, storage=0, kg=c[1]}
	POCKETS[name] = {c[3], c[4], c[5], c[6], c[7]}
end
Life.PERISH = {apple=4, potato=8, onion=8, ["cooked rice"]=1.5, ["cooked pasta"]=1.5, porridge=1, stew=1.5, flatbread=3, ["baked potato"]=1.5} -- days
Life.CONCEAL = {C=60, S=70, D=70, M=55, F=90, W=40} -- percent of you the furniture hides
Life.MODES = { -- cost multiplier, stamina per step, noise radius
	walk={1, 0.7, 6}, run={0.5, 4.9, 9}, crouch={2, 0.7, 3}, crawl={6, 0.7, 0}}
function Life.mode() -- what you're actually doing: ruined legs can override your choice
	local bad = (p.parts["left leg"] <= 0 and 1 or 0) + (p.parts["right leg"] <= 0 and 1 or 0)
	if bad == 2 or (bad == 1 and p.wield ~= "cane") then return "crawl" end
	if bad == 1 and p.mode == "run" then return "walk" end
	return p.mode
end
function Life.cover(x, y) -- furniture you're ducked behind
	local low = Life.mode() == "crouch" or Life.mode() == "crawl"
	return low and math.max(math.abs(x-p.x), math.abs(y-p.y)) == 1 and (Life.CONCEAL[map[y][x]] or 0) > 30
end
local function add(item, n)
	for _ = 1, n or 1 do
		if Life.PERISH[item] and p.turn > Life.PERISH[item]*86400 then item = "rotten food" end -- anything left lying about has turned
		local pk = findPocket(item)
		if pk then table.insert(pk.items, item)
		elseif not p.wield then p.wield = item
		else
			local k = p.y * SIZE + p.x
			loot[k] = loot[k] or {}
			table.insert(loot[k], item)
			msg("No room: the "..item.." lands at your feet.")
			continue
		end
		inv[item] = (inv[item] or 0) + 1
		if Life.PERISH[item] then
			p.rot[item] = p.rot[item] or {}
			table.insert(p.rot[item], p.turn + Life.PERISH[item]*86400)
		end
	end
end
local function pocketOf(item)
	local best, at = nil, nil
	for _, store in p.stores do
		for _, pk in store do
			local i = table.find(pk.items, item)
			if i and (not best or pk.cost < best.cost) then best, at = pk, i end
		end
	end
	return best, at
end
local function access(item)
	if p.wield == item then return 0 end
	local pk = pocketOf(item)
	return pk and pk.cost or 0
end
local function remove(item, keep) -- keep: the item still exists, so whatever is inside it stays there
	local pk, i = pocketOf(item)
	if pk then table.remove(pk.items, i) elseif p.wield == item then p.wield = nil else return end
	inv[item] -= 1
	if p.rot[item] then table.remove(p.rot[item], 1) end
	local packed = p.packed[item]
	if not keep and packed and #packed > inv[item] then
		for _, inside in table.remove(packed) do add(inside) end
	end
end
local function has(item, n) return (inv[item] or 0) >= (n or 1) end
local function key(x, y) return y * SIZE + x end
local function tile(x, y) return (map[y] and map[y][x]) or "#" end
function Life.active() -- zombies close enough to matter
	local stamp = (p.turn//5)*1000000 + (p.x//8)*1000 + p.y//8
	if Life.list ~= zombies or Life.count ~= #zombies or Life.stamp ~= stamp then
		local near = {}
		for _, z in zombies do
			if math.abs(z.x-p.x) <= 80 and math.abs(z.y-p.y) <= 80 then table.insert(near, z) end
		end
		Life.near, Life.list, Life.count, Life.stamp = near, zombies, #zombies, stamp
	end
	return Life.near
end
local function zombieAt(x, y)
	for _, z in Life.active() do
		if z.x == x and z.y == y and not z.dead then return z, table.find(zombies, z) end
	end
	return nil
end
local function clock() return (p.start + p.turn / 3600) % 24 end
local function night() local h = clock() return h >= 20 or h < 6 end

local CELL, CELLS = 24, 30
local over_map -- over_map[cy][cx] = terrain letter
local MOVE_OK = {["."]=true, [":"]=true, ["a"]=true, ["y"]=true}

local function addZombie(x, y)
	table.insert(zombies, {x=x, y=y, hp=rng:NextInteger(8,14), alert=0, speed=rng:NextInteger(65,90), moves=0})
end

local function spawn(minDist)
	if p.noZombies then return end
	local near = 0
	for _, z in zombies do
		if math.abs(z.x-p.x) < 30 and math.abs(z.y-p.y) < 30 then near += 1 end
	end
	if near >= 14 then return end
	for _ = 1, 50 do
		local x, y = p.x + rng:NextInteger(-28,28), p.y + rng:NextInteger(-28,28)
		local t = tile(x,y)
		if MOVE_OK[t] and not zombieAt(x,y) and math.abs(x-p.x)+math.abs(y-p.y) > minDist then
			addZombie(x, y)
			return
		end
	end
end

local function place(x, y, item)
	local k = key(x, y)
	loot[k] = loot[k] or {}
	for _ = 1, Life.AMMO[item] and rng:NextInteger(4, 15) or 1 do table.insert(loot[k], item) end
end

local FURN = { -- tile: name, seconds to take apart, what you get
	C={"counter", 300, {plank=3, nails=1}}, S={"shelves", 240, {plank=3, nails=1}}, D={"dresser", 300, {plank=4, nails=2}},
	M={"medicine cabinet", 120, {scrap=1, nails=1}}, W={"workbench", 420, {plank=4, pipe=1, nails=2}},
	F={"fridge", 600, {scrap=4, pipe=2, wire=3}}}
local FURNITURE = { -- tile: {max items, chance each slot is filled, loot}
	dining = {"C", 2, .5, {"plastic bottle","tin can","paper","salt","candle","soda","water","crackers"}},
	bar = {"S", 4, .65, {"soda","juice","water","jerky","chocolate","matches","lighter","rag"}},
	office = {"D", 3, .55, {"paper","paper","battery","circuit board","duct tape","scissors","coffee","painkillers","broken radio"}},
	armory = {"D", 3, .55, {"knife","bat","crowbar","bandage","battery","rope","leather belt","circuit board"}},
	firegear = {"S", 4, .65, {"hatchet","crowbar","rope","bandage","leg splint","towel","pipe","water"}},
	pews = {"C", 1, .25, {"paper","candle","matches","bedsheet","water"}},
	desks = {"C", 2, .5, {"paper","paper","scissors","glue","chocolate","apple","backpack"}},
	clothes = {"D", 4, .75, {"t-shirt","jeans","leather belt","backpack","towel","bedsheet","thread","sewing kit","needle"}},
	auto = {"W", 3, .65, {"plastic bottle","wrench","scrap","pipe","wire","battery","duct tape","rag","bleach","glue"}},
	crates = {"S", 5, .7, {"plastic bottle","plank","wood","nails","rope","scrap","pipe","canned beans","canned soup","dry rice","flour","bedsheet","light bulb"}},
	farm = {"S", 4, .65, {"potato","onion","apple","oats","rope","pitchfork","saw","hatchet","wood","plank"}},
	vault = {"M", 3, .4, {"paper","leather scrap","chocolate","lighter"}},
	mail = {"S", 4, .5, {"paper","paper","backpack","chocolate","battery","sewing kit","trail mix","light bulb"}},
	kitchen = {"C", 4, .7, {"saucepan","plastic bottle","kitchen knife","pot","pan","tin can","matches","lighter","salt","sugar","tea bag","coffee","candle","scissors"}},
	pantry = {"S", 5, .75, {"plastic bottle","canned beans","canned soup","crackers","dry rice","pasta","flour","oats","peanut butter","jam","salt","water"}},
	fridge = {"F", 4, .6, {"apple","potato","onion","juice","soda","water","jam"}},
	dresser = {"D", 4, .65, {"t-shirt","jeans","leather belt","bedsheet","towel","rag","thread","sewing kit","needle","backpack","battery"}},
	bathroom = {"M", 3, .65, {"bandage","painkillers","disinfectant","towel","bleach","scissors","antibiotics"}},
	workbench = {"W", 4, .7, {"hammer","saw","wrench","screwdriver","nails","duct tape","wire","glue","scrap","pipe","rope","plank","hatchet","crowbar","broken radio"}},
	shop_food = {"S", 5, .8, {"canned beans","canned soup","crackers","chocolate","jerky","soda","water","pasta","dry rice","trail mix","matches","battery"}},
	meds = {"M", 5, .7, {"arm splint","cane","bandage","sterile bandage","antibiotics","painkillers","disinfectant","leg splint","water"}},
	tools = {"S", 5, .75, {"hammer","saw","wrench","screwdriver","nails","duct tape","wire","rope","pipe","plank","hatchet","crowbar","battery","light bulb","charcoal","pitchfork"}},
	books = {"S", 3, .55, {"Alley Scrapping","The Heavy End","Keen Edges","Point First","Sheds and Sundries","Patch Them Up","Close Quarters","Footwork","Wire and Solder","The Patient Stitch","One Pot Meals","Living Off Lots","paper","paper","candle"}},
	parts = {"W", 4, .7, {"circuit board","wire","battery","broken radio","scrap","duct tape","light bulb"}},
}
for set, extra in {
	clothes = {"hoodie","winter coat","cargo pants","sweatpants","sneakers","beanie","satchel","leather jacket"},
	dresser = {"hoodie","sweatpants","sneakers","beanie","cargo pants"},
	firegear = {"firefighter coat","work boots","work gloves","hard hat"},
	armory = {"police vest","riot helmet","work boots"},
	auto = {"work gloves","work boots"}, tools = {"work gloves","hard hat","work boots"},
	crates = {"hard hat","work gloves","winter coat"}, mail = {"satchel","bike helmet"},
} do
	for _, item in extra do table.insert(FURNITURE[set][4], item) end
end

FURNITURE.guns = {"D", 3, .6, {"9mm rounds","9mm rounds",".22 rounds",".22 rounds",".308 rounds","shotgun shells","shotgun shells","arrows",
	"9mm pistol",".22 rifle","hunting rifle","pump shotgun","hunting bow","holster","gun sling"}}
for set, extra in {armory={"9mm rounds","9mm rounds","9mm pistol","shotgun shells","pump shotgun","holster","gun sling","submachine gun"},
	farm={".22 rounds",".22 rifle","shotgun shells"}, dresser={"9mm rounds"}, workbench={".22 rounds","arrows"}} do
	for _, item in extra do table.insert(FURNITURE[set][4], item) end
end

local BUILDINGS = { -- map letter, furniture found there
	house = {"H", {"kitchen","kitchen","pantry","fridge","dresser","dresser","bathroom","workbench","pantry","dresser"}},
	store = {"S", {"shop_food","shop_food","shop_food","shop_food","fridge","shop_food","shop_food"}},
	pharmacy = {"P", {"meds","meds","meds","shop_food","meds","bathroom"}},
	hardware = {"W", {"tools","tools","tools","workbench","tools","tools"}},
	library = {"L", {"books","books","books","books","books","books","books","books"}},
	bookstore = {"B", {"books","books","books","books","books","pantry"}},
	["gs"] = {"gs", {"shop_food","shop_food","fridge","auto","auto"}},
	["rs"] = {"rs", {"kitchen","kitchen","fridge","pantry","dining","dining","dining"}},
	["br"] = {"br", {"bar","bar","bar","fridge","dining","dining"}},
	["cl"] = {"cl", {"meds","meds","meds","bathroom","office","office"}},
	["ch"] = {"ch", {"pews","pews","pews","pews","office"}},
	["pd"] = {"pd", {"armory","armory","office","office","office"}},
	["fd"] = {"fd", {"firegear","firegear","firegear","kitchen","dresser"}},
	["sc"] = {"sc", {"desks","desks","desks","desks","books","office"}},
	["of"] = {"of", {"office","office","office","office","office","pantry"}},
	["cs"] = {"cs", {"clothes","clothes","clothes","clothes","clothes"}},
	["lq"] = {"lq", {"bar","bar","bar","bar","shop_food"}},
	["ga"] = {"ga", {"auto","auto","auto","workbench","workbench"}},
	["wh"] = {"wh", {"crates","crates","crates","crates","crates","crates","crates"}},
	["bk"] = {"bk", {"office","office","office","vault"}},
	["po"] = {"po", {"mail","mail","mail","office"}},
	["mo"] = {"mo", {"dresser","dresser","dresser","bathroom","bathroom","kitchen"}},
	["cb"] = {"cb", {"dresser","pantry","kitchen","workbench"}},
	["bn"] = {"bn", {"farm","farm","farm","farm","workbench"}},
	shelter = {"E", {"pantry","pantry","bathroom","dresser","dresser"}},
	gn = {"gn", {"guns","guns","guns","guns","office"}},
	radio = {"R", {"parts","parts","parts","pantry"}},
}

local PLANS = { -- original floor plans, 20x20, entrance on the bottom edge
	house = {
		"####o######o########",
		"#DD___#FCCCC_______#",
		"#_____#____________#",
		"o_____#______CC____o",
		"#_____+____________#",
		"#D____#____________#",
		"###+########+#######",
		"#M____#____________#",
		"o_____#____________o",
		"#M____+____________#",
		"#######____________#",
		"#DD___#____SS______#",
		"#_____#____________#",
		"o_____+____________o",
		"#_____#____#####+###",
		"#D____#____#WW_____#",
		"######o##++#_______#",
		".......:::.#______W#",
		".......:::.o_______#",
		".......:::.#########",
	},
	store = {
		"####################",
		"#SSSSS__#FFFF__SSSS#",
		"#_______+__________#",
		"#_______#__________#",
		"#########__________#",
		"#S________________S#",
		"#S__SS__SS__SS__SSS#",
		"#S__SS__SS__SS__SSS#",
		"#S__SS__SS__SS___SS#",
		"o___SS__SS__SS_____o",
		"#___SS__SS__SS_____#",
		"o__________________o",
		"#__________________#",
		"#CCC___CCC_________#",
		"#__________________#",
		"#_________________F#",
		"##oooo##++##oooo####",
		"::::::::::::::::::::",
		"::::::::::::::::::::",
		"::::::::::::::::::::",
	},
	church = {
		".....##########.....",
		".....#___CC___#.....",
		".....o________o.....",
		".....#________#.....",
		"..####________####..",
		"..#D_#________#_S#..",
		"..#__+________+__#..",
		"..#D_#________#_S#..",
		"..####________####..",
		".....oCCC__CCCo.....",
		".....#________#.....",
		".....#CCC__CCC#.....",
		".....o________o.....",
		".....#CCC__CCC#.....",
		".....#________#.....",
		".....oCCC__CCCo.....",
		".....#________#.....",
		".....####++####.....",
		"....::::::::::::....",
		"....::::::::::::....",
	},
	police = {
		"####################",
		"#DDDD#___o___o___o##",
		"#____+___#___#___###",
		"#____#___#___#___###",
		"#____##+###+###+####",
		"######_____________#",
		"#DDD_#_____________#",
		"#____+_____________#",
		"#____#######+#######",
		"######D___#____D___#",
		"#D___#____#________#",
		"#____+____+__CC____o",
		"#____#____#________#",
		"#D___#____#____D___#",
		"###########________#",
		"o__SS_+____________o",
		"#_____#_CC____CC___#",
		"####oo#o###++###oo##",
		"::::::::::::::::::::",
		"::::::::::::::::::::",
	},
	warehouse = {
		"####################",
		"#SS_SS_SS__SS_SS_SS#",
		"#SS_SS_SS__SS_SS_SS#",
		"#SS_SS_SS__SS_SS_SS#",
		"#SS_SS_SS__SS_SS_SS#",
		"#__________________#",
		"#__________________#",
		"#SS_SS_SS__SS_SS_SS#",
		"#SS_SS_SS__SS_SS_SS#",
		"#SS_SS_SS__SS_SS_SS#",
		"#SS_SS_SS__SS_SS_SS#",
		"#__________________#",
		"#__________________#",
		"####+##############o",
		"#WWW___#___________#",
		"#______+___________#",
		"######o####++++#####",
		"::::::::::::::::::::",
		"::::::::::::::::::::",
		"::::::::::::::::::::",
	},
	library = {
		"####################",
		"#SSSSSSSSSSSSSSSSSS#",
		"#__________________#",
		"o_SSSSSS____SSSSSS_o",
		"#__________________#",
		"#_SSSSSS____SSSSSS_#",
		"o__________________o",
		"#_SSSSSS____SSSSSS_#",
		"#__________________#",
		"o_SSSSSS____SSSSSS_o",
		"#__________________#",
		"###+#########+######",
		"#D___#______#__CC__#",
		"#____#______o______#",
		"o__________________o",
		"#___CC________CC___#",
		"###oo####++####oo###",
		"....::::::::::::....",
		"....::::::::::::....",
		"....::::::::::::....",
	},
	school = {
		"####################",
		"#CC_CC_o#_CC_CC_CC_#",
		"#______#___________#",
		"#CC_CC_#_CC_CC_CC__o",
		"#______+___________#",
		"#CC_CC_#___________#",
		"########___#########",
		"#SSSS__#___#_CC_CC_#",
		"#______+___+_______#",
		"#SSSS__#___#_CC_CC_#",
		"########___#_______#",
		"#DD____#___#_CC_CC_#",
		"#______+___+_______#",
		"#DD____#___#########",
		"########___#FF_CCC_#",
		"o__________+_______o",
		"#__________#_______#",
		"####oo#++######oo###",
		"::::::::::::::::::::",
		"::::::::::::::::::::",
	},
}
PLANS.motel = {
	"####################",
	"#M_#DD#M_#DD#M_#DD_#",
	"#+_#__#+_#__#+_#___#",
	"#_____#_____#______#",
	"##o+####o+####o+####",
	"::::::::::::::::::::",
	"::::::::::::::::::::",
	"##o+####o+####::::::",
	"#_____#_____#:::::::",
	"#+_#__#+_#__#:::::::",
	"#M_#DD#M_#DD#:::::::",
	"##############::::::",
	"::::::::::::::::::::",
	"::::::::::::::######",
	"::::::::::::::#CC__#",
	"::::::::::::::o____#",
	"::::::::::::::+____#",
	"::::::::::::::o__DD#",
	"::::::::::::::######",
	"::::::::::::::::::::",
}
PLANS.gas = {
	"####################",
	"#WW____#FFFFFF_____#",
	"#______#___________#",
	"#______+___________#",
	"#______#__SS__SS___#",
	"###++###__SS__SS___o",
	":::::::#__SS__SS___#",
	":::::::o___________o",
	":::::::#_______CCC_#",
	":::::::####o++o#####",
	"::::::::::::::::::::",
	"::::::::::::::::::::",
	":::#::::::#::::::#::",
	"::::::::::::::::::::",
	"::::::::::::::::::::",
	":::#::::::#::::::#::",
	"::::::::::::::::::::",
	"::::::::::::::::::::",
	"::::::::::::::::::::",
	"::::::::::::::::::::",
}
PLANS.fire = {
	"####################",
	"#DD_DD_#CCCC___#SSS#",
	"#______#_______#___#",
	"#______+_______+___#",
	"#DD_DD_#__CC___#SSS#",
	"####+########+######",
	"#__________________#",
	"o__________________o",
	"#_____#______#_____#",
	"o__________________o",
	"#SS___#______#___SS#",
	"#SS________________#",
	"#__________________#",
	"###++++##++++##+####",
	"::::::::::::::::::::",
	"::::::::::::::::::::",
	"::::::::::::::::::::",
	"::::::::::::::::::::",
	"::::::::::::::::::::",
	"::::::::::::::::::::",
}
local PLAN_FOR = {pharmacy="store", hardware="store", bookstore="library", clothing="store", cs="store", lq="store",
	ch="church", pd="police", wh="warehouse", sc="school", house="house", store="store", library="library", mo="motel", gs="gas", fd="fire"}

-- a big shell split into four rooms, for kinds without their own plan
local function shell()
	local rows = {}
	local sx, sy = rng:NextInteger(7,12), rng:NextInteger(7,11)
	for y = 1, 20 do
		local line = ""
		for x = 1, 20 do
			local c = "_"
			if y == 20 then c = ":"
			elseif x == 1 or x == 20 or y == 1 or y == 19 then c = (x+y) % 3 == 0 and "o" or "#"
			elseif x == sx or y == sy then c = "#" end
			if y == 19 and (x == 4 or x == 16) then c = "+" end
			if (x == sx and (y == sy//2+1 or y == sy+4)) or (y == sy and (x == sx//2+1 or x == sx+4)) then c = "+" end
			line ..= c
		end
		rows[y] = line
	end
	return rows
end

local function building(ox, oy, kind)
	p.sites[kind] = p.sites[kind] or {}
	table.insert(p.sites[kind], {ox, oy})
	local def = BUILDINGS[kind]
	local plan = PLANS[PLAN_FOR[kind]] or shell()
	-- turn the entrance towards a neighbouring street
	local cx, cy, turns = ox//CELL, oy//CELL, 0
	for _, side in {{0,1,0}, {-1,0,1}, {0,-1,2}, {1,0,3}} do
		local row = over_map[cy+side[2]]
		local n = row and row[cx+side[1]]
		if n and string.match(n, "^r%d") then turns = side[3] break end
	end
	local spots = {}
	for r = 0, 19 do
		for c = 0, 19 do
			local x, y = c, r
			for _ = 1, turns do x, y = 19 - y, x end
			local mx, my = ox + 3 + x, oy + 3 + y
			local t = string.sub(plan[r+1], c+1, c+1)
			local room = plan[r+1]
			if t ~= "." then map[my][mx] = t end
			if t == "_" and PLANS[PLAN_FOR[kind]] == nil then -- shells get furniture along walls
				local wall = c == 1 or c == 18 or r == 1 or r == 17
				local door = string.sub(room, c, c) == "+" or string.sub(room, c+2, c+2) == "+"
					or (r > 0 and string.sub(plan[r], c+1, c+1) == "+") or string.sub(plan[r+2], c+1, c+1) == "+"
				if wall and not door then table.insert(spots, {mx, my}) end
			elseif FURN[t] then
				table.insert(spots, {mx, my, t})
			end
		end
	end
	local used = {}
	local function stock(spot, set)
		table.insert(used, spot)
		for _ = 1, set[2] do
			if rng:NextNumber() < set[3] then place(spot[1], spot[2], set[4][rng:NextInteger(1,#set[4])]) end
		end
	end
	if PLANS[PLAN_FOR[kind]] then
		for _, spot in spots do
			-- use this building's own loot for that kind of furniture, if it has any
			local choices = {}
			for _, name in def[2] do
				if FURNITURE[name][1] == spot[3] then table.insert(choices, FURNITURE[name]) end
			end
			local set = choices[1] and choices[rng:NextInteger(1,#choices)] or FURNITURE[def[2][rng:NextInteger(1,#def[2])]]
			if rng:NextNumber() < 0.45 then stock(spot, set) end
		end
	else
		for i = 1, #def[2]*2 do
			if #spots == 0 then break end
			local spot = table.remove(spots, rng:NextInteger(1,#spots))
			local set = FURNITURE[def[2][(i-1) % #def[2] + 1]]
			map[spot[2]][spot[1]] = set[1]
			stock(spot, set)
		end
	end
	if kind == "radio" then
		for _, item in {"radio part","battery","scrap"} do
			local spot = used[rng:NextInteger(1,#used)]
			place(spot[1], spot[2], item)
		end
	end
end

local function newGame()
	map, loot, zombies, inv, log, over = {}, {}, {}, {}, {}, false
	p = {x=12*CELL+9, y=12*CELL+9, cx=12, cy=12, pain=0, hunger=10, thirst=10, bleed={}, infection=0, known={}, turn=0, moves=0, last=0, seen={}}
	p.skills = {}
	p.stats, p.creating, p.row, p.name = {str=8, dex=8, int=8, per=8}, true, 1, "Survivor"
	p.traits, p.job, p.tab = {}, 1, 1
	p.scen, p.sites, p.start, p.stamina, p.fatigue = 1, {}, 8, 100, 0
	p.loaded, p.sway, p.mode, p.rot, p.splint = {}, 100, "walk", {}, {}
	p.worn, p.stores, p.packed = {"t-shirt","jeans","sneakers"}, {}, {}
	for i, garment in p.worn do p.stores[i] = makePockets(garment) end
	for _, skill in {"melee","unarmed","bashing","cutting","piercing","dodging","first aid","fabrication","electronics","tailoring","cooking","survival","marksmanship","handguns","rifles","shotguns","submachine guns","archery"} do p.skills[skill] = {level=0, xp=0} end
	p.parts = {head=100, torso=100, ["left arm"]=100, ["right arm"]=100, ["left leg"]=100, ["right leg"]=100}
	local size = CELL * CELLS
	over_map = {}
	local road = {} -- road[cy*CELLS+cx] = connections: 1 north, 2 east, 4 south, 8 west
	local function link(x, y, dx, dy, steps)
		for _ = 1, steps do
			local a, b = y*CELLS+x, (y+dy)*CELLS+x+dx
			local out = dx == 1 and 2 or dx == -1 and 8 or dy == 1 and 4 or 1
			local back = dx == 1 and 8 or dx == -1 and 2 or dy == 1 and 1 or 4
			road[a] = bit32.bor(road[a] or 0, out)
			road[b] = bit32.bor(road[b] or 0, back)
			x += dx y += dy
		end
	end
	-- seven cities out of nine districts; district 4 (the middle) is always one, and you start there
	local isCity, cities, others = {[4]=true}, {4}, {0,1,2,3,5,6,7,8}
	for _ = 1, 6 do
		local d = table.remove(others, rng:NextInteger(1,#others))
		isCity[d] = true
		table.insert(cities, d)
	end
	for n, d in cities do
		local x, y = (d % 3)*10 + 2, (d // 3)*10 + 2
		link(x,y, 1,0, 3) link(x,y+3, 1,0, 3) link(x,y, 0,1, 3) link(x+3,y, 0,1, 3) -- ring road
		if n > 1 then -- highway from the previous city
			local from = cities[n-1]
			local fx, fy = (from % 3)*10 + 2, (from // 3)*10 + 2
			if fx ~= x then link(fx, fy, math.sign(x-fx), 0, math.abs(x-fx)) end
			if fy ~= y then link(x, fy, 0, math.sign(y-fy), math.abs(y-fy)) end
		end
	end
	for cy = 0, CELLS-1 do
		over_map[cy] = {}
		for cx = 0, CELLS-1 do
			local i = cy*CELLS+cx
			local city = isCity[(cy//10)*3 + cx//10] and cx%10 >= 1 and cx%10 <= 6 and cy%10 >= 1 and cy%10 <= 6
			local beside = (cx > 0 and road[i-1]) or (cx < CELLS-1 and road[i+1]) or road[i-CELLS] or road[i+CELLS]
			over_map[cy][cx] = road[i] and "r"..road[i] or city and "town" or (beside and rng:NextNumber() < 0.1) and "town" or (rng:NextNumber() < 0.65 and "F" or ".")
		end
	end
	-- three radio stations, each in a different corner, never on a road
	local corners = {{0,0}, {27,0}, {0,27}, {27,27}}
	table.remove(corners, rng:NextInteger(1,4))
	for _, c in corners do
		local cx, cy
		repeat cx, cy = c[1]+rng:NextInteger(0,2), c[2]+rng:NextInteger(0,2)
		until not road[cy*CELLS+cx]
		over_map[cy][cx] = "radio"
	end

	local woods = {} -- forest regions, noted before towns rename them
	for i = 0, CELLS*CELLS-1 do woods[i] = over_map[i//CELLS][i%CELLS] == "F" end
	local salt = rng:NextInteger(1, 100000)
	local function ground(x, y)
		if x < 1 or y < 1 or x > size or y > size then return nil end
		if x == 1 or y == 1 or x == size or y == size then return "#" end
		local h = (x*374761393 + y*668265263 + salt*2246822519) % 2147483647
		h = ((h % 65536) * 40503 + h // 65536) % 100003
		local r = h / 100003
		local trees = woods[(y-1)//CELL*CELLS + (x-1)//CELL] and 0.22 or 0.02
		return r < trees and "T" or r < trees+0.07 and "," or "."
	end
	for y = 1, size do
		map[y] = setmetatable({}, {__index = function(row, x)
			local t = ground(x, y)
			if t then rawset(row, x, t) end
			return t
		end})
	end

	-- a winding river down the gap west of the middle city; roads painted later bridge it
	local seed = rng:NextNumber(0, 100)
	for y = 2, size-1 do
		local mid = math.floor(8.5*CELL + math.noise(y/60, seed) * 22)
		for x = mid-4, mid+4 do map[y][x] = "~" end
	end

	-- streets are 11 wide: sidewalks at 7-8 and 16-17, asphalt 9-15, centre line 12
	local function fill(ox, oy, x1, y1, x2, y2, tileName)
		for y = oy+y1, oy+y2 do
			for x = ox+x1, ox+x2 do
				if x > 1 and y > 1 and x < size and y < size and not (tileName == ":" and map[y][x] == "a") then
					map[y][x] = tileName
				end
			end
		end
	end
	local function arm(m, bit, inner) -- rectangle for one connection, inset for asphalt
		if bit32.band(m, bit) == 0 then return nil end
		local lo, hi = 7 + inner, 17 - inner
		if bit == 1 then return lo, 1, hi, hi elseif bit == 4 then return lo, lo, hi, CELL
		elseif bit == 8 then return 1, lo, hi, hi else return lo, lo, CELL, hi end
	end
	local function paintRoad(ox, oy, m)
		for _, pass in {{0, ":"}, {2, "a"}} do
			for _, bit in {1,2,4,8} do
				local x1, y1, x2, y2 = arm(m, bit, pass[1])
				if x1 then fill(ox, oy, x1, y1, x2, y2, pass[2]) end
			end
		end
		local ways = 0
		for _, bit in {1,2,4,8} do
			if bit32.band(m, bit) ~= 0 then ways += 1 end
		end
		for along = 1, CELL do
			local junction = ways > 2 and along >= 9 and along <= 15
			if along % 4 < 2 and not junction then
				if bit32.band(m, along < 12 and 1 or 4) ~= 0 then fill(ox, oy, 12, along, 12, along, "y") end
				if bit32.band(m, along < 12 and 8 or 2) ~= 0 then fill(ox, oy, along, 12, along, 12, "y") end
			end
		end
	end

	local DECK, deck = {"gn","gn","house","house","house","house","house","house","house","house","house","house","house","house","house","house","store","store","store","store","pharmacy","pharmacy","pharmacy","hardware","hardware","hardware","library","library","bookstore","bookstore","gs","gs","gs","rs","rs","rs","rs","br","br","cl","cl","ch","ch","pd","pd","fd","fd","sc","sc","sc","of","of","of","of","of","cs","cs","cs","lq","lq","ga","ga","ga","wh","wh","bk","bk","po","po","mo","mo","mo"}, {}
	for cy = 0, CELLS-1 do
		for cx = 0, CELLS-1 do
			local ox, oy, terrain = cx*CELL, cy*CELL, over_map[cy][cx]
			if road[cy*CELLS+cx] then
				paintRoad(ox, oy, road[cy*CELLS+cx])
			elseif (terrain == "F" or terrain == ".") and rng:NextNumber() < 0.04 then
				local kind = terrain == "F" and "cb" or "bn" -- lone places out in the country
				building(ox, oy, kind)
				over_map[cy][cx] = kind
			elseif terrain == "town" or terrain == "radio" then
				local kind = "radio"
				if terrain == "town" then
					if #deck == 0 then deck = table.clone(DECK) end
					kind = table.remove(deck, rng:NextInteger(1,#deck))
				end
				building(ox, oy, kind)
				over_map[cy][cx] = BUILDINGS[kind][1]
				for _ = 1, rng:NextInteger(1,4) do
					local x, y = ox + rng:NextInteger(2,CELL-1), oy + rng:NextInteger(2,CELL-1)
					if MOVE_OK[map[y][x]] and math.abs(x-p.x)+math.abs(y-p.y) > 14 then addZombie(x, y) end
				end
			elseif terrain == "." and rng:NextNumber() < 0.4 then
				for y = oy+6, oy+17 do
					for x = ox+5, ox+19 do
						if ((x-ox-12)/7)^2 + ((y-oy-11.5)/6)^2 <= 1 then map[y][x] = "~" end
					end
				end
			end
		end
	end
	building(18*CELL, 13*CELL, "shelter") -- just outside the middle city, never on a road
	over_map[13][18] = "shelter"
	add("plastic bottle") add("canned beans", 2) add("water", 2) add("rag", 2)
	msg("Find 3 radio parts, 2 batteries and 2 scrap, then craft the beacon.")
	msg("Press m for the map. R marks a radio station once you get close.")
end

local MOVE_COST = {["."]=100, [":"]=100, a=100, y=100, C=200, S=200, F=200, D=200, M=200, W=200, f=400, O=300, ["_"]=100, ["/"]=120, [","]=160} -- 100 moves = 1 second at speed 100

local SKILLS = {"melee","unarmed","bashing","cutting","piercing","dodging","first aid","fabrication","electronics","tailoring","cooking","survival","marksmanship","handguns","rifles","shotguns","submachine guns","archery"}
local BOOKS = { -- title: skill it teaches, highest level it can take you to
	["Close Quarters"]={skill="melee", max=5},
	["Footwork"]={skill="dodging", max=5},
	["Wire and Solder"]={skill="electronics", max=5},
	["The Patient Stitch"]={skill="tailoring", max=5},
	["One Pot Meals"]={skill="cooking", max=5},
	["Living Off Lots"]={skill="survival", max=5},
	["Alley Scrapping"]={skill="unarmed", max=4},
	["The Heavy End"]={skill="bashing", max=5},
	["Keen Edges"]={skill="cutting", max=5},
	["Point First"]={skill="piercing", max=5},
	["Sheds and Sundries"]={skill="fabrication", max=5},
	["Patch Them Up"]={skill="first aid", max=5},
}
local WEAPON_SKILL = {}
for name, w in WEAPONS do WEAPON_SKILL[name] = w.kind end

local CAPACITY = 12

local function level(skill) return p.skills[skill].level end
local function practice(skill, xp, cap)
	local sk = p.skills[skill]
	cap = cap or 10
	if sk.level >= cap then return end
	local learn = (1 + (2*p.stats.int + p.stats.per)/24) * (1 + p.stats.int/40) / 2.4
	sk.xp += xp * learn * (trait("Quick Study") and 1.25 or 1) * (trait("Slow Learner") and 0.75 or 1)
	while sk.xp >= (sk.level+1)*100 and sk.level < cap do
		sk.xp -= (sk.level+1)*100
		sk.level += 1
		msg("Your "..skill.." skill is now "..sk.level..".")
	end
end
for title in BOOKS do WEIGHT[title] = 0.5 end

local function label(item)
	return BOOKS[item] and item.." ("..BOOKS[item].skill..")" or item
end

local function enc(region) -- percent hindrance, with a penalty for doubling up a layer
	local total, layers = 0, {}
	for _, item in p.worn do
		local c = CLOTHES[item]
		if table.find(c.covers, region) then
			total += c.enc
			if layers[c.layer] and c.enc > 0 then total += 5 end
			layers[c.layer] = true
		end
	end
	return total
end
local function armor(region)
	local total = trait("Thick Skin") and 1 or 0
	for _, item in p.worn do
		if table.find(CLOTHES[item].covers, region) then total += CLOTHES[item].armor end
	end
	return total
end
local FOOTWEAR = {sneakers=true, ["work boots"]=true}
-- Step cost multiplier from leg and foot encumbrance: each has a free allowance, then diminishing returns.
-- Legs count twice as much as feet.
local function gearMoveFactor()
	local feet = 0
	for _, item in p.worn do
		if FOOTWEAR[item] then feet += CLOTHES[item].enc end
	end
	local legs = enc("legs") - feet
	local legScore = 19 / (19 + math.max(0, legs - 6) / 3)
	local footScore = 19 / (19 + math.max(0, feet - 5) / 3)
	return (1/footScore + 2/legScore) / 3 * (trait("Long Stride") and 0.9 or 1) * (trait("Bad Knees") and 1.1 or 1)
end

local function capacity() return 13 + 4 * p.stats.str + (trait("Strong Back") and 10 or 0) end

local function load_()
	local total = 0
	for item, n in inv do total += WEIGHT[item] * n end
	for _, item in p.worn do total += WEIGHT[item] end
	for item, list in p.packed do
		for i = 1, math.min(#list, inv[item] or 0) do
			for _, inside in list[i] do total += WEIGHT[inside] end
		end
	end
	return total
end

local function owned()
	local list = {}
	for _, item in ITEMS do
		if has(item) then table.insert(list, item) end
	end
	return list
end

local PARTS = {"head","torso","left arm","right arm","left leg","right leg"}
local HIT_WEIGHT = {5, 35, 18, 18, 12, 12}

local function hurt(part, n)
	p.parts[part] = math.max(0, p.parts[part] - n)
	p.pain = math.min(100, p.pain + n * 1.5)
end

local function randomPart()
	local roll = rng:NextInteger(1, 100)
	for i, w in HIT_WEIGHT do
		roll -= w
		if roll <= 0 then return PARTS[i] end
	end
	return "torso"
end

-- 1.0 when both limbs are healthy, 2.0 when both are ruined
local function limbFactor(kind)
	return 1 + (200 - p.parts["left "..kind] - p.parts["right "..kind]) / 200
end

local function speed()
	local v = 100
	if p.hunger >= 60 then v -= 10 end
	if p.hunger >= 85 then v -= 10 end
	if p.thirst >= 60 then v -= 10 end
	if p.thirst >= 85 then v -= 15 end
	v -= math.floor(p.pain / 3)
	if p.fatigue >= 60 then v -= 10 end
	if p.fatigue >= 85 then v -= 10 end
	if p.infection > 0 then v -= 10 end
	v -= math.ceil(math.max(0, load_() - capacity()) * 3) -- overloaded
	return math.max(25, v)
end

local OPAQUE = {["#"]=true, ["+"]=true, ["T"]=true} -- windows ("o") can be seen through

-- walks a straight line between two tiles; the end tiles themselves never block
local function canSee(x0, y0, x1, y1)
	local dx, dy = math.abs(x1-x0), -math.abs(y1-y0)
	local sx, sy = math.sign(x1-x0), math.sign(y1-y0)
	local err, x, y = dx + dy, x0, y0
	while x ~= x1 or y ~= y1 do
		local e2 = 2*err
		if e2 >= dy then err += dy x += sx end
		if e2 <= dx then err += dx y += sy end
		if (x ~= x1 or y ~= y1) and (OPAQUE[tile(x, y)] or Life.cover(x, y)) then return false end
	end
	return true
end

local function zombieStep(z) -- performs one action and returns its move cost
	local dx, dy = p.x - z.x, p.y - z.y
	local dist = math.max(math.abs(dx), math.abs(dy))
	if dist <= (night() and 3 or 40) and canSee(z.x, z.y, p.x, p.y) then
		z.alert, z.tx, z.ty = 30, p.x, p.y -- remembers where it last saw you
	end
	if dist == 1 then
		if rng:NextNumber() < 0.65 then
			practice("dodging", 4)
			if rng:NextNumber() < 0.04 * level("dodging") + (p.stats.dex - 8) * 0.02 - enc("torso")/400 then msg("You dodge the zombie.") return 100 end
			local part = randomPart()
			local region = string.find(part, "arm") and "arms" or string.find(part, "leg") and "legs" or part
			local dmg = math.floor(rng:NextInteger(3,8) * (part == "head" and 1.5 or 1)) - rng:NextInteger(0, armor(region))
			if dmg <= 0 then msg("Your clothing stops the zombie's claws.") return 100 end
			dmg = math.max(1, math.floor(dmg * 84 / (60 + 3 * p.stats.str) + 0.5))
			hurt(part, dmg)
			p.hurt = true
			msg("A shambler claws your "..part.."!")
			if rng:NextNumber() < 0.2 then p.bleed[part] = trait("Bleeder") and 80 or 40 msg("Your "..part.." is bleeding.") end
			if p.infection == 0 and rng:NextNumber() < 0.06 then p.infection = 1 msg("The wound is infected.") end
		end
		return 100
	end
	if z.tx and z.x == z.tx and z.y == z.ty then z.alert, z.tx = 0, nil end
	if z.tx then dx, dy = z.tx - z.x, z.ty - z.y end
	local sx, sy = math.sign(dx), math.sign(dy)
	if z.alert <= 0 or not z.tx then
		if rng:NextNumber() < 0.7 then return 100 end
		sx, sy = rng:NextInteger(-1,1), rng:NextInteger(-1,1)
	end
	local first, second = {sx,0}, {0,sy}
	if math.abs(dy) > math.abs(dx) then first, second = second, first end
	for _, d in {{sx,sy}, first, second} do
		local nx, ny = z.x + d[1], z.y + d[2]
		local t = tile(nx, ny)
		if t == "o" and z.alert > 0 then
			if rng:NextNumber() < 0.15 then map[ny][nx] = "f" msg("Glass breaks!") end
			return 100
		elseif t == "+" and z.alert > 0 then
			if rng:NextNumber() < 0.08 then map[ny][nx] = "/" msg("A door bursts open!") end
			return 100
		elseif (d[1] ~= 0 or d[2] ~= 0) and MOVE_COST[t] and not zombieAt(nx,ny) and not (nx==p.x and ny==p.y) then
			z.x, z.y = nx, ny
			return math.ceil(MOVE_COST[t] * ((d[1] ~= 0 and d[2] ~= 0) and math.sqrt(2) or 1))
		end
	end
	return 100
end

function Life.remove(item) -- take one out of a pocket or your hands
	for _, store in p.stores do
		for _, pk in store do
			local i = table.find(pk.items, item)
			if i then table.remove(pk.items, i) inv[item] -= 1 table.remove(p.rot[item], 1) return end
		end
	end
	if p.wield == item then p.wield = nil inv[item] -= 1 table.remove(p.rot[item], 1) end
end
local function passSecond()
	p.turn += 1
	p.hunger = math.min(100, p.hunger + 100/172800 * (trait("Light Eater") and 0.7 or 1) * (trait("Big Appetite") and 1.5 or 1))
	p.thirst = math.min(100, p.thirst + 100/86400 * (trait("Always Parched") and 1.5 or 1))
	if p.hunger >= 100 and p.turn % 300 == 0 then hurt("torso", 1) end
	if p.thirst >= 100 and p.turn % 120 == 0 then hurt("torso", 1) end
	if p.turn % 10 == 0 then p.pain = math.max(0, p.pain - 1) end
	for part, left in p.bleed do
		if left % 5 == 0 then hurt(part, 1) end
		p.bleed[part] = left > 1 and left - 1 or nil
	end
	if p.infection > 0 then p.infection += 100/86400 end
	for part, done in p.splint do
		if p.turn >= done then
			p.splint[part], p.parts[part] = nil, 25
			msg("Your "..part.." has knit enough to use.")
		end
	end
	p.stamina = math.min(100, p.stamina + ((p.hunger >= 60 or p.thirst >= 60 or p.fatigue >= 60) and 0.4 or 1))
	if p.sleeping then p.fatigue = math.max(0, p.fatigue - 100/25200)
	else p.fatigue = math.min(100, p.fatigue + 100/57600) end
	if p.turn % 3600 == 0 then
		for item, dates in p.rot do
			while dates[1] and dates[1] <= p.turn and (inv[item] or 0) > 0 do
				Life.remove(item)
				add("rotten food")
				msg("Your "..item.." has gone bad.")
			end
		end
	end
	if p.hunger < 60 and p.thirst < 60 and not next(p.bleed) and p.turn % 300 == 0 then
		for _, part in PARTS do
			if p.parts[part] > 0 then p.parts[part] = math.min(100, p.parts[part]+1) end
		end
	end
	for _, z in p.sleeping or Life.active() do -- asleep, only the ones nearby are tracked
		if math.abs(z.x-p.x) > 65 or math.abs(z.y-p.y) > 65 then continue end
		z.moves += z.speed
		while z.moves > 0 do z.moves -= zombieStep(z) end
		z.alert = math.max(0, z.alert - 1)
	end
	if not p.sleeping and p.turn % (night() and 45 or 120) == 0 then spawn(14) end
	if p.parts.head <= 0 or p.parts.torso <= 0 or p.infection >= 100 then
		over = true
		msg("YOU DIED after "..p.turn.." seconds. Press Q (shift+q).")
	end
end

local function danger()
	for _, z in Life.active() do
		if math.abs(z.x-p.x) + math.abs(z.y-p.y) <= 6 and canSee(p.x, p.y, z.x, z.y) then return true end
	end
	return false
end

-- Spends moves, advancing the world. Long (interruptible) actions return false if stopped.
local function spend(cost, long)
	p.last, p.hurt = cost, false
	p.moves -= cost
	while p.moves < 0 and not over do
		p.moves += speed()
		passSecond()
		if long and (p.hurt or danger()) and p.moves < 0 then
			p.moves = 0
			msg("Interrupted by danger!")
			return false
		end
	end
	return not over
end

local function attack(z, i)
	local w = WEAPONS[p.wield]
	local dmg = rng:NextInteger(2,5) + (w and w.damage or 0)
	local skill = WEAPON_SKILL[p.wield] or "unarmed"
	dmg += math.floor(level(skill) * 0.8 + level("melee") * 0.4 + (p.stats.str - 8) * 0.75)
	practice(skill, 8)
	practice("melee", 4)
	if p.stamina < 25 then dmg = math.max(1, dmg - 2) end
	p.stamina = math.max(0, p.stamina - (w and w.cost or 60)/20)
	z.hp -= dmg
	z.alert, z.tx, z.ty = 30, p.x, p.y
	dmg = math.max(1, math.floor(dmg / limbFactor("arm")))
	msg("You hit for "..dmg..".")
	if z.hp <= 0 then
		zombies[i].dead = true
		table.remove(zombies, i)
		msg("It drops.")
		if rng:NextNumber() < 0.4 then add("rag") msg("You tear off a rag.") end
	end
	spend(math.floor((w and w.cost or 60) * limbFactor("arm") * (1 + enc("arms")/100) - (p.stats.dex - 8) // 2))
end

function Life.chance(g, x, y) -- percent, from distance, how steady you are and your skill
	local dist = math.sqrt((x-p.x)^2 + (y-p.y)^2)
	local skill = (level(g[10]) + level("marksmanship")) / 2
	local spread = g[3] + p.sway + math.max(0, 10 - skill)*2.5 - (p.stats.per - 8) - (p.stats.dex - 8)/2
	local scale = g[10] == "shotguns" and 220 or 120
	return math.clamp(math.floor(100 / (1 + math.max(1, spread) * dist / scale)), 2, 97)
end
function Life.targets()
	local g, list = Life.GUNS[p.wield], {}
	for _, z in Life.active() do
		if (z.x-p.x)^2 + (z.y-p.y)^2 <= g[5]^2 and canSee(p.x, p.y, z.x, z.y) then table.insert(list, z) end
	end
	table.sort(list, function(a, b) return (a.x-p.x)^2 + (a.y-p.y)^2 < (b.x-p.x)^2 + (b.y-p.y)^2 end)
	return list
end
function Life.target()
	if not p.loaded[p.wield] or p.loaded[p.wield] == 0 then msg("It isn't loaded. Press r.") return end
	local first = Life.targets()[1]
	p.target = {x=first and first.x or p.x, y=first and first.y or p.y, n=1}
end
function Life.cursor(dx, dy)
	local t, r = p.target, Life.GUNS[p.wield][5]
	local x, y = t.x+dx, t.y+dy
	if (x-p.x)^2 + (y-p.y)^2 <= r*r then t.x, t.y = x, y end
end
function Life.nextTarget()
	local list = Life.targets()
	if #list == 0 then return end
	p.target.n = p.target.n % #list + 1
	p.target.x, p.target.y = list[p.target.n].x, list[p.target.n].y
end
function Life.steady() -- one short moment of aiming
	local quick = 0.86 - level("marksmanship")*0.012 - (p.stats.dex - 8)*0.005
	p.sway = math.max(0, math.floor(p.sway*quick - 2))
	spend(10)
end
function Life.fire()
	local g, t = Life.GUNS[p.wield], p.target
	if t.x == p.x and t.y == p.y then msg("Pick somewhere else to shoot.") return end
	if not canSee(p.x, p.y, t.x, t.y) then msg("Something solid is in the way.") return end
	local steps = math.max(math.abs(t.x-p.x), math.abs(t.y-p.y))
	for i = 1, steps do -- windows on the way shatter
		local x, y = p.x + math.round((t.x-p.x)*i/steps), p.y + math.round((t.y-p.y)*i/steps)
		if map[y][x] == "o" then map[y][x] = "f" msg("Glass breaks!") end
	end
	for _ = 1, math.min(g.burst or 1, p.loaded[p.wield]) do
		p.loaded[p.wield] -= 1
		local z, i = zombieAt(t.x, t.y)
		if z then
			local roll, chance = rng:NextInteger(1, 100), Life.chance(g, t.x, t.y)
			if roll <= chance then
				local dmg = math.floor(g[4] * rng:NextNumber(0.7, 1.2) * (roll <= chance/4 and 2 or 1))
				z.hp -= dmg
				msg(roll <= chance/4 and "Critical hit!" or "Hit.")
				practice(g[10], 8) practice("marksmanship", 5)
				if z.hp <= 0 then z.dead = true table.remove(zombies, i) msg("It drops.") end
			else
				msg("You miss.")
				practice(g[10], 3) practice("marksmanship", 2)
			end
		end
		p.sway = math.min(100, p.sway + math.max(5, g[8] - level(g[10])*3 - (p.stats.str - 8)*2))
	end
	msg(g[1] == "arrows" and "Thwip." or "BANG!")
	for _, z in Life.active() do
		if math.max(math.abs(z.x-p.x), math.abs(z.y-p.y)) <= g[9] then z.alert, z.tx, z.ty = math.max(z.alert, 90), p.x, p.y end
	end
	p.target = nil
	spend(g[6])
end
local function reach()
	if Life.GUNS[p.wield] then Life.target() return end
	local w = WEAPONS[p.wield]
	if not w or w.reach < 2 then msg("Wield a spear to reach.") return end
	local best, bestDist = nil, math.huge
	for i, z in zombies do
		local dx, dy = z.x - p.x, z.y - p.y
		local far = math.max(math.abs(dx), math.abs(dy))
		local between = tile(p.x + math.round(dx/2), p.y + math.round(dy/2))
		local clear = far == 1 or (between ~= "#" and between ~= "o" and between ~= "+" and between ~= "T" and between ~= "L")
		local dist = dx*dx + dy*dy
		if far <= w.reach and clear and dist < bestDist then best, bestDist = i, dist end
	end
	if best then attack(zombies[best], best) else msg("Nothing in reach.") end
end

local function openMenu(title, options) play("menu") p.menu = {title=title, options=options} end

local function resume()
	local a = p.act
	p.menu = nil
	while a.left > 0 do
		local v = speed()
		spend(v)
		a.left -= v
		if over then return end
		if a.left > 0 and not a.ignore and (p.hurt or danger()) then
			openMenu(p.hurt and "You're being attacked! Keep going?" or "A zombie is close! Keep going?", {
				{"Continue", resume},
				{"Stop", function() p.act = nil msg("You stop.") end},
				{"Continue and ignore warnings", function() a.ignore = true resume() end},
			})
			return
		end
	end
	p.act = nil
	a.done()
end

local function start(cost, done)
	p.act = {left=cost, done=done}
	resume()
end

local BASH = { -- tile: min strength, max strength, becomes, noise radius
	["o"]={3, 6, "f", 16}, ["f"]={1, 1, "O", 12}, ["+"]={8, 80, "_", 14}}


for tileName in FURN do BASH[tileName] = {6, 24, "_", 12} end

local function smashTile(x, y)
	local b = BASH[map[y][x]]
	if not b then return end
	local w = WEAPONS[p.wield]
	spend(math.floor((w and w.cost or 100) * 0.8 * limbFactor("arm")))
	if over then return end
	p.stamina = math.max(0, p.stamina - 6)
	local power = (p.stats.str + (w and w.smash or 0)) / limbFactor("arm")
	local broke = power >= rng:NextNumber(b[1], b[2])
	local hopeless = not broke and power <= b[1]
	for _, z in zombies do -- noise
		if math.max(math.abs(z.x-x), math.abs(z.y-y)) <= b[4] then z.alert, z.tx, z.ty = 30, x, y end
	end
	if broke then
		local furniture = FURN[map[y][x]]
		if furniture then -- smashing salvages far less than taking apart
			for item, n in furniture[3] do
				for _ = 1, n//2 do place(x, y, item) end
			end
		end
		map[y][x] = b[3]
		msg(furniture and "The "..furniture[1].." breaks apart." or b[3] == "_" and "You smash the door down." or "You smash the glass.")
	else
		msg("Whack!")
		if hopeless then msg("You can't damage it with this.") return nil end
	end
	return broke
end

local function smash(dx, dy)
	local x, y = p.x+dx, p.y+dy
	local z, i = zombieAt(x, y)
	if z then attack(z, i) return end
	if not BASH[tile(x, y)] then msg("Nothing there to smash.") return end
	if smashTile(x, y) == false then
		openMenu("Keep smashing until destroyed?", {
			{"Yes", function()
				p.menu = nil
				while not over and not smashTile(x, y) do
					if danger() then msg("You stop: a zombie is close.") break end
				end
			end},
			{"No", function() p.menu = nil end},
		})
	end
end

local function aim() p.aim = true msg("Smash where? Press a direction.") end

local function move(dx, dy)
	if p.aim then p.aim = nil smash(dx, dy) return end
	if p.exam then p.exam = nil Life.examine(dx, dy) return end
	if p.target then Life.cursor(dx, dy) return end
	p.sway = 100
	local nx, ny = p.x+dx, p.y+dy
	local z, i = zombieAt(nx, ny)
	local t = tile(nx, ny)
	if z then
		attack(z, i)
	elseif t == "+" then
		map[ny][nx] = "/" msg("You open the door.") spend(100)
	elseif t == "L" then
		local k = key(nx, ny)
		if not loot[k] or #loot[k] == 0 then msg("Empty.") return end
		start(500, function()
			for _, item in loot[k] do add(item) end
			msg("Found: "..table.concat(loot[k], ", "))
			loot[k] = {}
		end)
	elseif t == "T" then
		msg("A tree is in the way. Press e to examine it.")
	elseif t == "~" then
		if not has("plastic bottle") then msg("You need an empty bottle to collect water.") return end
		if spend(300) then remove("plastic bottle") add("dirty water") msg("You fill a bottle.") end
	elseif MOVE_COST[t] then
		p.x, p.y = nx, ny
		play(STEP_SOUND[t] or "step_road")
		if t == "f" and rng:NextNumber() < 0.3 then hurt(randomPart(), 4) msg("Broken glass cuts you.") end
		local diagonal = (dx ~= 0 and dy ~= 0) and math.sqrt(2) or 1
		local how = Life.mode()
		if how == "run" and p.stamina < 5 then
			p.mode, how = "walk", "walk"
			msg("Too winded to keep running.")
		end
		local m = Life.MODES[how]
		p.stamina = math.max(0, p.stamina - m[2])
		for _, z in Life.active() do -- footsteps
			if m[3] > 0 and math.max(math.abs(z.x-p.x), math.abs(z.y-p.y)) <= m[3] then
				z.alert, z.tx, z.ty = math.max(z.alert, 15), p.x, p.y
			end
		end
		spend(math.floor(MOVE_COST[t] * limbFactor("leg") * diagonal * gearMoveFactor() * m[1]))
	end
end

local function floorPut(item)
	local k = key(p.x, p.y)
	loot[k] = loot[k] or {}
	table.insert(loot[k], item)
end

local function wield(item)
	local cost = (item and (access(item) + (WEAPONS[item] and WEAPONS[item].draw or 100))) or 100
	if not spend(cost) then return end
	local old = p.wield
	p.sway = 100
	if item then remove(item, true) end
	if old and p.wield == old then
		p.wield = nil
		inv[old] -= 1
		local pk = findPocket(old)
		if pk then table.insert(pk.items, old) inv[old] += 1
		else floorPut(old) msg("The "..old.." won't fit anywhere, so you set it down.") end
	end
	if item then p.wield = item inv[item] = (inv[item] or 0) + 1 msg("You hold the "..item..".")
	else msg("Your hands are free.") end
end

local function drop(item)
	local cost = access(item) + 50
	remove(item, true)
	floorPut(item)
	msg("You drop: "..item)
	spend(cost)
end

local function consume(item)
	local food = FOOD[item]
	start((food[1] == 0 and 300 or 6000) + access(item), function()
		remove(item)
		if item == "water" or item == "dirty water" or item == "juice" then add("plastic bottle") end
		p.hunger = math.clamp(p.hunger - food[1], 0, 100)
		p.thirst = math.clamp(p.thirst - food[2], 0, 100)
		msg("You consume the "..item..".")
		if item == "hot coffee" then p.pain = math.max(0, p.pain - 5) end
		if item == "dirty water" and not trait("Iron Gut") and rng:NextNumber() < (trait("Weak Stomach") and 1 or 0.3) then hurt("torso", 12) msg("Your gut cramps.") end
	end)
end

local function itemMenu(title, filter, action)
	local options = {}
	for _, item in ITEMS do
		if has(item) and filter(item) then
			local label = string.format("%s x%d (%.1f kg)%s", label(item), inv[item], WEIGHT[item]*inv[item], p.wield == item and " [wielded]" or "")
			table.insert(options, {label, function() p.menu = nil action(item) end})
		end
	end
	if #options == 0 then msg("You have nothing for that.") else openMenu(title, options) end
end
local function any() return true end
local function isBook(item) return BOOKS[item] ~= nil end
local function read(title)
	local b = BOOKS[title]
	if night() then msg("It's too dark to read.") return end
	if level(b.skill) >= b.max then msg("This book has nothing more to teach you.") return end
	start(600 * speed(), function()
		msg("You study "..title.." for ten minutes.")
		practice(b.skill, 50, b.max)
	end)
end
local function isWeapon(item) return WEAPONS[item] ~= nil end
local function isFood(item) return FOOD[item] ~= nil end

local function isClothing(item) return CLOTHES[item] ~= nil end
local function describeClothing(item)
	local c = CLOTHES[item]
	return string.format("%s [%s] armor %d, enc %d, +%d kg", item, table.concat(c.covers, "/"), c.armor, c.enc, c.storage)
end

local function wear(item)
	if table.find(p.worn, item) then msg("You're already wearing one.") return end
	start(500 + access(item), function()
		remove(item, true)
		table.insert(p.worn, item)
		table.insert(p.stores, makePockets(item))
		local contents = p.packed[item] and table.remove(p.packed[item])
		if contents then
			for _, inside in contents do add(inside) end
		end
		msg("You put on the "..item..".")
	end)
end

local function wearMenu()
	local options = {}
	for _, item in ITEMS do
		if CLOTHES[item] and has(item) then
			table.insert(options, {describeClothing(item), function() p.menu = nil wear(item) end})
		end
	end
	if #options == 0 then msg("You have nothing to wear.") else openMenu("Wear what?", options) end
end

local function takeOffMenu()
	local options = {}
	for _, item in p.worn do
		table.insert(options, {describeClothing(item), function()
			p.menu = nil
			start(300, function()
				local i = table.find(p.worn, item)
				if not i then return end
				local contents = {}
				for _, pk in p.stores[i] do
					for _, inside in pk.items do table.insert(contents, inside) inv[inside] -= 1 end
				end
				table.remove(p.worn, i)
				table.remove(p.stores, i)
				p.packed[item] = p.packed[item] or {}
				table.insert(p.packed[item], contents)
				msg("You take off the "..item..".")
				add(item)
			end)
		end})
	end
	if #options == 0 then msg("You aren't wearing anything.") else openMenu("Take off what?", options) end
end

local function inventory()
	local options = {}
	local function actions(item)
		return function()
			local list = {{"Drop", function() p.menu = nil drop(item) end},
				{"Hold / wield", function() p.menu = nil wield(item) end}}
			if isFood(item) then table.insert(list, {"Consume", function() p.menu = nil consume(item) end}) end
			if isClothing(item) then table.insert(list, {"Wear", function() p.menu = nil wear(item) end}) end
			if isBook(item) then table.insert(list, {"Read", function() p.menu = nil read(item) end}) end
			table.insert(list, 1, {"Examine", function() Life.inspect(item) end})
			openMenu(label(item), list)
		end
	end
	local function none() end
	table.insert(options, {"== HANDS"..(p.wield and "" or ": empty"), none})
	if p.wield then table.insert(options, {"   "..label(p.wield), actions(p.wield)}) end
	for i, garment in p.worn do
		if #p.stores[i] > 0 then
			local used, total, rows = 0, 0, {}
			for _, pk in p.stores[i] do
				total += pk.vol
				for _, item in pk.items do
					used += bulk(item)
					table.insert(rows, {"   "..label(item), actions(item)})
				end
			end
			table.insert(options, {string.format("== %s  %.1f/%.1f L", string.upper(garment), used, total), none})
			for _, row in rows do table.insert(options, row) end
		end
	end
	table.insert(options, {"== WORN", none})
	for _, garment in p.worn do
		table.insert(options, {"   "..garment, function() Life.inspect(garment) end})
	end
	openMenu("Inventory", options)
end

local function wieldMenu()
	itemMenu("Wield or hold what?", any, wield)
	if p.wield and p.menu then table.insert(p.menu.options, {"Put weapon away", function() p.menu = nil wield(nil) end}) end
end

local function apply()
	local options = {}
	if has("bandage") then
		for _, part in PARTS do
			table.insert(options, {string.format("Bandage %s (%d)%s", part, p.parts[part], p.bleed[part] and " BLEEDING" or ""), function()
				p.menu = nil
				start(1000, function()
					remove("bandage")
					p.bleed[part] = nil
					if p.parts[part] > 0 then p.parts[part] = math.min(100, p.parts[part] + 20 + 4*level("first aid")) end
					practice("first aid", 30)
					msg("You bandage your "..part..".")
				end)
			end})
		end
	end
	if has("painkillers") then
		table.insert(options, {"Take painkillers", function() p.menu = nil remove("painkillers") p.pain = math.max(0, p.pain-40) msg("The pain dulls.") spend(200) end})
	end
	for _, part in {"left arm","right arm","left leg","right leg"} do
		local kind = string.find(part, "arm") and "arm splint" or "leg splint"
		if p.parts[part] <= 0 and not p.splint[part] and has(kind) then
			table.insert(options, {"Splint "..part, function()
				p.menu = nil
				start(3000, function()
					remove(kind)
					p.splint[part] = p.turn + 3*86400
					msg("You splint your "..part..". It needs three days.")
				end)
			end})
		end
	end
	if has("antibiotics") then
		table.insert(options, {"Take antibiotics", function() p.menu = nil remove("antibiotics") p.infection = 0 msg("You take antibiotics.") spend(200) end})
	end
	if #options == 0 then msg("No medical supplies.") else openMenu("Apply what?", options) end
end

local RECIPES = {
	{"rag", 4, "Materials", 0, 60, {"cut"}, {{1, "bedsheet"}}},
	{"rag", 2, "Materials", 0, 40, {"cut"}, {{1, "t-shirt", "towel"}}},
	{"thread", 5, "Materials", 0, 120, {}, {{1, "rag"}}},
	{"stick", 4, "Materials", 0, 120, {"saw"}, {{1, "plank"}}},
	{"plank", 3, "Materials", 0, 600, {"saw"}, {{1, "wood"}}},
	{"wire", 2, "Materials", 0, 300, {"cut"}, {{1, "circuit board"}}},
	{"leather scrap", 3, "Materials", 0, 120, {"cut"}, {{1, "leather belt"}}},
	{"charcoal", 3, "Materials", 1, 900, {"fire"}, {{1, "wood"}}},
	{"bandage", 1, "Medical", 0, 60, {}, {{2, "rag"}}},
	{"sterile bandage", 1, "Medical", 1, 300, {"fire", "boil"}, {{1, "bandage"}, {1, "water"}}},
	{"disinfectant", 1, "Medical", 2, 300, {}, {{1, "bleach"}, {2, "water"}}},
	{"leg splint", 1, "Medical", 1, 300, {}, {{2, "stick", "plank"}, {2, "rag", "rope", "duct tape"}}},
	{"arm splint", 1, "Medical", 1, 300, {}, {{2, "stick", "plank"}, {2, "rag", "rope", "duct tape"}}},
	{"cane", 1, "Gear", 0, 600, {"cut"}, {{2, "stick", "plank"}}},
	{"water", 1, "Food", 0, 300, {"fire", "boil"}, {{1, "dirty water"}, {1, "wood", "stick", "charcoal"}}},
	{"cooked rice", 2, "Food", 0, 900, {"fire", "boil"}, {{1, "dry rice"}, {1, "water"}}},
	{"cooked pasta", 2, "Food", 0, 600, {"fire", "boil"}, {{1, "pasta"}, {1, "water"}}},
	{"porridge", 2, "Food", 0, 600, {"fire", "boil"}, {{1, "oats"}, {1, "water"}}},
	{"baked potato", 1, "Food", 0, 900, {"fire"}, {{1, "potato"}}},
	{"flatbread", 3, "Food", 1, 900, {"fire", "cook"}, {{1, "flour"}, {1, "water"}, {1, "salt"}}},
	{"stew", 3, "Food", 2, 1800, {"fire", "boil", "cut"}, {{2, "potato"}, {1, "onion"}, {2, "water"}, {1, "jerky", "canned beans"}}},
	{"trail mix", 2, "Food", 0, 60, {}, {{1, "crackers"}, {1, "chocolate"}}},
	{"hot tea", 1, "Food", 0, 200, {"fire", "boil"}, {{1, "water"}, {1, "tea bag"}}},
	{"hot coffee", 1, "Food", 0, 200, {"fire", "boil"}, {{1, "water"}, {1, "coffee"}}},
	{"arrows", 4, "Weapons", 1, 900, {"cut"}, {{2, "stick"}, {1, "scrap"}}},
	{"hunting bow", 1, "Weapons", 2, 3600, {"cut"}, {{2, "stick", "plank"}, {2, "rope", "thread"}}},
	{"spear", 1, "Weapons", 0, 600, {"cut"}, {{2, "stick", "plank", "pipe"}, {1, "rag", "duct tape"}}},
	{"knife spear", 1, "Weapons", 2, 900, {}, {{1, "spear"}, {1, "knife", "kitchen knife"}, {1, "duct tape", "wire", "rope"}}},
	{"nail bat", 1, "Weapons", 1, 600, {"hammer"}, {{1, "bat"}, {1, "nails"}}},
	{"frying club", 1, "Weapons", 0, 300, {}, {{1, "pipe"}, {1, "pan"}, {1, "duct tape", "wire"}}},
	{"knife", 1, "Weapons", 2, 1200, {"hammer"}, {{1, "scrap"}, {1, "leather scrap", "duct tape"}}},
	{"hatchet", 1, "Weapons", 3, 2400, {"hammer", "fire"}, {{2, "scrap"}, {1, "stick"}, {1, "wire", "rope"}}},
	{"rope", 1, "Gear", 1, 600, {}, {{6, "rag"}}},
	{"backpack", 1, "Gear", 2, 2400, {"sew"}, {{2, "jeans"}, {10, "thread"}, {1, "leather belt", "rope"}}},
	{"candle", 2, "Gear", 1, 900, {"fire", "cook"}, {{1, "candle"}, {1, "thread"}}},
	{"battery", 1, "Gear", 3, 1200, {"cut"}, {{2, "circuit board"}, {2, "wire"}, {1, "scrap"}}},
	{"circuit board", 1, "Gear", 0, 600, {"cut"}, {{1, "broken radio"}}},
	{"radio part", 1, "Gear", 4, 3600, {"hammer", "cut"}, {{2, "broken radio"}, {2, "circuit board"}, {3, "wire"}}},
	{"beacon", 0, "Gear", 0, 900, {}, {{3, "radio part"}, {2, "battery"}, {2, "scrap"}}},
}

local function nearby(item) -- floor piles within 6 tiles that you can see
	local found = {}
	for dy = -6, 6 do
		for dx = -6, 6 do
			local x, y = p.x+dx, p.y+dy
			local pile = loot[key(x, y)]
			if pile and canSee(p.x, p.y, x, y) then
				for _, other in pile do
					if other == item then table.insert(found, pile) end
				end
			end
		end
	end
	return found
end
local function available(item) return (inv[item] or 0) + #nearby(item) end

local function pickPart(part) -- first alternative you carry enough of
	for i = 2, #part do
		if available(part[i]) >= part[1] then return part[i] end
	end
	return nil
end
local RECIPE_SKILL = {thread="tailoring", rag="tailoring", ["leather scrap"]="tailoring", backpack="tailoring",
	bandage="first aid", ["sterile bandage"]="first aid", disinfectant="first aid", ["leg splint"]="first aid", ["arm splint"]="first aid", cane="survival",
	wire="electronics", ["circuit board"]="electronics", battery="electronics", ["radio part"]="electronics", beacon="electronics",
	charcoal="survival", arrows="survival", ["hunting bow"]="survival", candle="survival", rope="survival", spear="survival"}
local function skillFor(r)
	return r[3] == "Food" and "cooking" or RECIPE_SKILL[r[1]] or "fabrication"
end

local function missing(r)
	local skill = skillFor(r)
	if level(skill) < r[4] then return skill.." "..r[4] end
	for _, job in r[6] do
		local ok = false
		for _, tool in QUALITY[job] do ok = ok or available(tool) > 0 end
		if not ok then return "a tool to "..job.." ("..table.concat(QUALITY[job], ", ")..")" end
	end
	for _, part in r[7] do
		if not pickPart(part) then return part[1].." "..table.concat(part, " or ", 2) end
	end
	return nil
end

local function make_(r)
	p.menu = nil
	local need = missing(r)
	if need then msg(r[1].." needs "..need..".") return end
	start(math.floor(r[5] * 100 * (1 - 0.05*level(skillFor(r)))), function()
		if missing(r) then return end
		for _, part in r[7] do
			local item = pickPart(part)
			for _ = 1, part[1] do
				if has(item) then remove(item)
				else
					local pile = nearby(item)[1]
					if pile then table.remove(pile, table.find(pile, item)) end
				end
			end
		end
		practice(skillFor(r), 10 + math.floor(r[5]/30))
		if r[1] ~= "water" then -- boiling keeps its bottle; anything else empties it
			for _, part in r[7] do
				if part[2] == "water" then add("plastic bottle", part[1]) end
			end
		end
		if r[1] == "beacon" then
			over = true msg("A helicopter answers. YOU SURVIVED! Press Q (shift+q).")
			return
		end
		add(r[1], r[2])
		msg("Made: "..r[2].." "..r[1])
	end)
end

local function craftMenu()
	local cats = {}
	for _, cat in {"Materials","Medical","Food","Weapons","Gear"} do
		table.insert(cats, {cat, function()
			local options = {}
			for _, r in RECIPES do
				if r[3] == cat then
					local parts = {}
					for _, part in r[7] do table.insert(parts, part[1].." "..table.concat(part, "/", 2)) end
					table.insert(options, {(missing(r) and "- " or "+ ")..r[1].." ["..skillFor(r).." "..r[4].."]: "..table.concat(parts, ", "), function() make_(r) end})
				end
			end
			openMenu(cat.."  (+ means you can make it)", options)
		end})
	end
	openMenu("Craft what?", cats)
end

local function skillMenu() p.sheet = {sel=1} end

local function pickUp()
	local options = {}
	for dy = -1, 1 do
		for dx = -1, 1 do
			local x, y = p.x+dx, p.y+dy
			local pile = loot[key(x, y)]
			if tile(x, y) ~= "L" and pile then
				for _, item in pile do
					table.insert(options, {label(item), function()
						local i = table.find(pile, item)
						if i and not findPocket(item) and p.wield then
							msg("No pocket fits it and your hands are full.")
						elseif i and spend(100) then
							local n = 0
							repeat table.remove(pile, i) add(item) n += 1 i = Life.AMMO[item] and table.find(pile, item) until not i
							msg("Picked up: "..item..(n > 1 and " x"..n or ""))
						end
						p.menu = nil
						pickUp()
					end})
				end
			end
		end
	end
	while #options > 12 do table.remove(options) end
	if #options > 1 then
		local all = table.clone(options)
		table.insert(options, {"Take all of these", function()
			for _, o in all do o[2]() end
			p.menu = nil
		end})
	end
	if #options > 0 then openMenu("Pick up what?", options) end
end

local function closeDoors()
	local closed = false
	for dy = -1, 1 do
		for dx = -1, 1 do
			local x, y = p.x+dx, p.y+dy
			if (dx ~= 0 or dy ~= 0) and tile(x, y) == "/" and not zombieAt(x, y) then
				map[y][x], closed = "+", true
			end
		end
	end
	if closed then msg("You close the door.") spend(100) else msg("No door you can close.") end
end

function Life.set(mode)
	p.mode, p.menu = mode, nil
	msg(Life.mode() ~= mode and "Your legs won't allow it; you stay down." or "Movement: "..mode..".")
end
function Life.run() Life.set(p.mode == "run" and "walk" or "run") end
function Life.menu()
	p.menu = {title="Movement mode", options={
		{"walk", function() Life.set("walk") end},
		{"crouch (2x slower, half noise, hide behind furniture)", function() Life.set("crouch") end},
		{"crawl (6x slower, silent, hide)", function() Life.set("crawl") end},
		{"run (2x faster, tiring and loud)", function() Life.set("run") end},
	}}
end
function Life.sleep()
	if p.fatigue < 25 then msg("You aren't tired enough to sleep.") return end
	if danger() then msg("Not with a zombie that close.") return end
	p.sleeping = {}
	for _, z in zombies do
		if math.abs(z.x-p.x) <= 20 and math.abs(z.y-p.y) <= 20 then table.insert(p.sleeping, z) end
	end
	p.hurt = false
	local from = p.turn
	while p.fatigue > 0 and not over do
		passSecond()
		if p.hurt or (p.turn % 10 == 0 and danger()) then msg("Something wakes you!") break end
		if p.thirst >= 100 or p.hunger >= 100 then msg("Your body wakes you, desperate.") break end
	end
	p.sleeping, p.stamina = nil, 100
	msg(string.format("You slept %.1f hours.", (p.turn - from)/3600))
end

function Life.reload()
	local g = Life.GUNS[p.wield]
	if not g then msg("You aren't holding a gun or bow.") return end
	local need = g[2] - (p.loaded[p.wield] or 0)
	local n = math.min(need, inv[g[1]] or 0)
	if need <= 0 then msg("Already full.") return end
	if n <= 0 then msg("You have no "..g[1]..".") return end
	local gun = p.wield
	if not spend(g[10] == "shotguns" and 100*n or g[7]) then return end -- too quick to stop and ask
	for _ = 1, n do remove(g[1]) end
	p.loaded[gun] = (p.loaded[gun] or 0) + n
	msg("Loaded "..p.loaded[gun].."/"..g[2]..".")
end

function Life.inspect(item) p.menu, p.info = nil, {item=item, top=1} end
function Life.describe(item)
	Life.examineText = Life.examineText or require(script.Parent:WaitForChild("Examine"))
	return Life.examineText({WEIGHT=WEIGHT, bulk=bulk, WEAPONS=WEAPONS, CLOTHES=CLOTHES, POCKETS=POCKETS, FOOD=FOOD, BOOKS=BOOKS,
		GUNS=Life.GUNS, AMMO=Life.AMMO, PERISH=Life.PERISH, QUALITY=QUALITY, RECIPES=RECIPES, inv=inv, loaded=p.loaded, level=level}, item)
end
function Life.aimExamine() p.exam = true msg("Examine what? Press a direction.") end
function Life.examine(dx, dy)
	local x, y = p.x+dx, p.y+dy
	local pile = loot[key(x, y)]
	if pile and #pile > 0 then
		local options, listed = {}, {}
		for _, item in pile do
			if not listed[item] then
				listed[item] = true
				table.insert(options, {label(item), function() Life.inspect(item) end})
			end
		end
		openMenu("Examine what?", options)
		return
	end
	if tile(x, y) ~= "T" then msg("Nothing there to do anything with yet.") return end
	if not (has("hatchet") or has("saw")) then msg("A sturdy tree. You need a hatchet or a saw to cut it down.") return end
	openMenu("Start chopping this tree?", {
		{"Yes", function()
			p.menu = nil
			for _, z in zombies do -- chopping is loud
				if math.abs(z.x-p.x)+math.abs(z.y-p.y) < 14 then z.alert, z.tx, z.ty = 60, p.x, p.y end
			end
			start(12000, function()
				map[y][x] = "." add("wood", 2) msg("The tree falls. +2 wood")
			end)
		end},
		{"No", function() p.menu = nil end},
	})
end

local function waitTurn() spend(math.max(1, speed() + p.moves)) end
local function waitLong() start(600 * speed(), function() msg("Ten minutes pass.") end) end

local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "Rotfield", false, 10
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function make(class, parent, x, y, w, h, props)
	local o = Instance.new(class)
	o.Position, o.Size, o.BorderSizePixel = UDim2.fromScale(x,y), UDim2.fromScale(w,h), 0
	o.BackgroundColor3 = Color3.fromRGB(16,16,18)
	if class ~= "Frame" and class ~= "ImageLabel" then
		o.Font, o.TextColor3, o.TextScaled, o.Text = Enum.Font.Code, Color3.fromRGB(225,225,215), true, ""
	end
	for k, v in props or {} do o[k] = v end
	o.Parent = parent
	return o
end

local root = make("Frame", gui, 0, 0, 1, 1)
local grid = make("Frame", root, 0, 0, 0.72, 1)
root.BackgroundColor3 = Color3.new(0,0,0)
make("Frame", root, 0.722, 0, 0.002, 1, {BackgroundColor3=Color3.fromRGB(110,110,110)})
make("Frame", root, 0.73, 0.645, 0.265, 0.002, {BackgroundColor3=Color3.fromRGB(110,110,110)})
local cells = {}
local hovered, refreshLook
local function layout()
	VW, VH = ZOOMS[zoom][1], ZOOMS[zoom][2]
	for i = 1, math.max(#cells, VW*VH) do
		local c = cells[i] or make("TextLabel", grid, 0, 0, 0, 0)
		cells[i] = c
		c.Visible = i <= VW*VH
		c.Position = UDim2.fromScale(((i-1)%VW)/VW, ((i-1)//VW)/VH)
		c.Size = UDim2.fromScale(1/VW, 1/VH)
	end
end
layout()
local logBox = make("TextLabel", root, 0.732, 0.655, 0.263, 0.34, {TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Bottom,
	RichText=true, TextWrapped=true, TextScaled=false, TextSize=15, ClipsDescendants=true, BackgroundColor3=Color3.new(0,0,0)})
local stats = make("TextLabel", root, 0.732, 0.01, 0.263, 0.625, {TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top,
	RichText=true, BackgroundColor3=Color3.new(0,0,0)})
local panel = make("Frame", root, 0.05, 0.02, 0.58, 0.77, {Visible=false, ZIndex=5})
local heading = make("TextLabel", panel, 0.02, 0.01, 0.96, 0.06, {ZIndex=6, BackgroundColor3=Color3.new(0,0,0), TextColor3=Color3.fromRGB(110,230,110)})
panel.BackgroundColor3 = Color3.new(0,0,0)
local border = Instance.new("UIStroke")
border.Color, border.Thickness, border.Parent = Color3.fromRGB(170,170,170), 2, panel
local rows = {}

--[[ Pixel data converted from the supplied Larwick Overmap files, CDDA-Tilesets
     (https://github.com/I-am-Erk/CDDA-Tilesets), CC BY-SA 3.0
     (http://creativecommons.org/licenses/by-sa/3.0/). Changes: stored as pixel rows; roads recoloured grey. ]]
local SHOP = {"................",".....XXXXXX.....",".....XXXXXX.....","..XXX......XXX..","..XXXXXXXXXXXX..",".XXXXXXXXXXXXXX.",".XXXXXXXXXXXXXX.","................","..XXXXXXXXXXXX..","..X......XXXXX..","..X......X..XX..","..X......X..XX..","..XXXXXXXX..XX..","................","................","................"}
local ICONS = {
	["H"] = {rgb(150,150,150), table.unpack({"................","................","................","...XXXXXXXXXX...","...XXXXXXXXXX...","..XXXXX..XXXXX..","..XXXX.XX.XXXX..","......XXXX......","...XXXXXXXXXX...","...XXXXXXXXXX...","...X..X..X..X...","...X..X..X..X...","...XXXX..XXXX...","................","................","................"})},
	["R"] = {rgb(150,150,150), table.unpack({"......XXXX......",".....XXXXXX.....","....XXXXXXXX....",".....X....X.....","....XXXXXXXX....","....XXXXXXXX....",".....XX..XX.....",".....XX.XXX.....",".....XXXXXX.....",".....XXX.XX.....",".....XX..XX.....",".....XX.XXX.....",".....XXXXXX.....",".....XXX.XX.....",".....XX..XX.....","................"})},
	["F"] = {rgb(0,110,0), table.unpack({"................",".......XX.......","......XXXX......","......XXXX......","....XXXXXXXX....","....XXXXXXXX....",".....XXXXXX.....","...XXXXXXXXXX...","..XXXXXXXXXXXX..","..XXXXXXXXXXXX..","...XXXXXXXXXX...",".....XXXXXX.....",".......XX.......",".......XX.......","......XXXX......","................"})},
	["."] = {rgb(97,56,28), table.unpack({"................","................","................","................","................","................","........X.......","....X...X...X...",".....X..X..X....","................","................","................","................","................","................","................"})},
	["?"] = {rgb(99,99,99), table.unpack({".XXXXX...XXXXX..","XXXXX...XXXXX...","XXXX...XXXXX...X","XXX...XXXXX...XX","XX...XXXXX...XXX","X...XXXXX...XXXX","...XXXXX...XXXXX","..XXXXX...XXXXX.",".XXXXX...XXXXX..","XXXXX...XXXXX...","XXXX...XXXXX...X","XXX...XXXXX...XX","XX...XXXXX...XXX","X...XXXXX...XXXX","...XXXXX...XXXXX","..XXXXX...XXXXX."})},
	["@"] = {rgb(255,255,0), table.unpack({"XXXX........XXXX","X..............X","X..............X","X..............X","................","................","................","................","................","................","................","................","X..............X","X..............X","X..............X","XXXX........XXXX"})},
	["L"] = {rgb(170,110,60), table.unpack(SHOP)},
	["B"] = {rgb(230,210,70), table.unpack(SHOP)},
	["S"] = {rgb(0,110,0), table.unpack(SHOP)},
	["P"] = {rgb(255,150,150), table.unpack(SHOP)},
	["W"] = {rgb(0,150,180), table.unpack(SHOP)},
}

for m = 1, 15 do
	local rows = {rgb(150,150,155)}
	for y = 1, 16 do
		local line = ""
		for x = 1, 16 do
			local col, row = x == 8 or x == 9, y == 8 or y == 9
			local on = (col and row) or (col and y < 8 and bit32.band(m,1) ~= 0) or (col and y > 9 and bit32.band(m,4) ~= 0)
				or (row and x > 9 and bit32.band(m,2) ~= 0) or (row and x < 8 and bit32.band(m,8) ~= 0)
			line ..= on and "X" or "."
		end
		table.insert(rows, line)
	end
	ICONS["r"..m] = rows
end

local MW, MH = 21, 15
ICONS["gs"] = {rgb(100,100,255),"................","................","...XXXXXX..X....","...XXXXXX...X...","...X....X....X..","...X....XXX..X..","...XXXXXX.X..X..","...X.XX.X.X..X..","...X.XX.X.X..X..","...XXXXXX.X..X..","...XXXXXX..XX...","...XXXXXX.......","..XXXXXXXX......","..XXXXXXXX......","................","................"}
ICONS["rs"] = {rgb(255,150,40), table.unpack(SHOP)}
ICONS["br"] = {rgb(190,90,200), table.unpack(SHOP)}
ICONS["cl"] = {rgb(240,240,240), table.unpack(SHOP)}
ICONS["ch"] = {rgb(255,255,255),"................",".......XX.......",".......XX.......","......XXXX......",".....XXXXXX.....","......X..X......","......X..X......",".....XXXXXX.....","....XXX..XXX....","...XXX.XX.XXX...","..XXXXXXXXXXXX..","...X..X..X..X...","...X..X..X..X...","...X..X..X..X...","...XXXX..XXXX...","................"}
ICONS["pd"] = {rgb(100,100,255),"................","......XXXX......",".....XXXXXX.....","....XXXXXXXX....",".....XX..XX.....",".....XX..XX.....",".XXXXXXXXXXXXXX.",".XXXXXXXXXXXXXX.","..XXXX....XXXX..","..XXXXXXXXXXXX..","..X...XXXX...X..","..X...X..X...X..","..XXXXX..XXXXX..","..XXXXX..XXXXX..","................","................"}
ICONS["fd"] = {rgb(255,0,0),"................","...........XXXX.","...........XXXX.","...........XXXX.",".XXXXXXXXXXX..X.","...........X..X.",".XXXXXXXXXXXXXX.",".XXXXXXXXXXXXXX.",".X.........XXXX.",".X.XXX.XXX.XXXX.",".X.........XXXX.",".X.XXX.XXX.X..X.",".X.........X..X.",".X.XXX.XXX.X..X.","................","................"}
ICONS["sc"] = {rgb(255,255,0),"................","......XXXX......",".....XXXXXX.....","....XXXXXXXX....",".....XX..XX.....",".....XX..XX.....",".XXXXXXXXXXXXXX.",".XXXXXXXXXXXXXX.","..XXXX....XXXX..","..XXXXXXXXXXXX..","..X...XXXX...X..","..X...X..X...X..","..XXXXX..XXXXX..","..XXXXX..XXXXX..","................","................"}
ICONS["of"] = {rgb(150,150,150),"................","................",".....XXXXXXXX...",".....XXXXXXXX...",".XXXXXXXXXXXXXX.",".XXXXX.......XX.",".XXXXX.......XX.",".XXXXXXXXXXXXXX.",".XXXXX.......XX.",".XXXXX.......XX.",".XXXXXXXXXXXXXX.",".XXXXX..X.X..XX.",".XXXXX..X.X..XX.","................","................","................"}
ICONS["cs"] = {rgb(120,160,255), table.unpack(SHOP)}
ICONS["lq"] = {rgb(190,60,60), table.unpack(SHOP)}
ICONS["ga"] = {rgb(150,150,150),"................",".....XXXXXX.....",".....XXXXXX.....","..XXX......XXX..","..XXXXXXXXXXXX..",".XXXXXXXXXXXXXX.",".XXXXXXXXXXXXXX.","................","..XX.XXXXXX.XX..","..XX........XX..","..XX.XXXXXX.XX..","..XX........XX..","..XX.XXXXXX.XX..","................","................","................"}
ICONS["wh"] = {rgb(99,99,99),"................",".......XX.......",".....XX..XX.....","...XX..XX..XX...",".XX..XXXXXX..XX.","...XXXXXXXXXX...",".XXXXXXXXXXXXXX.",".X.........XXXX.",".X.XXX.XXX.XXXX.",".X.........XXXX.",".X.XXX.XXX.X..X.",".X.........X..X.",".X.XXX.XXX.X..X.","................","................","................"}
ICONS["bk"] = {rgb(97,56,28),".......XX.......",".....XX..XX.....","...XX..XX..XX...",".XX..XXXXXX..XX.","...XXXXXXXXXX...","................",".XXXXXXXXXXXXXX.","................","..XX.XX..XX.XX..","..XX.XX..XX.XX..","..XX.XX..XX.XX..","..XX.XX..XX.XX..","..XX.XX..XX.XX..",".XXXXXXXXXXXXXX.","................","................"}
ICONS["po"] = {rgb(97,56,28),"................","......XXXX......",".....XXXXXX.....","....XXXXXXXX....",".....XX..XX.....",".....XX..XX.....",".XXXXXXXXXXXXXX.",".XXXXXXXXXXXXXX.","..XXXX....XXXX..","..XXXXXXXXXXXX..","..X...XXXX...X..","..X...X..X...X..","..XXXXX..XXXXX..","..XXXXX..XXXXX..","................","................"}
ICONS["mo"] = {rgb(97,56,28),"................","................","..XXXXXXXXXXXX..","...XXXXXXXXXX...","...X..X..X..X...","...X..X..X..X...","...X..X..X..X...","..XXXXXXXXXXXX..","...X..X..X..X...","...X..XXXX..X...","...X..X..X..X...","...XXXX..XXXX...","...XXXX..XXXX...","................","................","................"}
ICONS["cb"] = {rgb(97,56,28),"................","................",".............XX.","...XXXXXXXXXX.X.","...XXXXXXXXXXXX.","..XXXXX..XXXXXX.","..XXXX.XX.XXXXX.","......XXXX....X.","...XXXXXXXXXX.X.","...XXXXXXXXXX.X.","...X..X..X..X.X.",".X.X..X..X..X.X.",".X.XXXX..XXXX.X.","................","................","................"}
ICONS["bn"] = {rgb(97,56,28),"................",".......XXX......","......X...X.....",".....X.XXX.X....","....X.XXXXX.X...","...X.XX...XX.X..","...X.XX...XX.X..","..X.XXX...XXX.X.","...XXXXXXXXXXX..","..XXX.......XXX.","..XXX.XX.XX.XXX.","..XXX.XX.XX.XXX.","..XXX.XX.XX.XXX.","..XXX.XX.XX.XXX.","................","................"}

ICONS.shelter = {rgb(140,230,200), table.unpack(SHOP)}

ICONS.gn = {rgb(200,80,60), table.unpack(SHOP)}

local mapBox = make("Frame", root, 0, 0, 1, 1, {Visible=false, ZIndex=4, BackgroundColor3=rgb(0,0,0), Active=true})
local board = make("Frame", mapBox, 0.005, 0.01, 0.73, 0.98, {ZIndex=4, BackgroundTransparency=1})
local info = make("TextLabel", mapBox, 0.75, 0.02, 0.24, 0.5, {ZIndex=4, TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top})
local mapCells = {}
local marker = make("Frame", board, (MW//2)/MW, (MH//2)/MH, 1/MW, 1/MH, {ZIndex=6, BackgroundTransparency=1})

local function drawIcon(cell, id)
	if cell.id == id then return end
	cell.id = id
	cell.frame:ClearAllChildren()
	cell.frame.BackgroundColor3 = id == "?" and rgb(34,34,40) or rgb(0,0,0)
	if id == " " or id == "?" then return end
	local icon = ICONS[id]
	local n = #icon - 1
	local row = 1
	while row <= n do -- identical rows become one taller block
		local line, last_ = icon[row+1], row
		while last_ < n and icon[last_+2] == line do last_ += 1 end
		for first, last in string.gmatch(line, "()X+()") do
			make("Frame", cell.frame, (first-1)/n, (row-1)/n, (last-first)/n, (last_-row+1)/n, {ZIndex=5, BackgroundColor3=icon[1]})
		end
		row = last_ + 1
	end
end

drawIcon({frame = marker}, "@")
local youMark = make("TextLabel", board, 0, 0, 1/MW, 1/MH, {ZIndex=7, BackgroundTransparency=1, Text="@"})

local NAMES = {H="house", S="grocery store", P="pharmacy", W="hardware store", R="radio station", F="forest", ["."]="field", gs="gas station", rs="restaurant", br="bar", cl="clinic", ch="church", pd="police station", fd="fire station", sc="school", of="office", cs="clothing store", lq="liquor store", ga="garage", wh="warehouse", bk="bank", po="post office", mo="motel", cb="cabin", bn="barn", shelter="evacuation shelter", gn="gun shop", ["?"]="unexplored", L="library", B="bookstore"}
local function overview()
	local pcx, pcy = (p.x-1)//CELL, (p.y-1)//CELL
	for cy = math.max(0,pcy-2), math.min(CELLS-1,pcy+2) do
		for cx = math.max(0,pcx-2), math.min(CELLS-1,pcx+2) do p.seen[cy*CELLS+cx] = true end
	end
	if not p.showMap then return end
	local function idAt(cx, cy)
		if cx < 0 or cy < 0 or cx >= CELLS or cy >= CELLS then return " " end
		return p.seen[cy*CELLS+cx] and over_map[cy][cx] or "?"
	end
	for i = 0, MW*MH-1 do
		mapCells[i] = mapCells[i] or {frame = make("Frame", board, (i % MW)/MW, (i // MW)/MH, 1/MW, 1/MH, {ZIndex=4, BackgroundColor3=rgb(0,0,0)})}
		drawIcon(mapCells[i], idAt(p.cx + i%MW - MW//2, p.cy + i//MW - MH//2))
	end
	local dx, dy = pcx - p.cx + MW//2, pcy - p.cy + MH//2
	youMark.Visible = dx >= 0 and dy >= 0 and dx < MW and dy < MH
	youMark.Position = UDim2.fromScale(dx/MW, dy/MH)
	local id = idAt(p.cx, p.cy)
	info.Text = string.format("OVERMAP\n\n%s\nat %d, %d\n%d east, %d south of you\n\nMove: hjkl yubn / arrows\nShift: move 5\n0: centre on you\nm or space: close",
		NAMES[id] or "road", p.cx, p.cy, p.cx-pcx, p.cy-pcy)
end

-- true where the centre line belongs to a street running left to right
local function ROAD_ROW(y)
	return (y-1) % CELL == 11
end

local ITEM_COLOR = {["%"]=rgb(255,150,90), ["!"]=rgb(90,200,255), ["&"]=rgb(255,120,160), [")"]=rgb(230,230,240),
	["*"]=rgb(215,170,110), ["$"]=rgb(255,230,60), ["("]=rgb(120,230,210), ["["]=rgb(160,180,255), B=rgb(190,150,255)}
for title in BOOKS do ITEM_GLYPH[title] = "B" end

local CLOSED, look
do
CLOSED = {C=true, D=true, M=true, F=true} -- contents hidden unless you stand next to them
local INFO = { -- name, description
	["."]={"grass", "Patchy, overgrown lawn."}, [","]={"tall brush", "Waist-high weeds that drag at your legs."},
	["T"]={"tree", "A sturdy tree. Examine it (e) with a hatchet or saw to chop it."}, ["~"]={"water", "Murky standing water. Walk into it with an empty bottle to fill it."},
	[":"]={"sidewalk", "Cracked concrete."}, ["a"]={"road", "Weathered asphalt."}, ["y"]={"road", "Asphalt with a painted centre line."},
	["_"]={"floor", "Scuffed floorboards."}, ["#"]={"wall", "A solid wall."}, ["o"]={"window", "Glass you can see through. Smash it with s."},
	["f"]={"broken window", "A frame still edged with glass. Climbing through may cut you."}, ["O"]={"empty window frame", "Cleared of glass."},
	["+"]={"closed door", "A wooden door. Walk into it to open it."}, ["/"]={"open door", "Close it with c."},
	C={"counter", "A kitchen counter with cupboards underneath."}, S={"shelves", "Open shelving."}, D={"dresser", "A chest of drawers."},
	M={"medicine cabinet", "A small cabinet with a mirrored door."}, W={"workbench", "A heavy, scarred bench."}, F={"fridge", "No power. It smells."},
}

local render -- defined below
look = make("TextLabel", root, 0.732, 0.01, 0.263, 0.625, {Visible=false, ZIndex=3, BackgroundColor3=rgb(0,0,0),
	BackgroundTransparency=0, TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top, TextWrapped=true})
local cap = Instance.new("UITextSizeConstraint")
cap.MaxTextSize, cap.Parent = 36, look

local function describe(x, y)
	if x < 1 or y < 1 or x > SIZE or y > SIZE then return "Nothing." end
	local radius = (night() and math.max(2, 6 + (p.stats.per-8)//2 + (trait("Cat Eyes") and 4 or 0) - (trait("Night Blind") and 2 or 0)) or 60)
	local visible = (x-p.x)^2 + (y-p.y)^2 <= radius^2 and canSee(p.x, p.y, x, y)
	if not visible and not p.known[key(x,y)] then return "Unexplored." end
	local t = visible and map[y][x] or p.known[key(x,y)]
	local info = INFO[t] or {"something", ""}
	local lines = {string.upper(info[1])..(visible and "" or " (remembered)"), info[2]}
	if t == "+" then table.insert(lines, "Move cost: 100 to open")
	elseif MOVE_COST[t] then table.insert(lines, "Move cost: "..MOVE_COST[t].." (x1.41 diagonally)")
	else table.insert(lines, "Impassable") end
	if OPAQUE[t] then table.insert(lines, "Blocks sight") end
	if BASH[t] then table.insert(lines, "Smashable") end
	if not visible then return table.concat(lines, "\n") end
	local z = zombieAt(x, y)
	if z then
		table.insert(lines, "\nZOMBIE\nA shambling corpse, drawn by sight and noise.")
		table.insert(lines, "Health: "..(z.hp > 9 and "sturdy" or z.hp > 4 and "wounded" or "barely standing"))
		table.insert(lines, "Speed: "..z.speed..(z.alert > 0 and ", alert" or ", unaware"))
	end
	if x == p.x and y == p.y then table.insert(lines, "\nYou are here.") end
	local pile = loot[key(x,y)]
	if CLOSED[t] and math.max(math.abs(x-p.x), math.abs(y-p.y)) > 1 then
		table.insert(lines, "\nStand next to it to see inside.")
	elseif pile and #pile > 0 then
		local count, order = {}, {}
		for _, item in pile do
			if not count[item] then count[item] = 0 table.insert(order, item) end
			count[item] += 1
		end
		table.insert(lines, "\nItems:")
		for _, item in order do table.insert(lines, "  "..label(item)..(count[item] > 1 and " x"..count[item] or "")) end
	end
	return table.concat(lines, "\n")
end

local ring = make("Frame", grid, 0, 0, 0, 0, {Visible=false, ZIndex=2, BackgroundTransparency=1})
local ringLine = Instance.new("UIStroke")
ringLine.Color, ringLine.Thickness, ringLine.Parent = rgb(255,230,60), 2, ring

function refreshLook()
	local col, row
	if p.look then
		col, row = p.look.x - p.x + (VW+1)//2, p.look.y - p.y + (VH+1)//2
	elseif hovered then
		col, row = (hovered-1)%VW + 1, (hovered-1)//VW + 1
	end
	look.Visible = col ~= nil and not p.menu and not p.showMap
	ring.Visible = look.Visible
	if not col then return end
	ring.Position, ring.Size = UDim2.fromScale((col-1)/VW, (row-1)/VH), UDim2.fromScale(1/VW, 1/VH)
	look.Text = describe(p.x + col - (VW+1)//2, p.y + row - (VH+1)//2)
end

end

local function toggleLook()
	p.look = not p.look and {x=p.x, y=p.y} or nil
end

local TRAITS = { -- name, point cost (negative gives points), effect
	{"Long Stride", 3, "Walking costs 10% fewer moves."}, {"Quick Study", 3, "Skills improve 25% faster."},
	{"Strong Back", 3, "Carry 10 kg more."}, {"Cat Eyes", 2, "See 4 tiles farther at night."},
	{"Thick Skin", 2, "One extra point of armor everywhere."}, {"Iron Gut", 1, "Dirty water never upsets you."},
	{"Light Eater", 1, "Hunger builds more slowly."}, {"Big Appetite", -1, "Hunger builds faster."},
	{"Always Parched", -1, "Thirst builds faster."}, {"Weak Stomach", -1, "Dirty water always upsets you."},
	{"Night Blind", -2, "See 2 tiles less at night."}, {"Bleeder", -2, "Bleeding lasts twice as long."},
	{"Bad Knees", -3, "Walking costs 10% more moves."}, {"Slow Learner", -3, "Skills improve 25% slower."},
}
-- character sheet
local STATS, JOBS
local drawSheet
local ORDER, skillRows, boxes, ABOUT = {}, {}, {}, {}
do
local SHEET_SKILLS = {
	{"Crafting", {"cooking","electronics","fabrication","survival","tailoring"}},
	{"Care", {"first aid"}},
	{"Ranged", {"marksmanship","handguns","rifles","shotguns","submachine guns","archery"}},
	{"Combat", {"bashing","cutting","dodging","melee","piercing","unarmed"}},
}
for k, v in {
	marksmanship="Steadies every ranged weapon and quickens aiming.", handguns="Accuracy with pistols.", rifles="Accuracy with rifles.",
	shotguns="Accuracy with shotguns.", ["submachine guns"]="Accuracy with submachine guns.", archery="Accuracy with bows.",
	cooking="Turns raw ingredients into filling meals and hot drinks.", electronics="Needed to salvage and build circuits, batteries and radio parts.",
	fabrication="General building. Higher levels craft faster.", survival="Making do: spears, rope, candles and charcoal.",
	tailoring="Cloth work, from rags and thread up to a backpack.", ["first aid"]="Bandages restore more, and unlocks medical recipes.",
	bashing="Extra damage with blunt weapons.", cutting="Extra damage with edged weapons.", piercing="Extra damage with pointed weapons.",
	unarmed="Extra damage with bare hands.", melee="Adds damage to every close attack.", dodging="A chance to avoid a zombie's swipe.",
} do ABOUT[k] = v end
local sheet = make("Frame", root, 0, 0, 0.46, 0.74, {Visible=false, ZIndex=8, BackgroundColor3=rgb(0,0,0), Active=true})
local function box(name, x, y, w, h)
	local frame = make("Frame", sheet, x, y, w, h, {ZIndex=8, BackgroundColor3=rgb(0,0,0)})
	local line = Instance.new("UIStroke")
	line.Color, line.Thickness, line.Parent = rgb(100,100,110), 1, frame
	local text = make("TextLabel", frame, 0.02, 0.02, 0.96, 0.96, {ZIndex=9, RichText=true, TextScaled=false, TextWrapped=true,
		BackgroundTransparency=1, TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top})
	boxes[name] = text
	return frame
end
box("title", 0.005, 0.008, 0.99, 0.045)
box("stats", 0.005, 0.065, 0.325, 0.23)
box("enc", 0.338, 0.065, 0.325, 0.23)
box("speed", 0.671, 0.065, 0.324, 0.23)
box("about", 0.005, 0.307, 0.99, 0.13)
local skillBox = box("skills", 0.005, 0.449, 0.325, 0.543)
box("traits", 0.338, 0.449, 0.325, 0.3)
box("bionics", 0.338, 0.761, 0.325, 0.231)
box("effects", 0.671, 0.449, 0.324, 0.3)
box("profs", 0.671, 0.761, 0.324, 0.231)
local edge = Instance.new("UIStroke")
edge.Color, edge.Thickness, edge.Parent = rgb(170,170,170), 2, sheet
boxes.skills.Visible = false

local line = 0
local function skillRow(text, skill)
	local b = make("TextButton", skillBox, 0.02, 0.005 + line*0.043, 0.96, 0.042, {ZIndex=9, Text=text, RichText=true,
		TextScaled=false, BackgroundColor3=rgb(0,0,0), TextXAlignment=Enum.TextXAlignment.Left})
	line += 1
	if skill then
		table.insert(ORDER, skill)
		local n = #ORDER
		skillRows[n] = b
		b.Activated:Connect(function() p.sheet.sel = n render() end)
	end
end
skillRow('<font color="#cfcfcf">SKILLS</font>')
for _, group in SHEET_SKILLS do
	skillRow('<font color="#55c8b4">'..group[1]..'</font>')
	for _, skill in group[2] do skillRow("", skill) end
end
local close = make("TextButton", sheet, 0.86, 0.012, 0.13, 0.037, {ZIndex=10, Text="close (space)", BackgroundColor3=rgb(50,52,60)})
close.Activated:Connect(function() p.sheet = nil render() end)

local function head(title) return '<font color="#ffffff"><b>'..title..'</b></font>\n' end
local function placeholder(title, why) return head(title)..'\n\n<font color="#666666">[ placeholder ]\n'..why..'</font>' end

function drawSheet()
	sheet.Visible = p.sheet ~= nil
	if not p.sheet then return end
	local size = math.max(9, math.floor(math.min(sheet.AbsoluteSize.Y / 42, sheet.AbsoluteSize.X / 52)))
	for _, text in boxes do text.TextSize = size end
	boxes.title.Text = p.name.."   |   up/down: read"
	boxes.stats.Text = head("STATS")
	local enc_ = head("ENCUMBRANCE AND WARMTH")
	for _, region in {"head","torso","arms","legs"} do
		enc_ ..= string.format("%s:  %d    armor %d    warmth --\n", region, enc(region), armor(region))
	end
	boxes.enc.Text = enc_
	local pace = head("SPEED")..string.format("Step on flat ground: %d moves\nCurrent speed: %d\n",
		math.floor(100 * limbFactor("leg") * gearMoveFactor()), speed())
	local function penalty(name, amount)
		if amount > 0 then pace ..= '<font color="#ff6060">'..name..": -"..amount.."</font>\n" end
	end
	penalty("Hunger", (p.hunger >= 60 and 10 or 0) + (p.hunger >= 85 and 10 or 0))
	penalty("Thirst", (p.thirst >= 60 and 10 or 0) + (p.thirst >= 85 and 15 or 0))
	penalty("Pain", math.floor(p.pain/3))
	penalty("Infection", p.infection > 0 and 10 or 0)
	penalty("Overloaded", math.ceil(math.max(0, load_() - capacity())*3))
	boxes.speed.Text = pace
	local chosen = ORDER[p.sheet.sel]
	boxes.about.Text = head(p.stats[chosen] and string.upper(chosen) or chosen)..ABOUT[chosen]
	for n, skill in ORDER do
		local sk = p.skills[skill]
		if sk then
			skillRows[n].Text = string.format("%s:  %d  (%d%%)", skill, sk.level, math.floor(sk.xp / ((sk.level+1)*100) * 100))
		else
			skillRows[n].Text = string.upper(skill)..":  "..p.stats[skill]
		end
		skillRows[n].TextSize = size
		skillRows[n].BackgroundColor3 = n == p.sheet.sel and rgb(30,90,80) or rgb(0,0,0)
	end
	for _, b in skillBox:GetChildren() do
		if b:IsA("TextButton") then b.TextSize = size end
	end
	boxes.profs.Text = placeholder("PROFICIENCIES", "Coming one day.")
	local mine = head("TRAITS")
	for _, t in TRAITS do
		if trait(t[1]) then mine ..= '<font color="'..(t[2] > 0 and "#66dd77" or "#ee8888")..'">'..t[1].."</font>\n" end
	end
	boxes.traits.Text = mine
	boxes.bionics.Text = placeholder("BIONICS", "No implants exist yet.")
	local effects = head("EFFECTS")
	local any_ = false
	local function effect(text) effects ..= text.."\n" any_ = true end
	for part in p.bleed do effect("Bleeding ("..part..")") end
	if p.infection > 0 then effect("Infected "..math.floor(p.infection).."%") end
	if p.pain > 0 then effect("In pain") end
	if p.hunger >= 60 then effect("Hungry") end
	if p.thirst >= 60 then effect("Thirsty") end
	for _, region in {"torso","arms","legs"} do
		if enc(region) >= 10 then effect("Hindered ("..region..")") end
	end
	boxes.effects.Text = effects..(any_ and "" or '<font color="#666666">Nothing affecting you.</font>')
end

STATS = {
	{"str", "Strength", "More melee damage, carry weight and smashing power, and you shrug off some harm."},
	{"dex", "Dexterity", "Faster attacks and a better chance to dodge."},
	{"int", "Intelligence", "Skills improve faster, from practice and from books."},
	{"per", "Perception", "You see farther at night."},
}
JOBS = { -- name, cost, skill levels, carried items, extra clothing
	{"Drifter", 0, {}, {}, {}},
	{"Short-order Cook", 1, {cooking=3, cutting=1}, {"kitchen knife","pot","lighter","canned soup"}, {}},
	{"Seamster", 1, {tailoring=3}, {"sewing kit","scissors","thread","thread"}, {"hoodie"}},
	{"Nurse", 2, {["first aid"]=4}, {"bandage","bandage","antibiotics","painkillers"}, {}},
	{"Electrician", 2, {electronics=3, fabrication=1}, {"screwdriver","wire","wire","battery"}, {"work gloves"}},
	{"Carpenter", 2, {fabrication=3, bashing=1}, {"hammer","saw","nails","nails"}, {"work gloves"}},
	{"Camper", 2, {survival=3}, {"hatchet","matches","trail mix","water"}, {"backpack"}},
	{"Off-Duty Officer", 3, {handguns=2, marksmanship=1}, {"9mm pistol","9mm rounds","9mm rounds","9mm rounds","9mm rounds","9mm rounds","9mm rounds","9mm rounds","9mm rounds","9mm rounds","9mm rounds"}, {"holster"}},
	{"Hunter", 3, {rifles=2, marksmanship=1, survival=1}, {".22 rifle",".22 rounds",".22 rounds",".22 rounds",".22 rounds",".22 rounds",".22 rounds",".22 rounds",".22 rounds",".22 rounds",".22 rounds"}, {"gun sling"}},
	{"Night Guard", 3, {melee=2, bashing=2, dodging=1}, {"bat","bandage"}, {"police vest","hard hat"}},
}
end

local Maker = {} -- the creation screen keeps its locals in its own block (Luau allows 200 per scope)
do
local SCENARIOS = { -- name, building to start in, description
	{"Evacuee", "shelter", "You reached the evacuation shelter. Nobody else did. A few supplies, and quiet."},
	{"Holed Up", "house", "You barricaded a house and stocked what you could."},
	{"Patient", "cl", "You wake in a clinic, hurt and sore, with no idea how long it has been."},
	{"Off the Grid", "cb", "A cabin in the woods, far from the streets and from help."},
	{"Night Out", "br", "Closing time went very wrong. It's late, dark, and you're in the middle of town."},
}
local function begin_(scen)
	local list = p.sites[scen[2]] or p.sites.house
	local site = list[rng:NextInteger(1, #list)]
	local spots = {}
	for y = site[2]+4, site[2]+21 do
		for x = site[1]+4, site[1]+21 do
			if map[y][x] == "_" then table.insert(spots, {x, y}) end
		end
	end
	if #spots > 0 then
		local spot = spots[rng:NextInteger(1, #spots)]
		p.x, p.y = spot[1], spot[2]
	end
	if scen[1] == "Holed Up" then
		for _, item in {"canned beans","canned soup","crackers","water","water","matches","bandage"} do add(item) end
		for _, spot in spots do
			if rng:NextNumber() < 0.05 then
				local k = spot[2]*SIZE + spot[1]
				loot[k] = loot[k] or {}
				table.insert(loot[k], ({"water","canned soup","plank","nails"})[rng:NextInteger(1,4)])
			end
		end
	elseif scen[1] == "Patient" then
		p.parts.torso, p.parts["left leg"], p.pain, p.thirst = 60, 70, 30, 40
	elseif scen[1] == "Night Out" then
		p.start, p.fatigue = 23, 45
	end
	local keep = scen[1] == "Night Out" and 7 or 16
	for i = #zombies, 1, -1 do
		if math.max(math.abs(zombies[i].x-p.x), math.abs(zombies[i].y-p.y)) < keep then table.remove(zombies, i) end
	end
end

local function points()
	local used = p.job and JOBS[p.job][2] or 0
	for _, v in p.stats do used += v + math.max(0, v - 12) end -- above 12 costs double
	for _, t in TRAITS do
		if trait(t[1]) then used += t[2] end
	end
	return 32 + 6 - used
end
local function traitTotal(sign)
	local total = 0
	for _, t in TRAITS do
		if trait(t[1]) and t[2]*sign > 0 then total += t[2]*sign end
	end
	return total
end

local maker = make("Frame", root, 0, 0, 1, 1, {Visible=false, ZIndex=12, BackgroundColor3=rgb(0,0,0), Active=true})
local function makerPart(class, x, y, w, h, text)
	return make(class, maker, x, y, w, h, {ZIndex=13, Text=text or "", TextWrapped=true, BackgroundColor3=rgb(20,20,24)})
end
local nameBox = makerPart("TextBox", 0.2, 0.02, 0.6, 0.06)
nameBox.PlaceholderText, nameBox.ClearTextOnFocus = "type a name", false
nameBox.FocusLost:Connect(function()
	p.name = nameBox.Text ~= "" and string.sub(nameBox.Text, 1, 24) or "Survivor"
end)
local pointsLabel = makerPart("TextLabel", 0.2, 0.16, 0.6, 0.05)
local function entries() return p.tab == 1 and 4 or p.tab == 2 and #TRAITS or p.tab == 3 and #JOBS or #SCENARIOS end
local function change(n, by)
	if p.tab == 1 then
		local id = STATS[n][1]
		local old = p.stats[id]
		p.stats[id] = math.clamp(old + by, 4, 14)
		if by > 0 and points() < 0 then p.stats[id] = old end
	elseif p.tab == 2 then
		local t = TRAITS[n]
		p.traits[t[1]] = not trait(t[1]) or nil
		if points() < 0 or traitTotal(1) > 12 or traitTotal(-1) > 12 then p.traits[t[1]] = not trait(t[1]) or nil end
	elseif p.tab == 4 then
		p.scen = n
	else
		local old = p.job
		p.job = n
		if points() < 0 then p.job = old end
	end
	p.row = n
end
for i, name in {"Stats", "Traits", "Profession", "Scenario"} do
	local b = makerPart("TextButton", 0.2 + (i-1)*0.152, 0.095, 0.144, 0.05, name)
	b.Activated:Connect(function() p.tab, p.row = i, 1 render() end)
end
local makerRows = {}
for n = 1, #TRAITS do
	makerRows[n] = makerPart("TextButton", 0.2, 0.22 + (n-1)*0.042, 0.6, 0.039)
	makerRows[n].Activated:Connect(function()
		if p.tab == 1 then p.row = n else change(n, 1) end
		render()
	end)
end
local less = makerPart("TextButton", 0.12, 0.22, 0.07, 0.06, "-")
local more = makerPart("TextButton", 0.81, 0.22, 0.07, 0.06, "+")
less.Activated:Connect(function() change(p.row, -1) render() end)
more.Activated:Connect(function() change(p.row, 1) render() end)
local aboutRow = makerPart("TextLabel", 0.2, 0.815, 0.6, 0.06)
makerPart("TextLabel", 0.2, 0.88, 0.6, 0.035, ", . tabs    up/down choose    left/right change    Enter starts")
local begin = makerPart("TextButton", 0.3, 0.92, 0.4, 0.07, "BEGIN")
begin.BackgroundColor3 = rgb(40,90,70)
local function startRun()
	p.creating = false
	local job = JOBS[p.job]
	for _, garment in job[5] do
		table.insert(p.worn, garment)
		table.insert(p.stores, makePockets(garment))
	end
	for skill, lv in job[3] do p.skills[skill].level = lv end
	for _, item in job[4] do add(item) end
	begin_(SCENARIOS[p.scen])
	msg(p.name..", "..string.lower(job[1])..", wakes up.")
end
begin.Activated:Connect(function() startRun() render() end)

local function drawMaker()
	maker.Visible = p.creating
	if not p.creating then return end
	nameBox.Text = p.name == "Survivor" and "" or p.name
	pointsLabel.Text = "Points left: "..points()
	less.Visible, more.Visible = p.tab == 1, p.tab == 1
	for n, row in makerRows do
		row.Visible = n <= entries()
		local on = false
		if not row.Visible then continue end
		if p.tab == 1 then row.Text = STATS[n][2]..":  "..p.stats[STATS[n][1]]
		elseif p.tab == 2 then
			local t = TRAITS[n]
			on = trait(t[1])
			row.Text = (on and "[x] " or "[ ] ")..t[1].."  ("..(t[2] > 0 and "costs "..t[2] or "gives "..-t[2])..")"
		elseif p.tab == 4 then
			on = n == p.scen
			row.Text = (on and "(o) " or "( ) ")..SCENARIOS[n][1]
		else
			on = n == p.job
			row.Text = (on and "(o) " or "( ) ")..JOBS[n][1].."  (costs "..JOBS[n][2]..")"
		end
		row.BackgroundColor3 = n == p.row and rgb(30,90,80) or rgb(20,20,24)
		row.TextColor3 = on and rgb(120,230,140) or rgb(225,225,215)
	end
	if p.tab == 1 then aboutRow.Text = STATS[p.row][3]
	elseif p.tab == 2 then aboutRow.Text = TRAITS[p.row][3]
	elseif p.tab == 4 then aboutRow.Text = SCENARIOS[p.row][3]
	else
		local job, parts = JOBS[p.row], {}
		for skill, lv in job[3] do table.insert(parts, skill.." "..lv) end
		for _, item in job[4] do table.insert(parts, item) end
		for _, item in job[5] do table.insert(parts, item) end
		aboutRow.Text = #parts > 0 and table.concat(parts, ", ") or "Nothing but the clothes you woke up in."
	end
end

Maker.start, Maker.entries, Maker.change, Maker.draw = startRun, entries, change, drawMaker
end

-- stats on the character sheet
for n, stat in STATS do
	local b = make("TextButton", boxes.stats.Parent, 0.02, 0.2 + (n-1)*0.19, 0.96, 0.17, {ZIndex=10, BackgroundColor3=rgb(0,0,0), TextScaled=false, TextXAlignment=Enum.TextXAlignment.Left})
	table.insert(ORDER, stat[1])
	local at = #ORDER
	skillRows[at] = b
	ABOUT[stat[1]] = stat[3]
	b.Activated:Connect(function() p.sheet.sel = at render() end)
end

function Life.paint(c, text, fg, bg)
	local old = Life.drawn[c]
	if not old then old = {} Life.drawn[c] = old end
	if old[1] ~= text then c.Text, old[1] = text, text end
	if old[2] ~= fg then c.TextColor3, old[2] = fg, fg end
	if old[3] ~= bg then c.BackgroundColor3, old[3] = bg, bg end
end
Life.drawn, Life.dim, Life.grass = {}, {}, {}
Life.black, Life.white, Life.red = Color3.new(0,0,0), Color3.new(1,1,1), Color3.fromRGB(255,80,70)
for t, look_ in TILES do Life.dim[t] = {look_[1], look_[2]:Lerp(Life.black, 0.6), look_[3]:Lerp(Life.black, 0.7)} end
for v = 0, 4 do Life.grass[v] = TILES["."][3]:Lerp(Color3.fromRGB(52,78,32), v/6) end

do -- the examine window
	local window = make("Frame", root, 0.08, 0.03, 0.56, 0.93, {Visible=false, ZIndex=9, BackgroundColor3=rgb(0,0,0), Active=true})
	local line_ = Instance.new("UIStroke")
	line_.Color, line_.Thickness, line_.Parent = rgb(170,170,170), 2, window
	local title = make("TextLabel", window, 0.02, 0.01, 0.96, 0.05, {ZIndex=10, BackgroundTransparency=1, TextColor3=rgb(110,230,110)})
	local body = make("TextLabel", window, 0.03, 0.07, 0.94, 0.84, {ZIndex=10, RichText=true, TextScaled=false, TextWrapped=true,
		BackgroundTransparency=1, ClipsDescendants=true, TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Top})
	local count = 0
	function Life.scroll(by)
		p.info.top = math.clamp(p.info.top + by, 1, math.max(1, count - 6))
		render()
	end
	for i, b in {{"up", function() Life.scroll(-4) end}, {"down", function() Life.scroll(4) end}, {"close (space)", function() p.info = nil render() end}} do
		local button_ = make("TextButton", window, 0.03 + (i-1)*0.32, 0.93, 0.3, 0.055, {ZIndex=10, Text=b[1], BackgroundColor3=rgb(50,52,60)})
		button_.Activated:Connect(function() if p.info then b[2]() end end)
	end
	function Life.drawInfo()
		window.Visible = p.info ~= nil
		if not p.info then return end
		local lines = Life.describe(p.info.item)
		count = #lines
		title.Text = string.upper(p.info.item)
		body.TextSize = math.max(10, math.floor(window.AbsoluteSize.Y / 38))
		local shown = {}
		for i = p.info.top, count do table.insert(shown, lines[i]) end
		body.Text = table.concat(shown, "\n")
	end
end

function render()
	local radius = (night() and math.max(2, 6 + (p.stats.per-8)//2 + (trait("Cat Eyes") and 4 or 0) - (trait("Night Blind") and 2 or 0)) or 60)
	local zed = {} -- zombie positions, so each tile is a single lookup
	for _, z in Life.active() do zed[key(z.x, z.y)] = true end
	for row = 1, VH do
		for col = 1, VW do
			local x, y = p.x + col - (VW+1)//2, p.y + row - (VH+1)//2
			local c = cells[(row-1)*VW + col]
			local inside = x>=1 and y>=1 and x<=SIZE and y<=SIZE
			local seen = inside and (x-p.x)^2 + (y-p.y)^2 <= radius^2 and canSee(p.x, p.y, x, y)
			if seen then p.known[key(x,y)] = map[y][x] end -- remember it as it looked
			if not seen then
				local m = inside and p.known[key(x,y)] and Life.dim[p.known[key(x,y)]]
				if m then Life.paint(c, m[1], m[2], m[3]) else Life.paint(c, "", Life.black, Life.black) end
			else
				local tileName = map[y][x]
				local t = TILES[tileName]
				local text, fg, bg = t[1], t[2], t[3]
				if tileName == "y" and ROAD_ROW(y) then text = "─" end
				if tileName == "." then -- break up flat grass
					local v = (x*7 + y*13 + x*y) % 5
					bg = Life.grass[v]
					if v == 0 then text = "'" end
				end
				local pile = loot[key(x,y)]
				if pile and #pile > 0 and not (CLOSED[tileName] and math.max(math.abs(x-p.x), math.abs(y-p.y)) > 1) then
					text = ITEM_GLYPH[pile[1]]
					fg = ITEM_COLOR[text]
				end
				if x == p.x and y == p.y then text, fg = "@", Life.white
				elseif zed[key(x,y)] then text, fg = "Z", Life.red end
				Life.paint(c, text, fg, bg)
			end
		end
	end
	local q = p.parts
	local function paint(colour, text) return '<font color="'..colour..'">'..text..'</font>' end
	local function shade(v) return v > 70 and "#5fd35f" or v > 35 and "#e8d44d" or "#ff5555" end
	local function bar(name, v)
		local n = math.ceil(v / 10)
		return name..string.rep(" ", 6 - #name)..paint(shade(v), string.rep("|", n))..paint("#444444", string.rep(".", 10 - n))
	end
	local function need(v, words) -- v: 0 is fine, 100 is dire
		local w = v < 25 and words[1] or v < 50 and words[2] or v < 80 and words[3] or words[4]
		return paint(shade(100 - v), w)
	end
	local lines = {
		bar("HEAD", q.head), bar("TORSO", q.torso), bar("L ARM", q["left arm"]), bar("R ARM", q["right arm"]),
		bar("L LEG", q["left leg"]), bar("R LEG", q["right leg"]),
		"",
		need(p.hunger, {"Fed", "Peckish", "Hungry", "Starving"}).."   "..need(p.thirst, {"Slaked", "Dry", "Thirsty", "Parched"}),
		p.pain > 0 and need(p.pain, {"Sore", "Hurting", "Agony", "Blinding pain"}) or "No pain",
		(next(p.bleed) and paint("#ff5555", "BLEEDING ") or "")..(p.infection > 0 and paint("#c070ff", "INFECTED "..math.floor(p.infection).."%") or ""),
		"Stamina "..paint(shade(p.stamina), math.floor(p.stamina))..(Life.mode() ~= "walk" and "  "..string.upper(Life.mode()) or "").."   "..(p.fatigue >= 85 and paint("#ff5555","Exhausted") or p.fatigue >= 60 and paint("#e8d44d","Tired") or "Rested"),
		"Speed "..paint(shade(speed()), speed()).."   Last move "..p.last,
		string.format("%s %02d:%02d:%02d", night() and paint("#7799ff", "Night") or paint("#ffdd66", "Day"), clock()//1, (p.turn//60)%60, p.turn%60),
		"",
		"Wield: "..paint("#ffffff", p.wield and label(p.wield) or "fists"),
		string.format("Weight %.1f/%d kg", load_(), capacity()),
		string.format("Encumb. head %d torso %d", enc("head"), enc("torso")),
		string.format("        arms %d legs %d", enc("arms"), enc("legs")),
		"",
		paint("#777777", "? touch buttons   x look   m map"),
	}
	if p.wield and Life.GUNS[p.wield] then
		local g = Life.GUNS[p.wield]
		table.insert(lines, 15, "Ammo "..(p.loaded[p.wield] or 0).."/"..g[2].."  (spare "..(inv[g[1]] or 0)..")")
		if p.target then
			lines = {paint("#ffdd66", "AIMING: "..p.wield), "", "Hit chance "..Life.chance(g, p.target.x, p.target.y).."%",
				bar("STEADY", 100 - p.sway), "Rounds "..p.loaded[p.wield].."/"..g[2], zombieAt(p.target.x, p.target.y) and "Target: zombie" or "Target: nothing",
				"", "move: cursor   , next target", ".  aim a moment", "f  fire now", "c  careful shot   p  precise shot", "space  cancel"}
		end
	end
	stats.Text = table.concat(lines, "\n")
	local recent = {}
	for n, line in log do
		table.insert(recent, '<font color="'..(n == #log and "#ffffff" or "#8f8f8f")..'">'..line..'</font>')
	end
	logBox.Text = table.concat(recent, "\n")
	drawSheet()
	Life.drawInfo()
	Maker.draw()
	local mark = p.target or p.look
	if mark then
		local col, row = mark.x - p.x + (VW+1)//2, mark.y - p.y + (VH+1)//2
		if col >= 1 and row >= 1 and col <= VW and row <= VH then local cell = cells[(row-1)*VW + col]
			cell.BackgroundColor3 = rgb(170,140,20)
			Life.drawn[cell] = nil end
	end
	refreshLook()
	overview()
	mapBox.Visible = p.showMap == true
	panel.Visible = p.menu ~= nil and not over
	heading.Text = p.menu and p.menu.title.."  (space: cancel"..(#p.menu.options > 20 and ", . next page" or "")..")" or ""
	for i, row in rows do
		local o = p.menu and p.menu.options[(p.menu.page or 0)*20 + i]
		row.Visible = o ~= nil
		if o then row.Text = string.char(96+i)..") "..o[1] end
	end
end

local function choose(i)
	local o = p.menu and p.menu.options[(p.menu.page or 0)*20 + i]
	if o then o[2]() render() end
end
local function cancel()
	p.menu, p.act = nil, nil
	render()
end
for i = 1, 20 do
	rows[i] = make("TextButton", panel, 0.02, 0.075 + (i-1)*0.042, 0.96, 0.039, {ZIndex=6, TextXAlignment=Enum.TextXAlignment.Left, BackgroundColor3=Color3.new(0,0,0)})
	rows[i].Activated:Connect(function() choose(i) end)
end
make("TextButton", panel, 0.3, 0.92, 0.4, 0.07, {Text="Cancel", ZIndex=6}).Activated:Connect(cancel)

local spawnBox = make("TextBox", root, 0.1, 0.34, 0.5, 0.08, {Visible=false, ZIndex=10, ClearTextOnFocus=true,
	PlaceholderText="item name, then optional count. Enter to spawn", BackgroundColor3=rgb(40,30,60)})
spawnBox.FocusLost:Connect(function(entered)
	spawnBox.Visible = false
	if not entered then return end
	local name, count = string.match(string.lower(spawnBox.Text), "^%s*(.-)%s*(%d*)%s*$")
	local found = nil
	for _, item in ITEMS do
		local low = string.lower(item)
		if low == name then found = item break end
		if not found and name ~= "" and string.find(low, name, 1, true) then found = item end
	end
	if found then
		local n = math.clamp(tonumber(count) or 1, 1, 100)
		add(found, n)
		msg("[debug] Spawned "..n.." "..found)
	else
		msg("[debug] No item matches '"..name.."'")
	end
	render()
end)

local function debugMenu()
	openMenu("DEBUG", {
		{"Remove all zombies from this run", function()
			table.clear(zombies)
			p.noZombies, p.menu = true, nil
			msg("[debug] Zombies removed.")
		end},
		{"Spawn item by name", function()
			p.menu = nil
			spawnBox.Visible = true
			task.defer(function() spawnBox:CaptureFocus() end)
		end},
	})
end

local DIGITS = {[Enum.KeyCode.One]="1", [Enum.KeyCode.Two]="2", [Enum.KeyCode.Four]="4", [Enum.KeyCode.Eight]="8"}
local typed = ""

local function act(fn)
	if over or p.menu or p.creating then return end
	fn()
	render()
end
local function toggleMap()
	p.showMap = not p.showMap
	p.cx, p.cy = (p.x-1)//CELL, (p.y-1)//CELL
end
local function scroll(dx, dy, n)
	p.cx = math.clamp(p.cx + dx*n, 0, CELLS-1)
	p.cy = math.clamp(p.cy + dy*n, 0, CELLS-1)
	render()
end
local function zoomBy(n)
	zoom = math.clamp(zoom + n, 1, #ZOOMS)
	layout()
	render()
end
local function restart() newGame() render() end

local touch = {}
local function button(text, x, y, w, h, fn)
	local b = make("TextButton", root, x, y, w, h, {Text=text, BackgroundColor3=Color3.fromRGB(50,52,60), Visible=false, ZIndex=3})
	table.insert(touch, b)
	b.Activated:Connect(fn)
end
local PAD = {{"↖ y",-1,-1},{"↑ k",0,-1},{"↗ u",1,-1},{"← h",-1,0},{"wait .",0,0},{"→ l",1,0},{"↙ b",-1,1},{"↓ j",0,1},{"↘ n",1,1}}
for i, d in PAD do
	button(d[1], 0.69 + ((i-1)%3)*0.102, 0.43 + ((i-1)//3)*0.07, 0.098, 0.065, function()
		act(function() if d[2] == 0 and d[3] == 0 then waitTurn() else move(d[2], d[3]) end end)
	end)
end
local COMMANDS = {{"inventory i", inventory}, {"pick up g", pickUp}, {"wield w", wieldMenu}, {"drop d", function() itemMenu("Drop what?", any, drop) end},
	{"consume E", function() itemMenu("Consume what?", isFood, consume) end}, {"apply a", apply}, {"craft &", craftMenu},
	{"close c", closeDoors}, {"reach f", reach}, {"wait long |", waitLong}, {"map m", toggleMap}}
for i, c in COMMANDS do
	button(c[1], 0.69 + ((i-1)%2)*0.153, 0.65 + ((i-1)//2)*0.058, 0.147, 0.054, function() act(c[2]) end)
end
button("restart Q", 0.843, 0.94, 0.147, 0.054, restart)
button("smash s", 0.095, 0.01, 0.1, 0.06, function() act(aim) end)
button("skills @", 0.205, 0.01, 0.1, 0.06, function() act(skillMenu) end)
button("look x", 0.31, 0.01, 0.1, 0.06, function() toggleLook() render() end)
button("wear W", 0.42, 0.01, 0.09, 0.06, function() act(wearMenu) end)
button("take off T", 0.52, 0.01, 0.12, 0.06, function() act(takeOffMenu) end)
local toggle = make("TextButton", root, 0.69, 0.94, 0.028, 0.05, {Text="?", ZIndex=3, BackgroundColor3=Color3.fromRGB(40,40,45)})
toggle.Activated:Connect(function()
	for _, b in touch do b.Visible = not b.Visible end
end)
button("move \"", 0.65, 0.01, 0.038, 0.06, function() act(Life.menu) end)
button("sleep $", 0.005, 0.08, 0.1, 0.06, function() act(Life.sleep) end)
button("examine e", 0.11, 0.08, 0.11, 0.06, function() act(Life.aimExamine) end)
button("reload r", 0.23, 0.08, 0.1, 0.06, function() act(Life.reload) end)
button("shoot", 0.34, 0.08, 0.08, 0.06, function() if p.target then act(Life.fire) else act(reach) end end)
button("aim .", 0.43, 0.08, 0.08, 0.06, function() if p.target then act(Life.steady) end end)
button("+", 0.005, 0.01, 0.04, 0.06, function() zoomBy(-1) end)
button("-", 0.05, 0.01, 0.04, 0.06, function() zoomBy(1) end)
for i, d in PAD do
	local b = make("TextButton", mapBox, 0.76 + ((i-1)%3)*0.075, 0.56 + ((i-1)//3)*0.1, 0.07, 0.09, {ZIndex=5, Text=i == 5 and "close" or d[1]})
	b.Activated:Connect(function()
		if i == 5 then toggleMap() render() else scroll(d[2], d[3], 1) end
	end)
end

local K = Enum.KeyCode
local MOVES = {[K.H]={-1,0}, [K.J]={0,1}, [K.K]={0,-1}, [K.L]={1,0}, [K.Y]={-1,-1}, [K.U]={1,-1}, [K.B]={-1,1}, [K.N]={1,1},
	[K.Left]={-1,0}, [K.Down]={0,1}, [K.Up]={0,-1}, [K.Right]={1,0}, [K.KeypadFour]={-1,0}, [K.KeypadTwo]={0,1}, [K.KeypadEight]={0,-1},
	[K.KeypadSix]={1,0}, [K.KeypadSeven]={-1,-1}, [K.KeypadNine]={1,-1}, [K.KeypadOne]={-1,1}, [K.KeypadThree]={1,1}}

local sticky = false -- ";" stands in for holding Shift, for setups that swallow Shift shortcuts

local function onKey(code)
	if code == K.Semicolon then
		sticky = not sticky
		msg(sticky and "Shift on for the next key." or "Shift off.")
		render()
		return
	end
	local shift = sticky or UIS:IsKeyDown(K.LeftShift) or UIS:IsKeyDown(K.RightShift)
	sticky = false
	if p.info then
		if code == K.Space or code == K.Q then p.info = nil render()
		elseif code == K.Up or code == K.K then Life.scroll(-2)
		elseif code == K.Down or code == K.J then Life.scroll(2) end
		return
	end
	if p.creating then
		if code == K.Return then Maker.start()
		elseif code == K.Up or code == K.K then p.row = (p.row - 2) % Maker.entries() + 1
		elseif code == K.Down or code == K.J then p.row = p.row % Maker.entries() + 1
		elseif code == K.Period then p.tab, p.row = p.tab % 4 + 1, 1
		elseif code == K.Comma then p.tab, p.row = (p.tab - 2) % 4 + 1, 1
		elseif code == K.Left or code == K.H then Maker.change(p.row, -1)
		elseif code == K.Right or code == K.L then Maker.change(p.row, 1) end
		render()
		return
	end
	if DIGITS[code] and not shift then
		typed = string.sub(typed..DIGITS[code], -6)
		if typed == "121418" then typed = "" act(debugMenu) end
	end
	if code == K.Q and shift then restart() return end
	if p.sheet then
		if code == K.Space or (code == K.Two and shift) then p.sheet = nil
		elseif code == K.Up or code == K.K then p.sheet.sel = (p.sheet.sel - 2) % #ORDER + 1
		elseif code == K.Down or code == K.J then p.sheet.sel = p.sheet.sel % #ORDER + 1 end
		render()
		return
	end
	if p.menu then
		if code == K.Space then cancel()
		elseif code == K.Period then p.menu.page = ((p.menu.page or 0) + 1) % math.ceil(#p.menu.options/20) render()
		elseif code.Value >= K.A.Value and code.Value <= K.T.Value then choose(code.Value - K.A.Value + 1) end
		return
	end
	local d = MOVES[code]
	if p.showMap then
		if d then scroll(d[1], d[2], shift and 5 or 1)
		elseif code == K.Zero then p.showMap = false toggleMap() render()
		elseif code == K.M or code == K.Space then toggleMap() render() end
		return
	end
	if p.target then
		if d then act(function() Life.cursor(d[1], d[2]) end)
		elseif code == K.Comma then act(Life.nextTarget)
		elseif code == K.Period then act(Life.steady)
		elseif code == K.F then act(Life.fire)
		elseif code == K.C or code == K.P then
			act(function()
				local goal = code == K.P and 0 or 15
				for _ = 1, 40 do
					if p.sway <= goal or p.hurt or over then break end
					Life.steady()
				end
				if p.target and not p.hurt and not over then Life.fire() end
			end)
		elseif code == K.Space or code == K.Q then p.target = nil render() end
		return
	end
	if p.exam and code == K.Period then p.exam = nil act(function() Life.examine(0, 0) end) return end
	if (p.aim or p.exam) and not d then p.aim, p.exam = nil, nil msg("Never mind.") end
	if p.look then
		if d then
			local n = shift and 5 or 1
			p.look.x = math.clamp(p.look.x + d[1]*n, p.x - VW//2, p.x + VW//2)
			p.look.y = math.clamp(p.look.y + d[2]*n, p.y - VH//2, p.y + VH//2)
			render()
		elseif code == K.X or code == K.Space then p.look = nil render() end
		return
	end
	if code == K.X then toggleLook() render() return end
	if code == K.Z then zoomBy(shift and -1 or 1) return end
	local fn
	if d then fn = function() move(d[1], d[2]) end
	elseif code == K.Period and not shift or code == K.KeypadFive then fn = waitTurn
	elseif code == K.BackSlash and shift then fn = waitLong
	elseif code == K.Seven and shift then fn = craftMenu
	elseif code == K.R and shift then fn = function() itemMenu("Read what?", isBook, read) end
	elseif code == K.Four and shift then fn = Life.sleep
	elseif code == K.Quote and shift then fn = Life.menu
	elseif code == K.Two and shift then fn = skillMenu
	elseif code == K.W and shift then fn = wearMenu
	elseif code == K.T and shift then fn = takeOffMenu
	elseif code == K.E and shift then fn = COMMANDS[5][2]
	elseif code == K.I then fn = inventory -- shift+i gets past Studio's own shortcut
	elseif not shift then
		local plain = {[K.I]=inventory, [K.G]=pickUp, [K.W]=wieldMenu, [K.D]=COMMANDS[4][2], [K.A]=apply, [K.C]=closeDoors, [K.F]=reach, [K.M]=toggleMap, [K.V]=Life.run, [K.R]=Life.reload, [K.E]=Life.aimExamine, [K.S]=aim}
		fn = plain[code]
	end
	if fn then act(fn) end
end

local codes = {K.Quote,K.V,K.Comma,K.Return,K.Semicolon,K.One,K.Four,K.Eight,K.X,K.O,K.P,K.Q,K.T,K.Two,K.S,K.Z,K.Zero,K.A,K.B,K.C,K.D,K.E,K.F,K.G,K.H,K.I,K.J,K.K,K.L,K.M,K.N,K.R,K.U,K.W,K.Y,K.Space,K.Period,K.BackSlash,K.Seven,
	K.Up,K.Down,K.Left,K.Right,K.KeypadOne,K.KeypadTwo,K.KeypadThree,K.KeypadFour,K.KeypadFive,K.KeypadSix,K.KeypadSeven,K.KeypadEight,K.KeypadNine}
CAS:BindActionAtPriority("RotfieldKeys", function(_, state, input)
	if UIS:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
	if state == Enum.UserInputState.Begin and input.KeyCode ~= K.I then onKey(input.KeyCode) end
	return Enum.ContextActionResult.Sink
end, false, 3000, table.unpack(codes))

-- I is also Roblox's zoom key, so read it straight from UserInputService
UIS.InputBegan:Connect(function(input)
	if input.KeyCode == K.I and not UIS:GetFocusedTextBox() then onKey(K.I) end
end)

-- the real mouse cursor: work out which tile it is over from its screen position
UIS.InputChanged:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
	local rx = (input.Position.X - grid.AbsolutePosition.X) / grid.AbsoluteSize.X
	local ry = (input.Position.Y - grid.AbsolutePosition.Y) / grid.AbsoluteSize.Y
	local found = nil
	if rx >= 0 and rx < 1 and ry >= 0 and ry < 1 and not p.showMap and not p.sheet then
		found = math.floor(ry*VH)*VW + math.floor(rx*VW) + 1
	end
	if found ~= hovered then
		hovered = found
		refreshLook()
	end
end)

UIS.InputBegan:Connect(function(input)
	local kind = input.UserInputType
	if (kind == Enum.UserInputType.Keyboard or kind == Enum.UserInputType.Touch) and hovered then
		hovered = nil
		refreshLook()
	end
end)

-- keep the log readable on large screens
local function sizeLog()
	logBox.TextSize = math.max(14, math.floor(logBox.AbsoluteSize.Y / 20))
end
logBox:GetPropertyChangedSignal("AbsoluteSize"):Connect(sizeLog)
sizeLog()

newGame()
render()
