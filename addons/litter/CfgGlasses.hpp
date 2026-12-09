// Burned-up cigarette and cigar (#456): left in the facewear slot when the unit catches fire while smoking
// (cigs_litter_fnc_burnUp). Charred, can't be smoked (no cigs_isSmokable), hidden in the arsenal.

class CfgGlasses {
    class None;

    class GVAR(burnedCig): None {
        scope = 1;
        author = ECSTRING(main,author);
        mass = 0.01;
        displayName = CSTRING(burnedCig);
        descriptionShort = CSTRING(burned_desc);
        model = QPATH_BASE_MODEL_CIG4;
        picture = QPATHTOF(data\ui\gear_burned_cig_x_ca.paa);
        identityTypes[] = {};
        hiddenSelections[] = { "Camo", "CamoB" };
        hiddenSelectionsTextures[] = { BURNED_TEXTURE, BURNED_TEXTURE };
        hiddenSelectionsMaterials[] = { QPATH_BASE_RVMAT, QPATH_BASE_RVMAT };
        PVAR(isBurned) = 1;
        KJW_Imposters_SuspicionAmount = 0;
    };

    class GVAR(burnedCigar): GVAR(burnedCig) {
        displayName = CSTRING(burnedCigar);
        descriptionShort = CSTRING(burned_desc_cigar);
        model = QPATHTOEF(base,data\cigar4.p3d);
        picture = QPATHTOF(data\ui\gear_burned_cigar_x_ca.paa);
    };
};
