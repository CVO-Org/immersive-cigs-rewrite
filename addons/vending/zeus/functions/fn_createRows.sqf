#include "..\script_component.hpp"

/*
* Author: Zorn
* Creates the column rows of the machine window's Brands and Stock pages (ui.hpp), as many as the machine with the
* most columns has (cigs_vending_zeus_fnc_getMaxColumns), below the rows the config gives them, and makes both pages
* as tall as their rows. Brands: label and field. Stock: label, slider and its value. Runs before the window is laid
* out (cigs_vending_zeus_fnc_initWindow).
*
* Arguments:
* 0: The machine window <DISPLAY>
*
* Return Value:
* None
*
* Example:
* [_display] call cigs_vending_zeus_fnc_createRows
*
* Public: No
*/

params [["_display", displayNull, [displayNull]]];

private _brands = _display displayCtrl IDC_BRANDS;
private _stock = _display displayCtrl IDC_STOCK;
if (isNull _brands || { isNull _stock }) exitWith {};

private _gridW = GRID_W;
private _gridH = GRID_H;
private _columns = [] call FUNC(getMaxColumns);
for "_i" from 0 to _columns - 1 do {
    // Brands: "Column N" and the brand's field
    private _y = (ROWS_BRANDS + _i) * ROW_H * _gridH;
    private _label = _display ctrlCreate ["RscText", IDC_BRAND_LABELS + _i, _brands];
    _label ctrlSetPosition [0, _y, 10 * _gridW, _gridH];
    _label ctrlSetBackgroundColor [0, 0, 0, 0.5];
    _label ctrlSetText format [LLSTRING(column), _i + 1];
    _label ctrlSetTooltip LLSTRING(column_tooltip);
    _label ctrlCommit 0;
    private _field = _display ctrlCreate ["RscCombo", IDC_BRAND_COLUMNS + _i, _brands];
    _field ctrlSetPosition [10.1 * _gridW, _y, 15.9 * _gridW, _gridH];
    _field ctrlSetTooltip LLSTRING(column_tooltip);
    _field ctrlCommit 0;

    // Stock: the column and its brand (filled in by cigs_vending_zeus_fnc_attributeStock), slider, value
    _y = (ROWS_STOCK + _i) * ROW_H * _gridH;
    _label = _display ctrlCreate ["RscText", IDC_STOCK_LABELS + _i, _stock];
    _label ctrlSetPosition [0, _y, 10 * _gridW, _gridH];
    _label ctrlSetBackgroundColor [0, 0, 0, 0.5];
    _label ctrlSetText format [LLSTRING(column), _i + 1];
    _label ctrlCommit 0;
    private _slider = _display ctrlCreate ["RscXSliderH", IDC_STOCK_SLIDERS + _i, _stock];
    _slider ctrlSetPosition [10.1 * _gridW, _y, 11.4 * _gridW, _gridH];
    _slider ctrlSetTooltip LLSTRING(zeus_stock_tooltip);
    _slider ctrlCommit 0;
    private _value = _display ctrlCreate ["RscText", IDC_STOCK_VALUES + _i, _stock];
    _value ctrlSetPosition [21.6 * _gridW, _y, 4.4 * _gridW, _gridH];
    _value ctrlSetBackgroundColor [0, 0, 0, 0.5];
    _value ctrlCommit 0;
};

{
    _x params ["_group", "_rows"];
    private _position = ctrlPosition _group;
    _position set [3, (_rows + _columns) * ROW_H * _gridH];
    _group ctrlSetPosition _position;
    _group ctrlCommit 0;
} forEach [[_brands, ROWS_BRANDS], [_stock, ROWS_STOCK]];
