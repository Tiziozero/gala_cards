local s,id=GetID()
SET_GALA = 0xff1
-- Gala Gato
function s.initial_effect(c)
    -- When this card is Normal or Special Summoned; you can send one "Gala" card
    -- from your Deck or Extra Deck to the GY.
    local e = Effect.CreateEffect(c)
    -- send to grave
	e:SetCategory(CATEGORY_TOGRAVE)
    -- optional trigger
	e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    -- "if" (vs "when". this makes it "if".)
	e:SetProperty(EFFECT_FLAG_DELAY)
    -- on ss
	e:SetCode(EVENT_SUMMON_SUCCESS)
    -- hard once per turn
	e:SetCountLimit(1,id)
    -- get target
	e:SetTarget(s.tgtarget)
	e:SetOperation(s.tgop)
	c:RegisterEffect(e)
    -- You can banish one card from your hand, field or GY; target one monster
    -- on the field; that target gains 500 ATK until the end of this turn.
    -- You can only use each effect of "Gala Faak" once per turn
    local e2=Effect.CreateEffect(c)
    -- e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_ATKCHANGE)
    -- user activates -> ignition
    e2:SetType(EFFECT_TYPE_IGNITION)
    -- if it's in monster zone
    e2:SetRange(LOCATION_MZONE)
    -- hard once per turn but next id ({id, 1}), so each effect is separate
    e2:SetCountLimit(1,{id,1})
    -- cost
    e2:SetCost(s.atkcost)
    -- select target
    e2:SetTarget(s.atktg)
    -- op that happens
    e2:SetOperation(s.atkop)
    c:RegisterEffect(e2)
end

function s.tgfilter(c)
    -- is a gala card AND CAN BE SENT TO GRAVE
	return (c:IsSetCard(SET_GALA)) and c:IsAbleToGrave()
end
-- copied from girsu, the orcust meckk-knight
function s.tgtarget(e,tp,eg,ep,ev,re,r,rp,chk)
    -- check if target exists AND IS IN DECK/EXTRA
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,
                        LOCATION_DECK+LOCATION_EXTRA,0,1,nil) end
    -- send to grave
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

function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
    -- cost
	if chk==0 then
        -- check if can activate, ie, there is a card in hand/field/GY
        -- that can be banished (IsAbleToRemove)
		return Duel.IsExistingMatchingCard(
			Card.IsAbleToRemove,
			tp,
			LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,
			0,
			1,
			nil
		)
	end

    -- ask user which card
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)

    -- select a card
	local g=Duel.SelectMatchingCard(
		tp,
		Card.IsAbleToRemove,
		tp,
		LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,
		0,
		1,
		1,
		nil
	)

    -- banish target
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.atkfilter(c)
    -- for card to gain attack it must be face up
	return c:IsFaceup()
end

-- target
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
        -- check if card is in monstere zone
		return chkc:IsLocation(LOCATION_MZONE)
			and s.atkfilter(chkc)
	end

    -- idk
	if chk==0 then
		return Duel.IsExistingTarget(
			s.atkfilter,
			tp,
			LOCATION_MZONE,
			LOCATION_MZONE,
			1,
			nil
		)
	end

    -- user msg?
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)

    -- select target to gain attack?
	Duel.SelectTarget(
		tp,
		s.atkfilter,
		tp,
		LOCATION_MZONE,
		LOCATION_MZONE,
		1,
		1,
		nil
	)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
    -- only one
	local tc=Duel.GetFirstTarget()

    -- check target card is related to effect AND STILL FACE UP
	if not tc
		or not tc:IsRelateToEffect(e)
		or not tc:IsFaceup() then
		return
	end

    -- add effect to target gard
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(500)
    -- resets at endphase
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc:RegisterEffect(e1)
end
