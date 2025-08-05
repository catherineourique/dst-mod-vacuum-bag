name = "Vacuum Bag"
description = [[
A backpack that loot items for you, like a portable Loot Pump!

Recipe: (At Alchemy Engine in the Science Tab)
-- 1 Gears
-- 2 Pig Skin
-- 2 Ropes

How to use:
-- Drop it on the ground
-- Turn it on

Yeah, just it! It will start looting itens just after being turned on!

Configurations:
-- Looting radius: choose the looting radius from 1 to 5 tiles!

Any question, feel free to ask in the comments!

Changelog:

--v1.01:
Added extra equip slots compatibility

--v1.00:
Release.

]]

author = "Gleenus and Catherine"
version = "1.01"
forumthread = ""
api_version = 10
dst_compatible = true

all_clients_require_mod = true
client_only_mod = false
server_filter_tags = {"GCMods"}

priority = -9999

icon_atlas = "images/modicon.xml"
icon = "modicon.tex"

----------------------------
-- Configuration settings --
----------------------------


configuration_options = 
{
  {
		name = "VACUUM_BAG_RADIUS",
		label = "Looting distance",
		hover = "Maximum distance looting distance (in tiles).",
		options =	
		{
		    {description = "1 tile   ", data = 4},
		    {description = "1.5 tiles", data =  6},
		    {description = "2 tiles", data =  8},
		    {description = "2.5 tiles", data =  10},
            {description = "3 tiles", data =  12},
			{description = "3.5 tiles", data = 14},
			{description = "4 tiles", data = 16},
			{description = "4.5 tiles", data = 18},
			{description = "5 tiles", data = 20},
		},
		default = 10,
	},
}

