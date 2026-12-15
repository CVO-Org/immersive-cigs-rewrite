/*
* Author: Zorn
* Vending machine logic (#459): config, the server's setup of a machine, setSlots and the window textures, the buy flow
* (insert a coin, press a button, the pack in the tray, take it), a blocked tray spot, stock running out, a free
* machine, the hooks, the economy and change (#546), pack sources, the sign, the close-up view, and the model (both variants, the wall one against a
* wall): tray spots, windows, tags, ACE node and click-area positions. The pictures are in the vendingshots mission.
* The machines are deleted at the end; the player's gear is restored.
*
* Arguments:
* None
*
* Return Value:
* Tests <ARRAY>
*
* Example:
* [["vendingLogic"]] spawn autotest_fnc_runAll;
*
* Public: No
*/

#define COLUMNS 8
#define COIN "cigs_vending_coin"
#define COIN_CENTS 100            // the coin (1.00) in the credit, which counts whole cents (#546)
#define TEX(OBJ,COL) (toLower ((getObjectTextures OBJ) select ((getArray (configOf OBJ >> "hiddenSelections")) find format ["pack_%1", COL])))
#define PACK_TEX(PACK) (toLower (((PACK call cigs_vending_fnc_getPackInfo) param [1, ""]) select [1]))
#define HAS_COIN(UNIT) ((magazines UNIT) findIf { _x == COIN } >= 0)

[
    ["Config: functions, coin, settings, 3DEN attributes, sounds, pack info", {
        private _fncs = [];
        {
            { _fncs pushBack format ["cigs_vending_fnc_%1", configName _x] } forEach ("true" configClasses _x);
        } forEach ("true" configClasses (configFile >> "CfgFunctions" >> "cigs_vending"));
        ["every function compiled", _fncs select { !((missionNamespace getVariable [_x, 0]) isEqualType {}) }, []] call autotest_fnc_checkEqual;

        private _coin = configFile >> "CfgMagazines" >> COIN;
        ["coin exists, scope 2", getNumber (_coin >> "scope"), 2] call autotest_fnc_checkEqual;
        ["coin picture exists", fileExists getText (_coin >> "picture"), getText (_coin >> "picture")] call autotest_fnc_check;
        ["coin registered as payment item", isClass (configFile >> "cigs_vending" >> "payItems" >> COIN)] call autotest_fnc_check;
        ["coin: value 1, group cigs_vending_coin, a coin (#546)", [getNumber (configFile >> "cigs_vending" >> "payItems" >> COIN >> "value"), getText (configFile >> "cigs_vending" >> "payItems" >> COIN >> "group"), getText (configFile >> "cigs_vending" >> "payItems" >> COIN >> "kind")], [1, COIN, "coin"]] call autotest_fnc_checkEqual;
        ["CBA settings currency name and decimals (#546)", [missionNamespace getVariable ["cigs_vending_set_currency", "nil"], missionNamespace getVariable ["cigs_vending_set_currencyDecimals", "nil"]], ["", 2]] call autotest_fnc_checkEqual;
        ["CBA setting payment", missionNamespace getVariable ["cigs_vending_set_payment", "nil"], true] call autotest_fnc_checkEqual;
        ["CBA setting payment item", missionNamespace getVariable ["cigs_vending_set_payItem", "nil"], COIN] call autotest_fnc_checkEqual;

        private _cfg = configFile >> "CfgVehicles" >> "cigs_vending_machine_wall";
        {
            private _attr = _cfg >> "Attributes" >> _x;
            [format ["3DEN attribute %1", _x], isClass _attr] call autotest_fnc_check;
            private _control = getText (_attr >> "control");
            [format ["3DEN control %1 exists for %2", _control, _x], isClass (configFile >> "Cfg3DEN" >> "Attributes" >> _control)] call autotest_fnc_check;
        } forEach ["cigs_vending_packSource", "cigs_vending_customPacks", "cigs_vending_payment", "cigs_vending_payItem", "cigs_vending_price", "cigs_vending_stockStart", "cigs_vending_signText"];
        // sounds (#464): every entry a CfgSounds class with an existing file, heard 10-15 m around the machine
        private _volumes = createHashMap;
        {
            private _entry = _x;
            private _sounds = getArray (_cfg >> _entry);
            [format ["%1[] has sounds", _entry], count _sounds > 0, _sounds] call autotest_fnc_check;
            private _bad = [];
            {
                private _sound = getArray (configFile >> "CfgSounds" >> _x >> "sound");
                _sound params [["_file", ""], ["_volume", 0], ["_pitch", 0], ["_distance", 0]];
                if (!fileExists _file || { !(_volume isEqualType 0) } || { _volume <= 0 } || { _distance < 10 } || { _distance > 15 }) then { _bad pushBack [_x, _sound] };
                _volumes set [_entry, _volume];
            } forEach _sounds;
            [format ["%1[]: CfgSounds classes, files, distances", _entry], _bad, []] call autotest_fnc_checkEqual;
            [format ["%1[] plays nothing without a machine", _x], [objNull, _x] call cigs_vending_fnc_playSound, ""] call autotest_fnc_checkEqual;
        } forEach ["soundInsert", "soundButton", "soundDrop", "soundRefused", "soundKnock"];
        ["the coin is quieter than the drop", (_volumes getOrDefault ["soundInsert", 9]) < (_volumes getOrDefault ["soundDrop", 0]), _volumes] call autotest_fnc_check;
        ["Eden handlers: placed machines get a random look", isText (configFile >> "Cfg3DEN" >> "EventHandlers" >> "cigs_vending" >> "OnEditableEntityAdded")] call autotest_fnc_check;
        ["3DEN Price: default 0 (the price of each item, #546)", getText (_cfg >> "Attributes" >> "cigs_vending_price" >> "defaultValue"), "0"] call autotest_fnc_checkEqual;
        ["columns", getNumber (_cfg >> "cigs_vending_columns"), COLUMNS] call autotest_fnc_checkEqual;

        private _info = "cigs_matelot_cigpack" call cigs_vending_fnc_getPackInfo;
        ["pack info: object", _info param [0, ""], "cigs_matelot_packObject"] call autotest_fnc_checkEqual;
        ["pack info: texture exists", fileExists (_info param [1, ""]), _info] call autotest_fnc_check;
        ["pack info: brand name", _info param [2, ""], "Matelot"] call autotest_fnc_checkEqual;
        ["a cigar box can't be sold (doesn't fit the window)", "cigs_cigars_cigarbox_5" call cigs_vending_fnc_getPackInfo, []] call autotest_fnc_checkEqual;
        ["unknown class: no info", "cigs_nonsense" call cigs_vending_fnc_getPackInfo, []] call autotest_fnc_checkEqual;
        private _global = getArray (configFile >> "cigs_vending" >> "packs");
        ["global list: every pack can be sold", _global select { (_x call cigs_vending_fnc_getPackInfo) isEqualTo [] }, []] call autotest_fnc_checkEqual;
        private _noName = (keys cigs_vending_packInfo) select { "Pack of" in ((cigs_vending_packInfo get _x) select 2) };
        ["every sellable pack has a brand name", _noName, []] call autotest_fnc_checkEqual;
    }],

    ["Server setup: slots filled, stock, credit, tray, windows", {
        params ["_ctx"];
        waitUntil { !isNull player && { time > 1 } };
        private _pos = (getPosATL player) vectorAdd [-8, 60, 0];
        _pos set [2, 0];
        private _machine = createVehicle ["cigs_vending_machine_pole", _pos, [], 0, "CAN_COLLIDE"];
        _machine setDir 180;
        _machine setPosATL _pos;
        _ctx set ["machine", _machine];
        // no change (#546): the tests count on the credit staying after a purchase; the change test sets it
        _machine setVariable ["cigs_vending_changeMode", 2, true];

        private _ok = [{ !isNil { _machine getVariable "cigs_vending_slots" } }, 5] call autotest_fnc_waitFor;
        ["the server set the slots within 5 s", _ok] call autotest_fnc_check;
        private _slots = _machine getVariable ["cigs_vending_slots", []];
        ["a slot per column", count _slots, COLUMNS] call autotest_fnc_checkEqual;
        ["every slot sells something (global list loaded)", _slots select { _x isEqualTo "" }, []] call autotest_fnc_checkEqual;
        // STOCK_START in addons\vending\script_component.hpp
        ["stock: 10 per column by default", _machine getVariable ["cigs_vending_stock", []], [10, 10, 10, 10, 10, 10, 10, 10]] call autotest_fnc_checkEqual;
        ["no credit", _machine getVariable ["cigs_vending_credit", -1], 0] call autotest_fnc_checkEqual;
        ["tray empty", { isNull _x } count (_machine getVariable ["cigs_vending_tray", []]), COLUMNS] call autotest_fnc_checkEqual;
        private _wrong = [];
        { if (TEX(_machine,_forEachIndex + 1) != PACK_TEX(_x)) then { _wrong pushBack [_forEachIndex + 1, TEX(_machine,_forEachIndex + 1)] } } forEach _slots;
        ["windows show the slots' packs", _wrong, []] call autotest_fnc_checkEqual;
        ["price by the CBA default: one coin", _machine call cigs_vending_fnc_getPrice, [COIN, 1]] call autotest_fnc_checkEqual;
        ["a machine created while the mission runs got a look", [_machine getVariable ["cigs_vending_bodyColour", ""], _machine getVariable ["cigs_vending_bodyWeathering", ""], _machine getVariable ["cigs_vending_stickers", ""]] select { _x isEqualTo "" }, []] call autotest_fnc_checkEqual;
    }],

    ["setSlots: textures, names, empty and unknown columns", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };

        private _packs = ["cigs_matelot_cigpack", "cigs_camel_cigpack", "", "cigs_nonsense", "CIGS_NIL_CIGPACK", "cigs_marlboro_cigpack"];
        private _slots = [_machine, _packs] call cigs_vending_fnc_setSlots;
        ["slots set (unknown and missing = empty, any case)", _slots, ["cigs_matelot_cigpack", "cigs_camel_cigpack", "", "", "cigs_nil_cigpack", "cigs_marlboro_cigpack", "", ""]] call autotest_fnc_checkEqual;
        ["window 1: Matelot", TEX(_machine,1), PACK_TEX("cigs_matelot_cigpack")] call autotest_fnc_checkEqual;
        ["window 5: NIL", TEX(_machine,5), PACK_TEX("cigs_nil_cigpack")] call autotest_fnc_checkEqual;
        ["window 3: empty", TEX(_machine,3), ""] call autotest_fnc_checkEqual;
        ["window 4 (unknown class): empty", TEX(_machine,4), ""] call autotest_fnc_checkEqual;
        uiSleep 0.2;
        private _nameIndex = (getArray (configOf _machine >> "hiddenSelections")) find "name_1";
        private _name = (getObjectTextures _machine) select _nameIndex;
        ["tag 1 shows Matelot", "Matelot" in _name, _name] call autotest_fnc_check;
    }],

    ["Buy flow: insert a coin, press, the pack in the tray, take it", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        _ctx set ["loadout", getUnitLoadout player];

        _machine setVariable ["cigs_vending_payment", 2, true];
        _machine setVariable ["cigs_vending_payItem", COIN, true];
        _machine setVariable ["cigs_vending_price", 1, true];

        cigs_test_bought = [];
        private _eh = ["cigs_vending_bought", { cigs_test_bought pushBack _this }] call CBA_fnc_addEventHandler;

        player addMagazine COIN;
        ["player has a coin", HAS_COIN(player)] call autotest_fnc_check;
        ["button without credit: no", ([player, _machine, 1] call cigs_vending_fnc_canPress) select 1, "credit"] call autotest_fnc_checkEqual;
        ["insert", [player, _machine] call cigs_vending_fnc_insertCoin] call autotest_fnc_check;
        ["the coin is gone", !HAS_COIN(player)] call autotest_fnc_check;
        private _ok = [{ (_machine getVariable ["cigs_vending_credit", 0]) == COIN_CENTS }, 3] call autotest_fnc_waitFor;
        ["credit 1.00", _ok, _machine getVariable "cigs_vending_credit"] call autotest_fnc_check;
        ["insert without a coin: no", !([player, _machine] call cigs_vending_fnc_insertCoin)] call autotest_fnc_check;

        ["press 1", [player, _machine, 1] call cigs_vending_fnc_pressButton] call autotest_fnc_check;
        _ok = [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]) }, 3] call autotest_fnc_waitFor;
        ["a pack in tray spot 1", _ok] call autotest_fnc_check;
        private _pack = (_machine getVariable ["cigs_vending_tray", []]) param [0, objNull];
        ["it's the Matelot pack object", typeOf _pack, "cigs_matelot_packObject"] call autotest_fnc_checkEqual;
        private _spot = _machine modelToWorld (_machine selectionPosition ["tray_1", "Memory"]);
        ["it lies at tray spot 1", (_pack distance _spot) < 0.1, _pack distance _spot] call autotest_fnc_check;
        ["credit spent", _machine getVariable ["cigs_vending_credit", -1], 0] call autotest_fnc_checkEqual;
        ["event cigs_vending_bought", cigs_test_bought, [[player, _machine, "cigs_matelot_cigpack"]]] call autotest_fnc_checkEqual;
        ["cigs_vending_bought", _eh] call CBA_fnc_removeEventHandler;

        // take it (the pickup object's Take, #458)
        private _before = { _x == "cigs_matelot_cigpack" } count magazines player;
        [_pack, player] call cigs_core_fnc_pickup_take;
        _ok = [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]) }, 3] call autotest_fnc_waitFor;
        ["taken: tray spot 1 free", _ok] call autotest_fnc_check;
        _ok = [{ ({ _x == "cigs_matelot_cigpack" } count magazines player) > _before }, 3] call autotest_fnc_waitFor;
        ["the player has the pack", _ok] call autotest_fnc_check;
    }],

    ["Free with each pack (#464): a matchbook on the pack, taken along", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        { if (!isNull _x) then { deleteVehicle _x } } forEach (_machine getVariable ["cigs_vending_tray", []]);
        uiSleep 0.2;
        ["default: the CBA setting", _machine call cigs_vending_fnc_getFreeLighter, missionNamespace getVariable ["cigs_vending_set_freeLighter", "cigs_matchbook"]] call autotest_fnc_checkEqual;
        // Not the matchbook: that's the CBA default, so it wouldn't show the machine's attribute winning
        _machine setVariable ["cigs_vending_freeLighter", "cigs_lighter_disposable", true];
        ["the machine's choice wins", _machine call cigs_vending_fnc_getFreeLighter, "cigs_lighter_disposable"] call autotest_fnc_checkEqual;
        // a mission saved before #532 holds the old classname
        _machine setVariable ["cigs_vending_freeLighter", "cigs_lighter_cheap", true];
        ["an old classname gives the renamed item", _machine call cigs_vending_fnc_getFreeLighter, "cigs_lighter_disposable"] call autotest_fnc_checkEqual;
        _machine setVariable ["cigs_vending_freeLighter", "cigs_matchbook", true];
        private _pack = [_machine, 1, "cigs_matelot_cigpack"] call cigs_vending_fnc_dispense;
        private _extras = attachedObjects _pack;
        ["a matchbook on the pack", _extras apply { typeOf _x }, ["cigs_matchbookObject"]] call autotest_fnc_checkEqual;
        ["the pack reads from the front: its top to the machine's back", ((vectorDir _pack) vectorDotProduct (vectorDir _machine)) < -0.99, str vectorDir _pack] call autotest_fnc_check;
        if (_extras isNotEqualTo []) then {
            ["... on top of it", ((getPosWorld (_extras select 0)) select 2) > ((getPosWorld _pack) select 2)] call autotest_fnc_check;
            ["... with no Take of its own: one action, on the pack", [_extras select 0, player] call cigs_core_fnc_pickup_canTake, false] call autotest_fnc_checkEqual;
            ["the pack can be taken", [_pack, player] call cigs_core_fnc_pickup_canTake, true] call autotest_fnc_checkEqual;
        };
        private _before = { _x == "cigs_matchbook" } count magazines player;
        [_pack, player] call cigs_core_fnc_pickup_take;
        private _ok = [{ ({ _x == "cigs_matchbook" } count magazines player) > _before }, 3] call autotest_fnc_waitFor;
        ["taken along: the player has the matchbook", _ok] call autotest_fnc_check;
        ["... and it's gone from the tray", _extras findIf { !isNull _x } == -1] call autotest_fnc_check;
        player removeMagazines "cigs_matchbook";
        player removeMagazines "cigs_matelot_cigpack";

        _machine setVariable ["cigs_vending_freeLighter", "", true];
        ["Nothing: none", _machine call cigs_vending_fnc_getFreeLighter, ""] call autotest_fnc_checkEqual;
        _pack = [_machine, 1, "cigs_matelot_cigpack"] call cigs_vending_fnc_dispense;
        ["no extra on the pack", attachedObjects _pack, []] call autotest_fnc_checkEqual;
        deleteVehicle _pack;
        _machine setVariable ["cigs_vending_freeLighter", "default", true];
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]) }, 2] call autotest_fnc_waitFor;
    }],

    ["A pack in the tray blocks its button", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        player addMagazine COIN;
        player addMagazine COIN;
        [player, _machine] call cigs_vending_fnc_insertCoin;
        [player, _machine] call cigs_vending_fnc_insertCoin;
        [{ (_machine getVariable ["cigs_vending_credit", 0]) == 2 * COIN_CENTS }, 3] call autotest_fnc_waitFor;
        [player, _machine, 2] call cigs_vending_fnc_pressButton;
        [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [1, objNull]) }, 3] call autotest_fnc_waitFor;
        private _first = (_machine getVariable ["cigs_vending_tray", []]) param [1, objNull];
        ["a pack in tray spot 2", !isNull _first] call autotest_fnc_check;
        ["button 2 blocked", ([player, _machine, 2] call cigs_vending_fnc_canPress) select 1, "tray"] call autotest_fnc_checkEqual;
        ["press 2 again: refused", !([player, _machine, 2] call cigs_vending_fnc_pressButton)] call autotest_fnc_check;
        // the server checks too
        private _server = [_machine, player, 2] call cigs_vending_fnc_pressButton_server;
        ["the server gives nothing either", isNull _server] call autotest_fnc_check;
        ["still the same pack", (_machine getVariable ["cigs_vending_tray", []]) param [1, objNull], _first] call autotest_fnc_checkEqual;
        ["credit kept", _machine getVariable ["cigs_vending_credit", -1], COIN_CENTS] call autotest_fnc_checkEqual;
        ["button 1 still works", ([player, _machine, 1] call cigs_vending_fnc_canPress) select 0] call autotest_fnc_check;
        ["an empty column: no", ([player, _machine, 3] call cigs_vending_fnc_canPress) select 1, "empty"] call autotest_fnc_checkEqual;
        deleteVehicle _first;
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [1, objNull]) }, 2] call autotest_fnc_waitFor;
        ["deleted pack frees the spot", ([player, _machine, 2] call cigs_vending_fnc_canPress) select 0] call autotest_fnc_check;
    }],

    ["Stock runs out, restock", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        // the earlier tests sold packs, so the other columns hold whatever they had
        private _expected = +(_machine getVariable ["cigs_vending_stock", []]);
        _expected set [5, 1];
        private _stock = [_machine, 1, 6] call cigs_vending_fnc_restock;
        ["restock column 6 to 1, the others untouched", _stock, _expected] call autotest_fnc_checkEqual;
        _machine setVariable ["cigs_vending_credit", 0, true];
        player addMagazine COIN;
        [player, _machine] call cigs_vending_fnc_insertCoin;
        [{ (_machine getVariable ["cigs_vending_credit", 0]) == COIN_CENTS }, 3] call autotest_fnc_waitFor;
        [player, _machine, 6] call cigs_vending_fnc_pressButton;
        private _ok = [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [5, objNull]) }, 3] call autotest_fnc_waitFor;
        ["the last pack drops", _ok] call autotest_fnc_check;
        ["stock 0", (_machine getVariable ["cigs_vending_stock", []]) param [5, -1], 0] call autotest_fnc_checkEqual;
        ["window 6 empty", TEX(_machine,6), ""] call autotest_fnc_checkEqual;
        deleteVehicle ((_machine getVariable ["cigs_vending_tray", []]) param [5, objNull]);
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [5, objNull]) }, 2] call autotest_fnc_waitFor;
        _machine setVariable ["cigs_vending_credit", 5 * COIN_CENTS, true];
        ["sold out", ([player, _machine, 6] call cigs_vending_fnc_canPress) select 1, "soldOut"] call autotest_fnc_checkEqual;
        [_machine, -1] call cigs_vending_fnc_restock;
        ["restocked: window 6 shows Marlboro again", TEX(_machine,6), PACK_TEX("cigs_marlboro_cigpack")] call autotest_fnc_checkEqual;
        ["restocked: button 6 works", ([player, _machine, 6] call cigs_vending_fnc_canPress) select 0] call autotest_fnc_check;
        _machine setVariable ["cigs_vending_credit", 0, true];
    }],

    ["Free machine: no coin step", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        _machine setVariable ["cigs_vending_payment", 1, true];
        ["price: free", _machine call cigs_vending_fnc_getPrice, ["", 0]] call autotest_fnc_checkEqual;
        player addMagazine COIN;
        ["insert does nothing", !([player, _machine] call cigs_vending_fnc_insertCoin)] call autotest_fnc_check;
        ["the coin stays", HAS_COIN(player)] call autotest_fnc_check;
        [player, _machine, 5] call cigs_vending_fnc_pressButton;
        private _ok = [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [4, objNull]) }, 3] call autotest_fnc_waitFor;
        ["a pack without paying", _ok] call autotest_fnc_check;
        deleteVehicle ((_machine getVariable ["cigs_vending_tray", []]) param [4, objNull]);

        // Default follows the CBA setting
        _machine setVariable ["cigs_vending_payment", 0, true];
        cigs_vending_set_payment = false;
        ["Default with the setting off: free", _machine call cigs_vending_fnc_getPrice, ["", 0]] call autotest_fnc_checkEqual;
        cigs_vending_set_payment = true;
        ["Default with the setting on: a coin", _machine call cigs_vending_fnc_getPrice, [COIN, 1]] call autotest_fnc_checkEqual;
        _machine setVariable ["cigs_vending_price", 3, true];
        ["Amount 3", _machine call cigs_vending_fnc_getPrice, [COIN, 3]] call autotest_fnc_checkEqual;
        _machine setVariable ["cigs_vending_price", 1, true];
    }],

    ["Sounds (#464): a refused knob clunks; coin, knob and drop on a sale", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        _machine setVariable ["cigs_vending_payment", 2, true];
        _machine setVariable ["cigs_vending_payItem", COIN, true];
        _machine setVariable ["cigs_vending_price", 2, true];
        [_machine, ["cigs_matelot_cigpack", "", "cigs_camel_cigpack"]] call cigs_vending_fnc_setSlots;
        deleteVehicle ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]);
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]) }, 2] call autotest_fnc_waitFor;

        // credit 0 of 2: the button refuses
        _machine setVariable ["cigs_vending_credit", 0, true];
        ["credit 0 of 2: no pack", ([player, _machine, 1] call cigs_vending_fnc_canPress) select 1, "credit"] call autotest_fnc_checkEqual;

        // the refused knob clunks, for everyone near (the sound event)
        cigs_test_sounds = [];
        private _eh = ["cigs_vending_EH_sound", { cigs_test_sounds pushBack (_this select 1) }] call CBA_fnc_addEventHandler;
        ["press without enough credit: refused", !([player, _machine, 1] call cigs_vending_fnc_pressButton)] call autotest_fnc_check;
        [{ count cigs_test_sounds > 0 }, 2] call autotest_fnc_waitFor;
        ["refused: the short knob sound", cigs_test_sounds, ["cigs_vending_knob_short_01"]] call autotest_fnc_checkEqual;

        // 2 coins: 2 of 2, the pack drops, the credit is spent; knob and drop sounds
        cigs_test_sounds = [];
        player addMagazine COIN;
        player addMagazine COIN;
        [player, _machine] call cigs_vending_fnc_insertCoin;
        [player, _machine] call cigs_vending_fnc_insertCoin;
        private _ok = [{ (_machine getVariable ["cigs_vending_credit", 0]) == 2 * COIN_CENTS }, 3] call autotest_fnc_waitFor;
        ["credit 2.00", _ok, _machine getVariable "cigs_vending_credit"] call autotest_fnc_check;
        ["press with 2 of 2", [player, _machine, 1] call cigs_vending_fnc_pressButton] call autotest_fnc_check;
        _ok = [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]) }, 3] call autotest_fnc_waitFor;
        ["the pack drops", _ok] call autotest_fnc_check;
        ["2 coins spent", _machine getVariable ["cigs_vending_credit", -1], 0] call autotest_fnc_checkEqual;
        [{ count cigs_test_sounds >= 4 }, 2] call autotest_fnc_waitFor;
        private _kinds = cigs_test_sounds apply { (_x splitString "_") select 2 };
        ["sounds: two coins, the knob, the drop", _kinds, ["coin", "coin", "knob", "drop"]] call autotest_fnc_checkEqual;
        ["cigs_vending_EH_sound", _eh] call CBA_fnc_removeEventHandler;
        deleteVehicle ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]);
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]) }, 2] call autotest_fnc_waitFor;
        _machine setVariable ["cigs_vending_price", 1, true];
    }],

    ["Random look (#464): rolled on the server for new machines, a script's choice kept", {
        params ["_ctx"];
        private _cfg = configFile >> "CfgVehicles" >> "cigs_vending_machine_pole";
        private _colours = getArray (_cfg >> "cigs_vending_bodyColours");
        private _levels = getArray (_cfg >> "cigs_vending_bodyWeatherings");
        private _modes = getArray (_cfg >> "cigs_vending_stickerModes");
        private _pos = (getPosATL player) vectorAdd [-14, 60, 0];
        _pos set [2, 0];
        private _a = createVehicle ["cigs_vending_machine_pole", _pos, [], 0, "CAN_COLLIDE"];
        private _b = createVehicle ["cigs_vending_machine_pole", _pos vectorAdd [2, 0, 0], [], 0, "CAN_COLLIDE"];
        // a script's colour, set right after createVehicle (as for the other attributes)
        _b setVariable ["cigs_vending_bodyColour", "green", true];
        [{ !isNil { _a getVariable "cigs_vending_slots" } && { !isNil { _b getVariable "cigs_vending_slots" } } }, 5] call autotest_fnc_waitFor;
        uiSleep 0.3;
        private _look = { [_this getVariable ["cigs_vending_bodyColour", ""], _this getVariable ["cigs_vending_bodyWeathering", ""], _this getVariable ["cigs_vending_stickers", ""]] };
        private _la = _a call _look;
        ["machine A: a look from the lists", (_la select 0) in _colours && { (_la select 1) in _levels } && { (_la select 2) in _modes }, _la] call autotest_fnc_check;
        private _index = (getArray (_cfg >> "hiddenSelections")) find "body";
        private _tex = toLower ((getObjectTextures _a) select _index);
        ["machine A painted with it", format ["body_%1_%2_co.paa", _la select 0, _la select 1] in _tex, _tex] call autotest_fnc_check;
        private _lb = _b call _look;
        ["machine B: the script's colour kept", _lb select 0, "green"] call autotest_fnc_checkEqual;
        ["machine B: weathering rolled", (_lb select 1) in _levels, _lb] call autotest_fnc_check;
        // rolls differ: 30 rolls give more than one colour and more than one weathering
        private _rolls = [];
        for "_i" from 1 to 30 do { _rolls pushBack ([_a, false] call cigs_vending_fnc_randomLook) };
        private _distinctColours = (_rolls apply { _x select 0 }) arrayIntersect (_rolls apply { _x select 0 });
        private _distinctLevels = (_rolls apply { _x select 1 }) arrayIntersect (_rolls apply { _x select 1 });
        ["30 rolls: several colours and levels", count _distinctColours > 1 && { count _distinctLevels > 1 }, [_distinctColours, _distinctLevels]] call autotest_fnc_check;
        ["every roll from the lists", _rolls select { !((_x select 0) in _colours) || { !((_x select 1) in _levels) } || { !((_x select 2) in _modes) } }, []] call autotest_fnc_checkEqual;
        ["not a machine: nothing", [player] call cigs_vending_fnc_randomLook, []] call autotest_fnc_checkEqual;
        deleteVehicle _a;
        deleteVehicle _b;
    }],

    ["CVO raven (#464): member check, a free Voron pack, then a cooldown per player", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        if (!isClass (configFile >> "CfgPatches" >> "cigs_propaganda")) exitWith { ["propaganda addon not loaded"] call autotest_fnc_skip };
        ["member check exists", !isNil "cigs_propaganda_fnc_isMember"] call autotest_fnc_check;
        ["the raven's pack can be sold", (getText (configOf _machine >> "cigs_vending_cvoPack") call cigs_vending_fnc_getPackInfo) isNotEqualTo []] call autotest_fnc_check;
        private _tag = _machine selectionPosition ["tag_cvo", "Memory"];
        ["memory point tag_cvo on the right side", (_tag select 0) < -0.36 && { (_tag select 2) > 1.2 }, _tag] call autotest_fnc_check;
        // the ACE action on it
        if (!isNil "ace_interact_menu_ActNamespace") then {
            private _tree = if (ace_interact_menu_ActNamespace isEqualType createHashMap) then {
                ace_interact_menu_ActNamespace getOrDefault [typeOf _machine, []]
            } else {
                ace_interact_menu_ActNamespace getVariable [typeOf _machine, []]
            };
            private _node = _tree select { ((_x select 0) select 0) == "cigs_vending_cvoPack" };
            ["ACE action on the raven", count _node, 1] call autotest_fnc_checkEqual;
            if (_node isNotEqualTo []) then {
                private _target = _machine;
                private _at = call (((_node select 0) select 0) select 7);
                ["... at tag_cvo", _at, _tag] call autotest_fnc_checkEqual;
            };
        };
        private _was = missionNamespace getVariable ["cigs_propaganda_cvo", false];
        [format ["this profile is a member: %1", [player] call cigs_propaganda_fnc_isMember]] call autotest_fnc_log;

        missionNamespace setVariable ["cigs_propaganda_cvo", true];
        ["member (mission variable)", [player] call cigs_propaganda_fnc_isMember] call autotest_fnc_check;
        _machine setVariable ["cigs_vending_cvoNext", [], true];
        { if (!isNull _x) then { deleteVehicle _x } } forEach (_machine getVariable ["cigs_vending_tray", []]);
        uiSleep 0.2;
        // the spots by distance to the raven, sideways: the pack lands in the one below the raven
        private _byDist = [];
        for "_i" from 1 to getNumber (configOf _machine >> "cigs_vending_columns") do {
            _byDist pushBack [abs (((_machine selectionPosition [format ["tray_%1", _i], "Memory"]) select 0) - (_tag select 0)), _i];
        };
        _byDist sort true;
        private _nearest = (_byDist select 0) select 1;
        private _second = (_byDist select 1) select 1;
        ["the spot next to the raven isn't the viewer's leftmost", _nearest != 1, _nearest] call autotest_fnc_check;
        private _column = [player, _machine] call cigs_vending_fnc_canCvoPack;
        ["a member may knock: the free spot next to the raven", _column, _nearest] call autotest_fnc_checkEqual;
        private _blocker = [_machine, _nearest, "cigs_matelot_cigpack"] call cigs_vending_fnc_dispense;
        ["... that one taken: the next nearest", [player, _machine] call cigs_vending_fnc_canCvoPack, _second] call autotest_fnc_checkEqual;
        deleteVehicle _blocker;
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [_nearest - 1, objNull]) }, 2] call autotest_fnc_waitFor;
        private _credit = _machine getVariable ["cigs_vending_credit", 0];
        cigs_test_sounds = [];
        private _eh = ["cigs_vending_EH_sound", { cigs_test_sounds pushBack (_this select 1) }] call CBA_fnc_addEventHandler;
        ["knock", [player, _machine] call cigs_vending_fnc_cvoPack] call autotest_fnc_check;
        private _ok = [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [_nearest - 1, objNull]) }, 3] call autotest_fnc_waitFor;
        // a slap on the side, the pack drops, the raven caws (when the propaganda addon has its sound)
        [{ count cigs_test_sounds >= 3 }, 3] call autotest_fnc_waitFor;
        ["cigs_vending_EH_sound", _eh] call CBA_fnc_removeEventHandler;
        ["sounds: slap, drop, caw", cigs_test_sounds apply { private _s = toLower _x; ["other", "slap", "drop", "caw"] select ((["slap", "drop", "caw"] findIf { _x in _s }) + 1) },["slap", "drop", "caw"]] call autotest_fnc_checkEqual;
        private _pack = (_machine getVariable ["cigs_vending_tray", []]) param [_nearest - 1, objNull];
        ["a Voron pack in the spot next to the raven", typeOf _pack, "cigs_voron_packObject"] call autotest_fnc_checkEqual;
        ["free: the credit untouched", _machine getVariable ["cigs_vending_credit", -1], _credit] call autotest_fnc_checkEqual;
        private _next = _machine getVariable ["cigs_vending_cvoNext", []];
        ["the player's cooldown is noted", _next apply { _x select 0 }, [getPlayerUID player]] call autotest_fnc_checkEqual;
        ["... ends cvoCooldown from now", abs (((_next param [0, ["", 0]]) select 1) - CBA_missionTime - getNumber (configOf _machine >> "cigs_vending_cvoCooldown")) < 5] call autotest_fnc_check;
        deleteVehicle _pack;
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [_nearest - 1, objNull]) }, 2] call autotest_fnc_waitFor;
        ["cooldown: no second pack yet", [player, _machine] call cigs_vending_fnc_canCvoPack, 0] call autotest_fnc_checkEqual;
        ["the server refuses too", !([_machine, player] call cigs_vending_fnc_cvoPack_server)] call autotest_fnc_check;
        _machine setVariable ["cigs_vending_cvoNext", [[getPlayerUID player, CBA_missionTime - 1]], true];
        ["cooldown over: may knock again", [player, _machine] call cigs_vending_fnc_canCvoPack, _nearest] call autotest_fnc_checkEqual;

        missionNamespace setVariable ["cigs_propaganda_cvo", _was];
        _machine setVariable ["cigs_vending_cvoNext", [], true];
        if (!([player] call cigs_propaganda_fnc_isMember)) then {
            ["not a member: no knock", [player, _machine] call cigs_vending_fnc_canCvoPack, 0] call autotest_fnc_checkEqual;
        };
    }],

    ["Hooks: onPayment replaces the item, condition at the button", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        _machine setVariable ["cigs_vending_payment", 2, true];
        _machine setVariable ["cigs_vending_credit", 0, true];
        { player removeMagazine COIN } forEach ((magazines player) select { _x == COIN });

        cigs_test_paid = [];
        cigs_vending_onPayment = { cigs_test_paid pushBack _this; true };
        ["hook pays without a coin", [player, _machine] call cigs_vending_fnc_insertCoin] call autotest_fnc_check;
        ["hook got [unit, machine, item]", cigs_test_paid, [[player, _machine, COIN]]] call autotest_fnc_checkEqual;
        private _ok = [{ (_machine getVariable ["cigs_vending_credit", 0]) == COIN_CENTS }, 3] call autotest_fnc_waitFor;
        ["credit 1.00 (the coin's value) from the hook", _ok] call autotest_fnc_check;
        cigs_vending_onPayment = { false };
        ["hook refuses: no credit", !([player, _machine] call cigs_vending_fnc_insertCoin)] call autotest_fnc_check;
        uiSleep 0.3;
        ["credit still 1.00", _machine getVariable ["cigs_vending_credit", -1], COIN_CENTS] call autotest_fnc_checkEqual;
        cigs_vending_onPayment = nil;

        cigs_test_condition = [];
        cigs_vending_condition = { cigs_test_condition pushBack _this; false };
        ["condition false: no pack", ([player, _machine, 1] call cigs_vending_fnc_canPress) select 1, "condition"] call autotest_fnc_checkEqual;
        ["condition got [unit, machine, pack]", cigs_test_condition param [0, []], [player, _machine, "cigs_matelot_cigpack"]] call autotest_fnc_checkEqual;
        cigs_vending_condition = { true };
        ["condition true: the button works", ([player, _machine, 1] call cigs_vending_fnc_canPress) select 0] call autotest_fnc_check;
        cigs_vending_condition = nil;
        _machine setVariable ["cigs_vending_credit", 0, true];
    }],

    ["Economy (#546): prices per item, fixed price, coin values, currency, decimals", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        { if (!isNull _x) then { deleteVehicle _x } } forEach (_machine getVariable ["cigs_vending_tray", []]);
        [{ ((_machine getVariable ["cigs_vending_tray", []]) findIf { !isNull _x }) < 0 }, 2] call autotest_fnc_waitFor;
        _machine setVariable ["cigs_vending_payment", 2, true];
        _machine setVariable ["cigs_vending_credit", 0, true];
        [_machine, ["cigs_matelot_cigpack", "cigs_camel_cigpack"]] call cigs_vending_fnc_setSlots;
        [_machine, -1] call cigs_vending_fnc_restock;

        // what the coin slot takes
        _machine setVariable ["cigs_vending_payItem", COIN, true];
        ["the coin: its group, value 1", _machine call cigs_vending_fnc_getPayItems, [[COIN, 1]]] call autotest_fnc_checkEqual;
        _machine setVariable ["cigs_vending_payItem", "FirstAidKit", true];
        ["an item not registered: itself, value 1", _machine call cigs_vending_fnc_getPayItems, [["FirstAidKit", 1]]] call autotest_fnc_checkEqual;
        _machine setVariable ["cigs_vending_payItem", COIN, true];

        // prices from the items' config (cigs_vending_price, inherited)
        ["a plain pack: 5.00 (cigs_base_cigpack)", "cigs_matelot_cigpack" call cigs_vending_fnc_getItemPrice, 5] call autotest_fnc_checkEqual;
        ["a premium pack: Sobranie 8.00", "cigs_sobranie_cigpack" call cigs_vending_fnc_getItemPrice, 8] call autotest_fnc_checkEqual;
        ["a cigar box: 12.00", "cigs_cigars_cigarbox_5" call cigs_vending_fnc_getItemPrice, 12] call autotest_fnc_checkEqual;
        ["matches: 1.00 (cigs_lighterBase)", "cigs_matches_standard" call cigs_vending_fnc_getItemPrice, 1] call autotest_fnc_checkEqual;
        ["a disposable lighter: 1.00", "cigs_lighter_disposable" call cigs_vending_fnc_getItemPrice, 1] call autotest_fnc_checkEqual;
        ["the Zippo-style lighter: 20.00", "cigs_lighter_zippo" call cigs_vending_fnc_getItemPrice, 20] call autotest_fnc_checkEqual;
        if (isClass (configFile >> "CfgMagazines" >> "cigs_lighter_zippo_raven_brass")) then {
            ["the raven Zippo inherits 20.00", "cigs_lighter_zippo_raven_brass" call cigs_vending_fnc_getItemPrice, 20] call autotest_fnc_checkEqual;
        };
        ["unknown: 1.00", "cigs_nonsense" call cigs_vending_fnc_getItemPrice, 1] call autotest_fnc_checkEqual;
        // the mission's price comes first
        cigs_vending_prices = createHashMapFromArray [["cigs_matelot_cigpack", 3]];
        ["the mission's price", "cigs_matelot_cigpack" call cigs_vending_fnc_getItemPrice, 3] call autotest_fnc_checkEqual;
        ["... in any case", "CIGS_MATELOT_CIGPACK" call cigs_vending_fnc_getItemPrice, 3] call autotest_fnc_checkEqual;

        // Price 0: per column; above 0: the same fixed price for all
        _machine setVariable ["cigs_vending_price", 0, true];
        ["Price 0: column 1 costs Matelot's 3.00", [_machine, 1] call cigs_vending_fnc_getPrice, [COIN, 3]] call autotest_fnc_checkEqual;
        ["Price 0: column 2 costs Camel's 5.00", [_machine, 2] call cigs_vending_fnc_getPrice, [COIN, 5]] call autotest_fnc_checkEqual;
        ["no column: 1 (the machine wants payment)", _machine call cigs_vending_fnc_getPrice, [COIN, 1]] call autotest_fnc_checkEqual;
        _machine setVariable ["cigs_vending_price", 2.5, true];
        ["Price 2.50: every column 2.50", [[_machine, 1] call cigs_vending_fnc_getPrice, [_machine, 2] call cigs_vending_fnc_getPrice], [[COIN, 2.5], [COIN, 2.5]]] call autotest_fnc_checkEqual;
        _machine setVariable ["cigs_vending_price", 0, true];

        // the knob checks its own column's price
        _machine setVariable ["cigs_vending_credit", 400, true];
        ["credit 4.00: column 2 (5.00) refuses", ([player, _machine, 2] call cigs_vending_fnc_canPress) select 1, "credit"] call autotest_fnc_checkEqual;
        ["credit 4.00: column 1 (3.00) works", ([player, _machine, 1] call cigs_vending_fnc_canPress) select 0] call autotest_fnc_check;
        ["press column 1 with 4.00", [player, _machine, 1] call cigs_vending_fnc_pressButton] call autotest_fnc_check;
        private _ok = [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]) }, 3] call autotest_fnc_waitFor;
        ["the pack drops", _ok] call autotest_fnc_check;
        ["3.00 came off the credit", _machine getVariable ["cigs_vending_credit", -1], 100] call autotest_fnc_checkEqual;
        deleteVehicle ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]);
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]) }, 2] call autotest_fnc_waitFor;

        // a hook may pay any sum
        _machine setVariable ["cigs_vending_credit", 0, true];
        cigs_vending_onPayment = { 5 };
        ["a hook that returns 5", [player, _machine] call cigs_vending_fnc_insertCoin] call autotest_fnc_check;
        _ok = [{ (_machine getVariable ["cigs_vending_credit", 0]) == 500 }, 3] call autotest_fnc_waitFor;
        ["credit 5.00 (500 cents)", _ok, _machine getVariable "cigs_vending_credit"] call autotest_fnc_check;
        cigs_vending_onPayment = nil;

        // cents stay exact: three times 0.10 pays a fixed price of 0.30 (0.1 + 0.1 + 0.1 isn't 0.3 in floating point)
        _machine setVariable ["cigs_vending_credit", 0, true];
        _machine setVariable ["cigs_vending_price", 0.3, true];
        cigs_vending_onPayment = { 0.1 };
        for "_i" from 1 to 3 do { [player, _machine] call cigs_vending_fnc_insertCoin };
        _ok = [{ (_machine getVariable ["cigs_vending_credit", 0]) == 30 }, 3] call autotest_fnc_waitFor;
        ["3 x 0.10: credit 30 cents", _ok, _machine getVariable "cigs_vending_credit"] call autotest_fnc_check;
        ["... pays 0.30", ([player, _machine, 2] call cigs_vending_fnc_canPress) select 0] call autotest_fnc_check;
        cigs_vending_onPayment = nil;
        _machine setVariable ["cigs_vending_price", 0, true];

        // currency name and decimals, in the knob's tooltip
        private _coinName = getText (configFile >> "CfgMagazines" >> COIN >> "displayName");
        ["currency: the coin's name", _machine call cigs_vending_fnc_getCurrency, _coinName] call autotest_fnc_checkEqual;
        private _tip = [player, _machine, 2] call cigs_vending_fnc_getText;
        ["the knob's tooltip has its price", (_tip find format [" 5.00 %1", _coinName]) > 0, _tip] call autotest_fnc_check;
        cigs_vending_currency = "Euro";
        ["currency: the mission's", _machine call cigs_vending_fnc_getCurrency, "Euro"] call autotest_fnc_checkEqual;
        ["3.5 with the default 2 decimals", 3.5 call cigs_vending_fnc_formatMoney, "3.50"] call autotest_fnc_checkEqual;
        _tip = [player, _machine, 2] call cigs_vending_fnc_getText;
        ["the tooltip: 5.00 Euro", (_tip find "5.00 Euro") > 0, _tip] call autotest_fnc_check;
        cigs_vending_currencyDecimals = 0;
        ["the mission's 0 decimals", 3 call cigs_vending_fnc_formatMoney, "3"] call autotest_fnc_checkEqual;
        cigs_vending_currencyDecimals = nil;

        // the price stickers above the knobs (#546): the column's price, none on an empty column or a free machine
        private _sticker = {
            private _index = (getArray (configOf _machine >> "hiddenSelections")) find format ["price_%1", _this];
            (getObjectTextures _machine) param [_index, "?"]
        };
        _machine call cigs_vending_fnc_refresh;
        ["sticker 1: Matelot at the mission's 3.00", "3.00" in (1 call _sticker), 1 call _sticker] call autotest_fnc_check;
        ["sticker 2: Camel 5.00", "5.00" in (2 call _sticker), 2 call _sticker] call autotest_fnc_check;
        ["sticker 3: empty column, none", 3 call _sticker, ""] call autotest_fnc_checkEqual;
        ["setSetting price 2.5", [_machine, "price", 2.5] call cigs_vending_fnc_setSetting] call autotest_fnc_check;
        private _ok2 = [{ "2.50" in (2 call _sticker) }, 3] call autotest_fnc_waitFor;
        ["a fixed price: 2.50 on every sticker", _ok2 && { "2.50" in (1 call _sticker) }, [1 call _sticker, 2 call _sticker]] call autotest_fnc_check;
        [_machine, "payment", 1] call cigs_vending_fnc_setSetting;
        _ok2 = [{ (1 call _sticker) isEqualTo "" }, 3] call autotest_fnc_waitFor;
        ["free: no stickers", _ok2, 1 call _sticker] call autotest_fnc_check;
        [_machine, "payment", 2] call cigs_vending_fnc_setSetting;
        [_machine, "price", 0] call cigs_vending_fnc_setSetting;

        cigs_vending_currency = nil;
        cigs_vending_prices = nil;
        _machine setVariable ["cigs_vending_credit", 0, true];
        _machine setVariable ["cigs_vending_price", 1, true];
    }],

    ["Change (#546): worked out, into the return cup, taken, the return knob, the coin pool, the hook", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };

        // the sum: as few pieces as possible, not greedy, limited counts, what can't be paid stays out
        private _coins = [["c2", 2, -1], ["c1", 1, -1], ["c05", 0.5, -1]];
        ["5 in 2, 1 and 0.50: 2 + 2 + 1", [5, _coins] call cigs_vending_fnc_getChange, [["c2", 2], ["c2", 2], ["c1", 1]]] call autotest_fnc_checkEqual;
        ["3.50: 2 + 1 + 0.50", [3.5, _coins] call cigs_vending_fnc_getChange, [["c2", 2], ["c1", 1], ["c05", 0.5]]] call autotest_fnc_checkEqual;
        ["a pool of one 2 and two 1s: 5 pays 2 + 1 + 1", [5, [["c2", 2, 1], ["c1", 1, 2]]] call cigs_vending_fnc_getChange, [["c2", 2], ["c1", 1], ["c1", 1]]] call autotest_fnc_checkEqual;
        ["not greedy: 6 in 4s and 3s is 3 + 3", [6, [["c4", 4, -1], ["c3", 3, -1]]] call cigs_vending_fnc_getChange, [["c3", 3], ["c3", 3]]] call autotest_fnc_checkEqual;
        ["cents: 0.30 in 0.10s", [0.3, [["c01", 0.1, -1]]] call cigs_vending_fnc_getChange, [["c01", 0.1], ["c01", 0.1], ["c01", 0.1]]] call autotest_fnc_checkEqual;
        ["0.50 in 1s: nothing", [0.5, [["c1", 1, -1]]] call cigs_vending_fnc_getChange, []] call autotest_fnc_checkEqual;
        ["an empty pool: nothing", [3, [["c1", 1, 0]]] call cigs_vending_fnc_getChange, []] call autotest_fnc_checkEqual;

        { if (!isNull _x) then { deleteVehicle _x } } forEach (_machine getVariable ["cigs_vending_tray", []]);
        [{ ((_machine getVariable ["cigs_vending_tray", []]) findIf { !isNull _x }) < 0 }, 2] call autotest_fnc_waitFor;
        _machine setVariable ["cigs_vending_payment", 2, true];
        _machine setVariable ["cigs_vending_payItem", COIN, true];
        _machine setVariable ["cigs_vending_price", 1, true];
        _machine setVariable ["cigs_vending_credit", 0, true];
        _machine setVariable ["cigs_vending_returnCup", [], true];
        // the model's config: coins only, 20 of each coin for change
        ["config: change in coins", getNumber (configOf _machine >> "cigs_vending_changeMode"), 0] call autotest_fnc_checkEqual;
        ["config: 20 coins for change", getNumber (configOf _machine >> "cigs_vending_changePool"), 20] call autotest_fnc_checkEqual;
        ["3DEN: Coins for change default 20", getText (configOf _machine >> "Attributes" >> "cigs_vending_changePool" >> "defaultValue"), "20"] call autotest_fnc_checkEqual;
        _machine setVariable ["cigs_vending_changeMode", nil, true];
        _machine setVariable ["cigs_vending_changePool", nil, true];
        _machine setVariable ["cigs_vending_pool", nil];
        ["a fresh pool: 20 coins", ((_machine call cigs_vending_fnc_getPool) select 1) getOrDefault [COIN, -1], 20] call autotest_fnc_checkEqual;
        [_machine, -1] call cigs_vending_fnc_restock;
        { player removeMagazine _x } forEach ((magazines player) select { _x == COIN });

        // a purchase: what's left comes back into the cup, shown there
        for "_i" from 1 to 3 do { player addMagazine COIN; [player, _machine] call cigs_vending_fnc_insertCoin };
        [{ (_machine getVariable ["cigs_vending_credit", 0]) == 3 * COIN_CENTS }, 3] call autotest_fnc_waitFor;
        ["buy for 1.00 with 3.00", [player, _machine, 1] call cigs_vending_fnc_pressButton] call autotest_fnc_check;
        private _ok = [{ count (_machine getVariable ["cigs_vending_returnCup", []]) == 2 }, 3] call autotest_fnc_waitFor;
        ["2.00 change in the cup", _ok, _machine getVariable "cigs_vending_returnCup"] call autotest_fnc_check;
        ["the credit is 0", _machine getVariable ["cigs_vending_credit", -1], 0] call autotest_fnc_checkEqual;
        ["two coins lie in the cup", count ((_machine getVariable ["cigs_vending_returnObjects", []]) select { !isNull _x }), 2] call autotest_fnc_checkEqual;
        private _cup = _machine modelToWorldWorld (_machine selectionPosition ["return_cup", "Memory"]);
        private _far = (_machine getVariable ["cigs_vending_returnObjects", []]) select { ((getPosWorld _x) vectorDistance _cup) > 0.05 };
        ["... in the cup (within 5 cm of return_cup)", _far, []] call autotest_fnc_checkEqual;
        private _tip = [player, _machine, -2] call cigs_vending_fnc_getText;
        ["the cup's text lists the pieces", (_tip find "1.00 + 1.00") > 0, _tip] call autotest_fnc_check;

        // taking it
        ["take the change", [player, _machine] call cigs_vending_fnc_takeChange] call autotest_fnc_check;
        _ok = [{ ({ _x == COIN } count magazines player) == 2 }, 3] call autotest_fnc_waitFor;
        ["2 coins in the inventory", _ok, { _x == COIN } count magazines player] call autotest_fnc_check;
        ["the cup is empty", _machine getVariable ["cigs_vending_returnCup", []], []] call autotest_fnc_checkEqual;
        _ok = [{ ((_machine getVariable ["cigs_vending_returnObjects", []]) select { !isNull _x }) isEqualTo [] }, 2] call autotest_fnc_waitFor;
        ["... and shows nothing", _ok] call autotest_fnc_check;
        deleteVehicle ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]);
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [0, objNull]) }, 2] call autotest_fnc_waitFor;

        // the return knob
        ["without credit the knob only clunks", !([player, _machine] call cigs_vending_fnc_returnCoins)] call autotest_fnc_check;
        { [player, _machine] call cigs_vending_fnc_insertCoin } forEach [1, 2];
        [{ (_machine getVariable ["cigs_vending_credit", 0]) == 2 * COIN_CENTS }, 3] call autotest_fnc_waitFor;
        ["pull the return knob", [player, _machine] call cigs_vending_fnc_returnCoins] call autotest_fnc_check;
        _ok = [{ count (_machine getVariable ["cigs_vending_returnCup", []]) == 2 && { (_machine getVariable ["cigs_vending_credit", -1]) == 0 } }, 3] call autotest_fnc_waitFor;
        ["the 2.00 came back", _ok, [_machine getVariable "cigs_vending_returnCup", _machine getVariable "cigs_vending_credit"]] call autotest_fnc_check;
        [player, _machine] call cigs_vending_fnc_takeChange;
        [{ (_machine getVariable ["cigs_vending_returnCup", []]) isEqualTo [] }, 3] call autotest_fnc_waitFor;

        // a limited pool: starts empty here, what's inserted goes in, the machine keeps what it can't pay
        ["setting changePool 0", [_machine, "changePool", 0] call cigs_vending_fnc_setSetting] call autotest_fnc_check;
        _machine setVariable ["cigs_vending_credit", 300, true];
        [player, _machine, 2] call cigs_vending_fnc_pressButton;
        _ok = [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [1, objNull]) }, 3] call autotest_fnc_waitFor;
        ["empty pool: the pack drops", _ok] call autotest_fnc_check;
        ["... no change, the machine keeps the 2.00", [_machine getVariable ["cigs_vending_returnCup", []], _machine getVariable ["cigs_vending_credit", -1]], [[], 0]] call autotest_fnc_checkEqual;
        deleteVehicle ((_machine getVariable ["cigs_vending_tray", []]) param [1, objNull]);
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [1, objNull]) }, 2] call autotest_fnc_waitFor;
        { player addMagazine COIN; [player, _machine] call cigs_vending_fnc_insertCoin } forEach [1, 2];
        [{ (_machine getVariable ["cigs_vending_credit", 0]) == 2 * COIN_CENTS }, 3] call autotest_fnc_waitFor;
        ["two inserted coins went into the pool", ((_machine call cigs_vending_fnc_getPool) select 1) getOrDefault [COIN, -1], 2] call autotest_fnc_checkEqual;
        _machine setVariable ["cigs_vending_credit", 500, true];
        [player, _machine, 2] call cigs_vending_fnc_pressButton;
        _ok = [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [1, objNull]) }, 3] call autotest_fnc_waitFor;
        ["4.00 owed, 2 coins in the pool: 2 come back", count (_machine getVariable ["cigs_vending_returnCup", []]), 2] call autotest_fnc_checkEqual;
        ["... the pool is empty", ((_machine call cigs_vending_fnc_getPool) select 1) getOrDefault [COIN, -1], 0] call autotest_fnc_checkEqual;
        deleteVehicle ((_machine getVariable ["cigs_vending_tray", []]) param [1, objNull]);
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [1, objNull]) }, 2] call autotest_fnc_waitFor;
        [_machine, "changePool", 20] call cigs_vending_fnc_setSetting;
        _machine setVariable ["cigs_vending_returnCup", [], true];
        _machine call cigs_vending_fnc_updateReturn;

        // the hook pays instead of the coins
        cigs_vending_onChange = { autotest_vending_changed = _this select 2 };
        _machine setVariable ["cigs_vending_credit", 250, true];
        ["the hook: no coins", [_machine, player] call cigs_vending_fnc_giveChange, []] call autotest_fnc_checkEqual;
        ["... it got 2.50", missionNamespace getVariable ["autotest_vending_changed", -1], 2.5] call autotest_fnc_checkEqual;
        cigs_vending_onChange = nil;
        autotest_vending_changed = nil;

        // None: the credit stays, the knob does nothing
        _machine setVariable ["cigs_vending_changeMode", 2, true];
        _machine setVariable ["cigs_vending_credit", 300, true];
        ["None: no change", [_machine, player] call cigs_vending_fnc_giveChange, []] call autotest_fnc_checkEqual;
        ["... the credit stays", _machine getVariable ["cigs_vending_credit", -1], 300] call autotest_fnc_checkEqual;
        ["... the knob only clunks", !([player, _machine] call cigs_vending_fnc_returnCoins)] call autotest_fnc_check;
        ["... no knob text", [player, _machine, -1] call cigs_vending_fnc_getText, ""] call autotest_fnc_checkEqual;

        // the older tests count on the credit staying (set up so in the setup test)
        _machine setVariable ["cigs_vending_credit", 0, true];
        { player removeMagazine _x } forEach ((magazines player) select { _x == COIN });
    }],

    ["Pack sources: custom list in order, terrain + global at random", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        _machine setVariable ["cigs_vending_packSource", 1];
        _machine setVariable ["cigs_vending_customPacks", "cigs_nil_cigpack, cigs_nonsense" + toString [10] + "Cigs_Camel_Cigpack"];
        private _pool = _machine call cigs_vending_fnc_getPackPool;
        ["custom: in order, repeated, unknown left out", _pool, ["cigs_nil_cigpack", "cigs_camel_cigpack", "cigs_nil_cigpack", "cigs_camel_cigpack", "cigs_nil_cigpack", "cigs_camel_cigpack", "cigs_nil_cigpack", "cigs_camel_cigpack"]] call autotest_fnc_checkEqual;

        _machine setVariable ["cigs_vending_packSource", 0];
        _pool = _machine call cigs_vending_fnc_getPackPool;
        private _global = getArray (configFile >> "cigs_vending" >> "packs") apply { toLower _x };
        private _terrain = [] call cigs_ai_fnc_getTerrainPacks;
        if (isNil "_terrain") then { _terrain = [] };
        _terrain = _terrain apply { toLower _x };
        ["terrain + global: 8 packs", count _pool, COLUMNS] call autotest_fnc_checkEqual;
        ["terrain + global: all from the pool", _pool select { !(_x in _global) && { !(_x in _terrain) } }, []] call autotest_fnc_checkEqual;
        private _unique = _pool arrayIntersect _pool;
        ["every pack of the pool once before repeats", count _unique, COLUMNS min count ((_global + _terrain) arrayIntersect (_global + _terrain))] call autotest_fnc_checkEqual;

        _machine setVariable ["cigs_vending_packSource", 2];
        _machine setVariable ["cigs_vending_customPacks", "cigs_sobranie_cigpack"];
        private _found = false;
        for "_i" from 1 to 20 do { if ("cigs_sobranie_cigpack" in (_machine call cigs_vending_fnc_getPackPool)) exitWith { _found = true } };
        ["custom + terrain + global: the custom pack shows up", _found] call autotest_fnc_check;
        _machine setVariable ["cigs_vending_packSource", 0];
        _machine setVariable ["cigs_vending_customPacks", ""];
    }],

    ["Global default chain: script > module > CBA > built-in, machines roll again", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        private _cba = { format ["cigs_vending_set_defaultColumn_%1", _this] };
        ["CBA setting per column, default Not set", missionNamespace getVariable [1 call _cba, "nil"], "#default"] call autotest_fnc_checkEqual;
        ["a CBA setting for the last column", !isNil { missionNamespace getVariable (COLUMNS call _cba) }] call autotest_fnc_check;
        private _module = configFile >> "CfgVehicles" >> "cigs_vending_moduleDefaults";
        ["3DEN module: a column per machine column", count ("true" configClasses (_module >> "Attributes")) - 1, COLUMNS] call autotest_fnc_checkEqual;
        ["3DEN module in Zeus", getNumber (_module >> "scopeCurator"), 2] call autotest_fnc_checkEqual;
        ["Zeus window of the module exists", isClass (configFile >> getText (_module >> "curatorInfoType")), getText (_module >> "curatorInfoType")] call autotest_fnc_check;
        ["3DEN: one module per mission", isText (configFile >> "Cfg3DEN" >> "EventHandlers" >> "cigs_vending_defaults" >> "OnEditableEntityAdded")] call autotest_fnc_check;

        private _saved = [missionNamespace getVariable "cigs_vending_defaultSlots", missionNamespace getVariable "cigs_vending_moduleSlots", missionNamespace getVariable (1 call _cba), missionNamespace getVariable (2 call _cba)];
        cigs_vending_defaultSlots = [];
        cigs_vending_moduleSlots = [];
        missionNamespace setVariable [1 call _cba, "#default"];
        missionNamespace setVariable [2 call _cba, "#default"];
        private _all = [];
        _all resize [COLUMNS, "#default"];
        ["nothing set: built-in everywhere", [] call cigs_vending_fnc_getDefaultSlots, _all] call autotest_fnc_checkEqual;

        missionNamespace setVariable [1 call _cba, "cigs_camel_cigpack"];
        missionNamespace setVariable [2 call _cba, "#regional"];
        ["CBA: columns 1 and 2", [3] call cigs_vending_fnc_getDefaultSlots, ["cigs_camel_cigpack", "#regional", "#default"]] call autotest_fnc_checkEqual;
        cigs_vending_moduleSlots = ["#default", "cigs_nil_cigpack", ""];
        ["module over CBA, Not set and Empty", [3] call cigs_vending_fnc_getDefaultSlots, ["cigs_camel_cigpack", "cigs_nil_cigpack", ""]] call autotest_fnc_checkEqual;
        cigs_vending_defaultSlots = ["Cigs_Matelot_Cigpack", "cigs_nonsense"];
        ["script over module, unknown brand left to the next level", [3] call cigs_vending_fnc_getDefaultSlots, ["cigs_matelot_cigpack", "cigs_nil_cigpack", ""]] call autotest_fnc_checkEqual;
        cigs_vending_defaultSlots = ["#builtin"];
        ["#builtin: built-in, the levels below don't count", [3] call cigs_vending_fnc_getDefaultSlots, ["#default", "cigs_nil_cigpack", ""]] call autotest_fnc_checkEqual;
        cigs_vending_defaultSlots = [];
        cigs_vending_moduleSlots = [];

        // a machine on Global Default rolls again when the default changes; another one keeps its brands
        private _slots = [];
        _slots resize [COLUMNS, "#default"];
        [_machine, _slots] call cigs_vending_fnc_setSlots;
        ["machine on Global Default", _machine getVariable ["cigs_vending_globalDefault", false]] call autotest_fnc_check;
        ["the machine is registered for re-rolls", _machine in (missionNamespace getVariable ["cigs_vending_machines", []])] call autotest_fnc_check;
        [["cigs_matelot_cigpack", "cigs_kosmos_cigpack", "", "#default"]] call cigs_vending_fnc_setDefaultSlots;
        ["trailing Not set dropped, public variable", cigs_vending_defaultSlots, ["cigs_matelot_cigpack", "cigs_kosmos_cigpack", ""]] call autotest_fnc_checkEqual;
        private _ok = [{ ((_machine getVariable ["cigs_vending_slots", []]) select [0, 3]) isEqualTo ["cigs_matelot_cigpack", "cigs_kosmos_cigpack", ""] }, 3] call autotest_fnc_waitFor;
        ["re-rolled: columns 1-3 from the script, the rest built-in", _ok, _machine getVariable "cigs_vending_slots"] call autotest_fnc_check;
        ["built-in columns still sell", ((_machine getVariable ["cigs_vending_slots", []]) select [3]) select { _x isEqualTo "" }, []] call autotest_fnc_checkEqual;
        ["still on Global Default", _machine getVariable ["cigs_vending_globalDefault", false]] call autotest_fnc_check;
        ["window shows the new pack", TEX(_machine,1), PACK_TEX("cigs_matelot_cigpack")] call autotest_fnc_checkEqual;

        // overwrite (the Zeus module): every column set, Not set = built-in, the module no longer counts
        cigs_vending_moduleSlots = ["cigs_nil_cigpack", "cigs_nil_cigpack"];
        [["cigs_kosmos_cigpack"], true] call cigs_vending_fnc_setDefaultSlots;
        _ok = [{ (missionNamespace getVariable ["cigs_vending_defaultSlots", []]) param [0, ""] isEqualTo "cigs_kosmos_cigpack" }, 3] call autotest_fnc_waitFor;
        ["overwrite: a column per machine column, the rest #builtin", cigs_vending_defaultSlots, ["cigs_kosmos_cigpack"] + ((cigs_vending_defaultSlots select [1]) apply { "#builtin" }), cigs_vending_defaultSlots] call autotest_fnc_checkEqual;
        ["overwrite: count", count cigs_vending_defaultSlots, COLUMNS] call autotest_fnc_checkEqual;
        ["overwrite: the module's column 2 no longer counts", [2] call cigs_vending_fnc_getDefaultSlots, ["cigs_kosmos_cigpack", "#default"]] call autotest_fnc_checkEqual;
        cigs_vending_moduleSlots = [];
        uiSleep 0.2;

        [_machine, ["cigs_camel_cigpack"]] call cigs_vending_fnc_setSlots;
        [["cigs_nil_cigpack"]] call cigs_vending_fnc_setDefaultSlots;
        uiSleep 0.3;
        ["a machine off Global Default keeps its brands", (_machine getVariable ["cigs_vending_slots", []]) select 0, "cigs_camel_cigpack"] call autotest_fnc_checkEqual;

        // a CBA setting changed while the mission runs (its script calls rerollDefaults; CBA_settings_fnc_set would
        // write into the profile): machines on Global Default roll again, several changes in a frame roll once
        [[]] call cigs_vending_fnc_setDefaultSlots;
        uiSleep 0.2;
        [_machine, _slots] call cigs_vending_fnc_setSlots;
        missionNamespace setVariable [1 call _cba, "cigs_sobranie_cigpack"];
        [] call cigs_vending_fnc_rerollDefaults;
        ["second change in the same frame waits for the first roll", cigs_vending_rerollPending] call autotest_fnc_check;
        [] call cigs_vending_fnc_rerollDefaults;
        _ok = [{ ((_machine getVariable ["cigs_vending_slots", []]) select 0) isEqualTo "cigs_sobranie_cigpack" }, 3] call autotest_fnc_waitFor;
        ["CBA setting changed: re-rolled", _ok, _machine getVariable "cigs_vending_slots"] call autotest_fnc_check;

        _saved params [["_api", []], ["_moduleSlots", []], ["_cba1", "#default"], ["_cba2", "#default"]];
        cigs_vending_defaultSlots = _api;
        cigs_vending_moduleSlots = _moduleSlots;
        missionNamespace setVariable [1 call _cba, _cba1];
        missionNamespace setVariable [2 call _cba, _cba2];
        uiSleep 0.2;
    }],

    ["Sign text: set, quotes out, empty = localized", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        private _index = (getArray (configOf _machine >> "hiddenSelections")) find "sign";
        [_machine, "TABAK ""24h"""] call cigs_vending_fnc_setSignText;
        uiSleep 0.2;
        private _tex = (getObjectTextures _machine) select _index;
        ["sign shows the text, quotes out", "TABAK 24h" in _tex, _tex] call autotest_fnc_check;
        [_machine, ""] call cigs_vending_fnc_setSignText;
        uiSleep 0.2;
        _tex = (getObjectTextures _machine) select _index;
        ["empty: the localized word", (localize "STR_cigs_vending_sign") in _tex, _tex] call autotest_fnc_check;
    }],

    ["Close-up view: camera, click areas, hover, ends cleanly", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        _machine setVariable ["cigs_vending_payment", 2, true];
        _machine setVariable ["cigs_vending_credit", 0, true];
        // after the other suites the inventory can be full: make room for the coins (the loadout comes back at the end)
        if !(player canAdd [COIN, 2]) then { { player removeMagazine _x } forEach ((magazines player) select { _x != COIN }) };
        player addMagazine COIN;
        player addMagazine COIN;
        ["the player has coins to click in", HAS_COIN(player), magazines player] call autotest_fnc_check;

        private _viewPos = getPosASL player;
        ["view opens", _machine call cigs_vending_fnc_view_open] call autotest_fnc_check;
        private _ok = [{ !isNull findDisplay 94590 }, 3] call autotest_fnc_waitFor;
        ["dialog open", _ok] call autotest_fnc_check;
        ["camera made", !isNull (missionNamespace getVariable ["cigs_vending_view_camera", objNull])] call autotest_fnc_check;
        private _display = findDisplay 94590;
        _ok = [{ count ((findDisplay 94590) getVariable ["cigs_vending_areas", []]) > 0 }, 3] call autotest_fnc_waitFor;
        private _areas = _display getVariable ["cigs_vending_areas", []];
        ["click areas: 8 buttons and the coin slot", count _areas, COLUMNS + 1] call autotest_fnc_checkEqual;
        private _onScreen = _areas select {
            (_x select 2) params ["_x0", "_y0", "_x1", "_y1"];
            _x0 >= safeZoneX && { _x1 <= safeZoneX + safeZoneW } && { _y0 >= safeZoneY } && { _y1 <= safeZoneY + safeZoneH } && { _x1 > _x0 } && { _y1 > _y0 }
        };
        ["all areas on the screen", count _onScreen, count _areas] call autotest_fnc_checkEqual;
        [format ["areas: %1", _areas apply { [_x select 0, _x select 1, (_x select 2) apply { round (_x * 1000) / 1000 }] }]] call autotest_fnc_log;
        // the whole front is in the picture: the sign's top edge and the tray spots
        private _outside = [];
        {
            private _s = worldToScreen (_machine modelToWorldVisual (_machine selectionPosition [_x, "Memory"]));
            if (_s isEqualTo [] || { (_s select 1) < safeZoneY } || { (_s select 1) > safeZoneY + safeZoneH }) then { _outside pushBack _x };
        } forEach ["tray_1", "tray_8", "light_pos"];
        ["sign and tray in the picture", _outside, []] call autotest_fnc_checkEqual;
        // hover: the mouse over each area shows the frame and a tooltip
        private _tooltip = _display getVariable ["cigs_vending_tooltip", controlNull];
        private _noTip = [];
        {
            (_x select 2) params ["_x0", "_y0", "_x1", "_y1"];
            // UI coordinates, as getMousePosition returns them; again if the real cursor moved in between
            for "_try" from 1 to 3 do {
                setMousePosition [(_x0 + _x1) / 2, (_y0 + _y1) / 2];
                uiSleep 0.1;
                if (ctrlShown _tooltip) exitWith {};
            };
            if (!ctrlShown _tooltip) then { _noTip pushBack [_x select 0, _x select 1, getMousePosition] } else {
                if (_forEachIndex < 2) then { [format ["tooltip %1 %2: %3", _x select 0, _x select 1, (ctrlPosition _tooltip) select 2]] call autotest_fnc_log };
            };
        } forEach _areas;
        // the view ends by itself when the player moves over 1 m or takes damage, and on Esc: say which, the checks below all fail then
        ["view still open after the hover", !isNull _display, format ["damage %1, moved %2 m", damage player, player distance2D _viewPos]] call autotest_fnc_check;
        if (isNull _display) exitWith {};
        ["hover shows a tooltip on every area", _noTip, []] call autotest_fnc_checkEqual;
        private _left = (_areas select { _x select 0 == "button" }) apply { (_x select 2) select 0 };
        ["button 1 left of button 8", (_left select 0) < (_left select 7), _left] call autotest_fnc_check;

        // click the coin slot, then button 4, then the pack in the tray
        private _centre = { (_this select 2) params ["_x0", "_y0", "_x1", "_y1"]; [(_x0 + _x1) / 2, (_y0 + _y1) / 2] };
        private _coin = _areas select (_areas findIf { _x select 0 == "coin" });
        private _c = _coin call _centre;
        [_display, 0, _c select 0, _c select 1] call cigs_vending_fnc_view_click;
        _ok = [{ (_machine getVariable ["cigs_vending_credit", 0]) == COIN_CENTS }, 3] call autotest_fnc_waitFor;
        ["click on the coin slot: credit 1.00", _ok] call autotest_fnc_check;
        private _button = _areas select (_areas findIf { _x select 0 == "button" && { _x select 1 == 4 } });
        _c = _button call _centre;
        [_machine, ["cigs_matelot_cigpack", "cigs_camel_cigpack", "", "cigs_kosmos_cigpack"]] call cigs_vending_fnc_setSlots;
        [_display, 0, _c select 0, _c select 1] call cigs_vending_fnc_view_click;
        _ok = [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [3, objNull]) }, 3] call autotest_fnc_waitFor;
        ["click on button 4: a pack in the tray", _ok] call autotest_fnc_check;
        _ok = [{ (((findDisplay 94590) getVariable ["cigs_vending_areas", []]) findIf { _x select 0 == "pack" }) >= 0 }, 3] call autotest_fnc_waitFor;
        ["the pack gets a click area", _ok] call autotest_fnc_check;
        _areas = _display getVariable ["cigs_vending_areas", []];
        private _packArea = _areas select (_areas findIf { _x select 0 == "pack" });
        if (!isNil "_packArea") then {
            _c = _packArea call _centre;
            [_display, 0, _c select 0, _c select 1] call cigs_vending_fnc_view_click;
            _ok = [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [3, objNull]) }, 3] call autotest_fnc_waitFor;
            ["click on the pack: taken", _ok] call autotest_fnc_check;
        };

        _display closeDisplay 2;
        _ok = [{ isNull findDisplay 94590 }, 3] call autotest_fnc_waitFor;
        ["dialog closed", _ok] call autotest_fnc_check;
        ["camera gone", isNull (missionNamespace getVariable ["cigs_vending_view_camera", objNull])] call autotest_fnc_check;

        // moving away ends the view
        _machine call cigs_vending_fnc_view_open;
        [{ !isNull findDisplay 94590 }, 3] call autotest_fnc_waitFor;
        private _pos = getPosATL player;
        player setPosATL (_pos vectorAdd [3, 0, 0]);
        _ok = [{ isNull findDisplay 94590 }, 3] call autotest_fnc_waitFor;
        ["moving away ends the view", _ok] call autotest_fnc_check;
        ["camera gone after moving away", isNull (missionNamespace getVariable ["cigs_vending_view_camera", objNull])] call autotest_fnc_check;
        player setPosATL _pos;
    }, 60],

    ["Model: both variants, the wall one against a wall: tray spots, tags, knob nodes, close-up click areas", {
        params ["_ctx"];
        private _brands = ["cigs_matelot_cigpack", "cigs_camel_cigpack", "cigs_kosmos_cigpack", "cigs_nil_cigpack", "cigs_marlboro_cigpack", "cigs_parliament_cigpack", "cigs_newport_cigpack", "cigs_prism_cigpack"];
        private _wallClass = ["Land_Mil_WallBig_4m_F", "Land_ConcreteWall_01_l_8m_F", "Land_VR_Block_02_F"] select { isClass (configFile >> "CfgVehicles" >> _x) } param [0, ""];
        // ACE's class actions, for the node positions (a hash map in current ACE, a namespace before)
        private _aceTree = {
            params ["_class"];
            if (isNil "ace_interact_menu_ActNamespace") exitWith { [] };
            if (ace_interact_menu_ActNamespace isEqualType createHashMap) then {
                ace_interact_menu_ActNamespace getOrDefault [_class, []]
            } else {
                ace_interact_menu_ActNamespace getVariable [_class, []]
            }
        };
        {
            _x params ["_class", "_shot"];
            private _pos = (getPosATL player) vectorAdd [8, 60, 0];
            _pos set [2, 0];
            private _machine = createVehicle [_class, _pos, [], 0, "CAN_COLLIDE"];
            _machine setDir 180;
            _machine setPosATL _pos;
            private _cleanup = [_machine];
            [{ !isNil { _machine getVariable "cigs_vending_slots" } }, 5] call autotest_fnc_waitFor;
            _machine setVariable ["cigs_vending_payment", 1, true];
            [_machine, _brands] call cigs_vending_fnc_setSlots;

            // the wall variant: a real wall right behind its back
            if (_class == "cigs_vending_machine_wall" && { _wallClass != "" }) then {
                private _wall = createVehicle [_wallClass, [0, 0, 0], [], 0, "CAN_COLLIDE"];
                private _bb = boundingBoxReal _wall;
                private _sizeX = ((_bb select 1 select 0) - (_bb select 0 select 0));
                private _sizeY = ((_bb select 1 select 1) - (_bb select 0 select 1));
                // turn it so its long side runs along the machine's back
                private _turn = [0, 90] select (_sizeY > _sizeX);
                private _thick = (_sizeX min _sizeY) / 2;
                private _back = (boundingBoxReal _machine) select 0 select 1;
                _wall setDir (180 + _turn);
                _wall setPosATL (_machine modelToWorld [0, _back - _thick - 0.01, 0]);
                _wall setPosATL [getPosATL _wall select 0, getPosATL _wall select 1, 0];
                _cleanup pushBack _wall;
                [format ["wall %1 behind the machine's back (%2 m)", _wallClass, _back]] call autotest_fnc_log;
            };

            // a pack in every column
            {
                private _index = _forEachIndex;
                [player, _machine, _index + 1] call cigs_vending_fnc_pressButton;
                [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [_index, objNull]) }, 3] call autotest_fnc_waitFor;
            } forEach _brands;
            private _tray = _machine getVariable ["cigs_vending_tray", []];
            _cleanup append (_tray select { !isNull _x });
            private _wrong = [];
            {
                private _column = _forEachIndex + 1;
                private _pack = _tray param [_forEachIndex, objNull];
                private _spot = _machine selectionPosition [format ["tray_%1", _column], "Memory"];
                private _button = _machine selectionPosition [format ["button_%1", _column], "Memory"];
                private _window = _machine selectionPosition [format ["pack_%1", _column], 1, "AveragePoint"];
                if (isNull _pack) then { _wrong pushBack [_column, "no pack"]; continue };
                if (typeOf _pack != (((_x call cigs_vending_fnc_getPackInfo)) select 0)) then { _wrong pushBack [_column, "brand", typeOf _pack] };
                private _rel = _machine worldToModel ASLToAGL getPosWorld _pack;
                // below its own knob, on the tray spot
                if (abs ((_rel select 0) - (_spot select 0)) > 0.03) then { _wrong pushBack [_column, "x off the tray spot", _rel, _spot] };
                if (abs ((_spot select 0) - (_button select 0)) > 0.02) then { _wrong pushBack [_column, "tray spot not below the knob", _spot, _button] };
                if (_window isNotEqualTo [0, 0, 0] && { abs ((_window select 0) - (_button select 0)) > 0.02 }) then { _wrong pushBack [_column, "window not above the knob", _window, _button] };
                // neither sunk nor floating: its lowest point on the spot
                private _bottom = ((getPosWorld _pack) select 2) + ((boundingBoxReal _pack) select 0 select 2);
                private _spotZ = ((_machine modelToWorldWorld _spot) select 2);
                if (abs (_bottom - _spotZ) > 0.01) then { _wrong pushBack [_column, "height", _bottom - _spotZ] };
                // the window and the tag show the column's brand
                if (TEX(_machine,_column) != PACK_TEX(_x)) then { _wrong pushBack [_column, "window", TEX(_machine,_column)] };
                private _nameIdx = (getArray (configOf _machine >> "hiddenSelections")) find format ["name_%1", _column];
                private _name = (getObjectTextures _machine) param [_nameIdx, ""];
                private _brand = (_x call cigs_vending_fnc_getPackInfo) select 2;
                if !(_brand in _name) then { _wrong pushBack [_column, "tag", _name] };
            } forEach _brands;
            [format ["%1: packs on their tray spots, windows and tags per column", _class], _wrong, []] call autotest_fnc_checkEqual;

            // the ACE nodes: on the coin slot and the knobs (their position code gives the memory point)
            private _tree = _class call _aceTree;
            if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu")) then {
                private _nodes = createHashMap;
                { _nodes set [(_x select 0) select 0, (_x select 0) select 7] } forEach _tree;
                private _missing = [];
                {
                    _x params ["_node", "_point"];
                    private _code = _nodes getOrDefault [_node, {}];
                    private _target = _machine;
                    private _at = call _code;
                    if (isNil "_at" || { !(_at isEqualType []) } || { (_at vectorDistance (_machine selectionPosition [_point, "Memory"])) > 0.001 } || { _at isEqualTo [0, 0, 0] }) then { _missing pushBack _node };
                } forEach ([["cigs_vending_coin", "coin_slot"], ["cigs_vending_use", "view_target"], ["cigs_vending_return", "return_button"], ["cigs_vending_change", "return_cup"]] + ([1, 2, 3, 4, 5, 6, 7, 8] apply { [format ["cigs_vending_button_%1", _x], format ["button_%1", _x]] }));
                [format ["%1: ACE nodes on the coin slot, the return knob and cup, the knobs and the view target", _class], _missing, []] call autotest_fnc_checkEqual;
            };
            // the close-up view, paid, so the coin slot has its area
            _machine setVariable ["cigs_vending_payment", 2, true];
            ["view opens", _machine call cigs_vending_fnc_view_open] call autotest_fnc_check;
            [{ !isNull findDisplay 94590 }, 3] call autotest_fnc_waitFor;
            [{ count ((findDisplay 94590) getVariable ["cigs_vending_areas", []]) > 0 }, 3] call autotest_fnc_waitFor;
            private _areas = (findDisplay 94590) getVariable ["cigs_vending_areas", []];
            // each click area lies on its part: the part's point on the screen is inside its area
            private _off = [];
            {
                _x params ["_kind", "_column", "_rect", "_object"];
                private _point = switch (_kind) do {
                    case "coin": { "coin_slot" };
                    case "return": { "return_button" };
                    case "button": { format ["button_%1", _column] };
                    default { "" };
                };
                if (_point == "") then { continue };
                private _s = worldToScreen (_machine modelToWorldVisual (_machine selectionPosition [_point, "Memory"]));
                _rect params ["_x0", "_y0", "_x1", "_y1"];
                if (_s isEqualTo [] || { !((_s select 0) > _x0 && { (_s select 0) < _x1 } && { (_s select 1) > _y0 } && { (_s select 1) < _y1 }) }) then { _off pushBack [_kind, _column] };
            } forEach _areas;
            [format ["%1: click areas on the coin slot, the return knob and all 8 knobs", _class], [count (_areas select { _x select 0 in ["coin", "return", "button"] }), _off], [COLUMNS + 2, []]] call autotest_fnc_checkEqual;
            (findDisplay 94590) closeDisplay 2;
            [{ isNull findDisplay 94590 }, 3] call autotest_fnc_waitFor;

            { deleteVehicle _x } forEach _cleanup;
            [{ isNull _machine }, 3] call autotest_fnc_waitFor;
        } forEach [["cigs_vending_machine_pole", "pole"], ["cigs_vending_machine_wall", "wall"]];
    }, 90],

    ["Clean up", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        { deleteVehicle _x } forEach ((_machine getVariable ["cigs_vending_tray", []]) select { !isNull _x });
        deleteVehicle _machine;
        private _loadout = _ctx getOrDefault ["loadout", []];
        if (_loadout isNotEqualTo []) then { player setUnitLoadout _loadout };
        ["machine deleted", [{ isNull _machine }, 3] call autotest_fnc_waitFor] call autotest_fnc_check;
    }]
]
