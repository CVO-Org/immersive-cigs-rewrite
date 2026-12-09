#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Changes one setting of a vending machine while the mission runs, for everyone (JIP too): the settings the 3DEN
* attributes give it at mission start. Runs on the server; called elsewhere, it sends the change there. The Zeus
* attributes (cigs_zen, with ZEN) use it.
* Settings, their values and what changes:
*   "bodyColour", "bodyWeathering", "stickers" <STRING>: the look, as in cigs_vending_fnc_setBody ("" keeps it)
*   "plateText" <STRING>: the plate, as in cigs_vending_fnc_setPlateText
*   "signText" <STRING>: the sign, as in cigs_vending_fnc_setSignText
*   "packSource" <NUMBER> (0 terrain + global, 1 custom, 2 custom + terrain + global), "customPacks" <STRING>:
*       what it sells; the columns are filled again (stock, credit and packs in the tray stay)
*   "payment" <NUMBER> (0 default, 1 free, 2 item), "payItem" <STRING> (a CfgMagazines or CfgWeapons class, else
*       false), "price" <NUMBER>, "freeLighter" <STRING>
*       ("default", "" = none, or an item classname): read at every use
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Setting <STRING>, one of the names above (any case)
* 2: Value <STRING|NUMBER>, the type the setting takes
*
* Return Value:
* true when the setting is known and the value has its type (on the server: applied, elsewhere: sent) <BOOL>
*
* Example:
* [cursorObject, "price", 2] call cigs_vending_fnc_setSetting
* [cursorObject, "bodyColour", "green"] call cigs_vending_fnc_setSetting
* [cursorObject, "customPacks", "cigs_matelot_cigpack, cigs_camel_cigpack"] call cigs_vending_fnc_setSetting
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_setting", "", [""]], ["_value", "", ["", 0]]];

if (isNull _machine || { !(_machine isKindOf QGVAR(machine_base)) }) exitWith { false };

// each setting and the type of its value
private _types = createHashMapFromArray [
    ["bodycolour", ""], ["bodyweathering", ""], ["stickers", ""],
    ["platetext", ""], ["signtext", ""],
    ["packsource", 0], ["custompacks", ""],
    ["payment", 0], ["payitem", ""], ["price", 0], ["freelighter", ""]
];
private _key = toLower _setting;
if !(_key in _types) exitWith { false };
if !(_value isEqualType (_types get _key)) exitWith { false };
// the pay item has to be a magazine or an item (CfgWeapons)
if (_key == "payitem") then { _value = _value trim [" ", 0] };
if (_key == "payitem" && { !isClass (configFile >> "CfgMagazines" >> _value) } && { !isClass (configFile >> "CfgWeapons" >> _value) }) exitWith { false };

if (!isServer) exitWith {
    [QGVAR(EH_setting), [_machine, _setting, _value]] call CBA_fnc_serverEvent;
    true
};

// the machine variable of the setting (variable names ignore case): cigs_vending_<setting>
private _variable = format ["%1_%2", QUOTE(ADDON), _key];

switch (_key) do {
    case "bodycolour";
    case "bodyweathering";
    case "stickers": {
        private _args = ["", "", ""];
        _args set [["bodycolour", "bodyweathering", "stickers"] find _key, _value];
        // on the server first: it fills in the parts that stay and checks the names
        private _look = ([_machine] + _args) call FUNC(setBody);
        if (_look isEqualTo []) exitWith {};
        _look params ["_colour", "_weathering", "_stickers"];
        _machine setVariable [QGVAR(bodyColour), _colour, true];
        _machine setVariable [QGVAR(bodyWeathering), _weathering, true];
        _machine setVariable [QGVAR(stickers), _stickers, true];
        // on every machine, and for players joining later (the same JIP entry as cigs_vending_fnc_randomLook)
        private _jip = [QGVAR(EH_look), [_machine, _colour, _weathering, _stickers], format ["%1_%2", QGVAR(look), netId _machine]] call CBA_fnc_globalEventJIP;
        [_jip, _machine] call CBA_fnc_removeGlobalEventJIP;
    };
    case "platetext": {
        private _jip = [QGVAR(EH_plate), [_machine, _value], format ["%1_%2", QGVAR(plate), netId _machine]] call CBA_fnc_globalEventJIP;
        [_jip, _machine] call CBA_fnc_removeGlobalEventJIP;
    };
    case "signtext": {
        [_machine, _value] call FUNC(setSignText);
    };
    case "packsource";
    case "custompacks": {
        if (_key == "packsource") then { _value = 0 max (floor _value) min 2 };
        _machine setVariable [_variable, _value, true];
        [_machine, _machine call FUNC(getPackPool)] call FUNC(setSlots);
    };
    case "payment": {
        _machine setVariable [_variable, 0 max (floor _value) min 2, true];
    };
    case "price": {
        _machine setVariable [_variable, 1 max floor _value, true];
    };
    default {
        _machine setVariable [_variable, _value, true];
    };
};

true
