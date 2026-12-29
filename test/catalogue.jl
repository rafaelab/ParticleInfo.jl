# ----------------------------------------------------------------------------------------------- #
#
# reference values, computed as before the lookup tables existed: directly from the catalogue and the helpers of Corpuscles.jl
_referenceCorpuscleMass(U, code) = ParticleInfo.unitifyQuantity(U, convert(typeof(1.0 * u"kg"), Particle(abs(code)).mass.value), u"kg")

_referenceMass(U, code) = begin
	Corpuscles.isnucleus(code) || return _referenceCorpuscleMass(U, code)
	A, Z = Corpuscles.A(code), Corpuscles.Z(code)
	return abs(Z) * _referenceCorpuscleMass(U, 2212) + (A - abs(Z)) * _referenceCorpuscleMass(U, 2112)
end

_referenceRestEnergy(U, code) = ParticleInfo.unitifyQuantity(U, _referenceMass(U, code) * U.c², u"J")

_referenceChargeNumber(code) = Int(Corpuscles.threecharge(code)) // 3

_referenceCharge(U, code) = ParticleInfo.unitifyQuantity(U, _referenceChargeNumber(code) * U.e, u"C")


# codes of the catalogue, of a sample of nuclei (¹H, ²H, ⁴He, ⁵⁶Fe, ²⁰⁸Pb, ²³⁸U, the neutron, antinuclei), and of a grid over all digits of nuclear codes
const _catalogueCodes = sort!([Int(pdgid.value) for pdgid ∈ keys(Corpuscles.catalog.particle_dict)])
const _nucleusCodes = [1000010010, 1000010020, 1000020040, 1000260560, 1000822080, 1000922380, 1000000010, -1000000010, -1000010010, -1000020040, -1000260560]
const _nuclearGridCodes = vec([s * (1_000_000_000 + 10_000_000 * L + 10_000 * Z + 10 * A + I) for s ∈ (1, -1), L ∈ (0, 1, 9), Z ∈ 0 : 7 : 999, A ∈ 0 : 11 : 999, I ∈ (0, 9)])
const _int32GridCodes = collect(typemin(Int32) + 1 : 214_749 : typemax(Int32))


# ----------------------------------------------------------------------------------------------- #
#
@testset "catalogue: lookup tables" begin
	@test ParticleInfo._isCatalogueCurrent()
	@test length(ParticleInfo._catalogueMasses) == length(ParticleInfo._catalogueThreeCharges) == length(Corpuscles.catalog.particle_dict)
	@test keys(ParticleInfo._catalogueMasses) == Set(_catalogueCodes)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "catalogue: values identical to Corpuscles.jl (whole catalogue)" begin
	codesWithMass = filter(code -> Particle(abs(code)).mass.value ≥ zero(Particle(abs(code)).mass.value), _catalogueCodes)
	codesWithoutMass = setdiff(_catalogueCodes, codesWithMass)
	@test ! isempty(codesWithoutMass)

	for U ∈ (ɄnitSys, UnitSys)
		@test all(code -> getCorpuscleMass(U, code) === _referenceCorpuscleMass(U, code), codesWithMass)
		@test all(code -> getMass(U, code) === _referenceMass(U, code), codesWithMass)
		@test all(code -> getRestEnergy(U, code) === _referenceRestEnergy(U, code), codesWithMass)
		@test all(code -> getCharge(U, code) === _referenceCharge(U, code), _catalogueCodes)
		@test all(code -> getMass(U, PDGID(code)) === getMass(U, Particle(code)) === getMass(U, code), codesWithMass)
		for code ∈ codesWithoutMass
			@test_throws ErrorParticlePropertyUnknown getMass(U, code)
			@test_throws ErrorParticlePropertyUnknown getRestEnergy(U, code)
			@test_throws ErrorParticlePropertyUnknown getCorpuscleMass(U, code)
		end
	end
	@test all(code -> getChargeNumber(code) === _referenceChargeNumber(code), _catalogueCodes)
end


@testset "catalogue: values identical to Corpuscles.jl (nuclei)" begin
	for U ∈ (ɄnitSys, UnitSys), code ∈ _nucleusCodes
		@test getMass(U, code) === getNucleusMass(U, code) === _referenceMass(U, code)
		@test getRestEnergy(U, code) === _referenceRestEnergy(U, code)
		@test getCharge(U, code) === _referenceCharge(U, code)
		@test getChargeNumber(code) === _referenceChargeNumber(code)
	end
	@test getMass(ɄnitSys, -1000260560) === getMass(ɄnitSys, 1000260560)
	@test getChargeNumber(-1000260560) === -26 // 1
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "catalogue: digits of the codes, compared with Corpuscles.jl" begin
	codes = vcat(_catalogueCodes, - _catalogueCodes, _nuclearGridCodes, _int32GridCodes, [0, 999_999_999, 1_000_000_000, 1_099_999_999, 1_100_000_000, typemax(Int32), typemin(Int32) + 1, typemin(Int32)])
	# Corpuscles.jl accepts nuclei without baryons (A = 0)
	@test all(code -> isNucleus(code) == (Corpuscles.isnucleus(code) && Corpuscles.A(code) ≥ 1), codes)

	nuclei = filter(isNucleus, codes)
	@test length(nuclei) > 10_000
	@test all(code -> ParticleInfo._getNucleusAZ(code) == (Corpuscles.A(code), Corpuscles.Z(code)), nuclei)
	@test all(code -> isequal(ParticleInfo._getThreeCharge(code), Corpuscles.threecharge(code)), codes)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "catalogue: another catalogue of Corpuscles.jl" begin
	catalogue = Corpuscles.catalog.particle_dict
	particles = Corpuscles.catalog.particles
	massElectron = getMass(ɄnitSys, 11)
	try
		Corpuscles.use_catalog_file(only(filter(file -> occursin("2008", file), Corpuscles.available_catalog_files())))
		@test ! ParticleInfo._isCatalogueCurrent()
		@test getMass(ɄnitSys, 11) === _referenceCorpuscleMass(ɄnitSys, 11)
		@test getMass(ɄnitSys, 11) ≠ massElectron
		@test getMass(UnitSys, 1000020040) === _referenceMass(UnitSys, 1000020040)
	finally
		Corpuscles.catalog.particle_dict = catalogue
		Corpuscles.catalog.particles = particles
	end
	@test ParticleInfo._isCatalogueCurrent()
	@test getMass(ɄnitSys, 11) === massElectron
end


# ----------------------------------------------------------------------------------------------- #
