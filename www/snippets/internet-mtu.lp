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
	mapParams.uci_wan_mtu = "uci.network.interface.@wan.mtu"
	
	mapValid.uci_wan_mtu = validateNoNumber
end

local content, helpmsg = post_helper.handleQuery(mapParams, mapValid)

ngx.print('\
\
<fieldset>\
');  
ngx.print(ui_helper.createMessages(message_helper.popMessages()))
  ngx.print('\
<legend>');  ngx.print( T"MTU" ); ngx.print('</legend>\
\
');  
    local html = {}

	if session:getrole() == "engineer" then
		html[#html + 1] = ui_helper.createInputText(T"MTU", "uci_wan_mtu", content["uci_wan_mtu"], {}, helpmsg["uci_wan_mtu"])
		ngx.print(html)
	end

    
  ngx.print('\
\
</fieldset>')