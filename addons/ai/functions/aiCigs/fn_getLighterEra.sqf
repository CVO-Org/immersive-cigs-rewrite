#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Returns the era of a unit's lighters: the name of its lighter pool (cigs_ai_lighterPools, see lighterPools.hpp).
* "ww2", "coldwar", "vietnam" and "modern" come with the mod; other addons can add pools of their own.
*
* The first of these levels with a known era decides. An era without a pool class is skipped with a warning:
* 1. cigs_aiCigs_era                     - STRING, or HASHMAP per side string ("WEST", "EAST", "GUER", "CIV"), set by a script.
*                                          A side missing from the hashmap goes on to the next level.
* 2. AI lighter era CBA setting          - cigs_ai_set_aiCigs_lighterEra, "auto" skips it
* 3. Config presets                      - cigs_era of the compat presets, else of the unit class, else of the faction (see fn_getConfigPresets),
*                                          while cigs_ai_set_aiCigs_configPresets_enable is on
* 4. Terrain presets                     - era in cigs_terrainPacks >> worldName, while cigs_ai_set_aiCigs_terrainPresets_enable is on
* 5. Default                             - "vietnam" while S.O.G. Prairie Fire is loaded, otherwise "modern"
* A unit's own cigs_lighters[] beats any era (see fn_addFireToUnit).
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Config presets of the unit <HASHMAP> (optional, default: nil - read with fn_getConfigPresets when needed)
*
* Return Value:
* Era, lower case <STRING>
*
* Example:
* [_unit] call cigs_ai_fnc_getLighterEra
*
* Public: No
*/

params [ [ "_unit", objNull, [objNull] ], [ "_presets", nil, [createHashMap] ] ];

// An era counts when it is a non-empty string with a pool class
private _fnc_valid = {
    params [ "_era", "_source" ];
    if !( _era isEqualType "" ) exitWith {
        WARNING_2("Lighter era from %1 must be a STRING - got %2 - ignored",_source,typeName _era);
        ""
    };
    _era = toLowerANSI _era;
    if ( _era isEqualTo "" ) exitWith { "" };
    if !( isClass ( configFile >> QGVAR(lighterPools) >> _era ) ) exitWith {
        WARNING_2("Lighter era '%1' from %2 has no pool in cigs_ai_lighterPools - ignored",_era,_source);
        ""
    };
    _era
};

private _era = "";

// 1. API - a string for everyone, or a hashmap per side
if ( !isNil QEGVAR(aiCigs,era) ) then {
    private _api = EGVAR(aiCigs,era);
    if ( _api isEqualType createHashMap ) then { _api = _api getOrDefault [ str side _unit, "" ]; };
    _era = [ _api, QEGVAR(aiCigs,era) ] call _fnc_valid;
};
if ( _era isNotEqualTo "" ) exitWith { _era };

// 2. CBA setting - "auto" skips it
private _setting = missionNamespace getVariable [ QSET(aiCigs_lighterEra), "auto" ];
if ( _setting isNotEqualTo "auto" ) then { _era = [ _setting, QSET(aiCigs_lighterEra) ] call _fnc_valid; };
if ( _era isNotEqualTo "" ) exitWith { _era };

// 3. Config presets - compat, unit class, faction
if ( missionNamespace getVariable [ QSET(aiCigs_configPresets_enable), true ] ) then {
    if ( isNil "_presets" ) then { _presets = [_unit] call FUNC(getConfigPresets); };
    _era = [ _presets getOrDefault [ "era", "" ], format [ "the presets of %1", typeOf _unit ] ] call _fnc_valid;
};
if ( _era isNotEqualTo "" ) exitWith { _era };

// 4. Terrain presets
if ( missionNamespace getVariable [ QSET(aiCigs_terrainPresets_enable), true ] ) then {
    private _cfg = configFile >> QPVAR(terrainPacks) >> worldName >> "era";
    if ( isText _cfg ) then { _era = [ getText _cfg, format [ "terrain %1", worldName ] ] call _fnc_valid; };
};
if ( _era isNotEqualTo "" ) exitWith { _era };

// 5. Default
[ "modern", "vietnam" ] select PVAR(isLoaded_SOG)
