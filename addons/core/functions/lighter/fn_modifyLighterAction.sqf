#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Modifies "Light up your cigarette": names the cigarette and shows the icon of what a click lights it with.
* While smoking it becomes "Light the next one from this cigarette".
*
* Arguments:
* 0: Target <OBJECT>
* 1: Player <OBJECT>
* 2: Action parameters <ANY>
* 3: Action data <ARRAY>
*
* Return Value:
* None
*
* Example:
* Set as modifierFunction of the ACE action
*
* Public: No
*/

params ["_target", "_player", "_params", "_actionData"];

// index 1 is the display name, 2 the icon
if !([_player] call FUNC(canStartSmoking)) exitWith {
    _actionData set [1, LLSTRING(chain_light)];
    _actionData set [2, QPATHTOF(data\ui\light_cig.paa)];
};

_actionData set [1, format [LLSTRING(start_cig_own_custom), [_player] call FUNC(getSmokableDisplayName)]];

private _sources = [_player] call FUNC(getLightSources);
_actionData set [2, if (_sources isEqualTo []) then { QPATHTOF(data\ui\light_cig.paa) } else { (_sources select 0) select 3 }];
