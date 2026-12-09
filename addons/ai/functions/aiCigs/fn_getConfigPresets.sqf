#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Returns the config presets of a unit, from the first of these places that has an answer:
* - The compat presets (cigs_ai_compats, see fn_getCompats), e.g. the Antistasi templates of ai_presets_compats/a3a.
*   They replace both places below for the units they answer for.
* - Its own class in CfgVehicles (through config inheritance): cigs_packs[], cigs_lighters[], cigs_packsExtra[] and cigs_era
* - Its faction in CfgFactionClasses: cigs_packs[], cigs_lighters[] and cigs_era
* A property the unit class defines replaces the faction's. cigs_packsExtra[] only exists on unit classes.
*
* Only properties that are defined are returned. Classnames that are not a loaded pack / lighter are dropped,
* so a preset can list packs of optional brands.
* Cached per unit class and per faction for the game session, as the config can not change. Compat presets do their own caching.
*
* Arguments:
* 0: Unit <OBJECT>
*
* Return Value:
* Presets <HASHMAP> - Keys "packs", "lighters" and / or "packsExtra", Value: classnames - empty hashmap when nothing is defined.
*   Key "era" <STRING>: the lighter era (cigs_era, see fn_getLighterEra), when one is defined.
*   Key "noCigs" (true) when the unit class sets cigs_noCigs = 1.
*
* Example:
* ([_unit] call cigs_ai_fnc_getConfigPresets) get "packs"
*
* Public: No
*/

params [ [ "_unit", objNull, [objNull] ] ];

if ( isNull _unit ) exitWith { createHashMap };

// Compat presets - cigs_ai_compats, see fn_getCompats. The first one that doesn't return nil replaces both places below.
private _compat = nil;
( [] call FUNC(getCompats) ) findIf { _compat = [_unit] call _x; !isNil "_compat" };
if ( !isNil "_compat" && { !( _compat isEqualType createHashMap ) } ) then {
    ERROR_2("Compat presets for %1 must be a HASHMAP - got %2 - ignored",typeOf _unit,typeName _compat);
    _compat = nil;
};
if ( !isNil "_compat" ) exitWith { _compat };

// Reads the given properties of a config class: [ [ key, property, marker ], ... ]
private _fnc_read = {
    params [ "_cfg", "_properties" ];
    private _map = createHashMap;
    {
        _x params [ "_key", "_property", "_marker" ];
        if ( isArray ( _cfg >> _property ) ) then {
            // An entry is a classname or a { classname, weight } pair (cigs_lighters[], see fn_addFireToUnit); renamed classnames (#532) are replaced
            private _entries = getArray ( _cfg >> _property ) apply { if ( _x isEqualType [] ) then { [ ( _x param [0, ""] ) call EFUNC(core,getRenamedItem), _x param [1, 1] ] } else { _x call EFUNC(core,getRenamedItem) } };
            _map set [ _key, _entries select { getNumber ( configFile >> "CfgMagazines" >> ( _x param [0, ""] ) >> _marker ) isEqualTo 1 } ];
        };
    } forEach _properties;
    // cigs_era: the lighter era, see fn_getLighterEra
    if ( isText ( _cfg >> QPVAR(era) ) ) then { _map set [ "era", getText ( _cfg >> QPVAR(era) ) ]; };
    _map
};

private _packs    = [ "packs",    QPVAR(packs),    QPVAR(isPack)    ];
private _lighters = [ "lighters", QPVAR(lighters), QPVAR(isLighter) ];
private _extra    = [ "packsExtra", QPVAR(packsExtra), QPVAR(isPack) ];

private _class = typeOf _unit;

private _faction = faction _unit;
private _map = if ( _faction isEqualTo "" ) then { createHashMap } else {
    [ format ["aiCigs_configPresets_faction_%1", toLowerANSI _faction], {
        params [ "_faction", "_fnc_read", "_properties" ];
        [ configFile >> "CfgFactionClasses" >> _faction, _properties ] call _fnc_read
    }, [ _faction, _fnc_read, [ _packs, _lighters ] ] ] call EFUNC(core,getCached)
};

private _classMap = [ format ["aiCigs_configPresets_class_%1", toLowerANSI _class], {
    params [ "_class", "_fnc_read", "_properties" ];
    private _cfg = configFile >> "CfgVehicles" >> _class;
    private _map = [ _cfg, _properties ] call _fnc_read;
    // cigs_noCigs = 1: a non-smoker (snipers, divers) - no packs and no lighter, see fn_getCigItems
    if ( getNumber ( _cfg >> QPVAR(noCigs) ) isEqualTo 1 ) then { _map set [ "noCigs", true ] };
    _map
}, [ _class, _fnc_read, [ _packs, _lighters, _extra ] ] ] call EFUNC(core,getCached);

// getCached returns copies, so merging does not change the cache
_map merge [ _classMap, true ];
_map
