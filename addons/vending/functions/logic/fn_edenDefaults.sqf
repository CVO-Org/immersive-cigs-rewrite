#include "..\..\script_component.hpp"

/*
* Author: Zorn
* One Global Defaults module per mission (Cfg3DEN.hpp, OnEditableEntityAdded): a second one placed, pasted or brought
* back by undo is removed again, with a 3DEN notification. The one that was there first stays.
*
* Arguments:
* 0: The entity 3DEN added <OBJECT>
*
* Return Value:
* None
*
* Example:
* [_entity] call cigs_vending_fnc_edenDefaults
*
* Public: No
*/

params [["_entity", objNull]];

if !(_entity isEqualType objNull && { _entity isKindOf QGVAR(moduleDefaults) }) exitWith {};
if ((QGVAR(moduleDefaults) countType (all3DENEntities select 3)) < 2) exitWith {};

// after the handler, not while 3DEN is still adding it
_entity spawn {
    delete3DENEntities [_this];
    [localize LSTRING(moduleDefaults_once), 1] call BIS_fnc_3DENNotification;
};
