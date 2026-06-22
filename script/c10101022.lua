local s,id=GetID()
SET_GALA = 0xff1

-- Gala synchro
function s.initial_effect(c)
    -- syncro proc - 1,1 tuner, 1-99 non-tuners
    Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
    -- ss material
    local e=Effect.CreateEffect(c)
    e:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e:SetCode(EVENT_SPSUMMON_SUCCESS)
    e:SetProperty(EFFECT_FLAG_DELAY)
	c:RegisterEffect(e)
end
