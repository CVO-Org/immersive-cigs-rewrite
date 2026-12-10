#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Sets a vending machine up on the server, once the mission runs (the 3DEN attributes are applied by then): fills the
* columns from its 3DEN Brands section (Global Default: cigs_vending_fnc_getDefaultSlots, else the columns) unless a
* script already set them (cigs_vending_fnc_setSlots), and gives it its starting stock, no credit and an empty tray. A machine created while
* the mission runs gets a random look (cigs_vending_fnc_randomLook, keeping what a script set).
* Started by the machine's init (cigs_vending_fnc_initMachine) on the server, for machines from 3DEN, Zeus or scripts.
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* None
*
* Example:
* cursorObject call cigs_vending_fnc_initServer
*
* Public: No
*/

params [["_machine", objNull, [objNull]]];

if (!isServer || { isNull _machine } || { is3DEN }) exitWith {};
if (_machine getVariable [QGVAR(initServer), false]) exitWith {};
_machine setVariable [QGVAR(initServer), true];
// the machines a change of the global default rolls again (cigs_vending_fnc_rerollDefaults)
if (isNil QGVAR(machines)) then { GVAR(machines) = [] };
GVAR(machines) pushBack _machine;

// created while the mission runs (Zeus, scripts; cigs_vending_fnc_initMachine): a random look, the same for everyone
if (_machine getVariable [QGVAR(rollLook), false]) then { [_machine] call FUNC(randomLook) };

private _slots = _machine getVariable VAR_SLOTS;
// none set by a script: the 3DEN Brands section, Global Default or the columns
if (isNil "_slots") then {
    private _columns = getNumber (configOf _machine >> QGVAR(columns));
    _slots = [];
    if (_machine getVariable [QGVAR(globalDefault), true]) then {
        _slots resize [_columns, "#default"];
    } else {
        for "_i" from 1 to _columns do {
            // a column left at its default may not have been stored: the attribute's default then
            private _name = format ["%1_%2", QGVAR(column), _i];
            private _default = getText (configOf _machine >> "Attributes" >> _name >> "defaultValue");
            _slots pushBack (_machine getVariable [_name, if (_default == "") then { "" } else { call compile _default }]);
        };
    };
};
[_machine, _slots] call FUNC(setSlots);
