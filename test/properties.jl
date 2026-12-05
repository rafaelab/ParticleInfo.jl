# ----------------------------------------------------------------------------------------------- #
#                                         identification                                          #
# ----------------------------------------------------------------------------------------------- #


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getPDGCode" begin
	@test getPDGCode(-11) === -11
	@test getPDGCode(Int32(22)) === 22
	@test getPDGCode(PDGID(-2212)) === -2212
	@test getPDGCode(Particle(13)) === 13
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getParticleName" begin
	@test getParticleName(11) == "e^{-}"
	@test getParticleName(PDGID(-11)) == getParticleName(Particle(-11)) == "e^{+}"
	@test getParticleName(1000260560) == "^{56}_{26}\\text{Fe}"
	@test getParticleName(-1000020040) == "^{4}_{2}\\overline{\\text{He}}"
	@test getParticleName(2212) == getParticleName(1000010010) == "^{1}_{1}\\text{H}"
	@test getParticleName(1000000010) == getParticleName(2112) == "n"
	@test getParticleName(-1000000010) == getParticleName(-2112)
	@test getParticleName(1001183000) == "^{300}_{118}\\text{Og}"
	@test_throws ArgumentError getParticleName(1001193000)
	@test_throws ArgumentError getParticleName(1010010030)
	@test_throws ArgumentError getParticleName(39)
end


# ----------------------------------------------------------------------------------------------- #
#                                              mass                                               #
# ----------------------------------------------------------------------------------------------- #


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getMass" begin
	for id ∈ (11, 13, 25, 211, 321)
		@test getMass(ɄnitSys, id) == getCorpuscleMass(ɄnitSys, id)
	end
	@test getMass(ɄnitSys, 2212) == getCorpuscleMass(ɄnitSys, 2212)
	@test getMass(ɄnitSys, 2112) == getCorpuscleMass(ɄnitSys, 2112)
	@test isapprox(getMass(ɄnitSys, 11), ɄnitSys.mₑ; rtol = 1e-9)
	@test getMass(11) == getMass(UnitSys, 11)
	@test getMass(UnitSys, 11) isa Unitful.Mass
	@test getMass(ɄnitSys, 11) isa Float64

	@test isapprox(ustrip(u"MeV", getRestEnergy(UnitSys, 321)), 493.677; rtol = 1e-10)
	@test iszero(getMass(ɄnitSys, 22)) && iszero(getMass(ɄnitSys, 21))
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getMass (unit systems and input types)" begin
	for id ∈ (1, 6, 11, 13, 15, 22, 24, 25, 111, 211, 321, 2212, 2214, 1000020040, 1000260560)
		@test isapprox(ustrip(u"kg", getMass(UnitSys, id)), getMass(ɄnitSys, id); rtol = 1e-14)
		@test getMass(ɄnitSys, id) == getMass(ɄnitSys, - id)
		@test getMass(ɄnitSys, PDGID(id)) == getMass(ɄnitSys, id)
		@test @inferred(getMass(ɄnitSys, id)) ≥ 0
		@test @inferred(getMass(UnitSys, id)) ≥ 0u"kg"
	end
	@test getMass(ɄnitSys, Particle(-11)) == getMass(ɄnitSys, 11)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getMass (nuclei)" begin
	@test getMass(ɄnitSys, 1000010010) == getMass(ɄnitSys, 2212)
	@test getMass(ɄnitSys, 1000000010) == getMass(ɄnitSys, 2112)
	@test isapprox(getMass(ɄnitSys, 1000260560), 26 * getMass(ɄnitSys, 2212) + 30 * getMass(ɄnitSys, 2112); rtol = 1e-14)
	@test getMass(ɄnitSys, -1000260560) == getMass(ɄnitSys, 1000260560)

	# the free-nucleon approximation exceeds the α-particle mass by the binding energy of ⁴He, 28.296 MeV (CODATA 2022: mα c² = 3727.3794118 MeV)
	Δ = ustrip(u"MeV", getRestEnergy(UnitSys, 1000020040)) - 3727.3794118
	@test isapprox(Δ, 28.296; atol = 1e-2)

	@test_throws ArgumentError getMass(ɄnitSys, 1010010030)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getCorpuscleMass" begin
	@test isapprox(ustrip(u"MeV", uconvert(u"MeV", getCorpuscleMass(UnitSys, 321) * Unitful.c0^2)), 493.677; rtol = 1e-10)
	@test isapprox(ustrip(u"kg", getCorpuscleMass(321)), getCorpuscleMass(ɄnitSys, -321); rtol = 1e-14)
	@test isapprox(getCorpuscleMass(ɄnitSys, 11), ɄnitSys.mₑ; rtol = 1e-9)
	@test @inferred(getCorpuscleMass(ɄnitSys, 321)) isa Float64
	@test_throws ArgumentError getCorpuscleMass(ɄnitSys, 12)
	@test_throws ArgumentError getCorpuscleMass(ɄnitSys, 39)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getMass (exceptions)" begin
	@test_throws ArgumentError getMass(ɄnitSys, 51)
	@test_throws ArgumentError getMass(UnitSys, 4110000)
	@test_throws ArgumentError getMass(ɄnitSys, 12)
	@test_throws ArgumentError getMass(UnitSys, -16)
	@test_throws ArgumentError getMass(ɄnitSys, 39)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getRestEnergy" begin
	@test isapprox(ustrip(u"MeV", getRestEnergy(11)), 0.51099895069; rtol = 1e-10)
	@test isapprox(ustrip(u"MeV", getRestEnergy(2212)), 938.27208943; rtol = 1e-10)
	@test unit(getRestEnergy(UnitSys, 11)) == u"J"
	@test getRestEnergy(ɄnitSys, 11) == getMass(ɄnitSys, 11) * ɄnitSys.c²
	@test isapprox(ustrip(u"J", getRestEnergy(UnitSys, 13)), getRestEnergy(ɄnitSys, 13); rtol = 1e-14)
	@test iszero(getRestEnergy(ɄnitSys, 22))
	@test @inferred(getRestEnergy(ɄnitSys, 11)) isa Float64
end


# ----------------------------------------------------------------------------------------------- #
#                                             charge                                              #
# ----------------------------------------------------------------------------------------------- #


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getChargeNumber" begin
	@test getChargeNumber(11) === -1 // 1
	@test getChargeNumber(-11) === 1 // 1
	@test getChargeNumber(1) === -1 // 3
	@test getChargeNumber(2) === 2 // 3
	@test getChargeNumber(-2) === -2 // 3
	@test getChargeNumber(22) === 0 // 1
	@test getChargeNumber(2214) === 1 // 1
	@test getChargeNumber(1000260560) === 26 // 1
	@test getChargeNumber(-1000260560) === -26 // 1
	@test getChargeNumber(PDGID(2212)) === getChargeNumber(Particle(2212)) === 1 // 1
	@test_throws ArgumentError getChargeNumber(4110000)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getCharge" begin
	@test getCharge(ɄnitSys, -11) == ɄnitSys.e
	@test getCharge(ɄnitSys, 11) == - ɄnitSys.e
	@test isapprox(getCharge(ɄnitSys, 1), - ɄnitSys.e / 3; rtol = 1e-15)
	@test getCharge(11) == getCharge(UnitSys, 11)
	@test unit(getCharge(UnitSys, 11)) == u"C"
	@test isapprox(ustrip(u"C", getCharge(UnitSys, 1000260560)), 26 * ɄnitSys.e; rtol = 1e-15)
	@test iszero(getCharge(ɄnitSys, 22))
	@test @inferred(getCharge(ɄnitSys, 11)) isa Float64
	@test_throws ArgumentError getCharge(ɄnitSys, 4110000)
end


# ----------------------------------------------------------------------------------------------- #
#                                              spin                                               #
# ----------------------------------------------------------------------------------------------- #


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getSpinNumber" begin
	@test getSpinNumber(11) === 1 // 2
	@test getSpinNumber(-11) === 1 // 2
	@test getSpinNumber(22) === 1 // 1
	@test getSpinNumber(24) === 1 // 1
	@test getSpinNumber(25) === 0 // 1
	@test getSpinNumber(39) === 2 // 1
	@test getSpinNumber(51) === 0 // 1
	@test getSpinNumber(211) === 0 // 1
	@test getSpinNumber(2214) === 3 // 2
	@test getSpinNumber(1000010010) === 1 // 2
	@test getSpinNumber(PDGID(2212)) === getSpinNumber(Particle(2212)) === 1 // 2
	@test_throws ArgumentError getSpinNumber(1000020040)
	@test_throws ArgumentError getSpinNumber(-1000020030)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getSpin" begin
	@test getSpin(ɄnitSys, 11) == ɄnitSys.ħ / 2
	@test getSpin(ɄnitSys, 22) == ɄnitSys.ħ
	@test iszero(getSpin(ɄnitSys, 25))
	@test getSpin(11) == getSpin(UnitSys, 11)
	@test dimension(getSpin(UnitSys, 11)) == dimension(u"J * s")
	@test isapprox(ustrip(u"J * s", getSpin(UnitSys, 2214)), 3 * ɄnitSys.ħ / 2; rtol = 1e-15)
	@test @inferred(getSpin(ɄnitSys, 11)) isa Float64
	@test_throws ArgumentError getSpin(UnitSys, 1000260560)
end


# ----------------------------------------------------------------------------------------------- #
