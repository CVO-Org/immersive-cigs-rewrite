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

// Add lighter if any package is a smokeable
if ( _smokablesAmount isNotEqualTo 0 ) then {

    // Unit class and faction presets can define the lighters (e.g. matches for an era) - an empty or missing list uses the normal pool
    private _configLighters = if ( missionNamespace getVariable [QSET(aiCigs_configPresets_enable), true] ) then { ([_unit] call FUNC(getConfigPresets)) getOrDefault ["lighters", []] } else { [] };
    private _lighterPool = switch (true) do {
        case ( _configLighters isNotEqualTo [] ): { _configLighters };
        case ( PVAR(isLoaded_SOG) ):              { ["vn_b_item_lighter_01"] };
        default { ["LIGHTERS"] call EFUNC(core,getAllItems) };
    };
    if (_lighterPool isEqualTo []) exitWith { ERROR_1("No Lighters available for %1",_unit) };
    private _lighterSizes = _lighterPool apply { getNumber (configFile >> "CfgMagazines" >> _x >> "count") max 1 };

    private _lighterAmount = 0;

    while { _lighterAmount < _smokablesAmount } do {

        // Weighted by how well a lighter's size fits the remaining smokables - 1 is a perfect fit
        private _remaining = _smokablesAmount - _lighterAmount;
        private _weighted = [];
        { _weighted append [_x, (_lighterSizes#_forEachIndex min _remaining) / (_lighterSizes#_forEachIndex max _remaining)]; } forEach _lighterPool;

        private _lighterClass = selectRandomWeighted _weighted;
        private _lighterSize = _lighterSizes # (_lighterPool find _lighterClass);

        private _amount = ceil random [1, _lighterSize * 0.66, _lighterSize];

        _lighterAmount = _lighterAmount + _amount;
        _consumables pushBack [ _lighterClass, _amount ];
    };
};

if (_consumables isEqualTo []) exitWith {};


// Add items to Uniform Container (Can Overfill)
{ _uniformContainer addMagazineAmmoCargo [_x#0, 1, _x#1]; } forEach _consumables;

// DynamicSmoking
_unit call FUNC(addUnitToFramework);
