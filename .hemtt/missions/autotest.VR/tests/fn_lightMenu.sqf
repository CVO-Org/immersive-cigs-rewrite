/*
* Author: Zorn
* The "Light up your cigarette" menu: the sources it offers (one per lighter class, a fire or a burning body within reach), the child
* actions, lighting with a chosen lighter, the automatic choice, and "Light it up" under a pack. "Light up their
* cigarette": lighters only, the chosen one, and with your own cigarette (the cigarette kiss). About 45 seconds; the
* player's gear is restored.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["lightMenu"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

[
    ["Light menu: sources, children, chosen lighter, take and light", {
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };
        waitUntil { !isNull player && { time > 1 } };
        uiSleep 2;

        private _unit = player;
        private _pack = "cigs_morley_cigpack";
        private _cig  = "cigs_morley_cig0";
        private _hasAce = isClass (configFile >> "CfgPatches" >> "ace_interact_menu");

        private _isLighter = { getNumber (configFile >> "CfgMagazines" >> _this >> "cigs_isLighter") == 1 };
        private _isPack    = { getNumber (configFile >> "CfgMagazines" >> _this >> "cigs_isPack") == 1 };

        // ---------------------------------------------------------------- setup
        private _saved = [
            goggles _unit, hmd _unit, headgear _unit,
            magazinesAmmoFull _unit select { (_x select 0) call _isLighter || { (_x select 0) call _isPack } } apply { [_x select 0, _x select 1] },
            missionNamespace getVariable ["cigs_core_set_effect_combustion_chance", 0]
        ];
        missionNamespace setVariable ["cigs_core_set_effect_combustion_chance", 0];
        private _addedUniform = false;
        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam"; _addedUniform = true };
        removeHeadgear _unit;

        private _ammo = {
            params ["_class"];
            private _n = 0;
            { if ((_x select 0) isEqualTo _class) then { _n = _n + (_x select 1) } } forEach magazinesAmmoFull _unit;
            _n
        };
        private _sources = { [_unit, false] call cigs_core_fnc_getLightSources };
        private _kinds = { (call _sources) apply { [_x select 0, _x select 1] } };

        private _stop = {
            private _data = _unit getVariable "cigs_loopData";
            if (!isNil "_data") then { [_unit, _data, true, true] call cigs_core_fnc_loopStop };
            _unit setVariable ["cigs_isConsuming", false, true];
            _unit setVariable ["cigs_loopData", nil];
        };
        private _reset = {
            call _stop;
            removeGoggles _unit;
            if (hmd _unit isNotEqualTo "") then { _unit unlinkItem hmd _unit };
            { if (_x call _isLighter || { _x call _isPack }) then { _unit removeMagazine _x } } forEach magazines _unit;
            { if (_x find "cigs_morley_cig" == 0) then { _unit removeItem _x } } forEach items _unit;
            _unit setVariable ["cigs_core_lightSources", nil];
        };
        private _waitLit = {
            [{ _unit getVariable ["cigs_isConsuming", false] isEqualTo "SMOKE" }, 10] call autotest_fnc_waitFor
        };

        // ---------------------------------------------------------------- nothing to light it with
        call _reset;
        _unit addGoggles _cig;
        ["nothing: no sources", call _sources, []] call autotest_fnc_checkEqual;
        _unit setVariable ["cigs_core_lightSources", nil];
        ["nothing: no action", [_unit] call cigs_core_fnc_canLightOwn, false] call autotest_fnc_checkEqual;

        // ---------------------------------------------------------------- two of the same matches: one entry, no children
        _unit addMagazine "cigs_matches_standard";
        _unit addMagazine "cigs_matches_standard";
        ["same matches twice: one entry", call _kinds, [["LIGHTER", "cigs_matches_standard"]]] call autotest_fnc_checkEqual;
        ["same matches twice: action", [_unit] call cigs_core_fnc_canLightOwn, true] call autotest_fnc_checkEqual;
        if (_hasAce) then {
            ["one source: no children", count ([_unit] call cigs_core_fnc_action_light_children), 0] call autotest_fnc_checkEqual;
        };

        // ---------------------------------------------------------------- three kinds: three entries, three children
        _unit addMagazine "cigs_matches_storm";
        _unit addMagazine "cigs_lighter_zippo";
        private _classes = (call _kinds) apply { _x select 1 };
        ["three kinds: three entries", count _classes, 3] call autotest_fnc_checkEqual;
        ["three kinds: each once", _classes arrayIntersect _classes isEqualTo _classes && { "cigs_matches_standard" in _classes } && { "cigs_matches_storm" in _classes } && { "cigs_lighter_zippo" in _classes }, true] call autotest_fnc_checkEqual;
        if (_hasAce) then {
            ["three kinds: three children", count ([_unit] call cigs_core_fnc_action_light_children), 3] call autotest_fnc_checkEqual;
        };

        // ---------------------------------------------------------------- light with the chosen one: only its ammo goes down
        private _before = ["cigs_matches_storm", "cigs_matches_standard", "cigs_lighter_zippo"] apply { [_x] call _ammo };
        private _chosen = (call _sources) select ((call _sources) findIf { (_x select 1) isEqualTo "cigs_matches_storm" });
        [_unit, _chosen] call cigs_core_fnc_lightWith;
        ["chosen: lit", call _waitLit] call autotest_fnc_check;
        private _after = ["cigs_matches_storm", "cigs_matches_standard", "cigs_lighter_zippo"] apply { [_x] call _ammo };
        ["chosen: one hunting match used, the others untouched", _after, [(_before select 0) - 1, _before select 1, _before select 2]] call autotest_fnc_checkEqual;

        // ---------------------------------------------------------------- while smoking: no "Light up" - chain lighting is only in the CBA context menu (#547)
        _unit addMagazine _pack;
        ["smoking with a pack: no light up action", [_unit] call cigs_core_fnc_canLightOwn, false] call autotest_fnc_checkEqual;
        ["smoking with a pack: can chain light (context menu)", [_unit] call cigs_core_fnc_canChainLight, true] call autotest_fnc_checkEqual;
        if (_hasAce) then {
            ["smoking: no children", count ([_unit] call cigs_core_fnc_action_light_children), 0] call autotest_fnc_checkEqual;
        };
        ["smoking: can't take and light", [_unit, _pack] call cigs_core_fnc_canTakeAndLight, false] call autotest_fnc_checkEqual;

        // ---------------------------------------------------------------- the automatic choice: the first source
        call _reset;
        _unit addGoggles _cig;
        _unit addMagazine "cigs_lighter_zippo";
        _unit addMagazine "cigs_matches_standard";
        private _first = (call _sources) select 0 select 1;
        _before = [_first] call _ammo;
        [_unit] call cigs_core_fnc_lightOwn;
        ["auto: lit", call _waitLit] call autotest_fnc_check;
        ["auto: the first source was used", [_first] call _ammo, _before - 1] call autotest_fnc_checkEqual;

        // ---------------------------------------------------------------- take from a pack and light it
        call _reset;
        _unit addMagazine _pack;
        ["pack, no lighter: can't take and light", [_unit, _pack] call cigs_core_fnc_canTakeAndLight, false] call autotest_fnc_checkEqual;
        _unit addMagazine "cigs_matches_standard";
        _unit setVariable ["cigs_core_lightSources", nil];
        ["pack and matches: can take and light", [_unit, _pack] call cigs_core_fnc_canTakeAndLight, true] call autotest_fnc_checkEqual;
        _unit addGoggles _cig;
        ["already wearing one: can't take and light", [_unit, _pack] call cigs_core_fnc_canTakeAndLight, false] call autotest_fnc_checkEqual;
        removeGoggles _unit;
        private _packBefore = [_pack] call _ammo;
        [_unit, _pack] call cigs_core_fnc_takeFromPack;     // what "Light it up" does
        [_unit] call cigs_core_fnc_lightOwn;
        ["take and light: lit", call _waitLit] call autotest_fnc_check;
        ["take and light: from the pack", [_pack] call _ammo, _packBefore - 1] call autotest_fnc_checkEqual;
        ["take and light: in the facewear slot", goggles _unit find "cigs_morley_cig" == 0, true] call autotest_fnc_checkEqual;

        // ---------------------------------------------------------------- a fire within reach
        call _reset;
        _unit addGoggles _cig;
        private _fire = createVehicle ["FirePlace_burning_F", _unit getPos [1.5, getDir _unit], [], 0, "CAN_COLLIDE"];
        [{ inflamed _fire }, 5] call autotest_fnc_waitFor;
        private _fireIndex = (call _sources) findIf { (_x select 0) isEqualTo "FIRE" };
        ["fire 1.5 m away: a source", _fireIndex > -1] call autotest_fnc_check;
        if (_fireIndex > -1) then {
            ["fire: it's that fire", (call _sources) select _fireIndex select 1, _fire] call autotest_fnc_checkEqual;
            [_unit] call cigs_core_fnc_lightOwn;   // the only source - the click lights it at the fire
            ["fire: lit", call _waitLit] call autotest_fnc_check;
        };
        call _stop;
        _fire setPosATL (getPosATL _unit vectorAdd [10, 0, 0]);
        ["fire 10 m away: no source", (call _kinds) findIf { (_x select 0) isEqualTo "FIRE" }, -1] call autotest_fnc_checkEqual;
        deleteVehicle _fire;

        // ---------------------------------------------------------------- a burning body within reach (ACE Fire) - not your own
        if (isClass (configFile >> "CfgPatches" >> "ace_fire")) then {
            private _body = createAgent ["B_Soldier_F", _unit getPos [1.5, getDir _unit], [], 0, "CAN_COLLIDE"];
            _body setVariable ["ace_fire_intensity", 1];
            private _bodyIndex = (call _sources) findIf { (_x select 0) isEqualTo "FIRE" };
            ["burning body 1.5 m away: a source", _bodyIndex > -1] call autotest_fnc_check;
            if (_bodyIndex > -1) then {
                private _entry = (call _sources) select _bodyIndex;
                ["burning body: it's that body, labelled as one", [_entry select 1, _entry select 2], [_body, localize "STR_cigs_core_light_on_body"]] call autotest_fnc_checkEqual;
            };
            _body setVariable ["ace_fire_intensity", 0];
            ["body no longer burning: no source", (call _kinds) findIf { (_x select 0) isEqualTo "FIRE" }, -1] call autotest_fnc_checkEqual;
            deleteVehicle _body;

            // only the variable, for one check - no ACE burn loop starts from it
            _unit setVariable ["ace_fire_intensity", 1];
            ["your own burning body: no source", (call _kinds) findIf { (_x select 0) isEqualTo "FIRE" }, -1] call autotest_fnc_checkEqual;
            _unit setVariable ["ace_fire_intensity", nil];
        } else {
            ["burning body: ACE Fire not loaded, skipped"] call autotest_fnc_log;
        };

        // ---------------------------------------------------------------- someone else's cigarette: lighters only, the chosen one
        call _reset;
        _unit addMagazine "cigs_matches_standard";
        _unit addMagazine "cigs_matches_storm";
        _unit addMagazine "cigs_lighter_zippo";
        _fire = createVehicle ["FirePlace_burning_F", _unit getPos [1.5, getDir _unit + 90], [], 0, "CAN_COLLIDE"];
        [{ inflamed _fire }, 5] call autotest_fnc_waitFor;
        private _other = createAgent ["B_Soldier_F", _unit getPos [1, getDir _unit], [], 0, "CAN_COLLIDE"];
        removeHeadgear _other;
        removeGoggles _other;
        _other setVariable ["cigs_isConsuming", false, true];
        _other addGoggles _cig;
        ["their: can start smoking", [_other] call cigs_core_fnc_canStartSmoking, true] call autotest_fnc_checkEqual;
        ["their: own sources include the fire", (call _kinds) findIf { (_x select 0) isEqualTo "FIRE" } > -1] call autotest_fnc_check;
        if (_hasAce) then {
            ["their: three children, lighters only (no fire)", count ([_other, _unit] call cigs_core_fnc_action_light_their_children), 3] call autotest_fnc_checkEqual;
        };
        _before = ["cigs_matches_storm", "cigs_matches_standard", "cigs_lighter_zippo"] apply { [_x] call _ammo };
        [_other, _unit, "cigs_matches_storm"] call cigs_core_fnc_start_cig_their;
        private _otherLit = [{ _other getVariable ["cigs_isConsuming", false] isEqualTo "SMOKE" }, 10] call autotest_fnc_waitFor;
        ["their: lit", _otherLit] call autotest_fnc_check;
        _after = ["cigs_matches_storm", "cigs_matches_standard", "cigs_lighter_zippo"] apply { [_x] call _ammo };
        ["their: one hunting match used, the others untouched", _after, [(_before select 0) - 1, _before select 1, _before select 2]] call autotest_fnc_checkEqual;

        private _otherData = _other getVariable "cigs_loopData";
        if (!isNil "_otherData") then { [_other, _otherData, true, true] call cigs_core_fnc_loopStop };
        deleteVehicle _other;
        deleteVehicle _fire;
        _unit removeMagazines "cigs_matches_standard";
        _unit setVariable ["cigs_core_lightSources", nil];
        if (_hasAce) then {
            ["their: two kinds left, two children", count ([objNull, _unit] call cigs_core_fnc_action_light_their_children), 2] call autotest_fnc_checkEqual;
            _unit removeMagazines "cigs_matches_storm";
            _unit setVariable ["cigs_core_lightSources", nil];
            ["their: one lighter, no children", count ([objNull, _unit] call cigs_core_fnc_action_light_their_children), 0] call autotest_fnc_checkEqual;
        };

        // ---------------------------------------------------------------- someone else's cigarette, with yours (the cigarette kiss)
        call _reset;
        _unit addMagazine "cigs_lighter_zippo";
        _unit addGoggles _cig;
        [_unit] call cigs_core_fnc_smoking_start;
        ["kiss: player smoking", call _waitLit] call autotest_fnc_check;
        _other = createAgent ["B_Soldier_F", _unit getPos [1, getDir _unit], [], 0, "CAN_COLLIDE"];
        removeHeadgear _other;
        removeGoggles _other;
        _other setVariable ["cigs_isConsuming", false, true];
        _other addGoggles _cig;
        ["kiss: lighter and cigarette: action", [_other, _unit] call cigs_core_fnc_canLightTheirs, true] call autotest_fnc_checkEqual;
        if (_hasAce) then {
            ["kiss: lighter and cigarette: two children", count ([_other, _unit] call cigs_core_fnc_action_light_their_children), 2] call autotest_fnc_checkEqual;
        };
        _unit removeMagazines "cigs_lighter_zippo";
        _unit setVariable ["cigs_core_lightSources", nil];
        ["kiss: no lighter, smoking: action", [_other, _unit] call cigs_core_fnc_canLightTheirs, true] call autotest_fnc_checkEqual;
        if (_hasAce) then {
            ["kiss: only the cigarette: no children", count ([_other, _unit] call cigs_core_fnc_action_light_their_children), 0] call autotest_fnc_checkEqual;
        };
        [_other, _unit] call cigs_core_fnc_lightTheirs;     // the click: no lighter, so the cigarette
        _otherLit = [{ _other getVariable ["cigs_isConsuming", false] isEqualTo "SMOKE" }, 10] call autotest_fnc_waitFor;
        ["kiss: their cigarette lit", _otherLit] call autotest_fnc_check;
        ["kiss: still smoking yours", _unit getVariable ["cigs_isConsuming", false], "SMOKE"] call autotest_fnc_checkEqual;

        _otherData = _other getVariable "cigs_loopData";
        if (!isNil "_otherData") then { [_other, _otherData, true, true] call cigs_core_fnc_loopStop };
        _other setVariable ["cigs_isConsuming", false, true];
        _other setVariable ["cigs_loopData", nil];
        removeGoggles _other;
        _other addGoggles _cig;
        call _stop;
        ["kiss: no lighter, not smoking: no action", [_other, _unit] call cigs_core_fnc_canLightTheirs, false] call autotest_fnc_checkEqual;
        deleteVehicle _other;

        // ---------------------------------------------------------------- restore - after the burn check lightFromSource scheduled (2-4 s)
        uiSleep 5;
        call _reset;
        missionNamespace setVariable ["cigs_core_set_effect_combustion_chance", _saved select 4];
        { _unit addMagazine _x } forEach (_saved select 3);
        if ((_saved select 0) isNotEqualTo "") then { _unit addGoggles (_saved select 0) };
        if ((_saved select 1) isNotEqualTo "") then { _unit linkItem (_saved select 1) };
        if ((_saved select 2) isNotEqualTo "") then { _unit addHeadgear (_saved select 2) };
        if (_addedUniform) then { removeUniform _unit };
    }, 90]
]
