local uc = require("uciconv")
local o = uc.uci('old')
local n = uc.uci('new')

local count = 0
local for_name = {}

n:foreach('firewall', 'forwarding', function(s)
		
		if s.src and s.dest then
			if not for_name[s.src..s.dest] then
				for_name[s.src..s.dest] = {}
				for_name[s.src..s.dest]["highest_prio"] = 0
			end
			if (not s.name) or s.name == "" then
				for_name[s.src..s.dest][#for_name[s.src..s.dest]+1] = {}
				
				if s[".anonymous"] then
					for_name[s.src..s.dest][#for_name[s.src..s.dest]].prio = 1
				else
					for_name[s.src..s.dest][#for_name[s.src..s.dest]].prio = 3
				end
				
				if for_name[s.src..s.dest]["highest_prio"] <= for_name[s.src..s.dest][#for_name[s.src..s.dest]].prio then
					for_name[s.src..s.dest]["highest_prio"] = for_name[s.src..s.dest][#for_name[s.src..s.dest]].prio
				end
				
				for_name[s.src..s.dest][#for_name[s.src..s.dest]].instance = s[".name"]
			else
				for_name[s.src..s.dest][#for_name[s.src..s.dest]+1] = {}
				if s[".anonymous"] then
					for_name[s.src..s.dest][#for_name[s.src..s.dest]].prio = 2
				else
					for_name[s.src..s.dest][#for_name[s.src..s.dest]].prio = 4
				end
				
				if for_name[s.src..s.dest]["highest_prio"] <= for_name[s.src..s.dest][#for_name[s.src..s.dest]].prio then
					for_name[s.src..s.dest]["highest_prio"] = for_name[s.src..s.dest][#for_name[s.src..s.dest]].prio
				end
				
				for_name[s.src..s.dest][#for_name[s.src..s.dest]].instance = s[".name"]
			end
		end
  end)

for i,v in pairs(for_name) do
local one_entry = false

	if #v >= 2 then
		for j,k in ipairs(v) do

			if k.prio < v.highest_prio then
				n:delete('firewall', k.instance)
			elseif one_entry and v.highest_prio == k.prio then
				n:delete('firewall', k.instance)
			elseif (not one_entry) and v.highest_prio == k.prio then
				one_entry = true
			end
			
		end
	end
	
end

n:commit('firewall')
