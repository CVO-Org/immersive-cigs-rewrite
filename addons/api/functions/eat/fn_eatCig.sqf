#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The unit eats the cigarette or lollipop in its facewear or NVG slot, like "Eat" in the inventory: the item is gone,
* the smoking or sucking stops when it was the one being consumed, and eating a burning cigarette burns (ACE Medical).
* Raises cigs_api_eatCig.
* Can be called on any machine: the request is sent to where the unit is local.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Slot - "GOGGLES", "HMD" or "" for the one being consumed, else facewear before NVG <STRING> (default: "")
*
* Return Value:
* Where the unit is local: true when eaten. Elsewhere: true when the request was sent.
* false: null, or nothing to eat in the slot <BOOL>
*
* Example:
* [player] call cigs_api_fnc_eatCig
* [_unit, "HMD"] call cigs_api_fnc_eatCig
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]], ["_slot", "", [""]]];

if ( isNull _unit || { !(_unit isKindOf "CAManBase") } ) exitWith { false };

private _isConsumable = { getNumber (_this >> QPVAR(isSmokable)) == 1 || { getNumber (_this >> QPVAR(isSuckable)) == 1 } };
private _inGoggles = (configFile >> "CfgGlasses" >> goggles _unit) call _isConsumable;
private _inHMD = (configFile >> "CfgWeapons" >> hmd _unit) call _isConsumable;

if ( _slot isEqualTo "" ) then {
    private _current = (_unit getVariable [QPVAR(loopData), createHashMap]) getOrDefault ["itemType", ""];
    _slot = switch (true) do {
        case (_current isEqualTo "GOGGLES" && _inGoggles): { "GOGGLES" };
        case (_current isEqualTo "HMD" && _inHMD):         { "HMD" };
        case (_inGoggles):                                 { "GOGGLES" };
        case (_inHMD):                                     { "HMD" };
        default { "" };
    };
};

private _item = switch (_slot) do {
    case "GOGGLES": { ["", goggles _unit] select _inGoggles };
    case "HMD":     { ["", hmd _unit] select _inHMD };
    default { "" };
};
if ( _item isEqualTo "" ) exitWith { false };

if !( local _unit ) exitWith {
    [QGVAR(EH_eatCig), [_unit, _slot], _unit] call CBA_fnc_targetEvent;
    true
};

[_unit, _item, _slot, true] call EFUNC(core,eatCig);
true
