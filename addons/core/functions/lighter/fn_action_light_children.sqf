#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Child actions of "Light up your cigarette" and of "Light it up" under a pack: one per source of getLightSources.
* None when there is only one source - the parent's click does the same.
*
* Arguments:
* 0: Player <OBJECT>
* 1: Pack to take the cigarette from first <STRING> (default: "" - none)
*
* Return Value:
* ACE child actions <ARRAY>
*
* Example:
* [player] call cigs_core_fnc_action_light_children
*
* Public: No
*/

params ["_player", ["_pack", "", [""]]];

// Nothing to light while smoking - the parent doesn't show then either (#547), and chain lighting is only in the CBA context menu
if ( _pack isEqualTo "" && { !([_player] call FUNC(canStartSmoking)) } ) exitWith { [] };

private _sources = [_player] call FUNC(getLightSources);
if (count _sources < 2) exitWith { [] };

private _actions = [];
{
    _x params ["_kind", "", "_name", "_icon"];
    private _action = [
        format [QPVAR(light_%1_%2), _kind, _forEachIndex],
        _name,
        _icon,
        {
            params ["", "_player", "_params"];
            _params params ["_source", "_pack"];
            if (_pack isNotEqualTo "") then { [_player, _pack] call FUNC(takeFromPack); };
            [_player, _source] call FUNC(lightWith);
        },
        { true },
        {},
        [_x, _pack]
    ] call ace_interact_menu_fnc_createAction;
    _actions pushBack [_action, [], _player];
} forEach _sources;

_actions
