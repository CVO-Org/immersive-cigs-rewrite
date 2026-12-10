#include "..\script_component.hpp"

/*
* Author: Zorn
* The Brands page of the machine window (ui.hpp), started by the window's script (cigs_vending_zeus_fnc_initWindow) as
* Bohemia's attribute framework does.
* - Global Default: the machine sells the global default (cigs_vending_fnc_getPackPool).
*   While it's ticked, the buttons and the columns are greyed out.
* - Fill buttons: every column gets Regional, International, Mixed (both, column by column), Random, or back to what
*   the machine sells now (Reset).
* - A field per column, from the viewer's left, as many as the machine with the most columns has (column N is the same
*   on every machine; rows a machine doesn't have are greyed out): Regional (a random brand of the terrain),
*   International (of the global list), Random (of all), Empty, or a brand, with its pack's picture and description.
* The window opens on what the machine has now. On OK the server sets the columns (cigs_vending_fnc_setSlots): the
* random ones are rolled there, columns left as they were keep their brand. Stock and credit stay.
* When the window closes, a module deletes itself.
*
* Arguments:
* 0: Mode <STRING> "onLoad", "confirmed", "onUnload"; from the controls: "fill" ([display, button index]) and
*    "toggle" ([display])
* 1: [Display] <ARRAY>
* 2: Target: the machine or the module <OBJECT>
*
* Return Value:
* None
*
* Example:
* ["onLoad", [_display], _machine] call cigs_vending_zeus_fnc_attributeBrands
*
* Public: No
*/

params [["_mode", "", [""]], ["_params", []], ["_target", objNull]];
_params params [["_display", displayNull], ["_button", -1]];

if !(_target isEqualType objNull) exitWith {};
if (_mode == "onUnload") exitWith { if (_target isKindOf QGVAR(module)) then { deleteVehicle _target } };
if (isNull _display) exitWith {};

// the columns of this machine (set by "onLoad")
private _fields = (_display getVariable [QGVAR(columns), 0]) call {
    private _list = [];
    for "_i" from 0 to _this - 1 do { _list pushBack (_display displayCtrl (IDC_BRAND_COLUMNS + _i)) };
    _list
};

// the Global Default box greys out the buttons and the columns
if (_mode == "toggle") exitWith {
    private _free = !(cbChecked (_display displayCtrl IDC_BRANDS_DEFAULT));
    for "_k" from 0 to 4 do { (_display displayCtrl (IDC_BRANDS_BUTTONS + _k)) ctrlEnable _free };
    { _x ctrlEnable _free } forEach _fields;
};

// a fill button: every column at once
if (_mode == "fill") exitWith {
    {
        private _values = _x getVariable [QGVAR(values), []];
        private _index = switch (_button) do {
            case 0: { _values find BRAND_REGIONAL };
            case 1: { _values find BRAND_INTERNATIONAL };
            case 2: { _values find ([BRAND_REGIONAL, BRAND_INTERNATIONAL] select (_forEachIndex mod 2)) };
            case 3: { _values find BRAND_RANDOM };
            default { _x getVariable [QGVAR(initial), 0] };
        };
        _x lbSetCurSel _index;
    } forEach _fields;
};

private _machine = [_target, _display] call FUNC(getMachine);
if (isNull _machine) exitWith {};

switch (_mode) do {
    case "onLoad": {
        private _columns = getNumber (configOf _machine >> QEGVAR(vending,columns));
        _display setVariable [QGVAR(columns), _columns];

        // Regional, International, Random, Empty, then every brand (cigs_vending_fnc_getBrandEntries)
        private _entries = [] call EFUNC(vending,getBrandEntries);
        private _values = _entries apply { _x select 0 };

        private _slots = _machine getVariable [QEGVAR(vending,slots), []];
        for "_i" from 0 to ([] call FUNC(getMaxColumns)) - 1 do {
            private _ctrl = _display displayCtrl (IDC_BRAND_COLUMNS + _i);
            if (_i >= _columns) then {
                // a column this machine doesn't have
                _ctrl ctrlEnable false;
                (_display displayCtrl (IDC_BRAND_LABELS + _i)) ctrlEnable false;
                continue;
            };

            lbClear _ctrl;
            {
                _x params ["_value", "_name", "_picture", "_tooltip"];
                private _index = _ctrl lbAdd _name;
                _ctrl lbSetPicture [_index, _picture];
                _ctrl lbSetTooltip [_index, _tooltip];
            } forEach _entries;
            _ctrl setVariable [QGVAR(values), _values];

            // the brand sold now (Empty when there is none)
            private _index = (_values find (_slots param [_i, ""])) max (_values find "");
            _ctrl setVariable [QGVAR(initial), _index];
            _ctrl lbSetCurSel _index;
        };

        private _box = _display displayCtrl IDC_BRANDS_DEFAULT;
        _box cbSetChecked (_machine getVariable [QEGVAR(vending,globalDefault), true]);
        _box setVariable [QGVAR(initial), cbChecked _box];
        _box ctrlAddEventHandler ["CheckedChanged", {
            with missionNamespace do { ["toggle", [ctrlParent (_this select 0)]] call FUNC(attributeBrands) };
        }];
        for "_k" from 0 to 4 do {
            private _ctrlButton = _display displayCtrl (IDC_BRANDS_BUTTONS + _k);
            _ctrlButton setVariable [QGVAR(index), _k];
            _ctrlButton ctrlAddEventHandler ["ButtonClick", {
                params ["_ctrlButton"];
                with missionNamespace do {
                    ["fill", [ctrlParent _ctrlButton, _ctrlButton getVariable [QGVAR(index), -1]]] call FUNC(attributeBrands);
                };
            }];
        };
        ["toggle", [_display]] call FUNC(attributeBrands);
    };
    case "confirmed": {
        private _box = _display displayCtrl IDC_BRANDS_DEFAULT;
        private _default = cbChecked _box;
        private _changed = _default isNotEqualTo (_box getVariable [QGVAR(initial), true]);

        // Global Default: every column from the global default
        if (_default) exitWith {
            if (!_changed) exitWith {};
            [QEGVAR(vending,EH_slots), [_machine, _fields apply { BRAND_DEFAULT }]] call CBA_fnc_serverEvent;
        };

        // the columns whose field changed; the others keep their brand
        private _choices = _fields apply {
            private _index = lbCurSel _x;
            [
                (_x getVariable [QGVAR(values), []]) param [_index, BRAND_KEEP],
                BRAND_KEEP
            ] select (_index == (_x getVariable [QGVAR(initial), -1]))
        };
        if (!_changed && { (_choices findIf { _x isNotEqualTo BRAND_KEEP }) < 0 }) exitWith {};
        [QEGVAR(vending,EH_slots), [_machine, _choices]] call CBA_fnc_serverEvent;
    };
};
