#include "..\script_component.hpp"

// CBA settings (#459): what a machine on Payment "Default" asks for
[
    QSET(payment),
    "CHECKBOX",
    SETLSTRING(payment),
    [LSTRING(set_cat)],
    true,
    1,
    {},
    false
] call CBA_fnc_addSetting;

// The payment item: one of the items registered in cigs_vending >> payItems (mods add theirs there)
private _items = ("true" configClasses (configFile >> QUOTE(ADDON) >> "payItems")) apply { configName _x };
_items = _items select { isClass (configFile >> "CfgMagazines" >> _x) || { isClass (configFile >> "CfgWeapons" >> _x) } };
if (_items isEqualTo []) then { _items = [QGVAR(coin)] };
private _labels = _items apply {
    private _cfg = [configFile >> "CfgWeapons" >> _x, configFile >> "CfgMagazines" >> _x] select (isClass (configFile >> "CfgMagazines" >> _x));
    [getText (_cfg >> "displayName"), _x]
};
[
    QSET(payItem),
    "LIST",
    SETLSTRING(payItem),
    [LSTRING(set_cat)],
    [_items, _labels, 0 max (_items find QGVAR(coin))],
    1,
    {},
    false
] call CBA_fnc_addSetting;

// With ACE, each player picks how to use the machines: ACE nodes on the coin slot and the knobs, or the close-up view
if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu")) then {
    [
        QSET(aceNodes),
        "CHECKBOX",
        SETLSTRING(aceNodes),
        [LSTRING(set_cat)],
        true,
        0,
        {},
        false
    ] call CBA_fnc_addSetting;
};
GVAR(set_aceNodes) = missionNamespace getVariable [QSET(aceNodes), false];

// Server: the three steps arrive here; insert and button are checked again on the server
[QGVAR(EH_insert), { _this call FUNC(insertCoin_server) }] call CBA_fnc_addEventHandler;
[QGVAR(EH_press), { _this call FUNC(pressButton_server) }] call CBA_fnc_addEventHandler;

// Everyone: sounds at the machine, names on the tags and the sign after the server changed them
[QGVAR(EH_sound), {
    params [["_machine", objNull], ["_sound", ""]];
    if (hasInterface && { !isNull _machine } && { _sound isNotEqualTo "" }) then { _machine say3D _sound };
}] call CBA_fnc_addEventHandler;
[QGVAR(EH_refresh), { _this call FUNC(refresh) }] call CBA_fnc_addEventHandler;
