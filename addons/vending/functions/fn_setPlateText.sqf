#include "..\script_component.hpp"

/*
* Author: Zorn
* Puts something on a vending machine's plate (the blank plate above the windows, 2:1). The input can be:
* - plain text: one line as a procedural text texture, in the font, size and colours of the machine's config
*   (cigs_vending_plateFont, ...PlateSize, ...PlateColors[]). Double quotes are taken out, they would end the string.
* - a procedural texture, starting with "#(": used as it is, e.g. your own font, size and colours:
*   #(rgb,1024,512,3)text(1,1,"EtelkaMonospacePro",0.1,"#000000","#FFD000","CLOSED")
*   (the plate is 2:1, so a 2:1 texture like 1024,512 keeps the text in proportion)
* - an image: a texture path ending in .paa or .jpg, e.g. "a3\ui_f\data\gui\cfg\hints\miss_icon_ca.paa"
* Local effect: the 3DEN attribute "Plate text" runs it on every machine. Empty = the blank plate again.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Text, procedural texture or image path <STRING> (default: "")
*
* Return Value:
* The texture set <STRING>
*
* Example:
* [cursorObject, "1 coin per pack"] call cigs_vending_fnc_setPlateText
* [cursorObject, "#(rgb,1024,512,3)text(1,1,""PuristaBold"",0.2,""#202020"",""#F0E8D0"",""OUT OF ORDER"")"] call cigs_vending_fnc_setPlateText
* [cursorObject, "\myMod\data\plate_ad.paa"] call cigs_vending_fnc_setPlateText
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_text", "", [""]]];

if (isNull _machine) exitWith { "" };

private _cfg = configOf _machine;
private _index = getArray (_cfg >> "hiddenSelections") findIf { _x == "plate" };
if (_index < 0) exitWith { "" };

private _input = _text trim [" ", 0];
private _lower = toLower _input;
private _isTexture = _lower select [0, 2] == "#(";
private _isImage = !_isTexture && { (_lower select [(count _lower - 4) max 0]) in [".paa", ".jpg"] };

private _texture = switch (true) do {
    case (_input == ""): { getArray (_cfg >> "hiddenSelectionsTextures") param [_index, ""] };
    case (_isTexture || _isImage): { _input };
    default {
        getArray (_cfg >> QGVAR(plateColors)) params [["_background", "#EAE4D4"], ["_color", "#2A2420"]];
        format [
            "#(rgb,1024,512,3)text(1,1,""%1"",%2,""%3"",""%4"",""%5"")",
            getText (_cfg >> QGVAR(plateFont)), getNumber (_cfg >> QGVAR(plateSize)), _background, _color,
            (_input splitString """") joinString ""
        ]
    };
};

_machine setObjectTexture [_index, _texture];
_machine setVariable [QGVAR(plateText), _input];
_texture
