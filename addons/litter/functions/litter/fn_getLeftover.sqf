#include "..\..\script_component.hpp"

/*
* Author: Zorn
* What field-stripping a butt leaves (#456), from its cigs_type: a filter keeps its filter, a papirosa its cardboard
* tube, a filterless cigarette nothing (tobacco and paper go into the wind). Cigar butts can't be field-stripped.
*
* Arguments:
* 0: Butt class name (CfgWeapons) <STRING>
*
* Return Value:
* [can be field-stripped <BOOL>, leftover class name or "" <STRING>] <ARRAY>
*
* Example:
* "cigs_marlboro_butt" call cigs_litter_fnc_getLeftover  // [true, "cigs_litter_strippedFilter"]
*
* Public: Yes
*/

params [["_item", "", [""]]];

private _cfg = configFile >> "CfgWeapons" >> _item;
if (getNumber (_cfg >> QPVAR(isButt)) != 1) exitWith { [false, ""] };

switch (getText (_cfg >> QPVAR(type))) do {
    case "filter": { [true, QGVAR(strippedFilter)] };
    case "papirosa": { [true, QGVAR(strippedTube)] };
    case "filterless": { [true, ""] };
    default { [false, ""] };
}
