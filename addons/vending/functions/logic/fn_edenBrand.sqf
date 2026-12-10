#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The Brands column control of the machine's and the Global Defaults module's 3DEN attributes (Cfg3DEN.hpp,
* cigs_vending_brand): fills the field with Regional, International, Random, Empty and every brand
* (cigs_vending_fnc_getBrandEntries), with "Not set" ("#default") first where the attribute has cigs_vending_notSet = 1,
* and selects the saved value ("load"), or returns the selected one ("save"). A saved brand that isn't loaded keeps its
* own entry, so it isn't lost. The label says "Column N" (the attribute's cigs_vending_column).
*
* Arguments:
* 0: Mode <STRING> "load" or "save"
* 1: The attribute's controls group <CONTROL>
* 2: Value <STRING> ("load")
* 3: The attribute's config <CONFIG> ("load")
*
* Return Value:
* "save": the value <STRING>; "load": nothing
*
* Example:
* ["save", _this] call cigs_vending_fnc_edenBrand
*
* Public: No
*/

params [["_mode", "", [""]], ["_group", controlNull, [controlNull]], ["_value", ""], ["_config", configNull, [configNull]]];

private _ctrl = _group controlsGroupCtrl 100;
if (_mode == "save") exitWith { _ctrl lbData (lbCurSel _ctrl) };

if !(_value isEqualType "") then { _value = "" };
_value = toLower _value;
(_group controlsGroupCtrl 101) ctrlSetText format [LLSTRING(column), getNumber (_config >> QGVAR(column))];

lbClear _ctrl;
// the Global Defaults module: "Not set", the column is left to the CBA settings and the built-in default
private _entries = [];
if (getNumber (_config >> QGVAR(notSet)) == 1) then {
    _entries pushBack ["#default", LLSTRING(brand_notSet), "", LLSTRING(brand_notSet_tooltip)];
};
private _selected = -1;
{
    _x params ["_data", "_name", "_picture", "_tooltip"];
    private _index = _ctrl lbAdd _name;
    _ctrl lbSetData [_index, _data];
    _ctrl lbSetPicture [_index, _picture];
    _ctrl lbSetTooltip [_index, _tooltip];
    if (_data isEqualTo _value) then { _selected = _index };
} forEach (_entries + ([] call FUNC(getBrandEntries)));
if (_selected < 0) then {
    _selected = _ctrl lbAdd _value;
    _ctrl lbSetData [_selected, _value];
};
_ctrl lbSetCurSel _selected;
