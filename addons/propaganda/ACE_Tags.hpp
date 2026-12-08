// CVO members only (cigs_propaganda_cvo), and not where CVO Auxiliary brings its own stencils
#define STENCIL_CONDITION QUOTE(missionNamespace getVariable [ARR_2(QQGVAR(cvo),false)] && {!isClass (configFile >> 'CfgPatches' >> 'cvo_branding')})

class ACE_Tags {
    class cvo_stencil_black {
        displayName = "Voron";
        requiredItem = "CVO_SpraypaintBlack";
        textures[] = {QPATHTOF(data\cvo_stencil_black_ca.paa)};
        icon = QPATHTOF(data\cvo_stencil_black_ca.paa);
        condition = STENCIL_CONDITION;
    };
    class cvo_stencil_white: cvo_stencil_black {
        requiredItem = "CVO_SpraypaintWhite";
        textures[] = {QPATHTOF(data\cvo_stencil_white_ca.paa)};
        icon = QPATHTOF(data\cvo_stencil_white_ca.paa);
    };
    class cvo_stencil_red: cvo_stencil_black {
        requiredItem = "CVO_SpraypaintRed";
        textures[] = {QPATHTOF(data\cvo_stencil_red_ca.paa)};
        icon = QPATHTOF(data\cvo_stencil_red_ca.paa);
    };
};
