-- Gala Big Bouncy
local s,id=GetID()

function s.initial_effect(c)
	-- Synchro: 1 "Gala" + 1+ non-tuners
	Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0xff1),1,1,Synchro.NonTuner(nil),1,99)
	c:EnableReviveLimit()

	------------------------------------------------
	-- (1) On Synchro Summon: add "Gala" Card
	------------------------------------------------
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,{id,0})
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)

	------------------------------------------------
	-- (2) GY recycle + banish cost
	------------------------------------------------
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.rgtg)
	e2:SetOperation(s.rgop)
	c:RegisterEffect(e2)
end

------------------------------------------------
-- Synchro condition
------------------------------------------------
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end

------------------------------------------------
-- filter: Gala S/T
------------------------------------------------
function s.stfilter(c)
	return c:IsSetCard(0xff1) and c:IsAbleToHand()
end

function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.stfilter,tp,LOCATION_DECK,0,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end

function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local tc=Duel.SelectMatchingCard(tp,s.stfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if tc then
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,tc)
	end
end

------------------------------------------------
-- (2) GY target + mandatory banish
------------------------------------------------
function s.gyfilter(c)
	return c:IsSetCard(0xff1) and c:IsAbleToHand()
end

function s.costfilter(c)
	return c:IsAbleToRemoveAsCost()
end

function s.rgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.gyfilter(chkc)
	end

	if chk==0 then
		return Duel.IsExistingTarget(s.gyfilter,tp,LOCATION_GRAVE,0,1,nil)
			and Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,1,nil)
	end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectTarget(tp,s.gyfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE)
end

function s.rgop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if not tc or not tc:IsRelateToEffect(e) then return end

	if Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 then return end

	Duel.ConfirmCards(1-tp,tc)

	-- mandatory banish after successful add
	if Duel.IsExistingMatchingCard(Card.IsAbleToRemoveAsCost,tp,
		LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) then

		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemoveAsCost,tp,
			LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil)

		if #g>0 then
			Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
		end
	end
end
