# ----------------------------------------------------------------------------------------------- #
#
# effective masses in kg, of the order of 0.05 eV/c²
const _massesNeutrinos = (1e-37, 2e-37, 3e-37)
const _naturesMassive = (NeutrinoFamilyDirac(_massesNeutrinos...), NeutrinoFamilyMajorana(_massesNeutrinos...))
const _naturesMassiveUnitful = (NeutrinoFamilyDirac((_massesNeutrinos .* u"kg")...), NeutrinoFamilyMajorana((_massesNeutrinos .* u"kg")...))
const _naturesNeutrinos = (NeutrinoFamilyStandardModel(), _naturesMassive..., _naturesMassiveUnitful...)


# ----------------------------------------------------------------------------------------------- #
#
@testset "neutrinos: constructors" begin
	for Nature ∈ (NeutrinoFamilyDirac, NeutrinoFamilyMajorana)
		# the masses are stored as given
		@test Nature(1e-37) === Nature(1e-37, 1e-37, 1e-37, NeutrinoMassHierarchyDegenerate())
		@test @inferred(Nature(_massesNeutrinos...)).masses === _massesNeutrinos
		@test @inferred(Nature((_massesNeutrinos .* u"kg")...)).masses === _massesNeutrinos .* u"kg"
		@test @inferred(Nature(0.05u"eV")).masses === ntuple(i -> 0.05u"eV", 3)
		@test Nature(1e-37) isa Nature{Float64}
		@test Nature(1f-37) isa Nature{Float32}
		@test Nature(big"1e-37") isa Nature{BigFloat}
		@test Nature(1f-37, 1e-37, big"1e-37") isa Nature{BigFloat}
		@test Nature(1.0f0 * u"J") isa Nature{typeof(1.0f0 * u"J")}
		@test Nature(1u"J") isa Nature{typeof(1.0 * u"J")}

		# different units are promoted; masses and energies combined become rest energies
		@test eltype(Nature(1e-34u"g", 2e-37u"kg", 3e-37u"kg").masses) <: Unitful.Mass
		@test Nature(1e-34u"g", 2e-37u"kg", 3e-37u"kg").masses[1] ≈ 1e-37u"kg"
		@test Nature(1.0u"J", 1e-37u"kg", 1.0u"J").masses === (1.0u"J", 1e-37 * ɄnitSys.c² * u"J", 1.0u"J")

		# the same neutrino in every representation, in both unit systems (m c² = 0.05 eV)
		E = uconvert(u"J", 0.05u"eV")
		m = uconvert(u"kg", E / UnitSys.c²)
		for mass ∈ (ustrip(u"kg", m), m, uconvert(u"g", m), 0.05u"eV" / u"c0^2", E, 0.05u"eV", 5e-5u"keV")
			nature = Nature(mass)
			@test isapprox(getRestEnergy(UnitSys, 12, nature), E; rtol = 1e-14)
			@test isapprox(getRestEnergy(ɄnitSys, 12, nature), ustrip(u"J", E); rtol = 1e-14)
			@test isapprox(getMass(UnitSys, 12, nature), m; rtol = 1e-14)
			@test isapprox(getMass(ɄnitSys, 12, nature), ustrip(u"kg", m); rtol = 1e-14)
			@test @inferred(getRestEnergy(UnitSys, 12, nature)) isa typeof(1.0 * u"J")
			@test @inferred(getRestEnergy(ɄnitSys, 12, nature)) isa Float64
		end

		for m ∈ (0.0, -1e-37, NaN, Inf, -Inf, 0.0u"kg", -1e-37u"kg", NaN * u"kg", 0.0u"J", -1.0u"eV", NaN * u"J", Inf * u"J")
			@test_throws ArgumentError Nature(m)
		end
		for i ∈ 1 : 3
			@test_throws ArgumentError Nature(ntuple(j -> i == j ? NaN : 1e-37, 3)...)
		end
		# the mass is finite, but m c² overflows
		@test_throws ArgumentError Nature(1e300)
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
		@test getMass(ɄnitSys, particle, NeutrinoFamilyStandardModel()) === getRestEnergy(ɄnitSys, particle, NeutrinoFamilyStandardModel()) === 0.0
		@test getMass(particle, NeutrinoFamilyStandardModel()) === 0.0u"kg"
		for nature ∈ (_naturesMassive..., _naturesMassiveUnitful...)
			@test getMass(ɄnitSys, particle, nature) ≈ _massesNeutrinos[i]
			@test getRestEnergy(ɄnitSys, particle, nature) === getNeutrinoRestEnergy(ɄnitSys, nature, particle) === _massesNeutrinos[i] * ɄnitSys.c²
			@test isapprox(ustrip(u"kg", getMass(UnitSys, particle, nature)), _massesNeutrinos[i]; rtol = 1e-14)
			@test getRestEnergy(particle, nature) === getRestEnergy(UnitSys, particle, nature) === getNeutrinoRestEnergy(nature, particle)
		end
	end
	@test getMass(ɄnitSys, 12, NeutrinoFamilyDirac(big"1e-37")) isa BigFloat

	# the nature has no effect on other particles, nor on the catalogue
	for nature ∈ (NeutrinoFamilyUnspecified(), _naturesNeutrinos...), id ∈ (11, -2212, 1000020040)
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
		@test @inferred(getNeutrinoHelicities(id, NeutrinoFamilyStandardModel())) === (-1 // 2, )
		@test getNeutrinoHelicities(getAntiparticle(id), NeutrinoFamilyStandardModel()) === (1 // 2, )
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
		for nature ∈ (NeutrinoFamilyStandardModel(), dirac)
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
	for nature ∈ (NeutrinoFamilyUnspecified(), _naturesNeutrinos...), id ∈ (11, 22, 111, 1000020040)
		@test isSelfConjugate(id, nature) == isSelfConjugate(id)
		@test getAntiparticle(id, nature) == getAntiparticle(id)
	end
	# the catalogue convention does not change
	@test ! isSelfConjugate(14) && getAntiparticle(14) == -14
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "neutrinos: mass hierarchy" begin
	normal, inverted = NeutrinoMassHierarchyNormal(), NeutrinoMassHierarchyInverted()
	degenerate, unspecified = NeutrinoMassHierarchyDegenerate(), NeutrinoMassHierarchyUnspecified()
	m₁, m₂, m₃ = _massesNeutrinos

	@test @inferred(getNeutrinoMassHierarchy(NeutrinoFamilyStandardModel())) === degenerate
	@test @inferred(getNeutrinoMassHierarchy(NeutrinoFamilyUnspecified())) === unspecified

	for Nature ∈ (NeutrinoFamilyDirac, NeutrinoFamilyMajorana)
		# the hierarchy is the one given, and it is not inferred from the masses
		@test @inferred(getNeutrinoMassHierarchy(Nature(m₁))) === degenerate
		@test @inferred(getNeutrinoMassHierarchy(Nature(m₁, m₂, m₃))) === unspecified
		for unit ∈ (1, u"kg", u"J"), (hierarchy, masses) ∈ ((normal, (m₁, m₂, m₃)), (inverted, (m₂, m₃, m₁)), (degenerate, (m₁, m₁, m₁)), (unspecified, (m₃, m₂, m₁)))
			nature = @inferred Nature((masses .* unit)..., hierarchy)
			@test nature.masses === masses .* unit
			@test @inferred(getNeutrinoMassHierarchy(nature)) === hierarchy
			@test nature isa ParticleInfo.AbstractNeutrinoFamily{typeof(hierarchy)}
		end

		# masses that do not follow the hierarchy
		for (hierarchy, masses) ∈ ((normal, (m₂, m₃, m₁)), (normal, (m₁, m₁, m₂)), (inverted, (m₁, m₂, m₃)), (inverted, (m₃, m₂, m₁)), (degenerate, (m₁, m₁, m₂)))
			@test_throws ArgumentError Nature(masses..., hierarchy)
		end
		# only the lightest neutrino of the normal and inverted hierarchies can be massless
		@test getMass(ɄnitSys, 12, Nature(0.0, m₁, m₂, normal)) === getMass(ɄnitSys, 16, Nature(m₁, m₂, 0.0, inverted)) === 0.0
		for (hierarchy, masses) ∈ ((normal, (- m₁, m₁, m₂)), (inverted, (0, 0, 0)), (degenerate, (0, 0, 0)), (unspecified, (0, m₁, m₂)))
			@test_throws ArgumentError Nature(masses..., hierarchy)
		end
	end
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "neutrinos: differences of squared masses" begin
	normal, inverted = NeutrinoMassHierarchyNormal(), NeutrinoMassHierarchyInverted()

	for Nature ∈ (NeutrinoFamilyDirac, NeutrinoFamilyMajorana)
		# Pythagorean triples: 3² + 4² = 5² and 5² + 12² = 13², in arbitrary units, which are kept; the differences are squared energies
		for (hierarchy, Δm², masses) ∈ ((normal, (16.0, 144.0), (3.0, 5.0, 13.0)), (inverted, (144.0, -160.0), (5.0, 13.0, 3.0))), (unit, unitEnergy) ∈ ((1, ɄnitSys.c²), (u"kg", u"kg" * UnitSys.c²), (u"eV", u"eV"), (u"eV/c^2", u"eV"))
			nature = @inferred Nature(3.0 * unit, Δm² .* unitEnergy ^ 2, hierarchy)
			@test nature isa Nature{typeof(3.0 * unit), typeof(hierarchy)}
			@test all(isapprox.(nature.masses, masses .* unit; rtol = 1e-14))
		end
		@test all(isapprox.(Nature(3.0u"eV", (16.0u"eV^2", 144.0e-6u"keV^2"), normal).masses, (3.0, 5.0, 13.0) .* u"eV"; rtol = 1e-14))
		@test Nature(3u"eV", (16u"eV^2", 144u"eV^2"), normal) isa Nature{typeof(1.0u"eV")}
		@test Nature(3f0 * u"eV", (16f0, 144f0) .* u"eV^2", normal) isa Nature{typeof(1f0 * u"eV")}
		@test Nature(big"3.0", (16.0, 144.0), normal) isa Nature{BigFloat}
		# the square of the lightest mass would underflow in Float32: (3² + 4²) × 10⁻⁷⁶ = 5² × 10⁻⁷⁶
		@test isapprox(Nature(3f-38, (16e-76, 144e-76) .* ɄnitSys.c² ^ 2, normal).masses[2], 5e-38; rtol = eps(Float32))

		# definitions of the differences, also for a massless lightest neutrino (round values, close to those of oscillations)
		Δm²₂₁, Δm²₃₂ = 7.5e-5u"eV^2", 2.5e-3u"eV^2"
		for (hierarchy, sign₃₂, lightest) ∈ ((normal, 1, 1), (inverted, -1, 3)), massLightest ∈ (0.0u"eV", 0.01u"eV", 0.1u"eV")
			masses = Nature(massLightest, (Δm²₂₁, sign₃₂ * Δm²₃₂), hierarchy).masses
			@test masses[lightest] === minimum(masses) === massLightest
			# round-off: m² / Δm²₂₁ ≈ 170, at most
			@test isapprox(masses[2] ^ 2 - masses[1] ^ 2, Δm²₂₁; rtol = 1e-12)
			@test isapprox(masses[3] ^ 2 - masses[2] ^ 2, sign₃₂ * Δm²₃₂; rtol = 1e-12)
		end

		# invalid masses and differences
		for massLightest ∈ (-1.0, NaN, Inf)
			@test_throws ArgumentError Nature(massLightest, (16.0, 144.0), normal)
		end
		for Δm² ∈ ((-16.0, 144.0), (0.0, 144.0), (16.0, 0.0), (16.0, -144.0), (NaN, 144.0), (16.0, NaN), (16.0, Inf))
			@test_throws ArgumentError Nature(3.0, Δm², normal)
		end
		# for the inverted hierarchy, m₃ < m₁ requires |Δm²₃₂| > Δm²₂₁
		for Δm² ∈ ((144.0, 160.0), (144.0, -144.0), (144.0, -100.0), (-144.0, -160.0), (144.0, -Inf))
			@test_throws ArgumentError Nature(3.0, Δm², inverted)
		end
		# mixed representations, differences that are not squared energies, and hierarchies for which they do not give the masses
		@test_throws ArgumentError Nature(3.0u"eV", (16.0, 144.0), normal)
		@test_throws ArgumentError Nature(3.0, (16.0u"eV^2", 144.0u"eV^2"), normal)
		@test_throws ArgumentError Nature(3.0u"eV", (16.0u"eV^2", 144.0), normal)
		@test_throws MethodError Nature(3.0u"eV", (16.0u"eV", 144.0u"eV"), normal)
		@test_throws MethodError Nature(3.0u"kg", (16.0u"kg^2", 144.0u"kg^2"), normal)
		for hierarchy ∈ (NeutrinoMassHierarchyDegenerate(), NeutrinoMassHierarchyUnspecified())
			@test_throws MethodError Nature(3.0, (16.0, 144.0), hierarchy)
		end
	end
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "neutrinos: exceptions" begin
	# for the fourth generation, the flavour is rejected before the nature
	for (ids, Error) ∈ (((12, -14, 16, PDGID(12)), ErrorNeutrinoNatureUnspecified), ((18, -18), ArgumentError)), id ∈ ids
		nature = NeutrinoFamilyUnspecified()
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
struct NeutrinoFourthGeneration <: ParticleInfo.AbstractNeutrinoFamily{NeutrinoMassHierarchyUnspecified}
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
