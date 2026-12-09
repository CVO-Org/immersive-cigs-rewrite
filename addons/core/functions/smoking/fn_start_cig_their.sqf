#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Function to light someone else's cigarette.
*
* Arguments:
* 0: Target - whose cigarette <OBJECT>
* 1: Player - who lights it <OBJECT>
* 2: Lighter class to use <STRING> (default: "" - the first one found)
*
* Return Value:
* None
*
* Example:
* [cursorObject, player, "cigs_matches_standard"] call cigs_core_fnc_start_cig_their;
*
* Public: No
*/

params ["_target", "_player", ["_lighterClass", "", [""]]];

_player playActionNow "PutDown";

[_player, false, "GIVING", _lighterClass] call FUNC(useLighter);

if (isPlayer _target) then { [QGVAR(EH_notify), [format [LLSTRING(gave_fire), name _player], 1], _target] call CBA_fnc_targetEvent; };

[QGVAR(EH_smoking_start), [_target, false, "RECEIVING", "", _player], _target] call CBA_fnc_targetEvent;
