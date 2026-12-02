--pretranslated: do not change this file
 
-- Enable localization
gettext.textdomain('webui-core')

local proxy = require("datamodel")
local content_helper = require("web.content_helper")
local ui_helper = require("web.ui_helper")
local message_helper = require("web.uimessage_helper")
local format, match, find, upper = string.format, string.match, string.find, string.upper
-- Process POST query
local session = ngx.ctx.session
local post_helper = require("web.post_helper")

local function validateNoNumber(value, object, key)
	if value:match("[^%d]+") then
		return nil, T"Only numbers are allowed"
	elseif value == "" then
		return nil, T"Can not be empty"
	end
	return true
end

local mapParams = {}
local mapValid = {}

if session:getrole() == "engineer" then
	mapParams.uci_device_iptv = "uci.network.device.@vlan_iptv.vid"
	mapParams.uci_device_wan = "uci.network.device.@vlan_wan.vid"
	mapParams.uci_device_voip = "uci.network.device.@vlan_voip.vid"
	
	mapValid.uci_device_iptv = validateNoNumber
	mapValid.uci_device_wan = validateNoNumber
	mapValid.uci_device_voip = validateNoNumber	
end

local content, helpmsg = post_helper.handleQuery(mapParams, mapValid)

ngx.print('\
\
<fieldset>\
');  
ngx.print(ui_helper.createMessages(message_helper.popMessages()))
  ngx.print('\
<legend>');  ngx.print( T"VLAN" ); ngx.print('</legend>\
\
');  
    local html = {}

	if session:getrole() == "engineer" then
		html[#html + 1] = ui_helper.createInputText(T"VLAN WAN", "uci_device_wan", content["uci_device_wan"], {}, helpmsg["uci_device_wan"])
		html[#html + 1] = ui_helper.createInputText(T"VLAN VOIP", "uci_device_voip", content["uci_device_voip"], {}, helpmsg["uci_device_voip"])
		html[#html + 1] = ui_helper.createInputText(T"VLAN IPTV", "uci_device_iptv", content["uci_device_iptv"], {}, helpmsg["uci_device_iptv"])
		ngx.print(html)
	end

    
  ngx.print('\
\
</fieldset>')