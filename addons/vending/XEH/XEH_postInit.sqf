#include "..\script_component.hpp"

if (!hasInterface) exitWith {};

// "Use vending machine": an ACE interaction with ACE, else a scroll-wheel action from the machine's init
// (cigs_vending_fnc_initMachine). Added per placeable class, so the classes need no extended event handlers.
if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu")) then {
    private _action = [
        QGVAR(use),
        localize LSTRING(use),
        "",
        { _target call FUNC(view_open) },
        { [_player, _target] call FUNC(canUse) },
        {},
        [],
        { _target selectionPosition ["view_target", "Memory"] },
        2.5
    ] call ace_interact_menu_fnc_createAction;

    private _classes = (format ["getNumber (_x >> 'scope') == 2 && { configName _x isKindOf ['%1', configFile >> 'CfgVehicles'] }", QGVAR(machine_base)]) configClasses (configFile >> "CfgVehicles");
    {
        [configName _x, 0, [], _action] call ace_interact_menu_fnc_addActionToClass;
    } forEach _classes;

    // ACE medical keeps damage at 0: a wound ends the close-up view
    ["ace_medical_woundReceived", {
        params [["_unit", objNull]];
        if (_unit isEqualTo player) then { (findDisplay IDD_VIEW) closeDisplay 2 };
    }] call CBA_fnc_addEventHandler;
};
