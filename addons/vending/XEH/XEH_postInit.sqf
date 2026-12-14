#include "..\script_component.hpp"

if (!hasInterface) exitWith {};

// With ACE, two ways to use a machine (client CBA setting cigs_vending_set_aceNodes):
// - nodes (default): an ACE node on the coin slot and one on each knob, the packs in the tray have their own Take;
// - the close-up view: one node "Use vending machine".
// Without ACE always the close-up view, from a scroll-wheel action (cigs_vending_fnc_initMachine).
// Added per placeable class, so the classes need no extended event handlers.
if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu")) then {
    private _actions = [];

    _actions pushBack ([
        QGVAR(use),
        localize LSTRING(use),
        "",
        { _target call FUNC(view_open) },
        { !GVAR(set_aceNodes) && { [_player, _target] call FUNC(canUse) } },
        {},
        [],
        { _target selectionPosition ["view_target", "Memory"] },
        2.5
    ] call ace_interact_menu_fnc_createAction);

    // the coin slot: only where the machine takes payment
    _actions pushBack ([
        QGVAR(coin),
        localize LSTRING(coin),
        "",
        { [_player, _target] call FUNC(insertCoin) },
        { GVAR(set_aceNodes) && { ((_target call FUNC(getPrice)) select 1) > 0 } && { [_player, _target] call FUNC(canUse) } },
        {},
        [],
        { _target selectionPosition ["coin_slot", "Memory"] },
        2,
        [false, false, false, false, false],
        { params ["_target", "_player", "", "_actionData"]; _actionData set [1, [_player, _target, 0] call FUNC(getText)] }
    ] call ace_interact_menu_fnc_createAction);

    // change (#546): the return knob pays the credit back, the coin return cup holds the change until it's taken
    _actions pushBack ([
        QGVAR(return),
        localize LSTRING(tip_return),
        "",
        { [_player, _target] call FUNC(returnCoins) },
        { GVAR(set_aceNodes) && { ([_player, _target, -1] call FUNC(getText)) isNotEqualTo "" } && { [_player, _target] call FUNC(canUse) } },
        {},
        [],
        { _target selectionPosition ["return_button", "Memory"] },
        2
    ] call ace_interact_menu_fnc_createAction);
    _actions pushBack ([
        QGVAR(change),
        "",
        "",
        { [_player, _target] call FUNC(takeChange) },
        { ((_target getVariable [VAR_RETURN, []]) isNotEqualTo []) && { [_player, _target] call FUNC(canUse) } },
        {},
        [],
        { _target selectionPosition ["return_cup", "Memory"] },
        2,
        [false, false, false, false, false],
        { params ["_target", "_player", "", "_actionData"]; _actionData set [1, [_player, _target, -2] call FUNC(getText)] }
    ] call ace_interact_menu_fnc_createAction);

    // easter egg: CVO members knock on the sprayed raven for a free Voron pack, then a cooldown per player. Only with
    // the propaganda addon, which knows who is a member (cigs_propaganda_fnc_isMember)
    if (isClass (configFile >> "CfgPatches" >> "cigs_propaganda")) then {
        _actions pushBack ([
            QGVAR(cvoPack),
            localize LSTRING(cvoPack),
            "",
            { [_player, _target] call FUNC(cvoPack) },
            { [_player, _target] call FUNC(canUse) && { ([_player, _target] call FUNC(canCvoPack)) > 0 } },
            {},
            [],
            { _target selectionPosition ["tag_cvo", "Memory"] },
            1.5
        ] call ace_interact_menu_fnc_createAction);
    };

    private _classes = (format ["getNumber (_x >> 'scope') == 2 && { configName _x isKindOf ['%1', configFile >> 'CfgVehicles'] }", QGVAR(machine_base)]) configClasses (configFile >> "CfgVehicles");
    {
        private _class = configName _x;
        { [_class, 0, [], _x] call ace_interact_menu_fnc_addActionToClass } forEach _actions;

        // a knob per column: its brand and stock as the name, a column that sells nothing has none
        for "_column" from 1 to getNumber (_x >> QGVAR(columns)) do {
            private _button = [
                format ["%1_%2", QGVAR(button), _column],
                "",
                "",
                { params ["_target", "_player", "_params"]; [_player, _target, _params select 0] call FUNC(pressButton) },
                {
                    params ["_target", "_player", "_params"];
                    GVAR(set_aceNodes)
                    && { ((_target getVariable [VAR_SLOTS, []]) param [(_params select 0) - 1, ""]) isNotEqualTo "" }
                    && { [_player, _target] call FUNC(canUse) }
                },
                {},
                [_column],
                compile format ["_target selectionPosition ['button_%1', 'Memory']", _column],
                2,
                [false, false, false, false, false],
                { params ["_target", "_player", "_params", "_actionData"]; _actionData set [1, [_player, _target, _params select 0] call FUNC(getText)] }
            ] call ace_interact_menu_fnc_createAction;
            [_class, 0, [], _button] call ace_interact_menu_fnc_addActionToClass;
        };
    } forEach _classes;

    // ACE medical keeps damage at 0: a wound ends the close-up view
    ["ace_medical_woundReceived", {
        params [["_unit", objNull]];
        if (_unit isEqualTo player) then { (findDisplay IDD_VIEW) closeDisplay 2 };
    }] call CBA_fnc_addEventHandler;
};
