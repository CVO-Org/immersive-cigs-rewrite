class CfgWeapons {

    class EGVAR(base,cigBase_nv);

    class GVAR(cig0_nv): EGVAR(base,cigBase_nv) {

        scope = 1;  // hidden without ACE Arsenal Extended; compat_aceax shows it with AAE
        author = CSTRING(author);

        displayName = CSTRING(cigarette);
        descriptionShort = ECSTRING(core,hmd_stage0);

        model = QPATH_BASE_MODEL_CIG0;
        picture = QPATHTOF(data\ui\gear_cig0_x_ca.paa);

        // Texture paths for the hiddenSelections are defined in an array in the same order as listed in hiddenSelections:
        hiddenSelectionsTextures[] = {  QPATH_TEXTURE, QPATH_TEXTURE };
        hiddenSelectionsMaterials[] = {  QPATH_BASE_RVMAT, QPATH_BASE_RVMAT_LIT };

        PVAR(totalPuffs) = TOTALPUFFS;
        PVAR(curStage) = 0;
        PVAR(flavor)[] = { "smooth, bright, unapologetic", "a parade on a sunny day", "every shade of smoke", "light, split six ways", "loud colours, quiet drag", "a rooftop party at golden hour", "brunch with the chosen family", "the after-party, still going", "a little fabulous, a little ashy", "out, proud and slightly coughing", "M100F approved" };
        

        class ItemInfo {
            type = 616;
            hmdType = 0;
            uniformModel = QPATH_BASE_MODEL_CIG0;
            modelOff = QPATH_BASE_MODEL_CIG0;
            mass = 0.02;

            hiddenSelections[]={"Camo","CamoB"};
            hiddenSelectionsTextures[] = {  QPATH_TEXTURE, QPATH_TEXTURE };
            hiddenSelectionsMaterials[] = {  QPATH_BASE_RVMAT, QPATH_BASE_RVMAT_LIT };
        };
    };

    class GVAR(cig1_nv): GVAR(cig0_nv) {
        scope = _DEBUG_SCOPE_;

        descriptionShort = ECSTRING(core,hmd_stage1);

        model = QPATH_BASE_MODEL_CIG1;
        picture = QPATHTOF(data\ui\gear_cig1_x_ca.paa);

        PVAR(curStage) = 1;
        

        class ItemInfo: ItemInfo {
            uniformModel = QPATH_BASE_MODEL_CIG1;
            modelOff = QPATH_BASE_MODEL_CIG1;
        };
    };

    class GVAR(cig2_nv): GVAR(cig1_nv) {

        descriptionShort = ECSTRING(core,hmd_stage2);

        model = QPATH_BASE_MODEL_CIG2;
        picture = QPATHTOF(data\ui\gear_cig2_x_ca.paa);

        PVAR(curStage) = 2;
        

        class ItemInfo: ItemInfo {
            uniformModel = QPATH_BASE_MODEL_CIG2;
            modelOff = QPATH_BASE_MODEL_CIG2;
        };
    };

    class GVAR(cig3_nv): GVAR(cig1_nv) {
        scope = _DEBUG_SCOPE_;

        descriptionShort = ECSTRING(core,hmd_stage3);

        model = QPATH_BASE_MODEL_CIG3;
        picture = QPATHTOF(data\ui\gear_cig3_x_ca.paa);

        PVAR(curStage) = 3;
        

        class ItemInfo: ItemInfo {
            uniformModel = QPATH_BASE_MODEL_CIG3;
            modelOff = QPATH_BASE_MODEL_CIG3;
        };
    };

    class GVAR(cig4_nv): GVAR(cig1_nv) {
        scope = _DEBUG_SCOPE_;

        descriptionShort = ECSTRING(core,hmd_stage4);

        model = QPATH_BASE_MODEL_CIG4;
        picture = QPATHTOF(data\ui\gear_cig4_x_ca.paa);

        PVAR(curStage) = 4;
        

        class ItemInfo: ItemInfo {
            uniformModel = QPATH_BASE_MODEL_CIG4;
            modelOff = QPATH_BASE_MODEL_CIG4;
        };
    };

    // what's left of a finished one (#456)
    BUTT(QPATH_BASE_MODEL_BUTT_FILTER,filter);
};
