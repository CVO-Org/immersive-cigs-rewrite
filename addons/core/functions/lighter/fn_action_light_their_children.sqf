#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Child actions of "Light up their cigarette": one per lighter class the player carries (see getLightSources - a fire
* or the player's barrel can't be held to someone else's cigarette), and "With your cigarette" while the player smokes.
* None with only one - the parent's click does it.
*
* Arguments:
* 0: Target - whose cigarette <OBJECT>
* 1: Player <OBJECT>
*
* Return Value:
* ACE child actions <ARRAY>
*
* Example:
* [cursorObject, player] call cigs_core_fnc_action_light_their_children
*
* Public: No
*/

params ["_target", "_player"];

// [name, display name, icon, statement, parameters]
private _choices = [];

{
    _x params ["_kind", "_class", "_name", "_icon"];
    if (_kind isEqualTo "LIGHTER") then {
        _choices pushBack [
            format [QPVAR(light_their_%1), _forEachIndex], _name, _icon,
            { params ["_target", "_player", "_params"]; [_target, _player, _params select 0] call FUNC(start_cig_their); },
            [_class]
        ];
    };
} forEach ([_player] call FUNC(getLightSources));

// The cigarette kiss
if ([_target, _player] call FUNC(canGiveFireFromCig)) then {
    _choices pushBack [
        QPVAR(light_their_cig), LLSTRING(light_with_own_cig), QPATHTOF(data\ui\light_cig.paa),
        { params ["_target", "_player"]; [_target, _player] call FUNC(giveFireFromCig); },
        []
    ];
};

if (count _choices < 2) exitWith { [] };

_choices apply {
    _x params ["_name", "_displayName", "_icon", "_statement", "_params"];
    [
        [_name, _displayName, _icon, _statement, { true }, {}, _params] call ace_interact_menu_fnc_createAction,
        [],
        _target
    ]
}
