// Weaponholder - The "empty vehicle" with the item in its inventory. Hidden from 3DEN and Zeus since the pickup object (#458), kept for existing missions.
class CfgVehicles {
    class EGVAR(base,cigpackItem);

    class GVAR(poppackItem): EGVAR(base,cigpackItem) {
        scope = 1;
        scopeCurator = 1;
        displayName = CSTRING(poppack);
        author = CSTRING(author);

        class TransportMagazines {
            class GVAR(poppack) {
                magazine = QGVAR(poppack);
                count = 1;
            };
        };
    };

    // Pickup object (#458): the PopRocks pack's own model, "Take" gives the item
    class EGVAR(base,pickupObject);
    class GVAR(packObject): EGVAR(base,pickupObject) {
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(poppack);
        author = CSTRING(author);
        model = QPATHTOF(data\poppack\poppack.p3d);
        PVAR(item) = QGVAR(poppack);
    };

    // Inspect view (#571): the direction of the lollipop's long axis, see addons\base\inspect.hpp
    class PVAR(inspect_base);
    class PVAR(inspect_pop): PVAR(inspect_base) {
        model = QPATHTOF(data\pop\pop.p3d);
        hiddenSelections[] = {};
        hiddenSelectionsTextures[] = {};
        hiddenSelectionsMaterials[] = {};
        PVAR(inspect_axis)[] = { 0.362, 0.844, 0.395 };
    };
};

class CfgMagazines {
    // Modded Item
    class EGVAR(base,cigpack);
    class GVAR(poppack): EGVAR(base,cigpack) {
        cigs_vending_price = 1;        // at the vending machines (#546)
        author = CSTRING(author);
        scope = 2;

        displayName = CSTRING(poppack);
        descriptionShort = CSTRING(poppack_desc);
        model = QPATHTOF(data\poppack\poppack.p3d);
        picture = QPATHTOF(data\ui\gear_poppack_x_ca.paa);

        count = 1;

        PVAR(item_glasses) = QGVAR(pop0);
        PVAR(item_hmd) = QGVAR(pop0_nv);
    };
};
