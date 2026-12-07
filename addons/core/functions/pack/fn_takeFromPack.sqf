#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Function to Take a Cigarette from a box
*
* The item goes into a free facewear/NVG slot only when neither slot holds a smokable/suckable already:
* one at a time, the next one waits in the inventory (chain lighting takes it from there).
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Pack classname <STRING> (default: the first pack the unit carries)
* 2: Container slot to take it from - "UNIFORM_CONTAINER", "VEST_CONTAINER", "BACKPACK_CONTAINER" <STRING>
*    (default: "", the container with the emptiest pack)
* 3: Target slot - "GOGGLES" or "HMD" puts it there without checks (chain lighting, the slot is free) <STRING>
*    (default: "", the first free slot or the inventory)
*
* Return Value:
* None
*
* Example:
* [player, "cigs_morley_cigpack"] call cigs_core_fnc_takeFromPack
* [player, "cigs_morley_cigpack", "", "HMD"] call cigs_core_fnc_takeFromPack
*
* Public: No
*/

params [ "_unit", "_class_cigpack", ["_slot", ""], ["_targetSlot", ""] ];

if (isNil "_class_cigpack") then {
    private _magazines = magazines _unit;
    _class_cigpack = _magazines select ( _magazines findIf { getNumber (configFile >> "CfgMagazines" >> _x >> "cigs_isPack" ) == 1 } );
};


[_unit, _class_cigpack, _slot] call FUNC(removeItemFromMag);


private _sound = [ configFile >> "CfgMagazines" >> _class_cigpack >> QPVAR(unpackSound) ] call CBA_fnc_getCfgDataRandom;
if (!isNil "_sound" && { _sound != "" }) then { [_unit, _sound, nil, true, true, true] call CBA_fnc_globalSay3D; };


private _item_glasses = [ ( configFile >> "CfgMagazines" >> _class_cigpack >> QPVAR(item_glasses) ) ] call CBA_fnc_getCfgDataRandom;
private _item_hmd =     [ ( configFile >> "CfgMagazines" >> _class_cigpack >> QPVAR(item_hmd)     ) ] call CBA_fnc_getCfgDataRandom;


private _isConsumable = {
    getNumber (_this >> QPVAR(isSmokable)) == 1 || { getNumber (_this >> QPVAR(isSuckable)) == 1 }
};

switch (true) do {
    case (_targetSlot isEqualTo "GOGGLES"): { _unit addGoggles _item_glasses };
    case (_targetSlot isEqualTo "HMD"):     { _unit linkItem _item_hmd };
    case ([_unit] call FUNC(isMouthCovered)): { [_unit, _item_glasses, true] call CBA_fnc_addItem; }; // not into a covered mouth (#429)
    // One at a time: not into the other slot while one is equipped (or smoked) already
    case (
        (configFile >> "CfgGlasses" >> goggles _unit) call _isConsumable
        || { (configFile >> "CfgWeapons" >> hmd _unit) call _isConsumable }
    ): { [_unit, _item_glasses, true] call CBA_fnc_addItem; };
    case (goggles _unit == ""): { _unit addGoggles _item_glasses };
    case (    hmd _unit == ""): { _unit addItem _item_hmd; _unit assignItem _item_hmd; };
    default { [_unit, _item_glasses, true] call CBA_fnc_addItem; }; // Inventory, or the ground when it's full
};


[QEGVAR(api,takeFromPack), [_unit,_class_cigpack, _item_glasses, _item_hmd]] call CBA_fnc_localEvent;
