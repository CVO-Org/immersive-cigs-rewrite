// Butts on the ground (#456): pickup objects (cigs_base_pickupObject, #458) with a butt model of their own, lying
// flat. cigs_litter_fnc_dropButt picks one of the four variants of the butt's shape, gives it the brand's texture and
// sets cigs_item to the brand's butt, so "Take" (ACE or the scroll wheel) gives back what was dropped.
#define BUTT_OBJECT(SHAPE,N) \
    class DOUBLES(GVAR(butt),DOUBLES(SHAPE,N)): GVAR(buttObject) { \
        model = QPATHTOEF(base,data\butts\butt_##SHAPE##_##N##.p3d); \
    }

#define BUTT_OBJECTS(SHAPE) \
    BUTT_OBJECT(SHAPE,1); \
    BUTT_OBJECT(SHAPE,2); \
    BUTT_OBJECT(SHAPE,3); \
    BUTT_OBJECT(SHAPE,4)

class CfgVehicles {
    class EGVAR(base,pickupObject);
    class GVAR(buttObject): EGVAR(base,pickupObject) {
        scope = 1;
        scopeCurator = 0;
        displayName = ECSTRING(base,butt);
        model = QPATH_BASE_MODEL_BUTT_FILTER;
        hiddenSelections[] = { "Camo", "CamoB" };
        hiddenSelectionsTextures[] = { QPATHTOEF(base,data\texture.paa), QPATHTOEF(base,data\texture.paa) };
        hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT, QPATH_BASE_RVMAT };
        // set per object by cigs_litter_fnc_dropButt
        PVAR(item) = "";
    };

    BUTT_OBJECTS(filter);
    BUTT_OBJECTS(slim);
    BUTT_OBJECTS(filterless);
    BUTT_OBJECTS(papirosa);
    BUTT_OBJECTS(cigar);
};
