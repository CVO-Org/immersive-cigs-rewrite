// Weaponholder - The "empty vehicle" with the item in its inventory. Hidden from 3DEN and Zeus since the pickup object (#458), kept for existing missions.
class CfgVehicles {
    class EGVAR(base,cigpackItem);
    class GVAR(crayonpackItem): EGVAR(base,cigpackItem) {
        scope = 1;
        scopeCurator = 1;
        displayName = CSTRING(crayonpack);
        author = CSTRING(author);

        class TransportMagazines {
            class GVAR(crayonpack) {
                magazine = QGVAR(crayonpack);
                count = 1;
            };
        };
    };

    // Pickup object (#458): the crayon pack's own model, "Take" gives the item
    class EGVAR(base,pickupObject);
    class GVAR(packObject): EGVAR(base,pickupObject) {
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(crayonpack);
        author = CSTRING(author);
        model = QPATHTOF(data\crayonpack\crayonpack.p3d);
        PVAR(item) = QGVAR(crayonpack);
    };

    // Inspect view (#571): the crayons share one model, see addons\base\inspect.hpp
    class PVAR(inspect_base);
    class PVAR(inspect_crayon): PVAR(inspect_base) {
        model = QPATHTOF(data\crayon\crayon.p3d);
        hiddenSelections[] = { "camo" };
        hiddenSelectionsTextures[] = { QPATHTOF(data\crayon\crayon_black_CO.paa) };
        hiddenSelectionsMaterials[] = {};
        PVAR(inspect_axis)[] = { 0.090, 0.967, 0.239 };
    };
};

class CfgMagazines {
    // Modded Item
    class EGVAR(base,cigpack);
    class GVAR(crayonpack): EGVAR(base,cigpack) {
        cigs_vending_price = 2;        // at the vending machines (#546)
        author = CSTRING(author);
        scope = 2;

        displayName = CSTRING(crayonpack);
        descriptionShort = CSTRING(crayonpack_desc);
        model = QPATHTOF(data\crayonpack\crayonpack.p3d);
        picture = QPATHTOF(data\ui\gear_crayonpack_ca.paa);

        count = 24;

        PVAR(item_glasses)[] = { CRAYONS };
        PVAR(item_hmd)[] = { CRAYONS_NV };
    };
};
