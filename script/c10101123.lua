-- Gala Big gurl
local s,id=GetID()

function s.initial_effect(c)
	-- Synchro: 1 "Gala" + 1+ non-tuners
	Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0xff1),1,1,Synchro.NonTuner(nil),1,99)
	c:EnableReviveLimit()

	------------------------------------------------
	-- ATK gain per banished "Gala"
	------------------------------------------------
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_UPDATE_ATTACK)
	e0:SetValue(s.atkval)
	c:RegisterEffect(e0)

	------------------------------------------------
	-- Quick Effect: banish to negate multiple
	------------------------------------------------
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
end

------------------------------------------------
-- ATK scaling
------------------------------------------------
function s.atkfilter(c)
	return c:IsSetCard(0xff1) and c:IsRemoved()
end

function s.atkval(e,c)
	return Duel.GetMatchingGroupCount(s.atkfilter,c:GetControler(),LOCATION_REMOVED,0,nil)*200
end

------------------------------------------------
-- cost: banish any number from hand + field
------------------------------------------------
function s.costfilter(c)
	return c:IsAbleToRemoveAsCost()
end

function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil)
	end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,99,nil)

	local ct=Duel.Remove(g,POS_FACEUP,REASON_COST)
	e:SetLabel(ct)
end

------------------------------------------------
-- target: choose face-up cards up to ct
------------------------------------------------
function s.disfilter(c)
	return c:IsFaceup() and c:IsNegatable()
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=e:GetLabel()

	if chk==0 then
		return ct>0 and Duel.IsExistingMatchingCard(s.disfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	end

	Duel.SetOperationInfo(0,CATEGORY_DISABLE,nil,ct,0,0)
end

------------------------------------------------
-- operation: negate up to ct cards
------------------------------------------------
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetLabel()
	if ct<=0 then return end

	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local g=Duel.SelectMatchingCard(tp,s.disfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,nil)

	for tc in aux.Next(g) do
		if tc:IsFaceup() and tc:IsRelateToEffect(e) then
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)

			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)

			local e2=e1:Clone()
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			tc:RegisterEffect(e2)
		end
	end
end
