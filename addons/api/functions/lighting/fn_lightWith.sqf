#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Lights the unit's cigarette with one source of cigs_api_fnc_getLightSources: with animation and sound, a lighter
* or matches are used up like from the menu, a fire or hot barrel can set the unit on fire (ACE Fire). Raises the
* same events as the menu (cigs_api_lighterUsed, cigs_api_litFrom, cigs_api_startsSmoking).
* Can be called on any machine: the request is sent to where the unit is local.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Source - an entry of cigs_api_fnc_getLightSources; [kind, data] is enough <ARRAY>
*
* Return Value:
* Where the unit is local: true when it smokes now (for "CHAIN": the next cigarette is lit).
* Elsewhere: true when the request was sent, the result is not known yet.
* false: null, unknown kind, or the source can't be used (no longer carried, out of reach, not smoking any more...) <BOOL>
*
* Example:
* [player, ([player] call cigs_api_fnc_getLightSources) select 0] call cigs_api_fnc_lightWith
* [player, ["LIGHTER", "cigs_matches_standard"]] call cigs_api_fnc_lightWith
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]], ["_source", [], [[]]]];
_source params [["_kind", "", [""]], ["_data", ""]];

if ( isNull _unit || { !(_unit isKindOf "CAManBase") } ) exitWith { false };
if !( _kind in ["LIGHTER", "FIRE", "BARREL", "CIGARETTE", "CHAIN"] ) exitWith { false };

if !( local _unit ) exitWith {
    [QGVAR(EH_lightWith), [_unit, _source], _unit] call CBA_fnc_targetEvent;
    true
};

private _isSmoking = { _unit getVariable [QPVAR(isConsuming), false] isEqualTo "SMOKE" };

if ( _kind isEqualTo "CHAIN" ) exitWith {
    if !( [_unit] call EFUNC(core,canChainLight) ) exitWith { false };
    [_unit] call EFUNC(core,chainLight);
    call _isSmoking
};

if !( [_unit] call EFUNC(core,canStartSmoking) ) exitWith { false };

switch (_kind) do {
    case "LIGHTER": {
        if ( _data isEqualType "" && { _data in magazines _unit || { _data in items _unit } } ) then {
            [_unit, [_kind, _data]] call EFUNC(core,lightWith);
        };
    };
    case "FIRE": {
        if ( _data isEqualType objNull && { _unit distance _data < 5 } ) then { [_unit, [_kind, _data]] call EFUNC(core,lightWith); };
    };
    case "BARREL": { [_unit, [_kind, ""]] call EFUNC(core,lightWith); };
    case "CIGARETTE": {
        if ( _data isEqualType objNull && { _data isNotEqualTo _unit } && { _unit distance _data < 5 } && { [_data, _unit] call EFUNC(core,canLightFromTheirs) } ) then {
            [_data, _unit] call EFUNC(core,lightFromTheirs);
        };
    };
};

call _isSmoking
