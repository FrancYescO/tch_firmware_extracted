local M = {}

function M.entry(runtime)

   -- workaround for NG-21968, before root cause issue fixed
   -- os.execute("/etc/init.d/xtm restart")

   return true
end

function M.exit(runtime, l2type)
   local uci = runtime.uci
   local conn = runtime.ubus
   local logger = runtime.logger

   local x = uci.cursor()
   local origL2 = x:get("wansensing", "global", "l2type")

   -- do nothing if sensed l2type is not changed
   if origL2 == l2type then
		-- Workaround for NG-xxxx (NG-52864)
		
		 os.execute("/etc/init.d/pppoe-relay-tch reload")

      return true
   end

   -- reconfigure if sensed l2type changed
   logger:notice("Configuring the lower layer interfaces of the network stack using l2type " .. l2type)

   if l2type == "ETH" then
      -- 1 interface to route all services
      x:set("network", "vlan_wan", "ifname", "eth4")
      x:set("network", "vlan_voip", "ifname", "eth4")
      x:set("network", "vlan_iptv", "ifname", "eth4")
      x:set("network", "wan", "ifname", "vlan_wan")
      x:set("network", "voip", "ifname", "@voiptag")
      x:set("network", "iptv", "ifname", "@iptvtag")
     	  
      x:commit("network")

	os.execute("/etc/init.d/xtm reload")	

	  
   elseif l2type == "VDSL" then
      -- 1 interface to rout all services (services are NOT interface specific)
      x:set("network", "vlan_wan", "ifname", "ptm0")
      x:set("network", "vlan_voip", "ifname", "ptm0")
      x:set("network", "vlan_iptv", "ifname", "ptm0")
      x:set("network", "wan", "ifname", "vlan_wan")
      x:set("network", "voip", "ifname", "@voiptag")
      x:set("network", "iptv", "ifname", "@iptvtag")
      	  
      x:commit("network")

	x:commit("xtm")
	os.execute("/etc/init.d/xtm reload")	

	  
	  
   elseif l2type == "ADSL" then
     x:set("network", "wan", "ifname", "atm_wan")
     x:set("network", "voip", "ifname", "atm_voip")
     x:set("network", "iptv", "ifname", "atm_iptv")
      x:commit("network")

	os.execute("/etc/init.d/xtm reload")	

	  

   end

      -- this reload + up of wan will reload mwan rules too
      conn:call("network", "reload", { })
	  os.execute("/etc/init.d/pppoe-relay-tch reload")
      -- conn:call("network.interface.wan", "up", { })


   return true
end

return M

