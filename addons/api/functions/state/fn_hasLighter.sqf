#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Whether the unit carries a lighter or matches. Inventory checks are reliable where the unit is local.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Has a lighter or matches <BOOL>
*
* Example:
* [player] call cigs_api_fnc_hasLighter
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith { false };

[_unit] call EFUNC(core,hasLighter)
