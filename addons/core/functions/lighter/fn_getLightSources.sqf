#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Everything the unit could light a cigarette with right now, in the order the automatic choice takes them:
* lighters and matches (one entry per class - two of the same matches are one entry, three kinds of matches three),
* a fire within reach, the unit's own hot barrel.
* Doesn't check whether the unit can start smoking - the caller does.
* Cached for half a second: ACE asks for it every frame (condition, label) while the menu is open.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Use the cache <BOOL> (default: true)
*
* Return Value:
* Sources <ARRAY> of [kind <STRING>, data <ANY>, display name <STRING>, icon <STRING>]
*   kind "LIGHTER": data = lighter class <STRING>
*   kind "FIRE":    data = fire source <OBJECT>
*   kind "BARREL":  data = "" <STRING>
*
* Example:
* [player] call cigs_core_fnc_getLightSources
*
* Public: No
*/

params ["_unit", ["_useCache", true, [true]]];

private _cache = _unit getVariable [QGVAR(lightSources), [-1, []]];
if ( _useCache && { diag_tickTime - (_cache select 0) < 0.5 } ) exitWith { _cache select 1 };

private _sources = [];

// Lighters and matches - finite ones are magazines, infinite ones items (see getLighter)
{
    _x params ["_cfgRoot", "_classes"];
    _classes = _classes arrayIntersect _classes;
    {
        private _cfg = configFile >> _cfgRoot >> _x;
        if (getNumber (_cfg >> QPVAR(isLighter)) == 1) then {
            _sources pushBack ["LIGHTER", _x, format [LLSTRING(light_with), getText (_cfg >> "displayName")], getText (_cfg >> "picture")];
        };
    } forEach _classes;
} forEach [ ["CfgMagazines", magazines _unit], ["CfgWeapons", items _unit] ];

// A fire within reach - the nearest one, not the unit itself
private _fires = nearestObjects [_unit, [] call FUNC(getFireSourceClasses), 3];
private _index = _fires findIf { _x isNotEqualTo _unit && { [_x] call FUNC(isFireSource) } };
if (_index > -1) then {
    private _fire = _fires select _index;
    private _name = [LLSTRING(light_at_fire), LLSTRING(light_on_body)] select (_fire isKindOf "CAManBase");
    _sources pushBack ["FIRE", _fire, _name, QPATHTOF(data\ui\light_cig.paa)];
};

// The unit's own hot barrel
if ([_unit, false] call FUNC(canLightFromBarrel)) then {
    _sources pushBack ["BARREL", "", LLSTRING(light_at_barrel), QPATHTOF(data\ui\light_cig.paa)];
};

_unit setVariable [QGVAR(lightSources), [diag_tickTime, _sources]];

_sources
