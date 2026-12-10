#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Function to add packages based on hashmap to units.
*
* Arguments:
*
* Return Value:
* None
*
* Example:
* ['something', player] call prefix_component_fnc_functionname
*
* Public: No
*/

params ["_unit"];

if ( isNull _unit ) exitWith {};

// Check if Unit has a Uniform Container

private _uniformContainer = uniformContainer _unit;
if (isNull _uniformContainer) exitWith {};


//Prep Possible Package Classes
private _packagePool = _unit call FUNC(getCigItems);
if (_packagePool isEqualTo []) exitWith {
    // a non-smoker (cigs_noCigs = 1) is meant to have none: no error for it
    private _noCigs = missionNamespace getVariable [QSET(aiCigs_configPresets_enable), true] && { ([_unit] call FUNC(getConfigPresets)) getOrDefault ["noCigs", false] };
    if !( _noCigs ) then { ERROR_2("No Cigs enabled for %1 - %2",_unit,str side _unit) };
};

// Nested Array of ["Classname", AmmoCount, isSmokable]
private _consumables = [];
private _smokablesAmount = 0;

// Add Random Amount of Packages
for "_i" from 1 to (ceil random 3) do {
 
    private _packClassname = selectRandom _packagePool;
    if (isNil "_packClassname") then { ERROR_2("package nil - Unit %1 Side %2 undefined - Default: NIL Cigs",_unit,str side _unit); _packClassname = QEGVAR(nil,cigpack); };

    private _packCfg = (configFile >> "CfgMagazines" >> _packClassname);
 
    private _packageSize = getNumber ( _packCfg >> "count");
    private _packageSmokable = getNumber (configFile >> "CfgGlasses" >> (getText (_packCfg >> QPVAR(item_glasses))) >> QPVAR(isSmokable)) isEqualTo 1;
    
    private _ammoCount = ceil random [1, _packageSize * 0.66, _packageSize];

    if (_packageSmokable) then { _smokablesAmount = _smokablesAmount + _ammoCount; };

    _consumables pushBack [_packClassname, _ammoCount, _packageSmokable];
};

if (_consumables isEqualTo []) exitWith {};


// Add items to Uniform Container (Can Overfill)
{ _uniformContainer addMagazineAmmoCargo [_x#0, 1, _x#1]; } forEach _consumables;

// Lighters or matches for part of the smokables, see fn_addFireToUnit
if ( _smokablesAmount > 0 ) then { [_unit, _smokablesAmount] call FUNC(addFireToUnit); };

// Now and then a few coins for the vending machines, see fn_addCoinsToUnit
[_unit] call FUNC(addCoinsToUnit);

// DynamicSmoking
_unit call FUNC(addUnitToFramework);
