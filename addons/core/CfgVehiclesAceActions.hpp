class Man;
class CAManBase: Man {
    class ACE_Actions {
        class ACE_Head {
            class PVAR(start_cig_their)
            {
                displayName = CSTRING(start_cig_their);
                condition = Q([_player] call FUNC(hasLighter) && { [_target] call FUNC(canStartSmoking) });
                statement = Q(call FUNC(start_cig_their));
                showDisabled = 0;
                exceptions[] = {"isNotInside", "isNotSitting"};
                icon = QPATHTOF(data\ui\light_cig.paa);
            };        
            class PVAR(give_fire_from_cig)
            {
                displayName = CSTRING(give_fire_from_cig);
                condition = Q(call FUNC(canGiveFireFromCig));
                statement = Q(call FUNC(giveFireFromCig));
                showDisabled = 0;
                exceptions[] = {"isNotInside", "isNotSitting"};
                icon = QPATHTOF(data\ui\light_cig.paa);
            };
            class PVAR(light_from_theirs)
            {
                displayName = CSTRING(light_from_theirs);
                condition = Q(call FUNC(canLightFromTheirs));
                statement = Q(call FUNC(lightFromTheirs));
                showDisabled = 0;
                exceptions[] = {"isNotInside", "isNotSitting"};
                icon = QPATHTOF(data\ui\light_cig.paa);
            };
            class PVAR(pay_respect)
            {
                displayName = CSTRING(pay_respect);
                condition = Q(call FUNC(canPayRespect));
                statement = Q(call FUNC(payRespect));
                showDisabled = 0;
                exceptions[] = {"isNotInside", "isNotSitting"};
                icon = QPATHTOF(data\ui\light_cig.paa);
            };        
        };
    };

    class ACE_SelfActions {
        class ACE_Equipment {
            // Take from Pack
            class PVAR(takeFromPack)
            {
                displayName = CSTRING(takeFromPack);
                condition = Q([_player] call FUNC(canTakeFromPack));
                statement = "";
                insertChildren = Q([_player] call FUNC(action_pack_children));
                showDisabled = 0;
                exceptions[] = {"isNotInside", "isNotSitting"};
                icon = QPATHTOF(data\ui\take_cig.paa);
            };

            // Smokable Actions
            class PVAR(start_cig_own)
            {
                displayName = CSTRING(start_cig_own);
                condition = Q([_player] call FUNC(hasLighter) && { [_player] call FUNC(canStartSmoking) });
                statement = Q([_player] call FUNC(start_cig));
                modifierFunction = Q(call FUNC(modifyLighterAction));
                showDisabled = 0;
                exceptions[] = {"isNotInside", "isNotSitting"};
                icon = QPATHTOF(data\ui\light_cig.paa);
            };
            class PVAR(chain_light)
            {
                displayName = CSTRING(chain_light);
                condition = Q([_player] call FUNC(canChainLight));
                statement = Q([_player] call FUNC(chainLight));
                showDisabled = 0;
                exceptions[] = {"isNotInside", "isNotSitting"};
                icon = QPATHTOF(data\ui\light_cig.paa);
            };
            class PVAR(light_from_barrel)
            {
                displayName = CSTRING(light_from_barrel);
                condition = Q([_player] call FUNC(canLightFromBarrel));
                statement = Q([ARR_3(_player,_player,true)] call FUNC(lightFromSource));
                showDisabled = 0;
                exceptions[] = {"isNotInside", "isNotSitting"};
                icon = QPATHTOF(data\ui\light_cig.paa);
            };
            class PVAR(stop_cig)
            {
                displayName = CSTRING(stop_cig);
                condition = Q([_player] call FUNC(canStopSmoking));
                statement = Q([_player] call FUNC(stop_cig));
                showDisabled = 0;
                exceptions[] = {"isNotInside", "isNotSitting"};
                icon = QPATHTOF(data\ui\light_cig.paa);
            };

            // Suckable Actions
            class PVAR(start_suck)
            {
                displayName = CSTRING(sucking_start);
                condition = Q([_player] call FUNC(canStartSucking));
                statement = Q([_player] call FUNC(start_suck));
                showDisabled = 0;
                exceptions[] = {"isNotInside", "isNotSitting"};
                icon = QPATHTOF(data\ui\pop_consume.paa);
            };
            class PVAR(stop_suck)
            {
                displayName = CSTRING(sucking_stop);
                condition = Q([_player] call FUNC(canStopSucking));
                statement = Q([_player] call FUNC(stop_suck));
                showDisabled = 0;
                exceptions[] = {"isNotInside", "isNotSitting"};
                icon = QPATHTOF(data\ui\pop_consume.paa);
            };
        };
    };
};
