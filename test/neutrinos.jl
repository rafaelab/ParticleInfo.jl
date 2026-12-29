# ----------------------------------------------------------------------------------------------- #
#
# effective masses in kg, of the order of 0.05 eV/c²
const _massesNeutrinos = (1e-37, 2e-37, 3e-37)
const _naturesMassive = (NeutrinoDirac(_massesNeutrinos...), NeutrinoMajorana(_massesNeutrinos...))
const _naturesNeutrinos = (NeutrinoStandardModel(), _naturesMassive...)


# ----------------------------------------------------------------------------------------------- #
#
@testset "neutrinos: constructors" begin
	for Nature ∈ (NeutrinoDirac, NeutrinoMajorana)
		@test Nature(1e-37) === Nature(1e-37, 1e-37, 1e-37) === Nature(1e-37u"kg")
		@test @inferred(Nature(_massesNeutrinos...)).restEnergies === map(m -> m * ɄnitSys.c², _massesNeutrinos)
		@test isapprox(first(Nature(0.05u"eV" / u"c0^2").restEnergies), ustrip(u"J", 0.05u"eV"); rtol = 1e-14)
		@test Nature(1e-34u"g", 2e-37u"kg", 3e-37u"kg").restEnergies[1] ≈ 1e-37 * ɄnitSys.c²

		@test Nature(1f-37) isa Nature{Float64}
		@test Nature(big"1e-37") isa Nature{BigFloat}
		@test Nature(1f-37, 1e-37, big"1e-37") isa Nature{BigFloat}

		for m ∈ (0.0, -1e-37, NaN, Inf, -Inf, 0.0u"kg", -1e-37u"kg", NaN * u"kg")
			@test_throws ArgumentError Nature(m)
		end
		for i ∈ 1 : 3
			@test_throws ArgumentError Nature(ntuple(j -> i == j ? NaN : 1e-37, 3)...)
		end
		# the mass is finite, but m c² overflows
		@test_throws ArgumentError Nature(1e300)
		# Unitful energies are rest energies, and can be combined with Unitful masses
		@test Nature(2.0u"J").restEnergies === (2.0, 2.0, 2.0)
		@test Nature(0.05u"eV").restEnergies[1] ≈ Nature(0.05u"eV" / u"c0^2").restEnergies[1]
		@test Nature(1.0u"J", 1e-37u"kg", 1.0u"J").restEnergies === (1.0, 1e-37 * ɄnitSys.c², 1.0)
		@test Nature(1.0f0 * u"J") isa Nature{Float32}
		for E ∈ (0.0u"J", -1.0u"eV", NaN * u"J", Inf * u"J")
			@test_throws ArgumentError Nature(E)
		end
		# mixed representations and wrong dimensions
		@test_throws ArgumentError Nature(1e-37, 1e-37u"kg", 1e-37)
		@test_throws ArgumentError Nature(1.0, 1.0u"J", 1.0)
		@test_throws MethodError Nature(1.0u"m")
	end
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "neutrinos: mass and rest energy" begin
	for (i, id) ∈ enumerate((12, 14, 16)), code ∈ (id, - id), particle ∈ (code, Int32(code), PDGID(code), Particle(code))
		@test getMass(ɄnitSys, particle, NeutrinoStandardModel()) === getRestEnergy(ɄnitSys, particle, NeutrinoStandardModel()) === 0.0
		@test getMass(particle, NeutrinoStandardModel()) === 0.0u"kg"
		for nature ∈ _naturesMassive
			@test getMass(ɄnitSys, particle, nature) ≈ _massesNeutrinos[i]
			@test getRestEnergy(ɄnitSys, particle, nature) === getNeutrinoRestEnergy(ɄnitSys, nature, particle) === _massesNeutrinos[i] * ɄnitSys.c²
			@test isapprox(ustrip(u"kg", getMass(UnitSys, particle, nature)), _massesNeutrinos[i]; rtol = 1e-14)
			@test getRestEnergy(particle, nature) === getRestEnergy(UnitSys, particle, nature) === getNeutrinoRestEnergy(nature, particle)
		end
	end
	@test getMass(ɄnitSys, 12, NeutrinoDirac(big"1e-37")) isa BigFloat

	# the nature has no effect on other particles, nor on the catalogue
	for nature ∈ (NeutrinoUnspecified(), _naturesNeutrinos...), id ∈ (11, -2212, 1000020040)
		@test getMass(ɄnitSys, id, nature) === getMass(ɄnitSys, id)
		@test getRestEnergy(id, nature) === getRestEnergy(id)
	end
	@test_throws ErrorParticlePropertyUnknown getMass(12)
	@test_throws ErrorParticlePropertyUnknown getRestEnergy(ɄnitSys, -14)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "neutrinos: flavour" begin
	for (i, id) ∈ enumerate((12, 14, 16)), code ∈ (id, - id)
		@test @inferred(getNeutrinoFlavour(code)) === getNeutrinoFlavour(PDGID(code)) === getNeutrinoFlavour(Particle(code)) === i
	end
	for id ∈ (11, 18, -18, 22)
		@test_throws ArgumentError getNeutrinoFlavour(id)
	end
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "neutrinos: helicities" begin
	for id ∈ (12, 14, 16, PDGID(12), Particle(14))
		@test @inferred(getNeutrinoHelicities(id, NeutrinoStandardModel())) === (-1 // 2, )
		@test getNeutrinoHelicities(getAntiparticle(id), NeutrinoStandardModel()) === (1 // 2, )
		for nature ∈ _naturesMassive
			@test @inferred(getNeutrinoHelicities(id, nature)) === getNeutrinoHelicities(getAntiparticle(id), nature) === (1 // 2, -1 // 2)
		end
	end
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "neutrinos: charge conjugation" begin
	dirac, majorana = _naturesMassive
	for id ∈ (12, -14, Int32(16), PDGID(-12), Particle(14))
		for nature ∈ (NeutrinoStandardModel(), dirac)
			@test ! isSelfConjugate(id, nature)
			@test getAntiparticle(id, nature) === getAntiparticle(id)
			@test getPDGCode(getAntiparticle(id, nature)) == - getPDGCode(id)
		end
		@test isSelfConjugate(id, majorana)
		@test getAntiparticle(id, majorana) === id
		for nature ∈ _naturesNeutrinos
			@test getAntiparticle(getAntiparticle(id, nature), nature) == id
		end
	end
	for nature ∈ (NeutrinoUnspecified(), _naturesNeutrinos...), id ∈ (11, 22, 111, 1000020040)
		@test isSelfConjugate(id, nature) == isSelfConjugate(id)
		@test getAntiparticle(id, nature) == getAntiparticle(id)
	end
	# the catalogue convention does not change
	@test ! isSelfConjugate(14) && getAntiparticle(14) == -14
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "neutrinos: exceptions" begin
	# for the fourth generation, the flavour is rejected before the nature
	for (ids, Error) ∈ (((12, -14, 16, PDGID(12)), ErrorNeutrinoNatureUnspecified), ((18, -18), ArgumentError)), id ∈ ids
		nature = NeutrinoUnspecified()
		@test_throws Error getMass(id, nature)
		@test_throws Error getRestEnergy(ɄnitSys, id, nature)
		@test_throws Error getNeutrinoHelicities(id, nature)
		@test_throws Error isSelfConjugate(id, nature)
		@test_throws Error getAntiparticle(id, nature)
	end
	for nature ∈ _naturesNeutrinos
		# a neutrino, but not of one of the three known flavours
		for id ∈ (18, -18)
			@test isNeutrino(id)
			@test_throws ArgumentError getMass(id, nature)
			@test_throws ArgumentError getRestEnergy(id, nature)
			@test_throws ArgumentError isSelfConjugate(id, nature)
			@test_throws ArgumentError getAntiparticle(id, nature)
		end
		for id ∈ (11, 18, 22, 2112)
			@test_throws ArgumentError getNeutrinoRestEnergy(ɄnitSys, nature, id)
			@test_throws ArgumentError getNeutrinoHelicities(id, nature)
		end
	end
end


# ----------------------------------------------------------------------------------------------- #
#
# a nature defined outside the package, for the fourth generation
struct NeutrinoFourthGeneration <: ParticleInfo.AbstractNeutrinoNature
end

ParticleInfo.getNeutrinoRestEnergy(U::ParticleInfo.AbstractUnitSystem, ::NeutrinoFourthGeneration, id::ParticleInfo.ParticleType) = ParticleInfo.attachUnit(U, 1e-8, u"J")
ParticleInfo.isSelfConjugate(id::ParticleInfo.ParticleType, ::NeutrinoFourthGeneration) = isNeutrino(id) || isSelfConjugate(id)


@testset "neutrinos: other natures" begin
	nature = NeutrinoFourthGeneration()
	@test getRestEnergy(18, nature) === 1e-8u"J"
	@test getMass(ɄnitSys, 18, nature) ≈ 1e-8 / ɄnitSys.c²
	@test getAntiparticle(18, nature) == 18 && getAntiparticle(11, nature) == -11
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "neutrinos: type stability and allocations" begin
	for nature ∈ _naturesNeutrinos, id ∈ (12, -14, PDGID(16), Particle(12), 11)
		@test @inferred(getMass(ɄnitSys, id, nature)) isa Float64
		@test @inferred(getMass(UnitSys, id, nature)) isa typeof(1.0 * u"kg")
		@test @inferred(getRestEnergy(UnitSys, id, nature)) isa typeof(1.0 * u"J")
		@test @inferred(getAntiparticle(id, nature)) isa typeof(id)
		for U ∈ (ɄnitSys, UnitSys)
			@test _measureAllocated(getMass, U, id, nature) == 0
			@test _measureAllocated(getRestEnergy, U, id, nature) == 0
		end
	end
end


# ----------------------------------------------------------------------------------------------- #
