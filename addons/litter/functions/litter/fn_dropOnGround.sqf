#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Puts an item on the ground at the unit's feet. A butt becomes a ground object of its own (cigs_litter_fnc_dropButt);
* anything else (a half-smoked cigarette), and a butt dropped in a vehicle, goes into a weapon holder within 1 m, or
* a new one - the same as the old drop of a cigarette (cigs_core_fnc_drop_cig).
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Item class name <STRING>
*
* Return Value:
* The ground object or the weapon holder <OBJECT>
*
* Example:
* [player, "cigs_marlboro_butt"] call cigs_litter_fnc_dropOnGround
*
* Public: No
*/

params ["_unit", "_item"];

private _object = objNull;
if (getNumber (configFile >> "CfgWeapons" >> _item >> QPVAR(isButt)) == 1) then {
    _object = [_unit, _item] call FUNC(dropButt);
};
if (!isNull _object) exitWith { _object };

private _holder = getPos _unit nearObjects ["WeaponHolder", 1];
if (_holder isEqualTo []) then {
    _holder = createVehicle ["GroundWeaponHolder", [0, 0, 0], [], 0, "NONE"];
    _holder setPosASL getPosASL _unit;
} else {
    _holder = selectRandom _holder;
};

_holder addItemCargoGlobal [_item, 1];
_holder
