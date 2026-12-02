---
-- Module L2 EntryExit.
-- Module Specifies the entry and exit functions of a L2 wansensing state
-- @module modulename
local M = {}

---
-- Entry function called if a wansensing L2 state is entered.
--
-- @function [parent=M] 
-- @param #1 runtime table holding the wansensing context (async/ubus/uci/logger/scripthelper)
-- @return #1 boolean indicates if the entry actions are executed/not executed
function M.entry(runtime)
  local uci = runtime.uci
  local conn = runtime.ubus
  
  if not uci or not conn then
      return false
  end
  
  local x = uci.cursor()
  
  -- bring down the data interface
  conn:call("network.interface.wan", "down", { })
  
   
  
  return true
end

---
-- Exit function called if a wansensing L2 state is exited.
--
-- @function [parent=M] 
-- @param #1 runtime table holding the wansensing context (async/ubus/uci/logger/scripthelper)
-- @param #2 string specifying the sensed L2 type (see L2Main.lua example)
-- @param #3 string specifying the next state
-- @return #1 boolean indicates if the exit actions are executed/not executed
function M.exit(runtime, l2type, transition)
   local uci = runtime.uci
   local conn = runtime.ubus
   local format = string.format
   local logger = runtime.logger
   if not uci or not conn then
      return false
   end
   
   local x = uci.cursor()
	local ProfHotspotMode = x:get("env", "custovar", "ProfHotspotMode") or '0'
	
     conn:call("network", "reload", { })

     if l2type == "ETH" then
        x:set("network", "wan", "ifname", "eth4")
        logger:notice("Setup - Set to ETH")
     elseif l2type == "VDSL" then
        x:set("network", "wan", "ifname", "vlan_835")
        x:set("network", "voip", "ifname", "vlan_836")
		if ProfHotspotMode == "1" then
-- FRS org:	x:set("network", "nova", "ifname", "wl0_2 vlan_838")
			x:set("network", "nova", "ifname", "wl0_2 vlan_1211 vlan_838")
		end
			
        logger:notice("Setup - Set to VDSL")
     elseif l2type == "ADSL" then
        x:set("network", "wan", "ifname", "atm0")
        x:set("network", "voip", "ifname", "atm1")
		if ProfHotspotMode == "1" then		
			x:set("network", "nova", "ifname", "wl0_2 atm2")
		end
		
        logger:notice("Setup - Set to ADSL")
     end
     x:commit("network")
     conn:call("network", "reload", { })
     conn:call("network.interface.wan", "up", { })
     --Enable the CWMPd 
     x:set("cwmpd", "cwmpd_config", "state", "1")
     x:commit("cwmpd") 
     os.execute("/etc/init.d/cwmpd reload") 

   return true
end

return M
