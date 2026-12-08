#include "..\script_component.hpp"

/*
* Author: Zorn
* Fills the player up to the kit worked out at post init (cigs_propaganda_kit). Without a uniform, vest or backpack
* it tries again every 30 to 60 seconds. A newer run (the next respawn) or the player's death ends this one, so there
* is only ever one at a time. The server makes room in the container if it is full (cigs_propaganda_fnc_addItemsOverloadServer).
* The hint and the sound of the kit's branding only come when something was added.
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Run <NUMBER>, cigs_propaganda_fillRun when this run was started
*
* Return Value:
* None
*
* Example:
* [player, cigs_propaganda_fillRun] call cigs_propaganda_fnc_fillKit
*
* Public: No
*/

params ["_unit", "_run"];

if (_run != GVAR(fillRun) || { _unit isNotEqualTo player } || { !alive _unit }) exitWith {};

GVAR(kit) params [["_items", []], ["_branding", []]];
if (_items isEqualTo []) exitWith {};

private _container = switch (true) do {
    case (backpack _unit isNotEqualTo ""): { backpackContainer _unit };
    case (vest _unit isNotEqualTo ""): { vestContainer _unit };
    case (uniform _unit isNotEqualTo ""): { uniformContainer _unit };
    default { objNull };
};

if (isNull _container) exitWith {
    [FUNC(fillKit), _this, RETRY_DELAY + random RETRY_DELAY] call CBA_fnc_waitAndExecute;
};

private _missing = [_unit, _items] call FUNC(missingItems);
if (_missing isEqualTo []) exitWith {};

[QGVAR(EH_addItemsOverloadServer), [_container, _missing]] call CBA_fnc_serverEvent;

if (_branding isEqualTo []) exitWith {};
_branding params [["_text", "", [""]], ["_picture", "", [""]], ["_sound", "", [""]]];
if (_text select [0, 1] == "$") then { _text = localize (_text select [1]) };

[
    {
        params ["_unit", "_text", "_picture", "_sound"];
        private _image = ["", format ["<img image='%1' size=5></img><br/>", _picture]] select (_picture isNotEqualTo "");
        [_image + _text, 6] call ace_common_fnc_displayTextStructured;
        if (_sound isNotEqualTo "") then { [_unit, _sound, 25, false, false, 0.15] call CBA_fnc_globalSay3D };
    },
    [_unit, _text, _picture, _sound],
    3
] call CBA_fnc_waitAndExecute;
