#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Child actions of "Light up their cigarette": one per lighter class the player carries (see getLightSources - a fire
* or the player's barrel can't be held to someone else's cigarette). None with only one - the parent's click does it.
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

private _lighters = [_player] call FUNC(getLightSources) select { (_x select 0) isEqualTo "LIGHTER" };
if (count _lighters < 2) exitWith { [] };

private _actions = [];
{
    _x params ["", "_class", "_name", "_icon"];
    private _action = [
        format [QPVAR(light_their_%1), _forEachIndex],
        _name,
        _icon,
        {
            params ["_target", "_player", "_params"];
            [_target, _player, _params select 0] call FUNC(start_cig_their);
        },
        { true },
        {},
        [_class]
    ] call ace_interact_menu_fnc_createAction;
    _actions pushBack [_action, [], _target];
} forEach _lighters;

_actions
