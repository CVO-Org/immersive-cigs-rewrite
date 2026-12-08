class CfgWeapons {

    // Butt (#456): what's left of a finished cigarette. A plain inventory item, so it can't be worn or lit.
    // Each brand declares its own with BUTT() / BUTT_CIGAR() (main\script_macros_cigs.hpp): the butt model of the
    // brand's shape (data\butts, tools\gear_icons\butt_models.py) and the brand's texture, both selections unlit.
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
    class GVAR(buttBase): CBA_MiscItem {
        scope = 0;
        author = CSTRING(author);
        displayName = CSTRING(butt);
        descriptionShort = CSTRING(butt_desc);

        model = QPATH_BASE_MODEL_BUTT_FILTER;
        picture = "";

        hiddenSelections[] = { "Camo", "CamoB" };
        hiddenSelectionsTextures[] = { QPATH_TEXTURE, QPATH_TEXTURE };
        hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT, QPATH_BASE_RVMAT };

        PVAR(isButt) = 1;
        // filter, filterless, papirosa or cigar: what field-stripping leaves (#456)
        PVAR(type) = "filter";

        // a weapon holder takes an item's textures from here (a butt dropped from the inventory)
        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 0.01;
            hiddenSelections[] = { "Camo", "CamoB" };
            hiddenSelectionsTextures[] = { QPATH_TEXTURE, QPATH_TEXTURE };
            hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT, QPATH_BASE_RVMAT };
        };
    };

    class NVGoggles;

    class GVAR(cigBase_nv): NVGoggles {
        visionMode[] = {"Normal"};
        thermalMode[] = {0};
        modelOptics[] = {};
        opticsPPEffects[] = {};

        scope = 0;
        author = CSTRING(author);
        mass = 0.02;

        displayName = CSTRING(cigarette);
        descriptionShort = ECSTRING(core,hmd_stage0);

        model = "";
        picture = "";

        // Camo is cigarette body, CamoB is lit portion. Defined in p3d. These names are in OFP2_ManSkeleton, no model.cfg change is needed.
        hiddenSelections[] = { "Camo", "CamoB" };

        // Texture paths for the hiddenSelections are defined in an array in the same order as listed in hiddenSelections:
        hiddenSelectionsTextures[] = {  QPATH_TEXTURE, QPATH_TEXTURE };
        hiddenSelectionsMaterials[] = {  QPATH_BASE_RVMAT, QPATH_BASE_RVMAT_LIT };

        PVAR(isSmokable) = 1;

        PVAR(totalPuffs) = 15;
        PVAR(curStage) = 0;
        PVAR(endStage) = 4;

        PVAR(smokeMultiplier) = 1;
        PVAR(smokeColor)[] = { 0.2, 0.2, 0.2 };
        PVAR(sound)[] = {QPVAR(smoke_3),QPVAR(smoke_4)};

        class ItemInfo {
            type = 616;
            hmdType = 0;
            uniformModel = "";
            modelOff = "";
            mass = 0.02;

            hiddenSelections[]={"Camo","CamoB"};
            hiddenSelectionsTextures[] = {  QPATH_TEXTURE, QPATH_TEXTURE };
            hiddenSelectionsMaterials[] = {  QPATH_BASE_RVMAT, QPATH_BASE_RVMAT_LIT };
        };

        KJW_Imposters_SuspicionAmount = 0;
        hoa_sling_slingWithHelmet = 0;
    };
};
