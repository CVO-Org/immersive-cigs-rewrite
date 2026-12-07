#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Adds the "Take <item>" action to every pickup object (cigs_base_pickupObject and its children, #458):
* an ACE interaction on the object when ACE is loaded, else a scroll-wheel action from the class init event handler.
* Players only.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* [] call cigs_core_fnc_pickup_addActions
*
* Public: No
*/

if (!hasInterface) exitWith {};

#define PICKUP_CLASS QEGVAR(base,pickupObject)

if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu")) then {
    private _action = [
        QGVAR(pickup_take),
        localize LSTRING(pickup_take),
        QPATHTOF(data\ui\take_cig.paa),
        { [_target, _player] call FUNC(pickup_take) },
        { [_target, _player] call FUNC(pickup_canTake) },
        {},
        [],
        [0, 0, 0.03],
        2.5,
        [false, false, false, false, false],
        {
            // "Take %1" with the item's name
            params ["_target", "", "", "_actionData"];
            _actionData set [1, format [localize LSTRING(pickup_take), (_target call FUNC(pickup_getItem)) select 1]];
        }
    ] call ace_interact_menu_fnc_createAction;

    [PICKUP_CLASS, 0, [], _action, true] call ace_interact_menu_fnc_addActionToClass;
} else {
    [PICKUP_CLASS, "init", { (_this select 0) call FUNC(pickup_addAction) }, true, [], true] call CBA_fnc_addClassEventHandler;
};
