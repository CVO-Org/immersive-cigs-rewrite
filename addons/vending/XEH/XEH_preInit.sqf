#include "..\script_component.hpp"

// CBA settings (#459): what a machine on Payment "Default" asks for
[
    QSET(payment),
    "CHECKBOX",
    SETLSTRING(payment),
    [LSTRING(set_cat)],
    true,
    1,
    { [] call FUNC(refresh) },  // the price stickers follow (#546)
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
    { [] call FUNC(refresh) },
    false
] call CBA_fnc_addSetting;

// The name of the currency the machines show with credit and prices (#546), e.g. "Euro". Empty: the payment item's
// name. The mission variable cigs_vending_currency overrides it (cigs_vending_fnc_getCurrency).
[
    QSET(currency),
    "EDITBOX",
    SETLSTRING(currency),
    [LSTRING(set_cat)],
    "",
    1,
    {},
    false
] call CBA_fnc_addSetting;

// Digits after the decimal point for credit and prices (#546), default 2 (a pack reads 5.00). The mission variable cigs_vending_currencyDecimals overrides it (cigs_vending_fnc_formatMoney).
[
    QSET(currencyDecimals),
    "SLIDER",
    SETLSTRING(currencyDecimals),
    [LSTRING(set_cat)],
    [0, 3, 2, 0],
    1,
    { [] call FUNC(refresh) },
    false
] call CBA_fnc_addSetting;

// Free matches or a lighter on every pack a machine on "Default" drops (#464): none, or one of the items. Default: the matchbook
[
    QSET(freeLighter),
    "LIST",
    SETLSTRING(freeLighter),
    [LSTRING(set_cat)],
    [["", "cigs_matchbook", "cigs_matches_standard", "cigs_matches_storm", "cigs_lighter_disposable", "cigs_lighter_cricket", "cigs_lighter_zippo"], [localize LSTRING(freeLighter_none), localize "STR_cigs_core_matchbook", localize "STR_cigs_core_matches_standard", localize "STR_cigs_core_matches_storm", localize "STR_cigs_core_lighter_disposable", localize "STR_cigs_core_lighter_cricket", localize "STR_cigs_core_lighter_zippo"], 1],
    1,
    {},
    false
] call CBA_fnc_addSetting;

// The global default per column (level 3 of the chain, cigs_vending_fnc_getDefaultSlots): what column N sells on every
// machine on Global Default, per mission or for the server. "Not set": the built-in default. A change while the mission
// runs rolls those machines again (cigs_vending_fnc_rerollDefaults).
private _entries = [["#default", localize LSTRING(brand_notSet), "", localize LSTRING(brand_notSet_tooltip)]] + ([] call FUNC(getBrandEntries));
private _values = _entries apply { _x select 0 };
private _names = _entries apply { [_x select 1, _x select 3] };
for "_i" from 1 to ([] call FUNC(getMaxColumns)) do {
    [
        format ["%1_%2", QSET(defaultColumn), _i],
        "LIST",
        [format [localize LSTRING(set_defaultColumn), _i], localize LSTRING(set_defaultColumn_desc)],
        [LSTRING(set_cat), LSTRING(globalDefault)],
        [_values, _names, 0],
        1,
        { if (isServer) then { [] call FUNC(rerollDefaults) } },
        false
    ] call CBA_fnc_addSetting;
};
// the 3DEN module Global Defaults (level 2): its column attributes fill this when the mission starts
if (isNil QGVAR(moduleSlots)) then { GVAR(moduleSlots) = [] };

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
[QGVAR(EH_cvo), { _this call FUNC(cvoPack_server) }] call CBA_fnc_addEventHandler;
// Server: change (#546): the return knob pays the credit back, the cup is emptied
[QGVAR(EH_return), {
    params [["_machine", objNull], ["_unit", objNull]];
    [_machine, "soundButton"] call FUNC(playSound);
    [_machine, _unit] call FUNC(giveChange);
}] call CBA_fnc_addEventHandler;
[QGVAR(EH_takeChange), { _this call FUNC(takeChange_server) }] call CBA_fnc_addEventHandler;
// Where the unit is local: what it took out of the cup, piece by piece ("Change: 2.00 + 1.00 + 1.00 Coin"), and
// what didn't fit. Never whether the change was right: the customer has to count.
[QGVAR(EH_changeTaken), {
    params [["_machine", objNull], ["_given", []], ["_left", []]];
    if (!hasInterface) exitWith {};
    if (_given isNotEqualTo []) then {
        private _sum = (_given apply { (_x select 1) call FUNC(formatMoney) }) joinString " + ";
        [format [LLSTRING(msg_change), _sum, _machine call FUNC(getCurrency)], 1] call CBA_fnc_notify;
    };
    if (_left isNotEqualTo []) then {
        private _item = (_left select 0) select 0;
        private _root = ["CfgWeapons", "CfgMagazines"] select (isClass (configFile >> "CfgMagazines" >> _item));
        [format [LELSTRING(core,pickup_noRoom), getText (configFile >> _root >> _item >> "displayName")], 1] call CBA_fnc_notify;
    };
}] call CBA_fnc_addEventHandler;
// Server: a setting, the brands or the stock changed while the mission runs (the Zeus modules, windows and actions)
[QGVAR(EH_setting), { _this call FUNC(setSetting) }] call CBA_fnc_addEventHandler;
[QGVAR(EH_slots), { _this call FUNC(setSlots) }] call CBA_fnc_addEventHandler;
[QGVAR(EH_restock), { _this call FUNC(restock) }] call CBA_fnc_addEventHandler;
[QGVAR(EH_defaults), { _this call FUNC(setDefaultSlots) }] call CBA_fnc_addEventHandler;

// Everyone: sounds at the machine, names on the tags and the sign after the server changed them
[QGVAR(EH_sound), {
    params [["_machine", objNull], ["_sound", ""]];
    if (hasInterface && { !isNull _machine } && { _sound isNotEqualTo "" }) then {
        // heard as far as its CfgSounds entry says (sound[] = {file, volume, pitch, distance}), from the machine
        private _distance = getArray (configFile >> "CfgSounds" >> _sound >> "sound") param [3, 15];
        if !(_distance isEqualType 0) then { _distance = 15 };
        _machine say3D [_sound, _distance];
    };
}] call CBA_fnc_addEventHandler;
[QGVAR(EH_refresh), { _this call FUNC(refresh) }] call CBA_fnc_addEventHandler;
// the look the server rolled for a machine created while the mission runs (cigs_vending_fnc_randomLook)
[QGVAR(EH_look), { _this call FUNC(setBody) }] call CBA_fnc_addEventHandler;
// the plate text set while the mission runs (cigs_vending_fnc_setSetting)
[QGVAR(EH_plate), { _this call FUNC(setPlateText) }] call CBA_fnc_addEventHandler;
