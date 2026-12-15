#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Is the item one that's worn in the mouth (cigarette, cigar, lollipop, crayon, burned-up cigarette)? Their models sit at
* the mouth of a unit and point forward; everything else lies on its back with the front up.
*
* Arguments:
* 0: Item <STRING>
*
* Return Value:
* Worn in the mouth <BOOL>
*
* Example:
* "cigs_marlboro_cig0" call cigs_core_fnc_inspect_isWorn
*
* Public: No
*/

params [ ["_item", "", [""]] ];

private _cfg = _item call CBA_fnc_getItemConfig;
[QPVAR(isSmokable), QPVAR(isSuckable), QPVAR(isBurned)] findIf { getNumber (_cfg >> _x) == 1 } >= 0
