local Player = FindMetaTable("Player")

function Player:GetMoney()
	return self:GetNWInt("r8_money", 0)
end

function Player:GetEarnings()
	return self:GetNWInt("r8_earnings", 0)
end

function R8DERZ:GetMoneyRampUp()
	return 1 + (CurTime() * 0.5 / 600)
end