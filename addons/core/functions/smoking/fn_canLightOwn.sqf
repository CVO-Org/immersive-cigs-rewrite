#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Condition of "Light up your cigarette": an unlit cigarette and something to light it with. Never while smoking -
* chain lighting is only in the CBA context menu (canChainLight, #547).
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

[_unit] call FUNC(canStartSmoking)
&&
{ [_unit] call FUNC(getLightSources) isNotEqualTo [] }
