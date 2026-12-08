#include "..\script_component.hpp"

/*
* Author: Zorn
* Puts a brand's name on the tag below one of a vending machine's windows, as a procedural text texture: set it with
* the pack in that column (hiddenSelection pack_<column>). Long names get smaller letters to fit the tag.
* Font, colours and size come from the machine's config (cigs_vending_nameFont, ...NameColors[], ...NameSize,
* ...NameFit). Local effect. Empty name = a blank tag. Double quotes are taken out, they would end the texture string.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Column <NUMBER> 1..8, 1 = the viewer's leftmost
* 2: Name <STRING> (default: "")
*
* Return Value:
* The texture set <STRING>, "" if the machine has no such column
*
* Example:
* [cursorObject, 3, "Matelot"] call cigs_vending_fnc_setPackName
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_column", 0, [0]], ["_name", "", [""]]];

if (isNull _machine) exitWith { "" };

private _cfg = configOf _machine;
private _index = getArray (_cfg >> "hiddenSelections") find format ["name_%1", _column];
if (_index < 0) exitWith { "" };

_name = (_name splitString """") joinString "";
getArray (_cfg >> QGVAR(nameColors)) params [["_background", "#E4DCC4"], ["_color", "#26221E"]];
if (_name == "") then { _name = " " };   // a blank tag: the background alone
private _size = getNumber (_cfg >> QGVAR(nameSize)) min (getNumber (_cfg >> QGVAR(nameFit)) / count _name);
private _texture = format [
    "#(rgb,512,512,3)text(1,1,""%1"",%2,""%3"",""%4"",""%5"")",
    getText (_cfg >> QGVAR(nameFont)), _size, _background, _color, _name
];

_machine setObjectTexture [_index, _texture];
_texture
