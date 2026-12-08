#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Sets a vending machine up on the server, once the mission runs (the 3DEN attributes are applied by then): fills the
* columns from its pack source (cigs_vending_fnc_getPackPool) unless a script already set them
* (cigs_vending_fnc_setSlots), and gives it its starting stock, no credit and an empty tray. A machine created while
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

// created while the mission runs (Zeus, scripts; cigs_vending_fnc_initMachine): a random look, the same for everyone
if (_machine getVariable [QGVAR(rollLook), false]) then { [_machine] call FUNC(randomLook) };

private _slots = _machine getVariable VAR_SLOTS;
if (isNil "_slots") then { _slots = _machine call FUNC(getPackPool) };
[_machine, _slots] call FUNC(setSlots);
