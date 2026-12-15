class CBA_Extended_EventHandlers_base;

class CfgVehicles {
    // Weaponholder - The "empty vehicle" with the pack in its inventory. Hidden from 3DEN and Zeus since the pickup
    // objects below (#458); kept so existing missions still work, and packs dropped from the inventory still use it.
    class WeaponHolder_Single_limited_item_F;

    class GVAR(cigpackItem): WeaponHolder_Single_limited_item_F {
        scope = 1;
        scopeCurator = 1;
        displayName = CSTRING(cigpack);
        author = CSTRING(author);
        vehicleClass = "Magazines";

        editorCategory = QPVAR(category_main);
        editorSubcategory = QPVAR(subcategory_cigpacks);

        class TransportMagazines {
            class GVAR(cigpack) {
                magazine = QGVAR(cigpack);
                count = 1;
            };
        };
    };

    // Pickup object - a static object (no PhysX, stays where it is placed) with a "Take <item>" action:
    // the server deletes it and the item named in cigs_item goes into the player's inventory (cigs_core_fnc_pickup_take).
    // Every format gets its own child with its model: packs (packObject), cigar boxes (cigs_cigars_boxObject), later tins, lighters ...
    class Static;
    class GVAR(pickupObject): Static {
        scope = 1;
        scopeCurator = 1;
        displayName = "";
        author = CSTRING(author);

        // Static inherits side = 4 (unknown) from All, and Zeus only lists empty objects with side = 3
        // (like Thing and Building: NonStrategic). 3DEN sorts by editorCategory and shows them either way.
        side = 3;

        simulation = "house";
        model = "\A3\Weapons_F\empty.p3d";
        destrType = "DestructNo";
        icon = "iconObject_1x1";
        mapSize = 0.1;
        vehicleClass = "Objects";

        editorCategory = QPVAR(category_main);
        editorSubcategory = QPVAR(subcategory_cigpacks);

        // CBA switches XEH off for Static; the class init event handler adds the scroll-wheel action without ACE
        class EventHandlers {
            class CBA_Extended_EventHandlers: CBA_Extended_EventHandlers_base {};
        };
        SLX_XEH_DISABLED = 0;

        // The item "Take" gives (a CfgMagazines, CfgWeapons or CfgGlasses class)
        PVAR(item) = "";
        // CfgSounds classes, one is played at random on "Take"; {} = silent
        PVAR(pickupSounds)[] = {QPVAR(pickup_01),QPVAR(pickup_02),QPVAR(pickup_03),QPVAR(pickup_04),QPVAR(pickup_05),QPVAR(pickup_06),QPVAR(pickup_07),QPVAR(pickup_08),QPVAR(pickup_09),QPVAR(pickup_10)};
    };

    // Cigarette pack - the base pack model, a brand only swaps the texture (PACK_OBJECT in script_macros_cigs.hpp)
    class GVAR(packObject): GVAR(pickupObject) {
        displayName = CSTRING(cigpack);
        model = QPATH_MODEL_CIGPACK;
        hiddenSelections[] = {"camo"};
        hiddenSelectionsTextures[] = {QPATH_TEXTURE};
        PVAR(item) = QGVAR(cigpack);
    };

    // Matches and lighters (core items) - their own models (#464). The two disposable lighters share one model and
    // differ in the body's texture (camo). Renamed in #532; the old classnames (cigs_matchesObject ...) live on in
    // cigs_legacy, scope 1, so missions that placed them keep them.
    class PVAR(matches_standardObject): GVAR(pickupObject) {
        scope = 2;
        scopeCurator = 2;
        displayName = ECSTRING(core,matches_standard);
        author = ECSTRING(core,author);
        editorSubcategory = QPVAR(subcategory_lighters);
        model = QPATHTOEF(core,data\matches\matches.p3d);
        PVAR(item) = QPVAR(matches_standard);
    };
    class PVAR(matches_stormObject): PVAR(matches_standardObject) {
        displayName = ECSTRING(core,matches_storm);
        model = QPATHTOEF(core,data\matches_storm\matches_storm.p3d);
        PVAR(item) = QPVAR(matches_storm);
    };
    // the same box with its drawer pulled out, showing the matches: gives the same item
    class PVAR(matches_storm_openObject): PVAR(matches_stormObject) {
        displayName = ECSTRING(core,matches_storm_open);
        model = QPATHTOEF(core,data\matches_storm\matches_storm_open.p3d);
    };
    class PVAR(matchbookObject): PVAR(matches_standardObject) {
        displayName = ECSTRING(core,matchbook);
        model = QPATHTOEF(core,data\matchbook\matchbook.p3d);
        PVAR(item) = QPVAR(matchbook);
    };
    class PVAR(lighter_zippoObject): PVAR(matches_standardObject) {
        displayName = ECSTRING(core,lighter_zippo);
        model = QPATHTOEF(core,data\lighter\lighter.p3d);
        PVAR(item) = QPVAR(lighter_zippo);
    };
    class PVAR(lighter_disposableObject): PVAR(lighter_zippoObject) {
        displayName = ECSTRING(core,lighter_disposable);
        model = QPATHTOEF(core,data\lighter_disposable\disposable.p3d);
        hiddenSelections[] = {"camo"};
        hiddenSelectionsTextures[] = {QPATHTOEF(core,data\lighter_disposable\disposable_green_co.paa)};
        PVAR(item) = QPVAR(lighter_disposable);
    };
    class PVAR(lighter_cricketObject): PVAR(lighter_zippoObject) {
        displayName = ECSTRING(core,lighter_cricket);
        model = QPATHTOEF(core,data\lighter_disposable\disposable.p3d);
        hiddenSelections[] = {"camo"};
        hiddenSelectionsTextures[] = {QPATHTOEF(core,data\lighter_disposable\disposable_orange_co.paa)};
        PVAR(item) = QPVAR(lighter_cricket);
    };

    #include "inspect.hpp"
};

// Magazine - The "Item" in a units inventory
class CfgMagazines {
    class CA_Magazine;

    class GVAR(cigpack): CA_Magazine {
        cigs_vending_price = 5;        // at the vending machines (#546), every pack that has no price of its own
        author = CSTRING(author);
        scope = 1;

        displayName = CSTRING(cigpack);
        descriptionShort = CSTRING(cigpack_desc);
        model = QPATH_MODEL_CIGPACK;
        picture = QPATHTOF(data\ui\gear_cigpack_x_ca.paa);

        ammo = "";
        count = 20;
        initSpeed = 0;
        tracersEvery = 0;
        lastRoundsTracer = 0;
        mass = 2;

        ACE_asItem = 1;

        PVAR(isPack) = 1;
        PVAR(unpackSound)[] = {QPVAR(unwrap_01),QPVAR(unwrap_02),QPVAR(unwrap_03)};
        PVAR(item_glasses) = QGVAR(cig0);
        PVAR(item_hmd) = QGVAR(cig0_nv);
    };
};
