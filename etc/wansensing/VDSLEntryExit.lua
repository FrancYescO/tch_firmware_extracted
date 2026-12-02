---
-- Module L3 EntryExit.
-- Module Specifies the entry and exit functions of a L3 wansensing state
-- @module modulename
local M = {}

---
-- Entry function called if a wansensing L3 state is entered.
--
-- @function [parent=M]
-- @param #1 runtime table holding the wansensing context (async/ubus/uci/logger/scripthelper)
-- @param #2 string specifying the sensed L2 type (see L2Main.lua example)
-- @return #1 boolean indicates if the entry actions are executed/not executed
function M.entry(runtime, l2type)
  local uci = runtime.uci
  local conn = runtime.ubus
  
  if not uci or not conn then
      return false
  end
  
  local x = uci.cursor()
  
  x:set("network", "wan2", "username", x:get("network", "wan", "username") or "")
  x:set("network", "wan2", "password", x:get("network", "wan", "password") or "")
  x:set("network", "wan2", "auto", "1")
  x:set("network", "voip2", "auto", "1")
  x:commit("network")
  conn:call("network.interface.wan2", "up", { })
  conn:call("network.interface.voip2", "up", { })  
  return true
end

---
-- Exit function called if a wansensing L3 state is exited.
--
-- @function [parent=M]
-- @param #1 runtime table holding the wansensing context (async/ubus/uci/logger/scripthelper)
-- @param #2 string specifying the sensed L2 type (see L2Main.lua example)
-- @param #3 string specifying the next state
-- @return #1 boolean indicates if the exit actions are executed/not executed
function M.exit(runtime, l2type, transition)
  local logger = runtime.logger
  local scripthelpers = runtime.scripth
  local uci = runtime.uci
  local conn = runtime.ubus
  
  if not uci or not conn or not scripthelpers or not logger then
      return false
  end
  
  local x = uci.cursor()
  local ProfHotspotMode = x:get("env", "custovar", "ProfHotspotMode") or '0'

  if scripthelpers.checkIfInterfaceIsUp("wan2") or scripthelpers.checkIfInterfaceIsUp("voip2") then
      x:set("network", "wan2", "auto", "0")
      x:set("network", "voip2", "auto", "0")
      x:set("network", "wan", "ifname", "vlan_1102")
      x:set("network", "voip", "ifname", "vlan_1202")
	  if ProfHotspotMode == "1" then
		x:set("network", "nova", "ifname", "wl0_2 vlan_1211")
	  end
      x:commit("network")
      conn:call("network", "reload", { })
      conn:call("network.interface.wan", "up", { })
      conn:call("network.interface.wan2", "down", { })
      conn:call("network.interface.voip", "up", { })
      conn:call("network.interface.voip2", "down", { })
	  if ProfHotspotMode == "1" then
		logger:notice("Setup - Set to VDSL 1102/1202/1211")
	  else
		logger:notice("Setup - Set to VDSL 1102/1202")
	  end
  else
      x:set("network", "wan2", "auto", "0")
      x:set("network", "voip2", "auto", "0")      
      x:commit("network")
      conn:call("network", "reload", { })
      conn:call("network.interface.wan2", "down", { })
      conn:call("network.interface.voip2", "down", { })
	  if ProfHotspotMode == "1" then	  
		logger:notice("Setup - Set to VDSL 835/836/838")
	  else
		logger:notice("Setup - Set to VDSL 835/836")
	  end
  end
  
                  
  return true
end

return M

