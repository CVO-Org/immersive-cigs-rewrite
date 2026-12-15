#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Can this item be looked at in the inspect view (#571)? Every pack, lighter, smokable, suckable and leftover of the mod
* and of brands built on it can. cigs_canInspect in the item's config decides for anything else (1 = yes, 0 = no).
*
* Arguments:
* 0: Item, a CfgMagazines, CfgWeapons or CfgGlasses class <STRING>
*
* Return Value:
* Can be inspected <BOOL>
*
* Example:
* "cigs_marlboro_cigpack" call cigs_core_fnc_canInspect
*
* Public: No
*/

params [ ["_item", "", [""]] ];

private _cfg = _item call CBA_fnc_getItemConfig;
if (isNull _cfg) exitWith { false };

private _flag = _cfg >> QPVAR(canInspect);
private _wanted = if (isNumber _flag) then {
    getNumber _flag == 1
} else {
    INSPECT_FLAGS findIf { getNumber (_cfg >> _x) == 1 } >= 0
};

_wanted && { fileExists getText (_cfg >> "model") }
