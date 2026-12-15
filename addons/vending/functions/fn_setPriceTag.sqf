#include "..\script_component.hpp"

/*
* Author: Zorn
* Writes a price on a column's price sticker above its knob (#546, selection price_<column>): a procedural text texture
* in the machine config's priceFont, priceSize and priceColors. "" hides the sticker. Local effect.
* cigs_vending_fnc_refresh puts every column's price on.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Column <NUMBER> 1 = the viewer's leftmost
* 2: Text <STRING> e.g. "5.00", "" = no sticker
*
* Return Value:
* The texture set <STRING>, "" when the machine has no such sticker or it is hidden
*
* Example:
* [cursorObject, 3, "5.00"] call cigs_vending_fnc_setPriceTag
*
* Public: No
*/

params [["_machine", objNull, [objNull]], ["_column", 0, [0]], ["_text", "", [""]]];

if (isNull _machine) exitWith { "" };

private _cfg = configOf _machine;
private _index = getArray (_cfg >> "hiddenSelections") find format ["price_%1", _column];
if (_index < 0) exitWith { "" };

_text = (_text splitString """") joinString "";
if (_text isEqualTo "") exitWith {
    _machine setObjectTexture [_index, ""];
    ""
};

getArray (_cfg >> QGVAR(priceColors)) params [["_background", "#F2D64B"], ["_color", "#A51C1C"]];
private _texture = format [
    "#(rgb,512,512,3)text(1,1,""%1"",%2,""%3"",""%4"",""%5"")",
    getText (_cfg >> QGVAR(priceFont)), getNumber (_cfg >> QGVAR(priceSize)), _background, _color, _text
];
_machine setObjectTexture [_index, _texture];
_texture
