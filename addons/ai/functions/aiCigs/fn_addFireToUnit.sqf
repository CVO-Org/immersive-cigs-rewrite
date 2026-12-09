#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Gives an AI unit lighters or matches for its cigarettes, added to its uniform.
*
* The lights cover a random 10-85% of the smokable cigarettes, from at most 2 items.
* Each item is filled with the lights still needed, at most its own size.
* Which items: the unit's cigs_lighters[] presets (unit class, faction or compat, see fn_getConfigPresets),
* else the lighter pool (cigs_ai_lighterPools, see lighterPools.hpp): "sog" while S.O.G. Prairie Fire is loaded, otherwise "modern".
* Both take classnames or { classname, weight } pairs.
*
* Nothing happens when the unit already carries a lighter or matches, or has no uniform.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Smokable cigarettes to cover <NUMBER> (optional, default: -1 - counts the smokable packs the unit carries)
*
* Return Value:
* None
*
* Example:
* [_unit, 24] call cigs_ai_fnc_addFireToUnit
*
* Public: No
*/

#define MAX_ITEMS 2
#define COVER_MIN 0.1
#define COVER_MAX 0.85

params [ [ "_unit", objNull, [objNull] ], [ "_smokables", -1, [0] ] ];

if ( isNull _unit ) exitWith {};

private _uniformContainer = uniformContainer _unit;
if ( isNull _uniformContainer ) exitWith {};

// Already has something to light it with
if ( magazines _unit findIf { getNumber ( configFile >> "CfgMagazines" >> _x >> QPVAR(isLighter) ) isEqualTo 1 } > -1 ) exitWith {};

private _usePresets = missionNamespace getVariable [QSET(aiCigs_configPresets_enable), true];
private _presets = if ( _usePresets ) then { [_unit] call FUNC(getConfigPresets) } else { createHashMap };

// Count what the unit carries - units that came with their own packs (see fn_processQueue)
if ( _smokables < 0 ) then {
    // A non-smoker unit class (cigs_noCigs = 1) gets no lighter from AI Cigs
    if ( _presets getOrDefault [ "noCigs", false ] ) exitWith { _smokables = 0; };
    _smokables = 0;
    {
        _x params [ "_class", "_ammo" ];
        private _packCfg = configFile >> "CfgMagazines" >> _class;
        if (
            getNumber ( _packCfg >> QPVAR(isPack) ) isEqualTo 1
            && { getNumber ( configFile >> "CfgGlasses" >> getText ( _packCfg >> QPVAR(item_glasses) ) >> QPVAR(isSmokable) ) isEqualTo 1 }
        ) then { _smokables = _smokables + _ammo; };
    } forEach magazinesAmmo _unit;
};

if ( _smokables <= 0 ) exitWith {};

// [ classname, weight, ... ] for selectRandomWeighted - only loaded lighters with a positive weight
private _fnc_weighted = {
    params [ "_list" ];
    private _weighted = [];
    {
        // renamed classnames (#532) from older pools are replaced
        private _class  = ( _x param [0, "", [""]] ) call EFUNC(core,getRenamedItem);
        private _weight = _x param [1, 1, [0]];
        if ( _weight > 0 && { getNumber ( configFile >> "CfgMagazines" >> _class >> QPVAR(isLighter) ) isEqualTo 1 } ) then {
            _weighted append [ _class, _weight ];
        };
    } forEach _list;
    _weighted
};

private _weighted = [ _presets getOrDefault [ "lighters", [] ] ] call _fnc_weighted;

if ( _weighted isEqualTo [] ) then {
    private _poolName = [ "modern", "sog" ] select PVAR(isLoaded_SOG);
    _weighted = [ format [ "aiCigs_lighterPool_%1", _poolName ], {
        params [ "_poolName", "_fnc_weighted" ];
        [ getArray ( configFile >> QGVAR(lighterPools) >> _poolName >> "lighters" ) ] call _fnc_weighted
    }, [ _poolName, _fnc_weighted ] ] call EFUNC(core,getCached);
};

// Last resort: every lighter, the same weight
if ( _weighted isEqualTo [] ) then { _weighted = [ ["LIGHTERS"] call EFUNC(core,getAllItems) ] call _fnc_weighted; };
if ( _weighted isEqualTo [] ) exitWith { ERROR_1("No Lighters available for %1",_unit) };

private _remaining = ceil ( _smokables * ( COVER_MIN + random ( COVER_MAX - COVER_MIN ) ) );

for "_i" from 1 to MAX_ITEMS do {
    if ( _remaining <= 0 ) then { break };

    private _class = selectRandomWeighted _weighted;
    private _size  = getNumber ( configFile >> "CfgMagazines" >> _class >> "count" ) max 1;
    private _amount = _remaining min _size;

    _uniformContainer addMagazineAmmoCargo [ _class, 1, _amount ];
    _remaining = _remaining - _amount;
};
