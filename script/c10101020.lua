local s,id=GetID()
SET_GALA = 0xff1

-- Gala Gato
function s.initial_effect(c)
    -- On Summon, Send one "Gala" gard from deck to grave
    local e = Effect.CreateEffect(c)
    -- send to grave
	e:SetCategory(CATEGORY_TOGRAVE)
    -- optional trigger
	e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    -- idfk
	e:SetProperty(EFFECT_FLAG_DELAY)
    -- on ss
	e:SetCode(EVENT_SUMMON_SUCCESS)
    -- hard once per turn
	e:SetCountLimit(1,id)
    -- get target
	e:SetTarget(s.tgtarget)
	e:SetOperation(s.tgop)
	c:RegisterEffect(e)

end
function s.tgfilter(c)
	return (c:IsSetCard(SET_GALA) or (c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_MACHINE))) and c:IsAbleToGrave()
end
-- copied from girsu, the orcust meckk-knight
function s.tgtarget(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,
                        LOCATION_DECK+LOCATION_EXTRA,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end
-- effect to send to grave
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local tc=Duel.SelectMatchingCard(tp,s.tgfilter,
            tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil):GetFirst()
	if not (tc and Duel.SendtoGrave(tc,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_GRAVE)) then
        return
    end
end

