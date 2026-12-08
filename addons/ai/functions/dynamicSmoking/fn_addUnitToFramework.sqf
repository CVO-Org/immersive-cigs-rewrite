#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Adds a unit to Dynamic AI Smoking. Server only - raise cigs_ai_EH_addUnitToFramework from elsewhere.
* The unit gets cigs_ai_dynamicSmoking_member (public). Players are skipped by the loop (canConsume).
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* None
*
* Example:
* _unit call cigs_ai_fnc_addUnitToFramework;
*
* Public: No
*/

params [ ["_unit", objNull, [objNull] ] ];

if (!isServer || {isNull _unit}) exitWith {};

// Add Unit to SmokerArray - by membership: canConsumeAgainAt is set by every AI's loopStop, in the framework or not
if !( _unit in GVAR(dynamicSmoking_units) ) then {

    GVAR(dynamicSmoking_units) pushBack _unit;
    _unit setVariable [QGVAR(dynamicSmoking_member), true, true];

    [_unit, true] call FUNC(updateCanConsumeAgain);

};
