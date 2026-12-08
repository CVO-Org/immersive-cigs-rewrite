/*
* Author: Zorn
* Vending machine logic (#459): config, the server's setup of a machine, setSlots and the window textures, the buy flow
* (insert a coin, press a button, the pack in the tray, take it), a blocked tray spot, stock running out, a free
* machine, the hooks, pack sources, the sign and the close-up view. About 30 seconds.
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
        ["CBA setting payment", missionNamespace getVariable ["cigs_vending_set_payment", "nil"], true] call autotest_fnc_checkEqual;
        ["CBA setting payment item", missionNamespace getVariable ["cigs_vending_set_payItem", "nil"], COIN] call autotest_fnc_checkEqual;

        private _cfg = configFile >> "CfgVehicles" >> "cigs_vending_machine_wall";
        {
            private _attr = _cfg >> "Attributes" >> _x;
            [format ["3DEN attribute %1", _x], isClass _attr] call autotest_fnc_check;
            private _control = getText (_attr >> "control");
            [format ["3DEN control %1 exists for %2", _control, _x], isClass (configFile >> "Cfg3DEN" >> "Attributes" >> _control)] call autotest_fnc_check;
        } forEach ["cigs_vending_packSource", "cigs_vending_customPacks", "cigs_vending_payment", "cigs_vending_payItem", "cigs_vending_price", "cigs_vending_stockStart", "cigs_vending_signText"];
        {
            [format ["%1[] is an array", _x], isArray (_cfg >> _x)] call autotest_fnc_check;
            [format ["%1[] plays nothing while empty", _x], [objNull, _x] call cigs_vending_fnc_playSound, ""] call autotest_fnc_checkEqual;
        } forEach ["soundInsert", "soundButton", "soundDrop"];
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

        private _ok = [{ !isNil { _machine getVariable "cigs_vending_slots" } }, 5] call autotest_fnc_waitFor;
        ["the server set the slots within 5 s", _ok] call autotest_fnc_check;
        private _slots = _machine getVariable ["cigs_vending_slots", []];
        ["a slot per column", count _slots, COLUMNS] call autotest_fnc_checkEqual;
        ["every slot sells something (global list loaded)", _slots select { _x isEqualTo "" }, []] call autotest_fnc_checkEqual;
        ["stock unlimited", _machine getVariable ["cigs_vending_stock", []], [-1, -1, -1, -1, -1, -1, -1, -1]] call autotest_fnc_checkEqual;
        ["no credit", _machine getVariable ["cigs_vending_credit", -1], 0] call autotest_fnc_checkEqual;
        ["tray empty", { isNull _x } count (_machine getVariable ["cigs_vending_tray", []]), COLUMNS] call autotest_fnc_checkEqual;
        private _wrong = [];
        { if (TEX(_machine,_forEachIndex + 1) != PACK_TEX(_x)) then { _wrong pushBack [_forEachIndex + 1, TEX(_machine,_forEachIndex + 1)] } } forEach _slots;
        ["windows show the slots' packs", _wrong, []] call autotest_fnc_checkEqual;
        ["price by the CBA default: one coin", _machine call cigs_vending_fnc_getPrice, [COIN, 1]] call autotest_fnc_checkEqual;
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
        private _ok = [{ (_machine getVariable ["cigs_vending_credit", 0]) == 1 }, 3] call autotest_fnc_waitFor;
        ["credit 1", _ok, _machine getVariable "cigs_vending_credit"] call autotest_fnc_check;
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

    ["A pack in the tray blocks its button", {
        params ["_ctx"];
        private _machine = _ctx getOrDefault ["machine", objNull];
        if (isNull _machine) exitWith { ["no machine from the setup test"] call autotest_fnc_skip };
        player addMagazine COIN;
        player addMagazine COIN;
        [player, _machine] call cigs_vending_fnc_insertCoin;
        [player, _machine] call cigs_vending_fnc_insertCoin;
        [{ (_machine getVariable ["cigs_vending_credit", 0]) == 2 }, 3] call autotest_fnc_waitFor;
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
        ["credit kept", _machine getVariable ["cigs_vending_credit", -1], 1] call autotest_fnc_checkEqual;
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
        private _stock = [_machine, 1, 6] call cigs_vending_fnc_restock;
        ["restock column 6 to 1", _stock, [-1, -1, -1, -1, -1, 1, -1, -1]] call autotest_fnc_checkEqual;
        _machine setVariable ["cigs_vending_credit", 0, true];
        player addMagazine COIN;
        [player, _machine] call cigs_vending_fnc_insertCoin;
        [{ (_machine getVariable ["cigs_vending_credit", 0]) == 1 }, 3] call autotest_fnc_waitFor;
        [player, _machine, 6] call cigs_vending_fnc_pressButton;
        private _ok = [{ !isNull ((_machine getVariable ["cigs_vending_tray", []]) param [5, objNull]) }, 3] call autotest_fnc_waitFor;
        ["the last pack drops", _ok] call autotest_fnc_check;
        ["stock 0", (_machine getVariable ["cigs_vending_stock", []]) param [5, -1], 0] call autotest_fnc_checkEqual;
        ["window 6 empty", TEX(_machine,6), ""] call autotest_fnc_checkEqual;
        deleteVehicle ((_machine getVariable ["cigs_vending_tray", []]) param [5, objNull]);
        [{ isNull ((_machine getVariable ["cigs_vending_tray", []]) param [5, objNull]) }, 2] call autotest_fnc_waitFor;
        _machine setVariable ["cigs_vending_credit", 5, true];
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
        private _ok = [{ (_machine getVariable ["cigs_vending_credit", 0]) == 1 }, 3] call autotest_fnc_waitFor;
        ["credit 1 from the hook", _ok] call autotest_fnc_check;
        cigs_vending_onPayment = { false };
        ["hook refuses: no credit", !([player, _machine] call cigs_vending_fnc_insertCoin)] call autotest_fnc_check;
        uiSleep 0.3;
        ["credit still 1", _machine getVariable ["cigs_vending_credit", -1], 1] call autotest_fnc_checkEqual;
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
        player addMagazine COIN;
        player addMagazine COIN;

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
        // the camera's picture, for a look at the framing (the screenshot leaves the dialog out)
        uiSleep 1.5;
        ["screenshot of the close-up view", screenshot "cigs_vending\closeup.png"] call autotest_fnc_check;
        uiSleep 0.5;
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
        ["hover shows a tooltip on every area", _noTip, []] call autotest_fnc_checkEqual;
        private _left = (_areas select { _x select 0 == "button" }) apply { (_x select 2) select 0 };
        ["button 1 left of button 8", (_left select 0) < (_left select 7), _left] call autotest_fnc_check;

        // click the coin slot, then button 4, then the pack in the tray
        private _centre = { (_this select 2) params ["_x0", "_y0", "_x1", "_y1"]; [(_x0 + _x1) / 2, (_y0 + _y1) / 2] };
        private _coin = _areas select (_areas findIf { _x select 0 == "coin" });
        private _c = _coin call _centre;
        [_display, 0, _c select 0, _c select 1] call cigs_vending_fnc_view_click;
        _ok = [{ (_machine getVariable ["cigs_vending_credit", 0]) == 1 }, 3] call autotest_fnc_waitFor;
        ["click on the coin slot: credit 1", _ok] call autotest_fnc_check;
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
