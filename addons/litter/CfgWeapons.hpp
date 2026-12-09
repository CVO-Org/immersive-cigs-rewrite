// What field-stripping a butt leaves (#456): generic, not per brand. Models from tools\gear_icons\butt_models.py,
// icons from tools\gear_icons\leftover_icons.py. Hidden in the arsenal, like the butts.
class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;

    class GVAR(strippedFilter): CBA_MiscItem {
        scope = 1;
        author = ECSTRING(main,author);
        displayName = CSTRING(strippedFilter);
        descriptionShort = CSTRING(strippedFilter_desc);
        model = QPATHTOEF(base,data\butts\stripped_filter.p3d);
        picture = QPATHTOF(data\ui\gear_stripped_filter_x_ca.paa);
        hiddenSelections[] = { "Camo" };
        // the base texture's filter part: plain cork paper
        hiddenSelectionsTextures[] = { QPATHTOEF(base,data\texture.paa) };
        hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT };
        PVAR(isLeftover) = 1;

        class ItemInfo: CBA_MiscItem_ItemInfo {
            mass = 0.005;
            hiddenSelections[] = { "Camo" };
            hiddenSelectionsTextures[] = { QPATHTOEF(base,data\texture.paa) };
            hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT };
        };
    };

    class GVAR(strippedTube): GVAR(strippedFilter) {
        displayName = CSTRING(strippedTube);
        descriptionShort = CSTRING(strippedTube_desc);
        model = QPATHTOEF(base,data\butts\stripped_tube.p3d);
        picture = QPATHTOF(data\ui\gear_stripped_tube_x_ca.paa);
        // plain cardboard
        hiddenSelectionsTextures[] = { "#(argb,8,8,3)color(0.92,0.9,0.84,1,co)" };

        class ItemInfo: ItemInfo {
            hiddenSelectionsTextures[] = { "#(argb,8,8,3)color(0.92,0.9,0.84,1,co)" };
        };
    };

    // Burned-up cigarette and cigar for the NVG slot (#456), see CfgGlasses.hpp.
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
        descriptionShort = CSTRING(burned_desc_cigar);
        model = QPATHTOEF(base,data\cigar4.p3d);
        picture = QPATHTOF(data\ui\gear_burned_cigar_x_ca.paa);

        class ItemInfo: ItemInfo {
            uniformModel = QPATHTOEF(base,data\cigar4.p3d);
            modelOff = QPATHTOEF(base,data\cigar4.p3d);
        };
    };
};
