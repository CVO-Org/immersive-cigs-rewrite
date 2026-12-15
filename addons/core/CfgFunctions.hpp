class CfgFunctions {
    class ADDON {
        // tag = "cigs"; // the function will be named TAG_fnc_myOtherFunction
        class adv_fatigue {
            file = PATH_TO_FUNC_SUB(adv_fatigue);
            class adv_fatigue_addPuffs {};
            class adv_fatigue_enable {};
            class adv_fatigue_dutyFactor {};

            class cough {};
            class cough_server {};
            class cough_aleart {};
        };

        class combustion {
            file = PATH_TO_FUNC_SUB(combustion);
            class combustion_init { postInit = 1; };
            class combustion_check {};
            class combustion_do {};
        };

        class common {
            file = PATH_TO_FUNC_SUB(common);
            class isPlayer {};
            class convertItem {};
            class eyeDepth {};
            class isSwimming {};
            class isMouthCovered {};

            class add_slotItemChanged_EH {};
            class putWeaponAway {};

            class removeItemFromMag {};

            class checkCompatibleSkeleton {};
        };

        class config {
            file = PATH_TO_FUNC_SUB(config);
            class getAllItems {};
            class getCached {};
            class getRenamedItem {};
        };

        class eat_cig {
            file = PATH_TO_FUNC_SUB(eat_cig);
            class addEatAction { preInit = 1; };
            class canEat {};
            class eatCig {};
        };

        class effects {
            file = PATH_TO_FUNC_SUB(effects);
            class anim {};
            class smoke_effect {};

            class light_lighter {};
            class light_cig_glow {};
        };

        class fire {
            file = PATH_TO_FUNC_SUB(fire);
            class isFireSource {};
            class getFireSourceClasses {};
            class addFireActions {};
            class canLightFromFire {};
            class getBarrelHeat {};
            class canLightFromBarrel {};
        };
        class inspect {
            file = PATH_TO_FUNC_SUB(inspect);
            class canInspect {};
            class inspect {};
            class inspect_createObject {};
            class inspect_isWorn {};
            class inspect_moveCamera {};
            class inspect_onLoad {};
            class inspect_onUnload {};
            class inspect_update {};
        };

        class lighter {
            file = PATH_TO_FUNC_SUB(lighter);
            class hasLighter {};
            class getLighter {};
            class useLighter {};
            class getLightSources {};

            class modifyLighterAction {};
            class action_light_children {};
            class modifyLightTheirAction {};
            class action_light_their_children {};
        };

        class loop {
            file = PATH_TO_FUNC_SUB(loop);
            class loop {};
            class loopStart {};
            class loopStop {};          
        };

        class misc {
            file = PATH_TO_FUNC_SUB(misc);
            class cba_contextMenu { preInit = 1; };

            class postInit { postInit = 1; };
            class incompatibility { postInit = 1; };

            class arsenalTab {};
        };

        class respect {
            file = PATH_TO_FUNC_SUB(respect);
            class payRespect {};
            class payRespect_target {};
            class canPayRespect {};
        };

        class pack {
            file = PATH_TO_FUNC_SUB(pack);
            class canTakeFromPack {};
            class takeFromPack {};
            class action_pack_children {};
            class canTakeAndLight {};
        };

        class pickup {
            file = PATH_TO_FUNC_SUB(pickup);
            class pickup_getItem {};
            class pickup_getSound {};
            class pickup_canTake {};
            class pickup_take {};
            class pickup_take_server {};
            class pickup_addAction {};
            class pickup_addActions {};
        };

        class singleplayer {
            file = PATH_TO_FUNC_SUB(singleplayer);
            class addItemsInSP { postInit = 1; };
        };

        class smoking {
            file = PATH_TO_FUNC_SUB(smoking);

            class canStartSmoking {};
            class canStopSmoking {};

            class start_cig_their {};
            class start_cig {};
            class stop_cig {};
            class drop_cig {};

            class canGiveFireFromCig {};
            class giveFireFromCig {};
            class canLightTheirs {};
            class lightTheirs {};
            class canLightFromTheirs {};
            class lightFromTheirs {};
            class canChainLight {};
            class chainLight {};
            class getNextCig {};
            class lightFromSource {};
            class canLightOwn {};
            class lightOwn {};
            class lightWith {};
            
            class smoking_start {};
            class smoking_stop {};

            class getSmokableDisplayName {};
        };

        class sucking {
            file = PATH_TO_FUNC_SUB(sucking);

            class canStartSucking {};
            class canStopSucking {};

            class start_suck {};
            class stop_suck {};

            class sucking_start {};
            class sucking_stop {};
        };

    };
};
