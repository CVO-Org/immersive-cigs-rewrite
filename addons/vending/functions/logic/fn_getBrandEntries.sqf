#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The entries of a column's field, in the 3DEN attributes and the Zeus Brands window: Regional, International, Random
* and Empty, then every brand a machine can sell (cigs_vending_fnc_getPackInfo) by name, with its pack's picture and
* description. The values are what cigs_vending_fnc_setSlots takes. Built once per game.
*
* Arguments:
* None
*
* Return Value:
* [[value, name, picture, tooltip], ...] <ARRAY>
*
* Example:
* [] call cigs_vending_fnc_getBrandEntries
*
* Public: No
*/

private _entries = uiNamespace getVariable QGVAR(brandEntries);
if (!isNil "_entries") exitWith { _entries };

"" call FUNC(getPackInfo);
private _brands = (keys GVAR(packInfo)) apply {
    private _cfg = configFile >> "CfgMagazines" >> _x;
    [
        getText (_cfg >> "displayName"),
        _x,
        getText (_cfg >> "picture"),
        trim ((getText (_cfg >> "descriptionShort")) regexReplace ["<[^>]*>/g", " "])
    ]
};
_brands sort true;

_entries = [
    ["#regional", LLSTRING(brand_regional), "", LLSTRING(brand_regional_tooltip)],
    ["#international", LLSTRING(brand_international), "", LLSTRING(brand_international_tooltip)],
    ["#random", LLSTRING(brand_random), "", LLSTRING(brand_random_tooltip)],
    ["", LLSTRING(brand_empty), "", LLSTRING(brand_empty_tooltip)]
] + (_brands apply { _x params ["_name", "_class", "_picture", "_description"]; [_class, _name, _picture, _description] });
uiNamespace setVariable [QGVAR(brandEntries), _entries];
_entries
