#include "..\script_component.hpp"

/*
* Author: Zorn
* Adds a row per column to the Brands window's field group, as many as the machine with the most columns has
* (cigs_vending_zeus_fnc_getMaxColumns): a label ("Column N") and a field (IDC_BRAND_LABELS + N, IDC_BRAND_COLUMNS + N),
* below the Global Default box and the fill buttons, and makes the group tall enough. Runs when the window opens,
* before Bohemia's layout script measures the group (ui\cigs_vending_zeus_RscDisplayBrands.sqf).
*
* Arguments:
* 0: The window <DISPLAY>
*
* Return Value:
* None
*
* Example:
* [_display] call cigs_vending_zeus_fnc_createBrandRows
*
* Public: No
*/

params [["_display", displayNull, [displayNull]]];

private _group = _display displayCtrl IDC_BRANDS;
if (isNull _group) exitWith {};

private _gridW = GRID_W;
private _gridH = GRID_H;
private _columns = [] call FUNC(getMaxColumns);
for "_i" from 0 to _columns - 1 do {
    private _y = (ROWS_BRANDS + _i) * ROW_H * _gridH;
    private _label = _display ctrlCreate ["RscText", IDC_BRAND_LABELS + _i, _group];
    _label ctrlSetPosition [0, _y, 10 * _gridW, _gridH];
    _label ctrlSetBackgroundColor [0, 0, 0, 0.5];
    _label ctrlSetText format [LLSTRING(column), _i + 1];
    _label ctrlSetTooltip LLSTRING(column_tooltip);
    _label ctrlCommit 0;
    private _field = _display ctrlCreate ["RscCombo", IDC_BRAND_COLUMNS + _i, _group];
    _field ctrlSetPosition [10.1 * _gridW, _y, 15.9 * _gridW, _gridH];
    _field ctrlSetTooltip LLSTRING(column_tooltip);
    _field ctrlCommit 0;
};

private _position = ctrlPosition _group;
_position set [3, (ROWS_BRANDS + _columns) * ROW_H * _gridH];
_group ctrlSetPosition _position;
_group ctrlCommit 0;
