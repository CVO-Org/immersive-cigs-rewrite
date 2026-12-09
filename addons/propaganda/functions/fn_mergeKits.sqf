#include "..\script_component.hpp"

/*
* Author: Zorn
* Merges the item lists of several kits into one list of [classname, quantity]. Each kit's items[] is a flat list,
* a classname listed twice means two. Across kits the highest quantity of a classname wins, they don't add up.
* Classnames that aren't loaded (no CfgWeapons, CfgMagazines, CfgGlasses or CfgVehicles class) are left out and
* written to the RPT.
*
* Arguments:
* 0: Item lists, one per kit <ARRAY of ARRAYs of STRINGs>
*
* Return Value:
* Items <ARRAY of [classname <STRING>, quantity <NUMBER>]>, in the order they first appear
*
* Example:
* [[["cigs_lighter_zippo", "cigs_voron_cigpack"], ["cigs_voron_cigpack", "cigs_voron_cigpack"]]] call cigs_propaganda_fnc_mergeKits
* // [["cigs_lighter_zippo", 1], ["cigs_voron_cigpack", 2]]
*
* Public: No
*/

params [["_lists", [], [[]]]];

private _order = [];
private _max = createHashMap;
{
    private _counts = createHashMap;
    {
        if !(_x isEqualType "") then { continue };
        if !(_x in _max) then { _order pushBack _x; _max set [_x, 0] };
        _counts set [_x, (_counts getOrDefault [_x, 0]) + 1];
    } forEach _x;
    { _max set [_x, (_max get _x) max _y] } forEach _counts;
} forEach _lists;

private _result = [];
{
    private _class = _x;
    private _loaded = ["CfgWeapons", "CfgMagazines", "CfgGlasses", "CfgVehicles"] findIf { isClass (configFile >> _x >> _class) } > -1;
    if (_loaded) then {
        _result pushBack [_class, _max get _class];
    } else {
        diag_log text format ["[cigs][propaganda] kit item %1 isn't loaded, left out", _class];
    };
} forEach _order;

_result
