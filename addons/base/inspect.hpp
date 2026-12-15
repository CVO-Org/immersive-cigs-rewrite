// Inspect view (#571): the models many items share, one class each, named after the model file: cigs_inspect_<file>.
// cigs_core_fnc_inspect_createObject makes a simple object of it, because only one made from a class takes the item's
// textures. Never placed by anyone. Included inside CfgVehicles (cigpack.hpp). A brand with its own retextured model adds its class the same way.
#define INSPECT_MODEL(NAME,PARENT) \
    class DOUBLES(PVAR(inspect),NAME): PVAR(PARENT) { \
        model = QPATHTOF(data\##NAME##.p3d); \
    }

#define INSPECT_STAGES(NAME,PARENT) \
    INSPECT_MODEL(NAME##0,PARENT); \
    INSPECT_MODEL(NAME##1,PARENT); \
    INSPECT_MODEL(NAME##2,PARENT); \
    INSPECT_MODEL(NAME##3,PARENT); \
    INSPECT_MODEL(NAME##4,PARENT)

#define INSPECT_BUTT(NAME) \
    class DOUBLES(PVAR(inspect),NAME): PVAR(inspect_base) { \
        model = QPATHTOF(data\butts\##NAME##.p3d); \
    }

    class PVAR(inspect_base): Static {
        scope = 1;
        scopeCurator = 0;
        author = CSTRING(author);
        displayName = "";
        simulation = "house";
        model = "\A3\Weapons_F\empty.p3d";
        destrType = "DestructNo";

        hiddenSelections[] = { "Camo", "CamoB" };
        hiddenSelectionsTextures[] = { QPATHTOF(data\texture.paa), QPATHTOF(data\texture.paa) };
        hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT, QPATH_BASE_RVMAT };
    };

    // worn in the mouth: the direction of the long axis in the model, so the view can show it level
    class PVAR(inspect_cigarette): PVAR(inspect_base) {
        PVAR(inspect_axis)[] = { 0.104, 0.964, 0.247 };
    };
    class PVAR(inspect_thick): PVAR(inspect_base) {
        PVAR(inspect_axis)[] = { -0.276, 0.890, 0.364 };
    };

    INSPECT_STAGES(cig,inspect_cigarette);
    INSPECT_STAGES(cig_nofilter,inspect_cigarette);
    INSPECT_STAGES(cig_slim,inspect_cigarette);
    INSPECT_STAGES(cig_papirosa,inspect_cigarette);
    INSPECT_STAGES(cigar,inspect_thick);

    INSPECT_BUTT(butt_filter_1);
    INSPECT_BUTT(butt_filterless_1);
    INSPECT_BUTT(butt_slim_1);
    INSPECT_BUTT(butt_papirosa_1);
    INSPECT_BUTT(butt_cigar_1);
    INSPECT_BUTT(stripped_filter);
    INSPECT_BUTT(stripped_tube);
