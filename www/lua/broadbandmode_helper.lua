local content_helper = require("web.content_helper")
local format = string.format

return {
    {
        name = "adsl",
        default = false,
        description = "ADSL2+",
        view = "broadband-xdsl.lp",
        card = "002_broadband_xdsl.lp",
        check = {
            { "rpc.network.interface.@wan.ppp.ll_intf", "^atm_wan$"},
        },
        operations = {
            { "uci.network.interface.@wan.ifname", "atm_wan" },
        },
    },
    {
        name = "vdsl",
        default = true,
        description = "VDSL2",
        view = "broadband-xdsl.lp",
        card = "002_broadband_xdsl.lp",
        check = {
            { "rpc.network.interface.@wan.ppp.ll_intf", "^ptm0$"},
        },
        operations = {
            { "uci.network.interface.@wan.ifname", "vlan_wan" },
            { "uci.network.device.@vlan_wan.ifname", "ptm0" }
        },
    },
    {
        name = "ethernet",
        default = false,
        description = "Ethernet",
        view = "broadband-ethernet.lp",
        card = "002_broadband_ethernet.lp",
        check = {
            { "rpc.network.interface.@wan.ppp.ll_intf", "^eth4$" },
        },
        operations = {
            { "uci.network.interface.@wan.ifname", "vlan_wan"},
            { "uci.network.device.@vlan_wan.ifname", "eth4" }
        },
    },
}
