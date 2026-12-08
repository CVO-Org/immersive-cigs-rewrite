#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Eden Editor event handlers (Cfg3DEN >> EventHandlers >> cigs_vending): a vending machine newly placed in 3DEN gets a
* random look once (#464, cigs_vending_fnc_randomLook), written into its attributes and saved with the mission.
* - "added" (OnEditableEntityAdded): a machine joins the queue, which is rolled a moment later.
* - "block" (OnMissionLoad, OnMissionNew, OnPaste, OnPasteUnitOrig, OnUndo, OnRedo, OnMissionPreviewEnd,
*   OnTerrainNew): entities that come back or are copied keep their look. Empties the queue and ignores new entries
*   for a second.
* Only machines still at the default look (red, weathered, stickers auto, as a new one is) are rolled, so a machine a
* mission maker changed is never re-rolled.
*
* Arguments:
* 0: Event <STRING> "added" or "block"
* 1: Event arguments <ARRAY> (default: [])
*
* Return Value:
* None
*
* Example:
* ["added", [_entity]] call cigs_vending_fnc_edenEvent
*
* Public: No
*/

params [["_event", "", [""]], ["_args", [], [[]]]];

if (!is3DEN) exitWith {};

if (_event == "block") exitWith {
    GVAR(edenBlock) = diag_tickTime + 1;
    GVAR(edenQueue) = [];
};

if (_event != "added") exitWith {};
_args params [["_entity", objNull]];
if !(_entity isEqualType objNull && { !isNull _entity } && { _entity isKindOf QGVAR(machine_base) }) exitWith {};
if (diag_tickTime < (missionNamespace getVariable [QGVAR(edenBlock), -1])) exitWith {};

if (isNil QGVAR(edenQueue)) then { GVAR(edenQueue) = [] };
GVAR(edenQueue) pushBackUnique _entity;
if (count GVAR(edenQueue) > 1) exitWith {};   // already waiting

// a moment later: a paste, an undo or a mission load (each blocks) is over by then
[] spawn {
    uiSleep 0.1;
    private _queue = GVAR(edenQueue);
    GVAR(edenQueue) = [];
    if (!is3DEN || { diag_tickTime < (missionNamespace getVariable [QGVAR(edenBlock), -1]) }) exitWith {};
    {
        private _machine = _x;
        if (!isNull _machine) then {
            private _cfg = configOf _machine;
            getArray (_cfg >> QGVAR(bodyDefault)) params [["_defColour", "red"], ["_defWeathering", "weathered"]];
            private _look = [QGVAR(bodyColour), QGVAR(bodyWeathering), QGVAR(stickers)] apply { (_machine get3DENAttribute _x) param [0, ""] };
            if (_look isEqualTo [_defColour, _defWeathering, getText (_cfg >> QGVAR(stickerDefault))]) then {
                [_machine] call FUNC(randomLook);
            };
        };
    } forEach _queue;
};
