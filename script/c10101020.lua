local s,id=GetID()
SET_GALA = 0xff1
-- Gala Aeh
function s.initial_effect(c)
    -- If you control a "Gala" card, you can special summon this card from your hand.
    ------------------------------------------------
	-- (1) Special Summon from hand if you control a Gala
	------------------------------------------------
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(s.hspcon)
	e1:SetCountLimit(1,{id,0})
	c:RegisterEffect(e1)

    -- You can banish this card from you GY, add one "Gala" card from your deck
    -- to your hand. You can only use each effect of "Gala Aeh" once per turn.
    local e2=Effect.CreateEffect(c)
    -- e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCountLimit(1,{id,1})
    e2:SetCost(s.thcost)
    e2:SetTarget(s.thtg)
    e2:SetOperation(s.thop)
    c:RegisterEffect(e2)
end

------------------------------------------------
-- (1) hand summon condition
------------------------------------------------
function s.galafilter(c)
	return c:IsSetCard(0xff1)
end

function s.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.IsExistingMatchingCard(s.galafilter,tp,LOCATION_ONFIELD,0,1,nil)
end


-- banish this card from your GY
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:IsAbleToRemoveAsCost()
    end
    Duel.Remove(c,POS_FACEUP,REASON_COST)
end
-- 1 "Gala" card/ any gala card
function s.thfilter(c)
    return c:IsSetCard(SET_GALA)
        and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(
            s.thfilter,
            tp,
            LOCATION_DECK,
            0,
            1,
            nil
        )
    end

    Duel.SetOperationInfo(
        0,
        CATEGORY_TOHAND,
        nil,
        1,
        tp,
        LOCATION_DECK
    )
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)

    local g=Duel.SelectMatchingCard(
        tp,
        s.thfilter,
        tp,
        LOCATION_DECK,
        0,
        1,
        1,
        nil
    )

    local tc=g:GetFirst()
    if tc then
        Duel.SendtoHand(tc,nil,REASON_EFFECT)
        Duel.ConfirmCards(1-tp,tc)
    end
end
