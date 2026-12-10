#include "..\script_component.hpp"
#include "..\defaults_defines.hpp"

/*
* Author: Zorn
* The field group of the Global Defaults window (defaults.hpp): the module Global Defaults in Zeus, placed anywhere.
* - Fill buttons: every column gets Not set, Regional, International, Mixed (both, column by column) or Random.
* - A field per column, as many as the machine with the most columns has (column N is the same on every machine): Not
*   set (the built-in default: brands of the terrain and of the global list), Regional, International, Random, Empty,
*   or a brand, with its pack's picture and description.
* The window opens on the global default in effect (cigs_vending_fnc_getDefaultSlots: what Zeus or a script set, the 3DEN
* module, the CBA settings). On OK it overwrites the global default with the whole window (cigs_vending_fnc_setDefaultSlots,
* stored in cigs_vending_defaultSlots, public) and every machine on Global Default rolls again; nothing happens when no
* field changed. When the window closes, the module deletes itself.
*
* Arguments:
* 0: Mode <STRING> "rows" (from the window's script, before the layout), "onLoad", "confirmed", "onUnload"; from the
*    buttons: "fill" ([display, button index])
* 1: [Display] <ARRAY>
* 2: Target: the module <OBJECT>
*
* Return Value:
* None
*
* Example:
* ["onLoad", [_display], _module] call cigs_vending_zeus_fnc_attributeDefaults
*
* Public: No
*/

params [["_mode", "", [""]], ["_params", []], ["_target", objNull]];
_params params [["_display", displayNull], ["_button", -1]];

if (_mode == "onUnload") exitWith {
    if (_target isEqualType objNull && { _target isKindOf QEGVAR(vending,moduleDefaults) }) then { deleteVehicle _target };
};
if (isNull _display) exitWith {};

private _columns = [] call EFUNC(vending,getMaxColumns);

// a row per column below the fill buttons: label "Column N" and a field, and the group tall enough for them
if (_mode == "rows") exitWith {
    private _group = _display displayCtrl IDC_DEFAULTS;
    if (isNull _group) exitWith {};
    private _gridW = GRID_W;
    private _gridH = GRID_H;
    for "_i" from 0 to _columns - 1 do {
        private _y = (ROWS_DEFAULTS + _i) * ROW_H * _gridH;
        private _label = _display ctrlCreate ["RscText", IDC_DEFAULTS_LABELS + _i, _group];
        _label ctrlSetPosition [0, _y, 10 * _gridW, _gridH];
        _label ctrlSetBackgroundColor [0, 0, 0, 0.5];
        _label ctrlSetText format [LLSTRING(column), _i + 1];
        _label ctrlSetTooltip LLSTRING(defaultColumn_tooltip);
        _label ctrlCommit 0;
        private _field = _display ctrlCreate ["RscCombo", IDC_DEFAULTS_COLUMNS + _i, _group];
        _field ctrlSetPosition [10.1 * _gridW, _y, 15.9 * _gridW, _gridH];
        _field ctrlSetTooltip LLSTRING(defaultColumn_tooltip);
        _field ctrlCommit 0;
    };
    private _position = ctrlPosition _group;
    _position set [3, (ROWS_DEFAULTS + _columns) * ROW_H * _gridH];
    _group ctrlSetPosition _position;
    _group ctrlCommit 0;
};

private _fields = [];
for "_i" from 0 to _columns - 1 do { _fields pushBack (_display displayCtrl (IDC_DEFAULTS_COLUMNS + _i)) };

switch (_mode) do {
    case "onLoad": {
        // Not set (here: the built-in default, the window overwrites everything), then Regional, International, Random,
        // Empty and every brand (cigs_vending_fnc_getBrandEntries)
        private _entries = [["#default", LLSTRING(brand_notSet), "", LLSTRING(brand_builtin_tooltip)]] + ([] call EFUNC(vending,getBrandEntries));
        private _values = _entries apply { _x select 0 };
        // the global default in effect, "#default" where it is the built-in one
        private _current = [_columns] call EFUNC(vending,getDefaultSlots);
        {
            private _ctrl = _x;
            private _column = _forEachIndex;
            lbClear _ctrl;
            {
                _x params ["", "_name", "_picture", "_tooltip"];
                private _index = _ctrl lbAdd _name;
                _ctrl lbSetPicture [_index, _picture];
                _ctrl lbSetTooltip [_index, _tooltip];
            } forEach _entries;
            _ctrl setVariable [QGVAR(values), _values];
            private _index = (_values find (_current param [_column, "#default"])) max 0;
            _ctrl setVariable [QGVAR(initial), _index];
            _ctrl lbSetCurSel _index;
        } forEach _fields;

        for "_k" from 0 to 4 do {
            private _ctrlButton = _display displayCtrl (IDC_DEFAULTS_BUTTONS + _k);
            _ctrlButton setVariable [QGVAR(index), _k];
            _ctrlButton ctrlAddEventHandler ["ButtonClick", {
                params ["_ctrlButton"];
                with missionNamespace do {
                    ["fill", [ctrlParent _ctrlButton, _ctrlButton getVariable [QGVAR(index), -1]]] call FUNC(attributeDefaults);
                };
            }];
        };
    };
    // a fill button: every column at once
    case "fill": {
        {
            private _values = _x getVariable [QGVAR(values), []];
            private _index = switch (_button) do {
                case 1: { _values find "#regional" };
                case 2: { _values find "#international" };
                case 3: { _values find (["#regional", "#international"] select (_forEachIndex mod 2)) };
                case 4: { _values find "#random" };
                default { _values find "#default" };
            };
            _x lbSetCurSel _index;
        } forEach _fields;
    };
    // the whole window overwrites the global default: Not set columns keep nothing from before
    case "confirmed": {
        if ((_fields findIf { lbCurSel _x != (_x getVariable [QGVAR(initial), -1]) }) < 0) exitWith {};
        private _slots = _fields apply { (_x getVariable [QGVAR(values), []]) param [lbCurSel _x, "#default"] };
        [_slots, true] call EFUNC(vending,setDefaultSlots);
    };
};
