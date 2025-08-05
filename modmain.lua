local _G = GLOBAL

Assets = {
    Asset("ATLAS", "images/inventoryimages/vacuum_bag.xml"),
    Asset("IMAGE", "images/inventoryimages/vacuum_bag.tex"),
}

PrefabFiles =
{
    "vacuum_bag",
}

AddRecipe("vacuum_bag",
	{
	    GLOBAL.Ingredient("pigskin", 2),
	    GLOBAL.Ingredient("rope", 2),
		GLOBAL.Ingredient("gears", 1),
	},
	GLOBAL.RECIPETABS.SCIENCE,
	GLOBAL.TECH.SCIENCE_TWO,
	nil, -- placer
	nil, -- min_spacing
	nil, -- nounlock
	nil, -- numtogive
	nil, -- builder_tag
	"images/inventoryimages/vacuum_bag.xml", -- atlas
	"vacuum_bag.tex" -- image
)

local containers = require "containers"

local params = {}

-- used the same script of the mod "Large Chest" (workshop-396026892) to make this container setup
-- More like a "Copy and Paste" of the function... I've learned a lot reading the scripts from your mod, so, thanks!

local containers_widgetsetup_old = containers.widgetsetup  
function containers.widgetsetup(container, prefab, data, ...)
    local t = params[prefab or container.inst.prefab]
    if t ~= nil then
        for k, v in pairs(t) do
            container[k] = v
        end
        container:SetNumSlots(container.widget.slotpos ~= nil and #container.widget.slotpos or 0)
    else
        containers_widgetsetup_old(container, prefab, data, ...)
    end
end

params.vacuum_bag =
{
    widget =
    {
        slotpos = {},
        animbank = "ui_backpack_2x4",
        animbuild = "ui_backpack_2x4",
        pos = _G.Vector3(-5, -70, 0),
    },
    issidewidget = true,
    type = "pack",
}

for y = 0, 3 do
    table.insert(params.vacuum_bag.widget.slotpos, _G.Vector3(-162, -75 * y + 114, 0))
    table.insert(params.vacuum_bag.widget.slotpos, _G.Vector3(-162 + 75, -75 * y + 114, 0))
end


GLOBAL.STRINGS.NAMES.VACUUM_BAG = "Vacuum Bag"
GLOBAL.STRINGS.RECIPE_DESC.VACUUM_BAG = "Ain't this a portable Loot Pump?"
GLOBAL.STRINGS.CHARACTERS.GENERIC.DESCRIBE.VACUUM_BAG = "Ain't this a portable Loot Pump?"

local vacuum_bag_looting_range=GetModConfigData("VACUUM_BAG_RADIUS")

AddPrefabPostInit("vacuum_bag",function(inst)
    inst.looting_range=vacuum_bag_looting_range
    if not _G.TheWorld.ismastersim then
        return inst
    end
    ---------------------------------------------------------------------
    -- Compatibility with extra equip slots mods (there are several around there, I don't know which one to cite)
    ---------------------------------------------------------------------
    if _G.EQUIPSLOTS.BACK then
        inst.components.equippable.equipslot = _G.EQUIPSLOTS.BACK
    end
end)


