// Weaponholder - The "empty vehicle" with the item in its inventory. Hidden from 3DEN and Zeus since the pickup object (#458), kept for existing missions.
class CfgVehicles {
    class EGVAR(base,cigpackItem);

    class GVAR(cigpackItem): EGVAR(base,cigpackItem) {
        scope = 1;
        scopeCurator = 1;
        displayName = CSTRING(cigpack);
        author = CSTRING(author);

        class TransportMagazines {
            class GVAR(cigpack) {
                magazine = QGVAR(cigpack);
                count = 1;
            };
        };
    };

    // Pickup object (#458): the base pack model with this brand's texture, "Take" gives the item
    PACK_OBJECT(cigpack);
};

// Magazine - The "Item" in a units inventory
class CfgMagazines {
    class EGVAR(base,cigpack);

    class GVAR(cigpack): EGVAR(base,cigpack) {
        cigs_vending_price = 6;        // at the vending machines (#546): premium
        author = CSTRING(author);
        scope = 2;

        displayName = CSTRING(cigpack);
        descriptionShort = CSTRING(cigpack_desc);
        model = QPATH_MODEL_CIGPACK;
        picture = QPATHTOF(data\ui\gear_cigpack_x_ca.paa);

        count = 20;

        PVAR(item_glasses) = QGVAR(cig0);
        PVAR(item_hmd) = QGVAR(cig0_nv);
    };
};
