#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The click on "Light up their cigarette": with the player's first lighter or matches, otherwise with the cigarette the
* player is smoking.
*
* Arguments:
* 0: Target - whose cigarette <OBJECT>
* 1: Player <OBJECT>
*
* Return Value:
* None
*
* Example:
* [cursorObject, player] call cigs_core_fnc_lightTheirs
*
* Public: No
*/

params ["_target", "_player"];

if ( [_player] call FUNC(hasLighter) && { [_target] call FUNC(canStartSmoking) } ) exitWith {
    [_target, _player] call FUNC(start_cig_their);
};

if ([_target, _player] call FUNC(canGiveFireFromCig)) then { [_target, _player] call FUNC(giveFireFromCig); };
