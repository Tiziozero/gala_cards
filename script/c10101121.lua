-- Gala Kitty
local s,id=GetID()

function s.initial_effect(c)
	-- Synchro procedure: 1 "Gala" + 1+ non-tuners
	Synchro.AddProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0xff1),1,1,Synchro.NonTuner(nil),1,99)
	c:EnableReviveLimit()

	-- Quick Effect: negate + banish self
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.negcon)
	e1:SetCost(s.negcost)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)

	-- return self at End Phase
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_REMOVED)
	e2:SetCountLimit(1,{id,1})
	e2:SetOperation(s.retop)
	c:RegisterEffect(e2)
end

------------------------------------------------
-- condition: opponent OR any chain activation
------------------------------------------------
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsChainNegatable(ev)
end

------------------------------------------------
-- cost: banish this card temporarily
------------------------------------------------
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end

	local c=e:GetHandler()
	Duel.Remove(c,POS_FACEUP,REASON_COST+REASON_TEMPORARY)
end

------------------------------------------------
-- target: negate activation
------------------------------------------------
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end

------------------------------------------------
-- operation
------------------------------------------------
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.NegateActivation(ev) then return end

	local rc=re:GetHandler()
	if rc and rc:IsRelateToEffect(re) then
		Duel.SendtoDeck(rc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end

------------------------------------------------
-- return banished card at End Phase
------------------------------------------------
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c then
		Duel.ReturnToField(c)
	end
end
