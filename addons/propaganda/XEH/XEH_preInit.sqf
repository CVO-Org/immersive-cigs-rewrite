#include "..\script_component.hpp"

// Server: adds kit items to a container, raising its load limit when it is full
[QGVAR(EH_addItemsOverloadServer), FUNC(addItemsOverloadServer)] call CBA_fnc_addEventHandler;

// the latest kit fill run, older ones stop (cigs_propaganda_fnc_fillKit)
GVAR(fillRun) = 0;
GVAR(kit) = [[], []];
