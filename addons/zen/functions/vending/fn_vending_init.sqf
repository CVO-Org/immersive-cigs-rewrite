#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Vending machines in Zeus (with ZEN): their settings in the attributes window (double-click), the same as the 3DEN
* attributes, and "Restock" in the context menu (right-click). The attributes show the machine's current values; a
* changed one goes to the server (cigs_vending_fnc_setSetting), which applies it for everyone, JIP too.
* The stock at mission start (3DEN "Stock per column") has no attribute: Restock sets the stock while the mission runs.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call cigs_zen_fnc_vending_init
*
* Public: No
*/

if (!hasInterface || { !isClass (configFile >> "CfgPatches" >> "cigs_vending") }) exitWith {};

private _cfg = configFile >> "CfgVehicles" >> "cigs_vending_machine_base";
private _condition = { _this isKindOf "cigs_vending_machine_base" };

// one attribute: label and tooltip from the 3DEN attribute's strings, the value from the machine's variable
private _priority = -1;
private _fnc_add = {
    params ["_setting", "_control", "_valueInfo", "_default"];
    [
        "Object",
        [format ["STR_cigs_vending_%1", _setting], format ["STR_cigs_vending_%1_tooltip", _setting]],
        _control,
        _valueInfo,
        compile format ["params ['_entity', '_value']; [_entity, '%1', _value] call cigs_vending_fnc_setSetting", _setting],
        compile format ["_this getVariable ['cigs_vending_%1', %2]", _setting, str _default],
        _condition,
        _priority
    ] call zen_attributes_fnc_addAttribute;
    _priority = _priority - 1;
};
// a combo from config names: [value, "STR_cigs_vending_<prefix>_<value>"]
private _fnc_names = {
    params ["_entry", "_prefix"];
    [getArray (_cfg >> _entry) apply { [_x, format ["STR_cigs_vending_%1_%2", _prefix, _x]] }]
};

// the look
getArray (_cfg >> "cigs_vending_bodyDefault") params [["_defColour", "red"], ["_defWeathering", "weathered"]];
["bodyColour", "zen_attributes_combo", ["cigs_vending_bodyColours", "colour"] call _fnc_names, _defColour] call _fnc_add;
["bodyWeathering", "zen_attributes_combo", ["cigs_vending_bodyWeatherings", "weathering"] call _fnc_names, _defWeathering] call _fnc_add;
["stickers", "zen_attributes_combo", ["cigs_vending_stickerModes", "stickers"] call _fnc_names, getText (_cfg >> "cigs_vending_stickerDefault")] call _fnc_add;
["plateText", "zen_attributes_edit", [], ""] call _fnc_add;
["signText", "zen_attributes_edit", [], ""] call _fnc_add;

// what it sells
["packSource", "zen_attributes_combo", [[
    [0, "STR_cigs_vending_packSource_terrain"],
    [1, "STR_cigs_vending_packSource_custom"],
    [2, "STR_cigs_vending_packSource_both"]
]], 0] call _fnc_add;
["customPacks", "zen_attributes_edit", [], ""] call _fnc_add;

// what it takes
["payment", "zen_attributes_combo", [[
    [0, "STR_cigs_vending_payment_default"],
    [1, "STR_cigs_vending_payment_free"],
    [2, "STR_cigs_vending_payment_item"]
]], 0] call _fnc_add;
// the items registered in cigs_vending >> payItems, and the machine's own when it's another one (set in 3DEN)
["payItem", "zen_attributes_combo", {
    private _items = ("true" configClasses (configFile >> "cigs_vending" >> "payItems")) apply { configName _x };
    private _current = _this getVariable ["cigs_vending_payItem", "cigs_vending_coin"];
    _items pushBackUnique _current;
    [_items apply {
        private _name = getText (configFile >> "CfgMagazines" >> _x >> "displayName");
        if (_name == "") then { _name = getText (configFile >> "CfgWeapons" >> _x >> "displayName") };
        if (_name == "") then { _name = _x };
        [_x, [_name, _x]]
    }]
}, "cigs_vending_coin"] call _fnc_add;
["price", "zen_attributes_slider", [1, 20, 1, false, 0], 1] call _fnc_add;
["freeLighter", "zen_attributes_combo", [[
    ["default", "STR_cigs_vending_payment_default"],
    ["", "STR_cigs_vending_freeLighter_none"],
    ["cigs_matchbook", "STR_cigs_core_matchbook"],
    ["cigs_matches_standard", "STR_cigs_core_matches_standard"],
    ["cigs_matches_storm", "STR_cigs_core_matches_storm"],
    ["cigs_lighter_disposable", "STR_cigs_core_lighter_disposable"],
    ["cigs_lighter_cricket", "STR_cigs_core_lighter_cricket"],
    ["cigs_lighter_zippo", "STR_cigs_core_lighter_zippo"]
]], "default"] call _fnc_add;

// Restock (right-click): every selected machine, the one under the cursor included
private _parent = [
    "cigs_vending_restock",
    LLSTRING(vending_restock),
    QPATHTOEF(core,data\UI\light_cig.paa),
    {},
    {
        params ["", "_objects"];
        (_objects findIf { _x isKindOf "cigs_vending_machine_base" }) > -1
    }
] call zen_context_menu_fnc_createAction;
private _path = [_parent, [], 0] call zen_context_menu_fnc_addAction;

{
    _x params ["_count", "_name"];
    private _action = [
        format ["cigs_vending_restock_%1", _forEachIndex],
        _name,
        "",
        {
            params ["", "_objects", "", "", "", "", "_args"];
            {
                ["cigs_vending_EH_restock", [_x, _args select 0]] call CBA_fnc_serverEvent;
            } forEach (_objects select { _x isKindOf "cigs_vending_machine_base" });
        },
        { true },
        [_count]
    ] call zen_context_menu_fnc_createAction;
    [_action, _path, -_forEachIndex] call zen_context_menu_fnc_addAction;
} forEach [
    [-1, LLSTRING(vending_restock_unlimited)],
    [10, format [LLSTRING(vending_restock_count), 10]],
    [5, format [LLSTRING(vending_restock_count), 5]],
    [1, format [LLSTRING(vending_restock_count), 1]],
    [0, LLSTRING(vending_restock_soldOut)]
];
