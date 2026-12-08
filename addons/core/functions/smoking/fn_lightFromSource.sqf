#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Lights the unit's cigarette from a source other than a lighter: another burning cigarette (theirs, or your own when
* chain lighting), a fire, a burning unit or a hot barrel.
* Executed where the unit is local.
*
* Arguments:
* 0: Source - the burning cigarette's unit (can be the unit itself), the fire, or the unit with the hot weapon <OBJECT>
* 1: Unit lighting its cigarette <OBJECT>
* 2: Risky - getting close to something hot: might set the unit on fire (ACE Fire, combustion chance setting) <BOOL> (default: false)
* 3: How, for the cigs_api_litFrom event - "CIGARETTE", "CHAIN", "FIRE" or "BARREL" <STRING> (default: "" - from 0 and 2)
*
* Return Value:
* None
*
* Example:
* [_target, player] call cigs_core_fnc_lightFromSource
* [_campfire, player, true] call cigs_core_fnc_lightFromSource
*
* Public: No
*/

params ["_source", "_unit", ["_risky", false, [false]], ["_how", "", [""]]];

if ( !local _unit || { !([_unit] call FUNC(canStartSmoking)) } ) exitWith {};

// Lean in and take a drag
[_unit, QEGVAR(anim,cig_in), 3] call FUNC(anim);
private _sound = selectRandom [QPVAR(smoke_3), QPVAR(smoke_4)];
[ CBA_fnc_globalSay3D, [_unit, _sound, 20, true, false, true], 1 ] call CBA_fnc_waitAndExecute;

[_unit] call FUNC(smoking_start);

// API
if (_unit getVariable [QPVAR(isConsuming), false] isEqualTo "SMOKE") then {
    if (_how isEqualTo "") then {
        _how = switch (true) do {
            case (_source isEqualTo _unit): { ["CHAIN", "BARREL"] select _risky };
            case (_risky):                  { "FIRE" };
            default                         { "CIGARETTE" };
        };
    };
    [QEGVAR(api,litFrom), [_unit, _source, _how]] call CBA_fnc_localEvent;
};

// Too close to the heat - uses the combustion chance setting
if ( _risky && { isClass (configFile >> "CfgPatches" >> "ace_fire") } && { missionNamespace getVariable ["ace_fire_enabled", false] } ) then {
    [ FUNC(combustion_check), [_unit], 2 + random 2 ] call CBA_fnc_waitAndExecute;
};
