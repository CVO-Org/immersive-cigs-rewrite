#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Whether the unit carries a pack (cigarettes, cigars, lollipops, crayons) to take one from.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Has a pack <BOOL>
*
* Example:
* [player] call cigs_api_fnc_canTakeFromPack
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith { false };

[_unit] call EFUNC(core,canTakeFromPack)
