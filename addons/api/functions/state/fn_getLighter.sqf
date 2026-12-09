#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The lighter or matches the unit would use: the first one in its inventory, magazines (finite) before items.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Classname, "" when it has none <STRING>
*
* Example:
* [player] call cigs_api_fnc_getLighter    // "cigs_matches_standard"
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith { "" };

private _class = ([_unit] call EFUNC(core,getLighter)) select 0;
[_class, ""] select (_class isEqualTo false)
