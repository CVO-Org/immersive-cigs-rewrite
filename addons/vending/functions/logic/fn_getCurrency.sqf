#include "..\..\script_component.hpp"

/*
* Author: Zorn
* The name of the currency a vending machine shows with credit and prices (#546), e.g. "Euro". The first that says
* wins: the mission variable cigs_vending_currency, the CBA setting "Currency name", else the display name of the
* machine's payment item (cigs_vending_fnc_getPrice), "Coin" by default.
*
* Arguments:
* 0: Machine <OBJECT>
*
* Return Value:
* Name <STRING>, "" on a free machine
*
* Example:
* cursorObject call cigs_vending_fnc_getCurrency
*
* Public: Yes
*/

params [["_machine", objNull, [objNull]]];

private _item = (_machine call FUNC(getPrice)) select 0;
if (_item isEqualTo "") exitWith { "" };

private _name = missionNamespace getVariable [QGVAR(currency), ""];
if !(_name isEqualType "") then { _name = "" };
if (_name isEqualTo "") then { _name = missionNamespace getVariable [QSET(currency), ""] };
if (_name isNotEqualTo "") exitWith { _name };

private _isMagazine = isClass (configFile >> "CfgMagazines" >> _item);
_name = getText (configFile >> (["CfgWeapons", "CfgMagazines"] select _isMagazine) >> _item >> "displayName");
[_name, _item] select (_name isEqualTo "")
