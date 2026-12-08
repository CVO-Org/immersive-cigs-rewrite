#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Step 1 at a vending machine: insert a coin. Where the unit is local: takes one payment item (cigs_vending_fnc_getPrice)
* from the unit's inventory and asks the server to add 1 to the machine's credit (cigs_vending_fnc_insertCoin_server).
* Nothing happens on a free machine.
*
* Hook: cigs_vending_onPayment <CODE>, when defined, replaces taking the item (for money systems). It runs here,
* where the unit is local, with [unit, machine, item]; return true when the unit paid (the credit goes up), anything
* else when not (nothing happens; tell the player why from the hook).
*
* Arguments:
* 0: Unit <OBJECT>
* 1: Machine <OBJECT>
*
* Return Value:
* Paid <BOOL>
*
* Example:
* [player, cursorObject] call cigs_vending_fnc_insertCoin
*
* Public: Yes
*/

params [["_unit", objNull, [objNull]], ["_machine", objNull, [objNull]]];

if (isNull _machine || { !local _unit } || { !alive _unit }) exitWith { false };

(_machine call FUNC(getPrice)) params ["_item", "_amount"];
if (_amount == 0) exitWith { false };

private _hook = missionNamespace getVariable QGVAR(onPayment);
if (!isNil "_hook") exitWith {
    private _paid = [_unit, _machine, _item] call _hook;
    if (_paid isNotEqualTo true) exitWith { false };
    [QGVAR(EH_insert), [_machine, _unit]] call CBA_fnc_serverEvent;
    true
};

private _isMagazine = isClass (configFile >> "CfgMagazines" >> _item);
private _has = ([items _unit, magazines _unit] select _isMagazine) findIf { _x == _item } >= 0;
if (!_has) exitWith {
    private _cfg = configFile >> (["CfgWeapons", "CfgMagazines"] select _isMagazine) >> _item;
    private _name = [getText (_cfg >> "displayName"), _item] select (getText (_cfg >> "displayName") isEqualTo "");
    [QEGVAR(core,EH_notify), [format [LLSTRING(noItem), _name], 1]] call CBA_fnc_localEvent;
    false
};

if (_isMagazine) then { _unit removeMagazine _item } else { _unit removeItem _item };
[QGVAR(EH_insert), [_machine, _unit]] call CBA_fnc_serverEvent;
true
