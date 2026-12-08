#include "..\script_component.hpp"

/*
* Author: Zorn
* Puts a line of text on a vending machine's plate (the blank plate above the windows), as a procedural text texture.
* Font, size and colours come from the machine's config (cigs_vending_plateFont, ...PlateSize, ...PlateColors[]).
* Local effect: the 3DEN attribute "Plate text" runs it on every machine. Empty text = the blank plate again.
* Double quotes are taken out of the text, they would end the texture string.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Text <STRING> (default: "")
*
* Return Value:
* The texture set <STRING>
*
* Example:
* [cursorObject, "1 coin per pack"] call cigs_vending_fnc_setPlateText
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_text", "", [""]]];

if (isNull _machine) exitWith { "" };

private _cfg = configOf _machine;
private _index = getArray (_cfg >> "hiddenSelections") findIf { _x == "plate" };
if (_index < 0) exitWith { "" };

_text = (_text splitString """") joinString "";

private _texture = if (_text == "") then {
    getArray (_cfg >> "hiddenSelectionsTextures") param [_index, ""]
} else {
    getArray (_cfg >> QGVAR(plateColors)) params [["_background", "#EAE4D4"], ["_color", "#2A2420"]];
    format [
        "#(rgb,1024,512,3)text(1,1,""%1"",%2,""%3"",""%4"",""%5"")",
        getText (_cfg >> QGVAR(plateFont)), getNumber (_cfg >> QGVAR(plateSize)), _background, _color, _text
    ]
};

_machine setObjectTexture [_index, _texture];
_machine setVariable [QGVAR(plateText), _text];
_texture
