#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Rolls a vending machine's look once (#464): colour, weathering and stickers, from the weighted lists of its config
* (cigs_vending_randomColours[], cigs_vending_randomWeatherings[], cigs_vending_randomStickers[]), and applies it so
* that it stays the same for everyone:
* - in 3DEN: written into the machine's attributes "Colour", "Weathering" and "Stickers" (saved with the mission,
*   the mission maker can change them). Done for every newly placed machine (cigs_vending_fnc_edenEvent).
* - in a mission, on the server: set as public variables and applied on every machine, JIP included. Done for machines
*   created while the mission runs (Zeus, scripts, cigs_vending_fnc_initServer); call it yourself for machines a script
*   creates at mission start. Parts a script already set (cigs_vending_bodyColour, cigs_vending_bodyWeathering,
*   cigs_vending_stickers, as public variables right after createVehicle) are kept when keep is true.
*
* Arguments:
* 0: Machine <OBJECT>
* 1: Keep the parts already set <BOOL> (default: true), in a mission only
*
* Return Value:
* [colour, weathering, stickers] <ARRAY>, [] when nothing was done (not the server, no machine)
*
* Example:
* [_machine] call cigs_vending_fnc_randomLook
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]], ["_keep", true, [true]]];

if (isNull _machine || { !(_machine isKindOf QGVAR(machine_base)) }) exitWith { [] };
if (!is3DEN && { !isServer }) exitWith { [] };

private _cfg = configOf _machine;
private _roll = {
    params ["_entry", "_variable"];
    private _list = getArray (_cfg >> _entry);
    private _values = [];
    private _weights = [];
    for "_i" from 0 to count _list - 2 step 2 do {
        _values pushBack (_list select _i);
        _weights pushBack (_list select (_i + 1));
    };
    private _value = if (_values isEqualTo []) then { "" } else { _values selectRandomWeighted _weights };
    if (!is3DEN && { _keep }) then { _value = _machine getVariable [_variable, _value] };
    _value
};
private _colour = [QGVAR(randomColours), QGVAR(bodyColour)] call _roll;
private _weathering = [QGVAR(randomWeatherings), QGVAR(bodyWeathering)] call _roll;
private _stickers = [QGVAR(randomStickers), QGVAR(stickers)] call _roll;

if (is3DEN) exitWith {
    // the attributes' expressions paint the machine (cigs_vending_fnc_setBody)
    _machine set3DENAttribute [QGVAR(bodyColour), _colour];
    _machine set3DENAttribute [QGVAR(bodyWeathering), _weathering];
    _machine set3DENAttribute [QGVAR(stickers), _stickers];
    [_colour, _weathering, _stickers]
};

_machine setVariable [QGVAR(bodyColour), _colour, true];
_machine setVariable [QGVAR(bodyWeathering), _weathering, true];
_machine setVariable [QGVAR(stickers), _stickers, true];
// on every machine, and for players joining later (the JIP entry is removed with the machine)
private _jip = [QGVAR(EH_look), [_machine, _colour, _weathering, _stickers], format ["%1_%2", QGVAR(look), netId _machine]] call CBA_fnc_globalEventJIP;
[_jip, _machine] call CBA_fnc_removeGlobalEventJIP;
[_colour, _weathering, _stickers]
