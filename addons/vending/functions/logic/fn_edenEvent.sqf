#include "..\..\script_component.hpp"

/*
* Author: Zorn
* Eden Editor event handlers (Cfg3DEN >> EventHandlers >> cigs_vending): a vending machine newly placed in 3DEN gets a
* random look once (#464, cigs_vending_fnc_randomLook), written into its attributes and saved with the mission.
* - "added" (OnEditableEntityAdded): a machine joins the queue, which is rolled a moment later.
* - "load" (OnMissionLoad): "block", and machines saved with the old Packs and Custom packs attributes (v4.0.1) get
*   their values moved into the Brands section: "Custom" with a usable list becomes the columns (Global Default off,
*   the list repeated as before), anything else stays on Global Default. The old values are cleared, with a
*   notification; saving the mission keeps it.
* - "block" (OnMissionLoad, OnMissionNew, OnPaste, OnPasteUnitOrig, OnUndo, OnRedo, OnMissionPreviewEnd,
*   OnTerrainNew): entities that come back or are copied keep their look. Empties the queue and ignores new entries
*   for a second.
* Only machines still at the default look (red, weathered, stickers auto, as a new one is) are rolled, so a machine a
* mission maker changed is never re-rolled.
*
* Arguments:
* 0: Event <STRING> "added", "load" or "block"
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

if (_event == "load") then {
    _event = "block";
    private _moved = 0;
    {
        private _machine = _x;
        private _source = (_machine get3DENAttribute QGVAR(packSource)) param [0, 0];
        private _custom = (_machine get3DENAttribute QGVAR(customPacks)) param [0, ""];
        if (_source isEqualTo 0 && { _custom isEqualTo "" }) then { continue };

        private _list = (_custom splitString (", ;""'" + toString [9, 10, 13])) apply { toLower _x };
        _list = _list select { isClass (configFile >> "CfgMagazines" >> _x) };
        if (_source isEqualTo 1 && { _list isNotEqualTo [] }) then {
            _machine set3DENAttribute [QGVAR(globalDefault), false];
            for "_i" from 1 to getNumber (configOf _machine >> QGVAR(columns)) do {
                _machine set3DENAttribute [format ["%1_%2", QGVAR(column), _i], _list select ((_i - 1) mod count _list)];
            };
        };
        _machine set3DENAttribute [QGVAR(packSource), 0];
        _machine set3DENAttribute [QGVAR(customPacks), ""];
        _moved = _moved + 1;
    } forEach ((all3DENEntities select 0) select { _x isKindOf QGVAR(machine_base) });
    if (_moved > 0) then {
        [format [LLSTRING(edenPacksMoved), _moved], 0, 10] call BIS_fnc_3DENNotification;
    };
};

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
