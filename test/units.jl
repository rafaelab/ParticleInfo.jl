# ----------------------------------------------------------------------------------------------- #
#
@testset "units: unit systems" begin
	@test ɄnitSys === ParticleInfo.UnitlessSystem()
	@test UnitSys === ParticleInfo.UnitfullSystem()
	@test ɄnitSys isa ParticleInfo.AbstractUnitSystem && UnitSys isa ParticleInfo.AbstractUnitSystem
	@test ɄnitSys === Cosmonstants.ɄnitSys && UnitSys === Cosmonstants.UnitSys
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "units: constants as properties of the unit systems" begin
	@test ɄnitSys.mₑ isa Float64
	@test isapprox(ustrip(u"kg", UnitSys.mₑ), ɄnitSys.mₑ; rtol = 1e-15)
	for U ∈ (ɄnitSys, UnitSys)
		@test U.c² === getUnitSystemModule(U).c²
		@test U.e === getUnitSystemModule(U).e
		@test U.ħ === getUnitSystemModule(U).ħ
	end
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "units: both representations" begin
	for id ∈ (11, -2212, 1, 1000260560)
		@test isapprox(ustrip(u"J", getRestEnergy(UnitSys, id)), getRestEnergy(ɄnitSys, id); rtol = 1e-14)
		@test isapprox(ustrip(u"C", getCharge(UnitSys, id)), getCharge(ɄnitSys, id); rtol = 1e-14)
	end
	@test @inferred(getRestEnergy(UnitSys, 11)) isa Unitful.Energy
	@test @inferred(getCharge(UnitSys, 11)) isa Unitful.Charge
	@test @inferred(getSpin(UnitSys, 11)) isa Unitful.Quantity
end


# ----------------------------------------------------------------------------------------------- #
