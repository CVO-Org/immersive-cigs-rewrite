class CfgVehicles {
    // Weaponholder - hidden from 3DEN and Zeus since the pickup object below (#458), kept for existing missions
    class EGVAR(base,cigpackItem);

    class GVAR(cigarbox_5Item): EGVAR(base,cigpackItem) {
        scope = 1;
        scopeCurator = 1;
        displayName = CSTRING(cigarbox_5);
        author = CSTRING(author_cigarbox_5);

        class TransportMagazines {
            class GVAR(cigarbox_5) {
                magazine = QGVAR(cigarbox_5);
                count = 1;
            };
        };
    };

    // Pickup object (#458) - the base for every cigar brand's box (CIGARBOX_OBJECT in script_macros_cigs.hpp).
    // camo = the box, camo1 = the cigars in it.
    class EGVAR(base,pickupObject);
    class GVAR(boxObject): EGVAR(base,pickupObject) {
        scope = 2;
        scopeCurator = 2;
        displayName = CSTRING(cigarbox_5);
        author = CSTRING(author_cigarbox_5);
        model = QPATHTOF(data\cigarbox_5\cigarbox_5.p3d);
        hiddenSelections[] = {"camo", "camo1"};
        hiddenSelectionsTextures[] = {QPATHTOF(data\cigarbox_5\cigarbox_5_co.paa), QPATH_TEXTURE_CIGAR};
        hiddenSelectionsMaterials[] = {QPATHTOF(data\cigarbox_5\cigarbox_5.rvmat)};
        PVAR(item) = QGVAR(cigarbox_5);
    };
};

// Magazine - The "Item" in a units inventory
class CfgMagazines {
    class EGVAR(base,cigpack);

    class GVAR(cigarbox_5): EGVAR(base,cigpack) {
        cigs_vending_price = 12;       // at the vending machines (#546)
        author = CSTRING(author_cigarbox_5);
        scope = 2;

        displayName = CSTRING(cigarbox_5);
        descriptionShort = CSTRING(cigarbox_5_desc);

        model = QPATHTOF(data\cigarbox_5\cigarbox_5.p3d);
        picture = QPATHTOF(data\ui\gear_cigarbox_5_x_ca.paa);

        count = 5;

        PVAR(unpackSound)[] = {QPVAR(unwrap_01)};

        PVAR(item_glasses) = QGVAR(cigar0);
        PVAR(item_hmd) = QGVAR(cigar0_nv);
    };
};
