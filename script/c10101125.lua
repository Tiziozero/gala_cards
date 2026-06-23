-- Gala Archer
local s,id=GetID()

function s.initial_effect(c)
	-- Synchro: 1 "Gala" + 1+ non-tuners
	Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0xff1),1,1,Synchro.NonTuner(nil),1,99)
	c:EnableReviveLimit()

	------------------------------------------------
	-- On Synchro Summon: banish to summon Gala
	------------------------------------------------
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
end

------------------------------------------------
-- condition: must be Synchro Summoned
------------------------------------------------
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end

------------------------------------------------
-- cost filter
------------------------------------------------
function s.costfilter(c)
	return c:IsAbleToRemoveAsCost()
end

------------------------------------------------
-- summon filter
------------------------------------------------
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xff1)
		and c:IsMonster()
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

------------------------------------------------
-- target
------------------------------------------------
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
			and Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,1,nil)
	end

	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end

------------------------------------------------
-- operation
------------------------------------------------
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- cost first: banish 1 card
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil)
	if #g==0 then return end
	Duel.Remove(g,POS_FACEUP,REASON_COST)

	-- then summon
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp):GetFirst()
	if tc then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
