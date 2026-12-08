#include "..\..\script_component.hpp"

/*
* Author: Zorn
* FNC to process the changes of the Setting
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

[QGVAR(eh_startCig), EFUNC(core,start_cig)] call CBA_fnc_addEventHandler;
[QGVAR(eh_startSuck), EFUNC(core,start_Suck)] call CBA_fnc_addEventHandler;

[QGVAR(EH_startConsuming), FUNC(startConsuming)] call CBA_fnc_addEventHandler;
[QGVAR(EH_addUnitToFramework), FUNC(addUnitToFramework)] call CBA_fnc_addEventHandler;
[QGVAR(EH_removeUnitFromFramework), FUNC(removeUnitFromFramework)] call CBA_fnc_addEventHandler;

if (!isServer) exitWith {};

///////////// Cigs on AI

addMissionEventHandler ["EntityCreated", FUNC(onEntityCreated)];

// Default Hashmap

// Resolved from the presets in config, see defaultPacks.hpp - shared with the default selection of the aiCigs module
EGVAR(aiCigs,default) = [] call FUNC(getDefaultPacks);

// Terrain presets of the current terrain, see ai_presets_terrains\terrainPacks.hpp
EGVAR(aiCigs,terrain) = [] call FUNC(getTerrainPacks);


///////////// Dynamic AI Smoking

GVAR(dynamicSmoking_units) = [];
GVAR(dynamicSmoking_loopID) = 0;

