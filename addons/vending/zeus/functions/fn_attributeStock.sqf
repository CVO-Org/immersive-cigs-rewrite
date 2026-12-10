#include "..\script_component.hpp"

/*
* Author: Zorn
* The Stock page of the machine window (ui.hpp): the packs left in each column.
* - Fill buttons: every column Unlimited, 10, 5, 1 or Sold out.
* - A row per column, from the viewer's left (rows a machine doesn't have are greyed out): the column and its brand, a
*   slider from 0 (sold out) to 20, one step more = unlimited (a higher stock stretches it), and the value.
* On OK the server restocks the columns whose slider moved (cigs_vending_fnc_restock); the others keep their stock.
* When the window closes, a module deletes itself.
*
* Arguments:
* 0: Mode <STRING> "onLoad", "confirmed", "onUnload"; from the buttons: "fill" ([display, button index])
* 1: [Display] <ARRAY>
* 2: Target: the machine or the module <OBJECT>
*
* Return Value:
* None
*
* Example:
* ["onLoad", [_display], _machine] call cigs_vending_zeus_fnc_attributeStock
*
* Public: No
*/

params [["_mode", "", [""]], ["_params", []], ["_target", objNull]];
_params params [["_display", displayNull], ["_button", -1]];

if !(_target isEqualType objNull) exitWith {};
if (_mode == "onUnload") exitWith { if (_target isKindOf QGVAR(module)) then { deleteVehicle _target } };
if (isNull _display) exitWith {};

// the sliders of this machine's columns (set by "onLoad")
private _sliders = [];
for "_i" from 0 to (_display getVariable [QGVAR(stockColumns), 0]) - 1 do {
    _sliders pushBack (_display displayCtrl (IDC_STOCK_SLIDERS + _i));
};

// a slider's stock: -1 at its last step (unlimited), else whole packs
private _fnc_value = {
    private _position = round sliderPosition _this;
    [_position, -1] select (_position >= (_this getVariable [QGVAR(unlimited), STOCK_MAX + 1]))
};
// sets a slider to a stock and shows it next to it
private _fnc_set = {
    params ["_slider", "_stock"];
    _slider sliderSetPosition ([_stock, _slider getVariable [QGVAR(unlimited), STOCK_MAX + 1]] select (_stock < 0));
    private _text = switch (true) do {
        case (_stock < 0): { LLSTRING(zeus_restock_unlimited) };
        case (_stock == 0): { LLSTRING(zeus_restock_soldOut) };
        default { str _stock };
    };
    ((ctrlParent _slider) displayCtrl (IDC_STOCK_VALUES - IDC_STOCK_SLIDERS + ctrlIDC _slider)) ctrlSetText _text;
};

// a fill button: every column at once
if (_mode == "fill") exitWith {
    private _stock = STOCK_FILLS param [_button, -1];
    { [_x, _stock] call _fnc_set } forEach _sliders;
};

private _machine = [_target, _display] call FUNC(getMachine);
if (isNull _machine) exitWith {};

switch (_mode) do {
    case "onLoad": {
        private _columns = getNumber (configOf _machine >> QEGVAR(vending,columns));
        _display setVariable [QGVAR(stockColumns), _columns];
        private _stock = _machine getVariable [QEGVAR(vending,stock), []];
        private _slots = _machine getVariable [QEGVAR(vending,slots), []];

        for "_i" from 0 to ([] call FUNC(getMaxColumns)) - 1 do {
            private _label = _display displayCtrl (IDC_STOCK_LABELS + _i);
            private _slider = _display displayCtrl (IDC_STOCK_SLIDERS + _i);
            if (_i >= _columns) then {
                // a column this machine doesn't have
                { _x ctrlEnable false } forEach [_label, _slider, _display displayCtrl (IDC_STOCK_VALUES + _i)];
                continue;
            };

            // "1: Matelot", the brand's full name as the tooltip
            private _pack = _slots param [_i, ""];
            private _name = if (_pack == "") then { LLSTRING(brand_empty) } else { getText (configFile >> "CfgMagazines" >> _pack >> "displayName") };
            _label ctrlSetText format ["%1: %2", _i + 1, _name];
            _label ctrlSetTooltip _name;

            private _current = _stock param [_i, -1];
            private _unlimited = (STOCK_MAX max _current) + 1;
            _slider setVariable [QGVAR(unlimited), _unlimited];
            _slider sliderSetRange [0, _unlimited];
            _slider sliderSetSpeed [1, 1];
            [_slider, _current] call _fnc_set;
            _slider setVariable [QGVAR(initial), _current];
            _slider setVariable [QGVAR(fnc_set), _fnc_set];
            _slider setVariable [QGVAR(fnc_value), _fnc_value];
            // whole packs only; the value next to it follows
            _slider ctrlAddEventHandler ["SliderPosChanged", {
                params ["_slider"];
                [_slider, _slider call (_slider getVariable QGVAR(fnc_value))] call (_slider getVariable QGVAR(fnc_set));
            }];
        };

        for "_k" from 0 to 4 do {
            private _ctrlButton = _display displayCtrl (IDC_STOCK_BUTTONS + _k);
            _ctrlButton setVariable [QGVAR(index), _k];
            _ctrlButton ctrlAddEventHandler ["ButtonClick", {
                params ["_ctrlButton"];
                with missionNamespace do {
                    ["fill", [ctrlParent _ctrlButton, _ctrlButton getVariable [QGVAR(index), -1]]] call FUNC(attributeStock);
                };
            }];
        };
    };
    case "confirmed": {
        {
            private _stock = _x call _fnc_value;
            if (_stock != (_x getVariable [QGVAR(initial), -1])) then {
                [QEGVAR(vending,EH_restock), [_machine, _stock, _forEachIndex + 1]] call CBA_fnc_serverEvent;
            };
        } forEach _sliders;
    };
};
