#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Condition of "Light up your cigarette": an unlit cigarette and something to light it with, or chain lighting.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Can light <BOOL>
*
* Example:
* [player] call cigs_core_fnc_canLightOwn
*
* Public: No
*/

params ["_unit"];

(
    [_unit] call FUNC(canStartSmoking)
    &&
    { [_unit] call FUNC(getLightSources) isNotEqualTo [] }
)
||
{ [_unit] call FUNC(canChainLight) }
