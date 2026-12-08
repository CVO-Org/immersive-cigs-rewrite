#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Puts an item on the ground at the unit's feet: into a weapon holder within 1 m, otherwise a new one.
* The same as the old drop of a cigarette (cigs_core_fnc_drop_cig). From #456 PR 2 on, butts get objects of their own.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Item class name <STRING>
*
* Return Value:
* The weapon holder <OBJECT>
*
* Example:
* [player, "cigs_marlboro_butt"] call cigs_litter_fnc_dropOnGround
*
* Public: No
*/

params ["_unit", "_item"];

private _holder = getPos _unit nearObjects ["WeaponHolder", 1];
if (_holder isEqualTo []) then {
    _holder = createVehicle ["GroundWeaponHolder", [0, 0, 0], [], 0, "NONE"];
    _holder setPosASL getPosASL _unit;
} else {
    _holder = selectRandom _holder;
};

_holder addItemCargoGlobal [_item, 1];
_holder
