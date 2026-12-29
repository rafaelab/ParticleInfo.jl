# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: getPDGCode" begin
	@test getPDGCode(-11) === -11
	@test getPDGCode(Int32(22)) === 22
	@test getPDGCode(PDGID(-2212)) === -2212
	@test getPDGCode(Particle(13)) === 13
end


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
	@test_throws ErrorParticleNotInCatalogue getParticleName(39)
end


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


@testset "properties: getCorpuscleMass" begin
	@test isapprox(ustrip(u"MeV", uconvert(u"MeV", getCorpuscleMass(UnitSys, 321) * Unitful.c0^2)), 493.677; rtol = 1e-10)
	@test isapprox(ustrip(u"kg", getCorpuscleMass(321)), getCorpuscleMass(ɄnitSys, -321); rtol = 1e-14)
	@test isapprox(getCorpuscleMass(ɄnitSys, 11), ɄnitSys.mₑ; rtol = 1e-9)
	@test @inferred(getCorpuscleMass(ɄnitSys, 321)) isa Float64
	@test_throws ErrorParticlePropertyUnknown getCorpuscleMass(ɄnitSys, 12)
	@test_throws ErrorParticleNotInCatalogue getCorpuscleMass(ɄnitSys, 39)
end


@testset "properties: getMass (exceptions)" begin
	@test_throws ErrorParticleNotInCatalogue getMass(ɄnitSys, 51)
	@test_throws ErrorParticleNotInCatalogue getMass(ɄnitSys, 1000000000)
	@test_throws ErrorParticleNotInCatalogue getMass(UnitSys, 4110000)
	@test_throws ErrorParticlePropertyUnknown getMass(ɄnitSys, 12)
	@test_throws ErrorParticlePropertyUnknown getMass(UnitSys, -16)
	@test_throws ErrorParticleNotInCatalogue getMass(ɄnitSys, 39)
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
	@test_throws ErrorParticlePropertyUnknown getChargeNumber(4110000)
end


@testset "properties: getCharge" begin
	@test getCharge(ɄnitSys, -11) == ɄnitSys.e
	@test getCharge(ɄnitSys, 11) == - ɄnitSys.e
	@test isapprox(getCharge(ɄnitSys, 1), - ɄnitSys.e / 3; rtol = 1e-15)
	@test getCharge(11) == getCharge(UnitSys, 11)
	@test unit(getCharge(UnitSys, 11)) == u"C"
	@test isapprox(ustrip(u"C", getCharge(UnitSys, 1000260560)), 26 * ɄnitSys.e; rtol = 1e-15)
	@test iszero(getCharge(ɄnitSys, 22))
	@test @inferred(getCharge(ɄnitSys, 11)) isa Float64
	@test_throws ErrorParticlePropertyUnknown getCharge(ɄnitSys, 4110000)
end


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
	@test_throws ErrorParticlePropertyUnknown getSpinNumber(1000020040)
	@test_throws ErrorParticlePropertyUnknown getSpinNumber(-1000020030)
end


@testset "properties: getSpinNumber (supersymmetric particles)" begin
	squarksAndSleptons = [n * 1000000 + partner for n ∈ (1, 2) for partner ∈ (1 : 6..., 11 : 16...)]
	# spin => codes, from the numbering scheme of the PDG
	classes = (
		0 // 1 => squarksAndSleptons,
		1 // 2 => (1000021, 1000022, 1000023, 1000025, 1000035, 1000024, 1000037),
		3 // 2 => (1000039, ),
	)
	for (spin, codes) ∈ classes, code ∈ codes, id ∈ (code, - code)
		@test getSpinNumber(id) === getSpinNumber(PDGID(id)) === spin
		@test @inferred(getSpinNumber(id)) === spin
		@test isFermion(id) == isodd(Int(2 * spin))
		@test isBoson(id) == ! isFermion(id)
	end
end


@testset "properties: getSpinNumber (no definite or derivable spin)" begin
	# R-hadrons, other supersymmetric codes, reggeon, pomeron, and odderon
	codes = (1000993, 1009213, 1000612, 1000010, 1000020, 1000007, 1000017, 2000021, 2000022, 1000045, 110, 990, 9990)
	for code ∈ codes, id ∈ (code, - code)
		for x ∈ (id, PDGID(id))
			@test_throws ErrorParticlePropertyUnknown(id, :spin) getSpinNumber(x)
		end
		@test_throws ErrorParticlePropertyUnknown isFermion(id)
		@test_throws ErrorParticlePropertyUnknown isBoson(id)
	end
end


@testset "properties: getSpinNumber (catalogue)" begin
	# no code of the catalogue is among those whose spin does not come from Corpuscles.jl
	for particle ∈ Corpuscles.particles()
		code = particle.pdgid.value
		# the catalogue has Higgs bosons without a spin in Corpuscles.jl, which the package provides
		isHiggs(code) && continue
		multiplicity = Corpuscles.jspin(abs(code))
		if isnothing(multiplicity)
			@test_throws ErrorParticlePropertyUnknown getSpinNumber(code)
		else
			@test getSpinNumber(code) === (Int(multiplicity) - 1) // 2
		end
	end
end


@testset "properties: getChargeNumber (squark-antiquark R-mesons)" begin
	# Q(q̃) - Q(q), with Q = -1/3 for d, s, and b, and Q = 2/3 for u, c, and t
	charges = (
		1000512 => 0 // 1, # b̃ d̄
		1000522 => -1 // 1, # b̃ ū
		1000542 => -1 // 1, # b̃ c̄
		2000322 => -1 // 1, # s̃ ū
		1000163 => -1 // 1, # d̃ t̄
		1000612 => 1 // 1, # t̃ d̄
		1000622 => 0 // 1, # t̃ ū
		2000211 => 1 // 1, # ũ d̄
		1000532 => 0 // 1, # b̃ s̄
	)
	for (code, charge) ∈ charges, (id, expected) ∈ ((code, charge), (- code, - charge))
		@test getChargeNumber(id) === getChargeNumber(PDGID(id)) === expected
		@test @inferred(getChargeNumber(id)) === expected
		@test getCharge(ɄnitSys, id) == expected * ɄnitSys.e
		@test isCharged(id) == ! iszero(expected)
		@test _measureAllocated(getChargeNumber, id) == 0
		@test _measureAllocated(getCharge, ɄnitSys, id) == 0
		@test _measureAllocated(getCharge, UnitSys, id) == 0
	end
end


@testset "properties: getChargeNumber (generic dark matter)" begin
	for code ∈ 52 : 60, id ∈ (code, - code)
		@test_throws ErrorParticlePropertyUnknown(id, :charge) getChargeNumber(id)
		@test_throws ErrorParticlePropertyUnknown(id, :charge) getCharge(PDGID(id))
		@test_throws ErrorParticlePropertyUnknown(id, :spin) getSpinNumber(id)
		@test ! isCharged(id)
	end
	# code 51 is the axion-like particle
	@test getChargeNumber(51) === getChargeNumber(-51) === 0 // 1
end


@testset "properties: getSpin" begin
	@test getSpin(ɄnitSys, 11) == ɄnitSys.ħ / 2
	@test getSpin(ɄnitSys, 22) == ɄnitSys.ħ
	@test iszero(getSpin(ɄnitSys, 25))
	@test getSpin(11) == getSpin(UnitSys, 11)
	@test dimension(getSpin(UnitSys, 11)) == dimension(u"J * s")
	@test isapprox(ustrip(u"J * s", getSpin(UnitSys, 2214)), 3 * ɄnitSys.ħ / 2; rtol = 1e-15)
	@test @inferred(getSpin(ɄnitSys, 11)) isa Float64
	@test_throws ErrorParticlePropertyUnknown getSpin(UnitSys, 1000260560)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "properties: allocations" begin
	for U ∈ (ɄnitSys, UnitSys), id ∈ (11, -11, 2212, 1000260560, -1000020040, Int32(11), PDGID(11), Particle(11), PDGID(1000260560))
		@test _measureAllocated(getMass, U, id) == 0
		@test _measureAllocated(getRestEnergy, U, id) == 0
		@test _measureAllocated(getCharge, U, id) == 0
		@test _measureAllocated(getChargeNumber, id) == 0
	end
	for U ∈ (ɄnitSys, UnitSys), id ∈ (11, -2212, 2112, PDGID(13), Particle(-11))
		@test _measureAllocated(getCorpuscleMass, U, id) == 0
	end
	for U ∈ (ɄnitSys, UnitSys), id ∈ (2212, 1000020040, -1000260560)
		@test _measureAllocated(getNucleusMass, U, id) == 0
	end
end


@testset "properties: type stability" begin
	for id ∈ (11, -11, 22, 2212, 1000260560, -1000020040, Int32(11), PDGID(11), Particle(11), PDGID(1000260560))
		@test @inferred(getMass(ɄnitSys, id)) isa Float64
		@test @inferred(getMass(UnitSys, id)) isa typeof(1.0 * u"kg")
		@test @inferred(getRestEnergy(ɄnitSys, id)) isa Float64
		@test @inferred(getRestEnergy(UnitSys, id)) isa typeof(1.0 * u"J")
		@test @inferred(getCharge(ɄnitSys, id)) isa Float64
		@test @inferred(getCharge(UnitSys, id)) isa typeof(1.0 * u"C")
		@test @inferred(getChargeNumber(id)) isa Rational{Int}
		@test @inferred(getChargeNumber(UnitSys, id)) isa Rational{Int}
	end
	for id ∈ (11, -2212, PDGID(13), Particle(-11))
		@test @inferred(getCorpuscleMass(ɄnitSys, id)) isa Float64
		@test @inferred(getCorpuscleMass(UnitSys, id)) isa typeof(1.0 * u"kg")
	end
	@test @inferred(getNucleusMass(UnitSys, 1000260560)) isa typeof(1.0 * u"kg")
end


@testset "properties: exceptions (unknown codes)" begin
	for U ∈ (ɄnitSys, UnitSys)
		# not in the catalogue of Corpuscles.jl (graviton, ALP, a code that is not assigned)
		for code ∈ (39, 51, 9999999)
			@test_throws ErrorParticleNotInCatalogue getMass(U, code)
			@test_throws ErrorParticleNotInCatalogue getRestEnergy(U, code)
		end
		@test_throws ErrorParticleNotInCatalogue getCorpuscleMass(U, 1000020040)

		# mass not tabulated (placeholder -1 MeV/c² in the catalogue), also for antiparticles
		@test_throws ErrorParticlePropertyUnknown getRestEnergy(U, -12)
		@test_throws ErrorParticlePropertyUnknown getCorpuscleMass(U, 14)

		# Corpuscles.jl stores PDG codes as Int32
		@test_throws InexactError getMass(U, 3_000_000_000)
		@test_throws InexactError getRestEnergy(U, -3_000_000_000)
		@test_throws InexactError getCharge(U, 3_000_000_000)
	end
	@test_throws ErrorParticlePropertyUnknown getChargeNumber(4110000)
	@test_throws InexactError getChargeNumber(2_147_483_648)
end


# ----------------------------------------------------------------------------------------------- #
