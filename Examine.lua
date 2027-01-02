-- Examine: turns one item into the text of its information screen.
-- Roblox: a ModuleScript named "Examine" next to the game script.
local DESC = {
	["canned beans"]="Beans in a dented tin. Filling, and they keep.", ["rotten food"]="It was food once.", water="A bottle of clean water.",
	["dirty water"]="Cloudy water. Boil it before you trust it.", ["plastic bottle"]="Empty. Fill it at open water.",
	bandage="A roll of cloth dressing.", antibiotics="A course of pills that clears an infection.", painkillers="Takes the edge off.",
	["leg splint"]="Rigid support for a ruined leg.", ["arm splint"]="Rigid support for a ruined arm.", cane="Held in the hand, it lets you stand on one bad leg.",
	knife="A small, sharp blade.", ["kitchen knife"]="Made for vegetables. It will do.", hatchet="A short axe. Cuts wood and worse.",
	bat="A solid club with a good swing.", ["nail bat"]="A bat, improved in an unfriendly way.", crowbar="Heavy steel. Very good at breaking things.",
	spear="A long point that keeps trouble two tiles away.", saw="For wood.", hammer="Drives nails and dents skulls.",
	pot="Deep enough to boil in.", saucepan="A small deep pan with a handle.", ["tin can"]="An empty can. Deep enough to boil in.",
	lighter="Makes fire on demand.", matches="A box of fire.", rag="A torn square of cloth.", ["duct tape"]="Holds most things together.",
	backpack="Roomy, and slow to dig through.", jeans="Sturdy trousers with four pockets.", holster="Carries a handgun at the hip.",
	["gun sling"]="A strap and sleeve for a long weapon.", ["radio part"]="One of the pieces a rescue beacon needs.",
}
local function head(t) return '\n<font color="#55c8b4">-- '..t..' --</font>' end

return function(c, item)
	local out = {}
	local function add(s) table.insert(out, s) end
	local weapon, cloth, food, book, gun = c.WEAPONS[item], c.CLOTHES[item], c.FOOD[item], c.BOOKS[item], c.GUNS[item]
	local litres, length = c.bulk(item)
	local category = gun and "ranged weapon" or weapon and "weapon" or cloth and "clothing" or food and "food and drink"
		or book and "book" or c.AMMO[item] and "ammunition" or "gear and materials"
	add('<font color="#aaaaaa">Category: '..category..'</font>')
	add(DESC[item] or (book and "A well-thumbed guide to "..book.skill..".") or "An ordinary "..item..".")
	add(head("BASICS"))
	add(string.format("Weight: %.2f kg    Volume: %.2f L    Length: %d cm", c.WEIGHT[item], litres, length))
	add("You carry: "..(c.inv[item] or 0))
	add(head("MELEE"))
	if weapon then
		add(string.format("Damage: +%d %s    Moves per attack: %d", weapon.damage, weapon.kind, weapon.cost))
		add(string.format("Moves to draw: %d    Reach: %d    Smashing bonus: %d", weapon.draw, weapon.reach, weapon.smash))
		add("Your "..weapon.kind.." skill: "..c.level(weapon.kind).."    melee: "..c.level("melee"))
	else add("Not a melee weapon. Holding it, you fight as if unarmed.") end
	if gun then
		add(head("RANGED"))
		add(string.format("Ammunition: %s    Holds: %d    Loaded: %d", gun[1], gun[2], c.loaded[item] or 0))
		add(string.format("Damage: %d    Range: %d    Spread: %d", gun[4], gun[5], gun[3]))
		add(string.format("Moves to fire: %d    To reload: %d%s", gun[6], gun[7], item == "pump shotgun" and " (100 per shell)" or ""))
		add(string.format("Recoil: %d    Noise: %d tiles    Burst: %d", gun[8], gun[9], gun.burst or 1))
		add("Skill: "..gun[10].." "..c.level(gun[10]).."    marksmanship "..c.level("marksmanship"))
	end
	if cloth then
		add(head("WORN"))
		add("Covers: "..table.concat(cloth.covers, ", ").."    Layer: "..({"close to skin","middle","outer"})[cloth.layer])
		add(string.format("Armor: %d    Encumbrance: %d    Warmth: not tracked yet", cloth.armor, cloth.enc))
	end
	local pockets = c.POCKETS[item]
	if pockets then
		add(head("POCKETS"))
		add(string.format("%d x  %.2f L, %.1f kg, longest item %d cm, %d moves to reach in", pockets[1], pockets[2], pockets[3], pockets[4], pockets[5]))
	end
	if food then
		add(head("NOURISHMENT"))
		add(string.format("Hunger: %+d    Thirst: %+d    (positive restores)", food[1], food[2]))
		local days = c.PERISH[item]
		add(days and "Perishable: keeps about "..days.." days." or "Does not spoil.")
	end
	if book then
		add(head("READING"))
		add(string.format("Teaches %s up to level %d (you are %d). Ten minutes a session, in daylight.", book.skill, book.max, c.level(book.skill)))
	end
	local jobs = {}
	for job, tools in c.QUALITY do
		if table.find(tools, item) then table.insert(jobs, job) end
	end
	if #jobs > 0 then add(head("TOOL QUALITIES")) add("Can be used to: "..table.concat(jobs, ", ")) end
	local uses = {}
	for _, r in c.RECIPES do
		for _, part in r[7] do
			if table.find(part, item, 2) then table.insert(uses, r[1]) break end
		end
	end
	if #uses > 0 then add(head("USED TO MAKE")) add(table.concat(uses, ", ")) end
	return out
end
