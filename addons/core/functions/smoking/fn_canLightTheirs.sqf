#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Condition of "Light up their cigarette": they can start smoking, and the player has a lighter or is smoking (to light
* it with their own cigarette).
*
* Arguments:
* 0: Target - whose cigarette <OBJECT>
* 1: Player <OBJECT>
*
* Return Value:
* Can light <BOOL>
*
* Example:
* [cursorObject, player] call cigs_core_fnc_canLightTheirs
*
* Public: No
*/

params ["_target", "_player"];

( [_player] call FUNC(hasLighter) && { [_target] call FUNC(canStartSmoking) } )
||
{ [_target, _player] call FUNC(canGiveFireFromCig) }
