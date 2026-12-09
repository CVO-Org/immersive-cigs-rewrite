class CfgVehicles {

    #include "CfgVehiclesAceActions.hpp"

    // Weaponholders - hidden from 3DEN and Zeus since the pickup objects (cigs_matches_standardObject ..., in cigs_base, #458),
    // kept for existing missions. Their classnames stay as they were; since #532 they hold the renamed items.
    class WeaponHolder_Single_limited_item_F;

    class PVAR(matchesItem): WeaponHolder_Single_limited_item_F {
        scope = 1;
        scopeCurator = 1;
        displayName = CSTRING(matches_standard);
        author = CSTRING(author);
        vehicleClass = "Magazines";

        editorCategory = QPVAR(category_main);
        editorSubcategory = QPVAR(subcategory_lighters);

        class TransportMagazines {
            class PVAR(matches_standard) {
                magazine = QPVAR(matches_standard);
                count = 1;
            };
        };
    };

    class PVAR(lighterItem): PVAR(matchesItem) {
        displayName = CSTRING(lighter_zippo);
        author = CSTRING(author);

        class TransportMagazines {
            class PVAR(lighter_zippo) {
                magazine = QPVAR(lighter_zippo);
                count = 1;
            };
        };
    };

    class PVAR(matches_huntingItem): PVAR(matchesItem) {
        displayName = CSTRING(matches_storm);

        class TransportMagazines {
            class PVAR(matches_storm) {
                magazine = QPVAR(matches_storm);
                count = 1;
            };
        };
    };

    class PVAR(matchbookItem): PVAR(matchesItem) {
        displayName = CSTRING(matchbook);

        class TransportMagazines {
            class PVAR(matchbook) {
                magazine = QPVAR(matchbook);
                count = 1;
            };
        };
    };

    class PVAR(lighter_cheapItem): PVAR(matchesItem) {
        displayName = CSTRING(lighter_disposable);

        class TransportMagazines {
            class PVAR(lighter_disposable) {
                magazine = QPVAR(lighter_disposable);
                count = 1;
            };
        };
    };

    class PVAR(lighter_cricketItem): PVAR(matchesItem) {
        displayName = CSTRING(lighter_cricket);

        class TransportMagazines {
            class PVAR(lighter_cricket) {
                magazine = QPVAR(lighter_cricket);
                count = 1;
            };
        };
    };
};
