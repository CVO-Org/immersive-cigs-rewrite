#include "..\script_component.hpp"

/*
* Author: Zorn
* What a unit lacks of a kit: for each [classname, quantity] the difference to what it carries (uniform, vest,
* backpack, assigned items, loaded magazines). Magazines (packs, lighters) only count when full, so a half-smoked
* pack gets a full one next to it.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Items <ARRAY of [classname <STRING>, quantity <NUMBER>]>
*
* Return Value:
* Classnames to add, one entry per item <ARRAY of STRINGs>
*
* Example:
* [player, [["cigs_voron_cigpack", 2]]] call cigs_propaganda_fnc_missingItems
*
* Public: No
*/

params [["_unit", objNull, [objNull]], ["_items", [], [[]]]];

if (isNull _unit) exitWith { [] };

private _have = createHashMap;
// full magazines only: magazinesAmmoFull gives [class, ammo, ...]
{
    _x params ["_class", "_ammo"];
    if (_ammo >= getNumber (configFile >> "CfgMagazines" >> _class >> "count")) then {
        _have set [toLower _class, (_have getOrDefault [toLower _class, 0]) + 1];
    };
} forEach magazinesAmmoFull _unit;
{
    _have set [toLower _x, (_have getOrDefault [toLower _x, 0]) + 1];
} forEach (items _unit + assignedItems _unit);

private _missing = [];
{
    _x params ["_class", "_quantity"];
    for "_i" from 1 to (_quantity - (_have getOrDefault [toLower _class, 0])) do { _missing pushBack _class };
} forEach _items;

_missing
