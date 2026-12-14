#include "..\script_component.hpp"

/*
* Author: Zorn
* The Configure page of the machine window (ui.hpp): appearance and payment. The window's script starts it
* (cigs_vending_zeus_fnc_initWindow) as Bohemia's attribute framework does: when the window opens ("onLoad":
* each field shows the machine's current value), on OK ("confirmed": each changed field goes to the server through
* cigs_vending_fnc_setSetting, for everyone, JIP too) and when it closes ("onUnload": a module deletes itself).
* A value the machine can't take (a pay item that isn't a magazine or an item) is left out, with a Zeus message.
*
* Arguments:
* 0: Mode <STRING> "onLoad", "confirmed" or "onUnload"
* 1: [Display] <ARRAY>
* 2: Target: the machine or the module <OBJECT>
*
* Return Value:
* None
*
* Example:
* ["onLoad", [_display], _machine] call cigs_vending_zeus_fnc_attributeConfigure
*
* Public: No
*/

params [["_mode", "", [""]], ["_params", []], ["_target", objNull]];
_params params [["_display", displayNull]];

if !(_target isEqualType objNull) exitWith {};
if (_mode == "onUnload") exitWith { if (_target isKindOf QGVAR(module)) then { deleteVehicle _target } };
if (isNull _display) exitWith {};
private _machine = [_target, _display] call FUNC(getMachine);
if (isNull _machine) exitWith {};

private _cfg = configOf _machine;
// a combo from config names: [value, localized "STR_cigs_vending_<prefix>_<value>"]
private _fnc_names = {
    params ["_entry", "_prefix"];
    getArray (_cfg >> _entry) apply { [_x, localize format ["STR_cigs_vending_%1_%2", _prefix, _x]] }
};
getArray (_cfg >> QEGVAR(vending,bodyDefault)) params [["_defColour", "red"], ["_defWeathering", "weathered"]];

// the fields, top to bottom: row (ui.hpp, IDC_CONFIGURE + 1 + row; rows 0 and 6 are headings), setting, current value,
// combo entries ([] = edit field, "slider" = the price slider, "number" = an edit field for a number)
private _fields = [
    [1, "bodyColour", _defColour, ["cigs_vending_bodyColours", "colour"] call _fnc_names],
    [2, "bodyWeathering", _defWeathering, ["cigs_vending_bodyWeatherings", "weathering"] call _fnc_names],
    [3, "stickers", getText (_cfg >> QEGVAR(vending,stickerDefault)), ["cigs_vending_stickerModes", "stickers"] call _fnc_names],
    [4, "plateText", "", []],
    [5, "signText", "", []],
    [7, "payment", 0, [
        [0, LLSTRING(payment_default)],
        [1, LLSTRING(payment_free)],
        [2, LLSTRING(payment_item)]
    ]],
    [8, "payItem", QEGVAR(vending,coin), []],
    [9, "price", 0, "slider"],
    [10, "freeLighter", "default", [
        ["default", LLSTRING(payment_default)],
        ["", LLSTRING(freeLighter_none)],
        [QPVAR(matchbook), LELSTRING(core,matchbook)],
        [QPVAR(matches_standard), LELSTRING(core,matches_standard)],
        [QPVAR(matches_storm), LELSTRING(core,matches_storm)],
        [QPVAR(lighter_disposable), LELSTRING(core,lighter_disposable)],
        [QPVAR(lighter_cricket), LELSTRING(core,lighter_cricket)],
        [QPVAR(lighter_zippo), LELSTRING(core,lighter_zippo)]
    ]],
    // change (#546)
    [11, "changeMode", CHANGE_COINS, [
        [CHANGE_COINS, LLSTRING(changeMode_coins)],
        [CHANGE_ALL, LLSTRING(changeMode_all)],
        [CHANGE_NONE, LLSTRING(changeMode_none)]
    ]],
    [12, "changePool", -1, "number"]
];
switch (_mode) do {
    case "onLoad": {
        {
            _x params ["_row", "_setting", "_default", "_entries"];
            private _ctrl = _display displayCtrl (IDC_CONFIGURE + 1 + _row);
            private _value = _machine getVariable [format ["%1_%2", QUOTE(ADDON), _setting], _default];
            _ctrl setVariable [QGVAR(initial), _value];
            if (_entries isEqualTo "slider") then {
                _ctrl ctrlSetPosition [ctrlPosition _ctrl select 0, ctrlPosition _ctrl select 1, 13.9 * GRID_W, ctrlPosition _ctrl select 3];
                _ctrl ctrlCommit 0;
                _ctrl sliderSetRange [0, PRICE_MAX max _value];
                _ctrl sliderSetSpeed [PRICE_STEP, PRICE_STEP];
                _ctrl sliderSetPosition _value;
                (_display displayCtrl IDC_PRICE_VALUE) ctrlSetText (_value call EFUNC(vending,formatMoney));
                // in steps of 0.50; the sum next to it follows, 0 = the price of each item (#546)
                _ctrl ctrlAddEventHandler ["SliderPosChanged", {
                    params ["_ctrl", "_position"];
                    _position = PRICE_STEP * round (_position / PRICE_STEP);
                    _ctrl sliderSetPosition _position;
                    ((ctrlParent _ctrl) displayCtrl IDC_PRICE_VALUE) ctrlSetText (_position call EFUNC(vending,formatMoney));
                }];
                continue;
            };
            if (_entries isEqualTo "number") then {
                _ctrl ctrlSetText str _value;
                continue;
            };
            if (_entries isEqualTo []) then {
                _ctrl ctrlSetText _value;
            } else {
                // a value the list doesn't have (another classname or price set in 3DEN) gets its own entry
                if ((_entries findIf { (_x select 0) isEqualTo _value }) < 0) then { _entries pushBack [_value, str _value] };
                lbClear _ctrl;
                { _ctrl lbAdd (_x select 1) } forEach _entries;
                _ctrl setVariable [QGVAR(values), _entries apply { _x select 0 }];
                _ctrl lbSetCurSel (_entries findIf { (_x select 0) isEqualTo _value });
            };
        } forEach _fields;
    };
    case "confirmed": {
        {
            _x params ["_row", "_setting", "", "_entries"];
            private _ctrl = _display displayCtrl (IDC_CONFIGURE + 1 + _row);
            private _value = switch (true) do {
                case (_entries isEqualTo "slider"): { PRICE_STEP * round ((sliderPosition _ctrl) / PRICE_STEP) };
                case (_entries isEqualTo "number"): { parseNumber (ctrlText _ctrl) };
                case (_entries isEqualTo []): { ctrlText _ctrl };
                default {
                    (_ctrl getVariable [QGVAR(values), []]) param [lbCurSel _ctrl, _ctrl getVariable QGVAR(initial)]
                };
            };
            if (_value isNotEqualTo (_ctrl getVariable QGVAR(initial))) then {
                if !([_machine, _setting, _value] call EFUNC(vending,setSetting)) then {
                    [objNull, format [LLSTRING(zeus_notChanged), str _value]] call BIS_fnc_showCuratorFeedbackMessage;
                };
            };
        } forEach _fields;
    };
};
