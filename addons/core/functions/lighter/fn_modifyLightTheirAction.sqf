#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Modifies "Light up their cigarette": shows the icon of the lighter a click uses.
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

private _sources = [_player] call FUNC(getLightSources);
private _index = _sources findIf { (_x select 0) isEqualTo "LIGHTER" };

// index 2 is the icon
_actionData set [2, if (_index < 0) then { QPATHTOF(data\ui\light_cig.paa) } else { (_sources select _index) select 3 }];
