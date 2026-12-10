#include "..\script_component.hpp"

/*
* Author: Zorn
* Vending machines in ZEN's context menu (right-click): a "Cigarette Vending Machine" node over a machine (under the
* cursor or selected) with Configure, Brands and Stock (the machine window of cigs_vending_zeus, on that tab) and
* Restock (every selected machine at once). A double-click opens the machine window too, with or without ZEN.
*
* Arguments:
* None
*
* Return Value:
* None
*
* Example:
* call cigs_vending_compat_zen_fnc_init
*
* Public: No
*/

if (!hasInterface) exitWith {};

// Right-click: a "Cigarette Vending Machine" node over a machine (under the cursor or selected), with Configure, Brands
// and Stock (the machine window on that tab, cigs_vending_zeus) and Restock
private _fnc_machines = {
    params ["_objects", "_hovered"];
    ([_hovered] + _objects) select { _x isEqualType objNull && { _x isKindOf "cigs_vending_machine_base" } }
};
private _parent = [
    "cigs_vending",
    LLSTRING(machine),
    QPATHTOEF(core,data\UI\light_cig.paa),
    {},
    {
        params ["", "_objects", "", "", "", "_hovered", "_args"];
        ([_objects, _hovered] call (_args select 0)) isNotEqualTo []
    },
    [_fnc_machines]
] call zen_context_menu_fnc_createAction;
private _path = [_parent, [], 0] call zen_context_menu_fnc_addAction;

// Configure, Brands, Stock: the machine under the cursor, else the first selected one
{
    _x params ["_window", "_name", "_priority"];
    private _action = [
        format ["cigs_vending_%1", _window],
        _name,
        "",
        {
            params ["", "_objects", "", "", "", "_hovered", "_args"];
            _args params ["_window", "_fnc_machines"];
            private _machines = [_objects, _hovered] call _fnc_machines;
            if (_machines isEqualTo []) exitWith {};
            // after the context menu has closed
            [{ _this call cigs_vending_zeus_fnc_openWindow }, [_machines select 0, _window]] call CBA_fnc_execNextFrame;
        },
        { true },
        [_window, _fnc_machines]
    ] call zen_context_menu_fnc_createAction;
    [_action, _path, _priority] call zen_context_menu_fnc_addAction;
} forEach [
    ["configure", LLSTRING(zeus_configure), 4],
    ["brands", LLSTRING(zeus_brands), 3],
    ["stock", LLSTRING(zeus_stock), 2]
];

// Restock: every selected machine, the one under the cursor included
private _restock = [
    "cigs_vending_restock",
    LLSTRING(zeus_restock),
    "",
    {},
    { true }
] call zen_context_menu_fnc_createAction;
private _restockPath = [_restock, _path, 1] call zen_context_menu_fnc_addAction;

{
    _x params ["_count", "_name"];
    private _action = [
        format ["cigs_vending_restock_%1", _forEachIndex],
        _name,
        "",
        {
            params ["", "_objects", "", "", "", "_hovered", "_args"];
            _args params ["_count", "_fnc_machines"];
            private _machines = [_objects, _hovered] call _fnc_machines;
            {
                [QEGVAR(vending,EH_restock), [_x, _count]] call CBA_fnc_serverEvent;
            } forEach (_machines arrayIntersect _machines);
        },
        { true },
        [_count, _fnc_machines]
    ] call zen_context_menu_fnc_createAction;
    [_action, _restockPath, -_forEachIndex] call zen_context_menu_fnc_addAction;
} forEach [
    [-1, LLSTRING(zeus_restock_unlimited)],
    [10, format [LLSTRING(zeus_restock_count), 10]],
    [5, format [LLSTRING(zeus_restock_count), 5]],
    [1, format [LLSTRING(zeus_restock_count), 1]],
    [0, LLSTRING(zeus_restock_soldOut)]
];
