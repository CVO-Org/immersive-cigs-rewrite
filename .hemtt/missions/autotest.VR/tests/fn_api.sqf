/*
* Author: Zorn
* The public scripting API (cigs_api_fnc_*, docs\api.md): every function compiled, the state queries, and
* makeUnitSmoke (#162) on AI, the player and every pack - explicit pack, "SIDE", both slots taken, no room for the pack,
* a cigarette already in the slot, the refusals, Dynamic AI Smoking. #515: getLightSources/lightWith (lighter,
* another unit's cigarette, chain lighting), the events cigs_api_litFrom, lighterUsed and respectPaid next to their
* deprecated spellings, eatCig, adding to and removing from Dynamic AI Smoking. Spawned AI are deleted, the player's
* gear is restored. About 100 seconds (every pack: one AI unit each, 1 s apart).
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["api"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define PACK    "cigs_morley_cigpack"
#define LIGHTER "cigs_matches_standard"
#define COVERED "H_PilotHelmetFighter_B"

[
    ["Config: the addon and every function, the helpers of this suite", {
        params ["_ctx"];

        // A bare civilian next to the player: no facewear, NVG, headgear, packs or lighters
        _ctx set ["spawnAI", {
            private _group = createGroup [civilian, true];
            private _ai = _group createUnit ["C_man_1", getPosATL player vectorAdd [4 + random 4, 4 + random 4, 0], [], 0, "CAN_COLLIDE"];
            _ai setBehaviour "SAFE";
            // Civilians get their random facewear a moment after they are created: wait for it, or it replaces the
            // cigarette between lighting up and the loop's start (first runs: goggles '' and a script error in loopStart)
            sleep 1;
            removeGoggles _ai;
            removeHeadgear _ai;
            if (hmd _ai isNotEqualTo "") then { _ai unlinkItem hmd _ai };
            if (uniform _ai isEqualTo "") then { _ai forceAddUniform "U_C_Poloshirt_blue" };
            { _ai removeMagazines _x } forEach (magazines _ai arrayIntersect magazines _ai);
            _ai
        }];

        // Stops the consuming at once, as the loop would at its end (skip the animation, the item vanishes)
        _ctx set ["stop", {
            params ["_unit"];
            private _data = _unit getVariable "cigs_loopData";
            if (!isNil "_data") then { [_unit, _data, true, true] call cigs_core_fnc_loopStop };
            _unit setVariable ["cigs_isConsuming", false, true];
        }];

        ["CfgPatches cigs_api", isClass (configFile >> "CfgPatches" >> "cigs_api")] call autotest_fnc_check;
        private _missing = [];
        {
            {
                {
                    private _fnc = format ["cigs_api_fnc_%1", configName _x];
                    if !(missionNamespace getVariable [_fnc, 0] isEqualType {}) then { _missing pushBack _fnc };
                } forEach configProperties [_x, "isClass _x"];
            } forEach configProperties [_x, "isClass _x"];
        } forEach [configFile >> "CfgFunctions" >> "cigs_api"];
        ["every function compiled", _missing, []] call autotest_fnc_checkEqual;
        ["zen: the server function is gone", isNil "cigs_zen_fnc_makeUnitSmoke_server"] call autotest_fnc_check;
    }],

    ["State queries on a bare AI unit", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _ai = call _spawnAI;

        ["isConsuming: false", [_ai] call cigs_api_fnc_isConsuming, false] call autotest_fnc_checkEqual;
        ["getLoopData: empty", [_ai] call cigs_api_fnc_getLoopData, createHashMap] call autotest_fnc_checkEqual;
        ["hasLighter: false", [_ai] call cigs_api_fnc_hasLighter, false] call autotest_fnc_checkEqual;
        ["getLighter: empty", [_ai] call cigs_api_fnc_getLighter, ""] call autotest_fnc_checkEqual;
        ["canTakeFromPack: false", [_ai] call cigs_api_fnc_canTakeFromPack, false] call autotest_fnc_checkEqual;
        ["canSmoke: false, nothing to smoke", [_ai] call cigs_api_fnc_canSmoke, false] call autotest_fnc_checkEqual;

        _ai addMagazine LIGHTER;
        _ai addMagazine PACK;
        ["hasLighter: true", [_ai] call cigs_api_fnc_hasLighter, true] call autotest_fnc_checkEqual;
        ["getLighter: the matches", [_ai] call cigs_api_fnc_getLighter, LIGHTER] call autotest_fnc_checkEqual;
        ["canTakeFromPack: true", [_ai] call cigs_api_fnc_canTakeFromPack, true] call autotest_fnc_checkEqual;
        ["canSmoke: true with a pack", [_ai] call cigs_api_fnc_canSmoke, true] call autotest_fnc_checkEqual;

        _ai addHeadgear COVERED;
        ["canSmoke: false under a covering helmet", [_ai] call cigs_api_fnc_canSmoke, false] call autotest_fnc_checkEqual;
        removeHeadgear _ai;

        _ai removeMagazines PACK;
        _ai addGoggles "cigs_morley_cig0";
        ["canSmoke: true with a cigarette in the slot, no pack", [_ai] call cigs_api_fnc_canSmoke, true] call autotest_fnc_checkEqual;
        ["canSmoke: null", [objNull] call cigs_api_fnc_canSmoke, false] call autotest_fnc_checkEqual;
        ["hasLighter: null", [objNull] call cigs_api_fnc_hasLighter, false] call autotest_fnc_checkEqual;

        deleteVehicle _ai;
    }],

    ["makeUnitSmoke: AI with a pack and matches", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _ai = call _spawnAI;

        private _ret = [_ai, PACK, LIGHTER] call cigs_api_fnc_makeUnitSmoke;
        ["returns true", _ret, true] call autotest_fnc_checkEqual;
        ["isConsuming: SMOKE", [_ai] call cigs_api_fnc_isConsuming, "SMOKE"] call autotest_fnc_checkEqual;
        ["a Morley in the facewear slot", goggles _ai find "cigs_morley_cig" == 0, goggles _ai] call autotest_fnc_check;
        ["the pack is in the inventory", PACK in magazines _ai, magazines _ai] call autotest_fnc_check;
        ["the matches are in the inventory", [_ai] call cigs_api_fnc_getLighter, LIGHTER] call autotest_fnc_checkEqual;
        private _data = [_ai] call cigs_api_fnc_getLoopData;
        ["getLoopData: consumeType SMOKE", _data getOrDefault ["consumeType", ""], "SMOKE"] call autotest_fnc_checkEqual;
        ["getLoopData: itemType GOGGLES", _data getOrDefault ["itemType", ""], "GOGGLES"] call autotest_fnc_checkEqual;
        ["canSmoke: false while smoking", [_ai] call cigs_api_fnc_canSmoke, false] call autotest_fnc_checkEqual;

        ["refused while smoking", [_ai, PACK] call cigs_api_fnc_makeUnitSmoke, false] call autotest_fnc_checkEqual;

        [_ai] call _stop;
        ["isConsuming: false after stop", [_ai] call cigs_api_fnc_isConsuming, false] call autotest_fnc_checkEqual;
        deleteVehicle _ai;
    }],

    ["makeUnitSmoke: both slots taken - the item goes back after smoking", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _ai = call _spawnAI;
        _ai addGoggles "G_Shades_Black";
        _ai linkItem "NVGoggles";

        private _ret = [_ai, PACK, "", "HMD"] call cigs_api_fnc_makeUnitSmoke;
        ["returns true", _ret, true] call autotest_fnc_checkEqual;
        ["facewear untouched", goggles _ai, "G_Shades_Black"] call autotest_fnc_checkEqual;
        ["a Morley in the NVG slot", hmd _ai find "cigs_morley_cig" == 0, hmd _ai] call autotest_fnc_check;
        ["the NVG are in the inventory", "NVGoggles" in items _ai, items _ai] call autotest_fnc_check;

        [_ai] call _stop;
        ["the NVG are back in the slot", hmd _ai, "NVGoggles"] call autotest_fnc_checkEqual;
        ["and not in the inventory too", "NVGoggles" in items _ai, false] call autotest_fnc_checkEqual;
        deleteVehicle _ai;
    }],

    ["makeUnitSmoke: no room for the pack - the cigarette goes straight into the slot", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _ai = call _spawnAI;
        removeUniform _ai;
        removeVest _ai;
        removeBackpack _ai;
        ["no room for a pack", _ai canAdd PACK, false] call autotest_fnc_checkEqual;

        private _ret = [_ai, PACK] call cigs_api_fnc_makeUnitSmoke;
        ["returns true", _ret, true] call autotest_fnc_checkEqual;
        ["isConsuming: SMOKE", [_ai] call cigs_api_fnc_isConsuming, "SMOKE"] call autotest_fnc_checkEqual;
        ["a Morley in the facewear slot", goggles _ai find "cigs_morley_cig" == 0, goggles _ai] call autotest_fnc_check;
        ["no pack", [_ai] call cigs_api_fnc_canTakeFromPack, false] call autotest_fnc_checkEqual;

        [_ai] call _stop;
        deleteVehicle _ai;
    }],

    ["makeUnitSmoke: a cigarette already in the slot is lit, no new one taken", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _ai = call _spawnAI;
        _ai addGoggles "cigs_morley_cig0";

        private _ret = [_ai, "cigs_kosmos_cigpack"] call cigs_api_fnc_makeUnitSmoke;
        ["returns true", _ret, true] call autotest_fnc_checkEqual;
        ["still the Morley in the slot", goggles _ai find "cigs_morley_cig" == 0, goggles _ai] call autotest_fnc_check;
        ["the pack is not added", "cigs_kosmos_cigpack" in magazines _ai, false] call autotest_fnc_checkEqual;

        [_ai] call _stop;
        deleteVehicle _ai;
    }],

    ["makeUnitSmoke: refusals", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _ai = call _spawnAI;

        ["null unit", [objNull, PACK] call cigs_api_fnc_makeUnitSmoke, false] call autotest_fnc_checkEqual;
        ["unknown pack", [_ai, "cigs_does_not_exist"] call cigs_api_fnc_makeUnitSmoke, false] call autotest_fnc_checkEqual;
        ["not a pack", [_ai, LIGHTER] call cigs_api_fnc_makeUnitSmoke, false] call autotest_fnc_checkEqual;
        private _box = "Land_PaperBox_closed_F" createVehicleLocal (getPosATL player vectorAdd [10, 0, 0]);
        ["not a man", [_box, PACK] call cigs_api_fnc_makeUnitSmoke, false] call autotest_fnc_checkEqual;
        deleteVehicle _box;

        _ai addHeadgear COVERED;
        ["mouth covered", [_ai, PACK] call cigs_api_fnc_makeUnitSmoke, false] call autotest_fnc_checkEqual;
        ["nothing added under the helmet", magazines _ai, []] call autotest_fnc_checkEqual;
        removeHeadgear _ai;

        _ai setDamage 1;
        ["dead", [_ai, PACK] call cigs_api_fnc_makeUnitSmoke, false] call autotest_fnc_checkEqual;
        deleteVehicle _ai;
    }],

    ["makeUnitSmoke: SIDE, RANDOM and Dynamic AI Smoking", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _ai = call _spawnAI;
        private _ret = [_ai, "SIDE", "RANDOM", "RANDOM", true] call cigs_api_fnc_makeUnitSmoke;
        ["SIDE: returns true (on the server it runs at once)", _ret, true] call autotest_fnc_checkEqual;
        ["SIDE: consuming", [_ai] call cigs_api_fnc_isConsuming in ["SMOKE", "SUCK"], [_ai] call cigs_api_fnc_isConsuming] call autotest_fnc_check;
        ["RANDOM lighter: has one", [_ai] call cigs_api_fnc_hasLighter, true] call autotest_fnc_checkEqual;
        private _added = [{ _ai in cigs_ai_dynamicSmoking_units }, 5] call autotest_fnc_waitFor;
        ["added to Dynamic AI Smoking", _added] call autotest_fnc_check;
        [_ai] call _stop;
        deleteVehicle _ai;

        _ai = call _spawnAI;
        _ret = [_ai, "RANDOM"] call cigs_api_fnc_makeUnitSmoke;
        ["RANDOM pack: returns true", _ret, true] call autotest_fnc_checkEqual;
        ["RANDOM pack: consuming", [_ai] call cigs_api_fnc_isConsuming in ["SMOKE", "SUCK"], [_ai] call cigs_api_fnc_isConsuming] call autotest_fnc_check;
        ["not added to Dynamic AI Smoking by default", _ai in cigs_ai_dynamicSmoking_units, false] call autotest_fnc_checkEqual;
        [_ai] call _stop;
        deleteVehicle _ai;
    }],

    ["makeUnitSmoke: the player", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        if (!hasInterface) exitWith { ["needs a player"] call autotest_fnc_skip };
        waitUntil { !isNull player && { time > 1 } };

        private _unit = player;
        private _loadout = getUnitLoadout _unit;
        [_unit] call _stop;
        removeGoggles _unit;
        removeHeadgear _unit;
        if (hmd _unit isNotEqualTo "") then { _unit unlinkItem hmd _unit };
        if (uniform _unit isEqualTo "") then { _unit forceAddUniform "U_B_CombatUniform_mcam" };

        private _ret = [_unit, PACK, LIGHTER] call cigs_api_fnc_makeUnitSmoke;
        ["returns true", _ret, true] call autotest_fnc_checkEqual;
        ["isConsuming: SMOKE", [_unit] call cigs_api_fnc_isConsuming, "SMOKE"] call autotest_fnc_checkEqual;
        ["a Morley in the facewear slot", goggles _unit find "cigs_morley_cig" == 0, goggles _unit] call autotest_fnc_check;
        ["getLoopData: consumeType SMOKE", ([_unit] call cigs_api_fnc_getLoopData) getOrDefault ["consumeType", ""], "SMOKE"] call autotest_fnc_checkEqual;

        [_unit] call _stop;
        ["isConsuming: false after stop", [_unit] call cigs_api_fnc_isConsuming, false] call autotest_fnc_checkEqual;
        _unit setUnitLoadout _loadout;
    }],

    ["getLightSources and lightWith: a lighter, refusals", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _ai = call _spawnAI;

        ["nothing to light: no sources", [_ai] call cigs_api_fnc_getLightSources, []] call autotest_fnc_checkEqual;
        _ai addGoggles "cigs_morley_cig0";
        ["a cigarette, no lighter: no sources", [_ai] call cigs_api_fnc_getLightSources, []] call autotest_fnc_checkEqual;
        _ai addMagazine LIGHTER;
        private _sources = [_ai] call cigs_api_fnc_getLightSources;
        ["one source: the matches", _sources apply { _x select [0, 2] }, [["LIGHTER", LIGHTER]]] call autotest_fnc_checkEqual;

        ["refused: a lighter it doesn't carry", [_ai, ["LIGHTER", "cigs_zippo"]] call cigs_api_fnc_lightWith, false] call autotest_fnc_checkEqual;
        ["refused: unknown kind", [_ai, ["MAGIC", ""]] call cigs_api_fnc_lightWith, false] call autotest_fnc_checkEqual;
        ["refused: null", [objNull, _sources select 0] call cigs_api_fnc_lightWith, false] call autotest_fnc_checkEqual;

        private _events = [];
        private _ids = ["cigs_api_lighterUsed", "cigs_api_useLighter", "cigs_api_litFrom"] apply {
            [_x, [_x, { _thisArgs pushBack [_thisType, _this select 3] }, _events] call CBA_fnc_addEventHandlerArgs]
        };
        ["lightWith the matches: true", [_ai, _sources select 0] call cigs_api_fnc_lightWith, true] call autotest_fnc_checkEqual;
        ["isConsuming: SMOKE", [_ai] call cigs_api_fnc_isConsuming, "SMOKE"] call autotest_fnc_checkEqual;
        { _x call CBA_fnc_removeEventHandler } forEach _ids;
        ["lighterUsed NORMAL, useLighter NORMAL, no litFrom", _events, [["cigs_api_lighterUsed", "NORMAL"], ["cigs_api_useLighter", "NORMAL"]]] call autotest_fnc_checkEqual;

        ["while smoking, no pack: no sources", [_ai] call cigs_api_fnc_getLightSources, []] call autotest_fnc_checkEqual;
        ["refused while smoking", [_ai, ["LIGHTER", LIGHTER]] call cigs_api_fnc_lightWith, false] call autotest_fnc_checkEqual;

        [_ai] call _stop;
        deleteVehicle _ai;
    }],

    ["lightWith: from another unit's cigarette, chain lighting - cigs_api_litFrom", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _smoker = call _spawnAI;
        private _ai = call _spawnAI;
        [_smoker, PACK] call cigs_api_fnc_makeUnitSmoke;
        _ai setPosATL (getPosATL _smoker vectorAdd [1, 0, 0]);
        _ai addGoggles "cigs_morley_cig0";

        private _sources = [_ai] call cigs_api_fnc_getLightSources;
        ["a CIGARETTE source: the smoker", _sources apply { _x select [0, 2] }, [["CIGARETTE", _smoker]]] call autotest_fnc_checkEqual;

        private _events = [];
        private _id = ["cigs_api_litFrom", { _thisArgs pushBack +_this }, _events] call CBA_fnc_addEventHandlerArgs;
        ["lightWith the cigarette: true", [_ai, _sources select 0] call cigs_api_fnc_lightWith, true] call autotest_fnc_checkEqual;
        ["litFrom CIGARETTE", _events, [[_ai, _smoker, "CIGARETTE"]]] call autotest_fnc_checkEqual;

        // Chain lighting: a pack gives it the next one
        ["smoking, no next cigarette: no sources", [_ai] call cigs_api_fnc_getLightSources, []] call autotest_fnc_checkEqual;
        _ai addMagazine PACK;
        _sources = [_ai] call cigs_api_fnc_getLightSources;
        ["smoking with a pack: only CHAIN", _sources apply { _x select [0, 2] }, [["CHAIN", _ai]]] call autotest_fnc_checkEqual;
        _events resize 0;
        ["lightWith CHAIN: true", [_ai, _sources select 0] call cigs_api_fnc_lightWith, true] call autotest_fnc_checkEqual;
        ["litFrom CHAIN", _events, [[_ai, _ai, "CHAIN"]]] call autotest_fnc_checkEqual;
        ["smoking the new one, from the pack", goggles _ai, ([_ai] call cigs_api_fnc_getLoopData) getOrDefault ["itemClass", "-"]] call autotest_fnc_checkEqual;
        [_ai] call _stop;
        ["CHAIN refused when not smoking", [_ai, ["CHAIN", _ai]] call cigs_api_fnc_lightWith, false] call autotest_fnc_checkEqual;
        ["cigs_api_litFrom", _id] call CBA_fnc_removeEventHandler;

        [_smoker] call _stop;
        deleteVehicle _ai;
        deleteVehicle _smoker;
    }],

    ["Lit by someone else's lighter: RECEIVING and the deprecated RECIEVING", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _giver = call _spawnAI;
        private _ai = call _spawnAI;
        _giver addMagazine LIGHTER;
        _ai addMagazine LIGHTER;        // useLighter only reports RECEIVING when the receiver carries a lighter itself
        _ai addGoggles "cigs_morley_cig0";

        private _events = [];
        private _ids = ["cigs_api_lighterUsed", "cigs_api_useLighter", "cigs_api_litFrom"] apply {
            [_x, [_x, { _thisArgs pushBack ([_thisType] + _this) }, _events] call CBA_fnc_addEventHandlerArgs]
        };
        [_ai, _giver] call cigs_core_fnc_start_cig_their;
        private _lit = [{ [_ai] call cigs_api_fnc_isConsuming isEqualTo "SMOKE" }, 5] call autotest_fnc_waitFor;
        { _x call CBA_fnc_removeEventHandler } forEach _ids;
        ["the receiver smokes", _lit] call autotest_fnc_check;

        private _of = { params ["_name", "_unit"]; _events select { _x select 0 == _name && { _x select 1 isEqualTo _unit } } };
        ["giver: lighterUsed GIVING", (["cigs_api_lighterUsed", _giver] call _of) apply { _x select 4 }, ["GIVING"]] call autotest_fnc_checkEqual;
        ["receiver: lighterUsed RECEIVING", (["cigs_api_lighterUsed", _ai] call _of) apply { _x select 4 }, ["RECEIVING"]] call autotest_fnc_checkEqual;
        ["receiver: useLighter RECIEVING (deprecated)", (["cigs_api_useLighter", _ai] call _of) apply { _x select 4 }, ["RECIEVING"]] call autotest_fnc_checkEqual;
        ["receiver: litFrom LIGHTER by the giver", (["cigs_api_litFrom", _ai] call _of) apply { _x select [2, 2] }, [[_giver, "LIGHTER"]]] call autotest_fnc_checkEqual;
        ["the receiver's matches aren't used up", (magazinesAmmo _ai select { _x select 0 == LIGHTER }) isNotEqualTo [], true] call autotest_fnc_checkEqual;

        [_ai] call _stop;
        deleteVehicle _ai;
        deleteVehicle _giver;
    }],

    ["Pay respect: respectPaid and the deprecated respectPayed", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _ai = call _spawnAI;
        private _dead = call _spawnAI;
        private _dead2 = call _spawnAI;
        _dead setDamage 1;
        _dead2 setDamage 1;
        [_ai, PACK] call cigs_api_fnc_makeUnitSmoke;

        ["can pay respect", [_dead, _ai] call cigs_core_fnc_canPayRespect, true] call autotest_fnc_checkEqual;
        private _events = [];
        private _ids = ["cigs_api_respectPaid", "cigs_api_respectPayed"] apply {
            [_x, [_x, { _thisArgs pushBack ([_thisType] + _this) }, _events] call CBA_fnc_addEventHandlerArgs]
        };
        [_dead, _ai] call cigs_core_fnc_payRespect;
        { _x call CBA_fnc_removeEventHandler } forEach _ids;
        ["both events", _events, [["cigs_api_respectPaid", _ai, _dead], ["cigs_api_respectPayed", _ai, _dead]]] call autotest_fnc_checkEqual;
        ["cigs_respectPaid set", _dead getVariable ["cigs_respectPaid", false], true] call autotest_fnc_checkEqual;
        ["cigs_respectPayed set (deprecated)", _dead getVariable ["cigs_respectPayed", false], true] call autotest_fnc_checkEqual;

        [_ai, PACK] call cigs_api_fnc_makeUnitSmoke;
        ["not twice", [_dead, _ai] call cigs_core_fnc_canPayRespect, false] call autotest_fnc_checkEqual;
        ["another one: can", [_dead2, _ai] call cigs_core_fnc_canPayRespect, true] call autotest_fnc_checkEqual;
        _dead2 setVariable ["cigs_respectPayed", true, true];
        ["the old variable still blocks it", [_dead2, _ai] call cigs_core_fnc_canPayRespect, false] call autotest_fnc_checkEqual;

        [_ai] call _stop;
        { deleteVehicle _x } forEach [_ai, _dead, _dead2];
    }],

    ["eatCig: the burning cigarette, a lollipop, nothing", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _ai = call _spawnAI;

        ["nothing to eat: false", [_ai] call cigs_api_fnc_eatCig, false] call autotest_fnc_checkEqual;
        ["null: false", [objNull] call cigs_api_fnc_eatCig, false] call autotest_fnc_checkEqual;

        [_ai, PACK] call cigs_api_fnc_makeUnitSmoke;
        private _item = goggles _ai;
        private _events = [];
        private _id = ["cigs_api_eatCig", { _thisArgs pushBack +_this }, _events] call CBA_fnc_addEventHandlerArgs;
        ["eat the burning one: true", [_ai] call cigs_api_fnc_eatCig, true] call autotest_fnc_checkEqual;
        ["stopped at once", [_ai] call cigs_api_fnc_isConsuming, false] call autotest_fnc_checkEqual;
        ["the slot is empty", goggles _ai, ""] call autotest_fnc_checkEqual;
        ["cigs_api_eatCig", _events, [[_ai, _item, "GOGGLES"]]] call autotest_fnc_checkEqual;

        // Not the consumed one: an unlit cigarette in the NVG slot
        _ai linkItem "cigs_morley_cig0_nv";
        ["eat from HMD: true", [_ai, "HMD"] call cigs_api_fnc_eatCig, true] call autotest_fnc_checkEqual;
        ["the NVG slot is empty", hmd _ai, ""] call autotest_fnc_checkEqual;
        ["wrong slot: false", [_ai, "HMD"] call cigs_api_fnc_eatCig, false] call autotest_fnc_checkEqual;

        [_ai, "cigs_pops_poppack"] call cigs_api_fnc_makeUnitSmoke;
        ["sucking", [_ai] call cigs_api_fnc_isConsuming, "SUCK"] call autotest_fnc_checkEqual;
        ["eat the lollipop: true", [_ai] call cigs_api_fnc_eatCig, true] call autotest_fnc_checkEqual;
        ["no longer sucking", [_ai] call cigs_api_fnc_isConsuming, false] call autotest_fnc_checkEqual;
        ["cigs_api_eatCig", _id] call CBA_fnc_removeEventHandler;

        [_ai] call _stop;
        deleteVehicle _ai;
    }],

    ["Dynamic AI Smoking: add, remove, add again after smoking", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _ai = call _spawnAI;
        _ai addMagazine PACK;           // the cleanup drops units without a pack

        ["not in", [_ai] call cigs_api_fnc_isInDynamicSmoking, false] call autotest_fnc_checkEqual;
        ["add: true", [_ai] call cigs_api_fnc_addToDynamicSmoking, true] call autotest_fnc_checkEqual;
        private _in = [{ [_ai] call cigs_api_fnc_isInDynamicSmoking && { _ai in cigs_ai_dynamicSmoking_units } }, 5] call autotest_fnc_waitFor;
        ["in", _in] call autotest_fnc_check;
        [_ai] call cigs_api_fnc_addToDynamicSmoking;
        ["added once only", { _x isEqualTo _ai } count cigs_ai_dynamicSmoking_units, 1] call autotest_fnc_checkEqual;

        ["remove: true", [_ai] call cigs_api_fnc_removeFromDynamicSmoking, true] call autotest_fnc_checkEqual;
        private _out = [{ !([_ai] call cigs_api_fnc_isInDynamicSmoking) && { !(_ai in cigs_ai_dynamicSmoking_units) } }, 5] call autotest_fnc_waitFor;
        ["out", _out] call autotest_fnc_check;

        // Smoked outside the framework: loopStop sets its timer - it can still be added
        [_ai, PACK] call cigs_api_fnc_makeUnitSmoke;
        [_ai] call _stop;
        [_ai] call cigs_api_fnc_addToDynamicSmoking;
        _in = [{ [_ai] call cigs_api_fnc_isInDynamicSmoking && { _ai in cigs_ai_dynamicSmoking_units } }, 5] call autotest_fnc_waitFor;
        ["in again after smoking", _in] call autotest_fnc_check;
        [_ai] call cigs_api_fnc_removeFromDynamicSmoking;

        ["player: false", [player] call cigs_api_fnc_addToDynamicSmoking, false] call autotest_fnc_checkEqual;
        ["null: false", [objNull] call cigs_api_fnc_removeFromDynamicSmoking, false] call autotest_fnc_checkEqual;

        [_ai] call _stop;
        deleteVehicle _ai;
    }],

    ["makeUnitSmoke: every pack", {
        params ["_ctx"];
        private _spawnAI = _ctx get "spawnAI";
        private _stop = _ctx get "stop";
        private _failed = [];
        private _packs = ["PACKAGES"] call cigs_core_fnc_getAllItems;
        {
            private _ai = call _spawnAI;
            if !([_ai, _x] call cigs_api_fnc_makeUnitSmoke) then {
                _failed pushBack _x;
                [format ["%1: goggles '%2', hmd '%3', canStartSmoking %4, canStartSucking %5", _x, goggles _ai, hmd _ai,
                    _ai call cigs_core_fnc_canStartSmoking, _ai call cigs_core_fnc_canStartSucking]] call autotest_fnc_log;
            };
            [_ai] call _stop;
            deleteVehicle _ai;
        } forEach _packs;
        [format ["every pack starts (%1 packs)", count _packs], _failed, []] call autotest_fnc_checkEqual;
    }, 300]
]
