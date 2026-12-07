#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Child actions of "Take from pack": one per kind of pack. Click takes one. Hover: "Light it up" takes one and lights it
* (click), with one child per source to choose from (see action_light_children).
*
* Arguments:
* 0: Player <OBJECT>
*
* Return Value:
* ACE child actions <ARRAY>
*
* Example:
* [player] call cigs_core_fnc_action_pack_children
*
* Public: No
*/

params ["_player"];

private _actions = [];

private _cigPacks = magazines _player select { getNumber (configFile >> "CfgMagazines" >> _x >> QPVAR(isPack)) == 1};
_cigPacks = _cigPacks arrayIntersect _cigPacks;

private _takeAndLight = {
    params ["", "_player", "_params"];
    _params params ["_class_cigpack"];

    if !([_player, _class_cigpack] call FUNC(canTakeAndLight)) exitWith { [] };

    private _action = [
        QPVAR(takeAndLight),
        LLSTRING(take_and_light),
        QPATHTOF(data\ui\light_cig.paa),
        {
            params ["", "_player", "_params"];
            [_player, _params select 0] call FUNC(takeFromPack);
            [_player] call FUNC(lightOwn);
        },
        { params ["", "_player", "_params"]; [_player, _params select 0] call FUNC(canTakeAndLight) },
        { params ["", "_player", "_params"]; [_player, _params select 0] call FUNC(action_light_children) },
        [_class_cigpack]
    ] call ace_interact_menu_fnc_createAction;

    [[_action, [], _player]]
};

{
    private _cigPack = _x;

    private _code = {
        params ["", "_player", "_actionParams"];
        _actionParams params ["_class_cigpack"];
        [_player, _class_cigpack] call FUNC(takeFromPack);
    };

    private _action = [
        _cigPack            // * 0: Action name <STRING>
        ,getText (configFile >> "CfgMagazines" >> _cigPack >> "displayName")            //  * 1: Name of the action shown in the menu <STRING>
        ,getText (configFile >> "CfgMagazines" >> _cigPack >> "picture")                //  * 2: Icon <STRING> "\A3\ui_f\data\igui\cfg\simpleTasks\types\backpack_ca.paa"
        ,_code                                                                          //  * 3: Statement <CODE>
        ,{true}                                                                         //  * 4: Condition <CODE>
        ,_takeAndLight                                                                  //  * 5: Insert children code <CODE> (Optional)
        ,[_cigPack]                                                                     //  * 6: Action parameters <ANY> (Optional)
    ] call ace_interact_menu_fnc_createAction;
    _actions pushBack [_action, [], _player];
} forEach _cigPacks;

_actions
