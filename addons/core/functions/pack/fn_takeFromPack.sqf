#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Function to Take a Cigarette from a box
*
* Arguments:
*
* Return Value:
* None
*
* Example:
* ['something', player] call cigs_core_fnc_takeFromPack
*
* Public: No
*/

params [ "_unit", "_class_cigpack", ["_slot", ""] ];   // no slot: the container with the emptiest pack

if (isNil "_class_cigpack") then {
    private _magazines = magazines _unit;
    _class_cigpack = _magazines select ( _magazines findIf { getNumber (configFile >> "CfgMagazines" >> _x >> "cigs_isPack" ) == 1 } );
};


[_unit, _class_cigpack, _slot] call FUNC(removeItemFromMag);


private _sound = [ configFile >> "CfgMagazines" >> _class_cigpack >> QPVAR(unpackSound) ] call CBA_fnc_getCfgDataRandom;
if (!isNil "_sound" && { _sound != "" }) then { [_unit, _sound, nil, true, true, true] call CBA_fnc_globalSay3D; };


private _item_glasses = [ ( configFile >> "CfgMagazines" >> _class_cigpack >> QPVAR(item_glasses) ) ] call CBA_fnc_getCfgDataRandom;
private _item_hmd =     [ ( configFile >> "CfgMagazines" >> _class_cigpack >> QPVAR(item_hmd)     ) ] call CBA_fnc_getCfgDataRandom;


switch (true) do {
    case ([_unit] call FUNC(isMouthCovered)): { [_unit, _item_glasses, true] call CBA_fnc_addItem; }; // not into a covered mouth (#429)
    case (goggles _unit == ""): { _unit addGoggles _item_glasses };
    case (    hmd _unit == ""): { _unit addItem _item_hmd; _unit assignItem _item_hmd; };
    default { [_unit, _item_glasses, true] call CBA_fnc_addItem; }; // Inventory, or the ground when it's full
};


[QEGVAR(api,takeFromPack), [_unit,_class_cigpack, _item_glasses, _item_hmd]] call CBA_fnc_localEvent;
