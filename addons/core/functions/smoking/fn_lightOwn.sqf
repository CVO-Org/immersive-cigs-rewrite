#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The click on "Light up your cigarette": lights it with the first source of getLightSources. Never chain lights, that
* puts out the current one and is only in the CBA context menu (chainLight, #547).
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* None
*
* Example:
* [player] call cigs_core_fnc_lightOwn
*
* Public: No
*/

params ["_unit"];

if !([_unit] call FUNC(canStartSmoking)) exitWith {};

private _sources = [_unit] call FUNC(getLightSources);
if (_sources isNotEqualTo []) then { [_unit, _sources select 0] call FUNC(lightWith); };
