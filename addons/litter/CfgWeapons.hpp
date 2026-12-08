// Burned-up cigarette and cigar for the NVG slot (#456), see CfgGlasses.hpp.

class CfgWeapons {
    class NVGoggles;

    class GVAR(burnedCig_nv): NVGoggles {
        visionMode[] = {"Normal"};
        thermalMode[] = {0};
        modelOptics[] = {};
        opticsPPEffects[] = {};

        scope = 1;
        author = ECSTRING(main,author);
        mass = 0.01;
        displayName = CSTRING(burnedCig);
        descriptionShort = CSTRING(burned_desc);
        model = QPATH_BASE_MODEL_CIG4;
        picture = QPATHTOF(data\ui\gear_burned_cig_x_ca.paa);
        hiddenSelections[] = { "Camo", "CamoB" };
        hiddenSelectionsTextures[] = { BURNED_TEXTURE, BURNED_TEXTURE };
        hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT, QPATH_BASE_RVMAT };
        PVAR(isBurned) = 1;

        class ItemInfo {
            type = 616;
            hmdType = 0;
            uniformModel = QPATH_BASE_MODEL_CIG4;
            modelOff = QPATH_BASE_MODEL_CIG4;
            mass = 0.01;
            hiddenSelections[] = { "Camo", "CamoB" };
            hiddenSelectionsTextures[] = { BURNED_TEXTURE, BURNED_TEXTURE };
            hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT, QPATH_BASE_RVMAT };
        };
    };

    class GVAR(burnedCigar_nv): GVAR(burnedCig_nv) {
        displayName = CSTRING(burnedCigar);
        model = QPATHTOEF(base,data\cigar4.p3d);
        picture = QPATHTOF(data\ui\gear_burned_cigar_x_ca.paa);

        class ItemInfo: ItemInfo {
            uniformModel = QPATHTOEF(base,data\cigar4.p3d);
            modelOff = QPATHTOEF(base,data\cigar4.p3d);
        };
    };
};
