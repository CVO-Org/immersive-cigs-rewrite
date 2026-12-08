#include "..\script_component.hpp"

/*
* Author: Zorn
* The kits a player gets: every class of cigs_propaganda (configFile and missionConfigFile) whose condition returns
* true or whose uids[] has the player's UID. Their items merged (cigs_propaganda_fnc_mergeKits), plus the branding
* of the first matching kit that has one.
*
* Kit class:
*   condition = "...";  // optional, SQF returning a bool, _player is the player
*   uids[] = {"..."};   // optional, Steam IDs (getPlayerUID)
*   items[] = {"..."};  // flat list, a classname listed twice means two
*   branded[] = {"text or $STR_ key", "picture path", "CfgSounds class"};  // optional: hint and sound when items were given
*
* Arguments:
* 0: Player <OBJECT>
*
* Return Value:
* [items <ARRAY of [classname, quantity]>, branding <ARRAY, [] = none>]
*
* Example:
* [player] call cigs_propaganda_fnc_getKits
*
* Public: No
*/

params [["_player", objNull, [objNull]]];

private _uid = getPlayerUID _player;
private _lists = [];
private _branding = [];

{
    {
        private _cfg = _x;
        private _condition = getText (_cfg >> "condition");
        private _match = _uid in getArray (_cfg >> "uids");
        if (!_match && { _condition isNotEqualTo "" }) then {
            _match = [_player] call compile ("params ['_player']; " + _condition);
            if !(_match isEqualType true) then {
                diag_log text format ["[cigs][propaganda] kit %1: condition didn't return a bool", configName _cfg];
                _match = false;
            };
        };
        if (!_match) then { continue };

        _lists pushBack getArray (_cfg >> "items");
        if (_branding isEqualTo []) then {
            private _branded = getArray (_cfg >> "branded");
            if (_branded isNotEqualTo []) then { _branding = _branded };
        };
    } forEach ("true" configClasses _x);
} forEach [configFile >> QUOTE(ADDON), missionConfigFile >> QUOTE(ADDON)];

[[_lists] call FUNC(mergeKits), _branding]
