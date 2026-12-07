#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The click on "Light up your cigarette": lights it with the first source of getLightSources. While smoking, lights the
* next one from the current cigarette instead - chain lighting is never picked otherwise, it puts out the current one.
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

if ([_unit] call FUNC(canStartSmoking)) exitWith {
    private _sources = [_unit] call FUNC(getLightSources);
    if (_sources isNotEqualTo []) then { [_unit, _sources select 0] call FUNC(lightWith); };
};

if ([_unit] call FUNC(canChainLight)) then { [_unit] call FUNC(chainLight); };
