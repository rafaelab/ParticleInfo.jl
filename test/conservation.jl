# ----------------------------------------------------------------------------------------------- #
#
@testset "conservation: isSpeciesKnown" begin
	@test all(isSpeciesKnown, (1, -6, 11, -16, 21, 22, 23, -24, 25, 39, 51, 111, -211, 130, 3122, 9000221, 2212, 1000010010, -1000020040, 1010010030))
	# diquark, fourth generation, new bosons, leptoquark, supersymmetric, R-hadrons, excited electron, hidden valley, and custom codes
	unknown = (0, 1103, 7, 17, 18, 34, 42, 52, 1000011, 1000022, 1000993, 1009213, 3000111, 4000011, 4900111, 9900441, 9950212, 9999999)
	for code ∈ unknown, id ∈ (code, - code)
		@test ! isSpeciesKnown(id)
		@test_throws ErrorParticlePropertyUnknown getBaryonNumber(id)
		@test_throws ErrorParticlePropertyUnknown getLeptonNumber(id)
		@test_throws ErrorParticlePropertyUnknown getElectronNumber(id)
	end
	# nucleus without nucleons
	@test ! isSpeciesKnown(1000000000)
	# in the catalogue, only the diquarks and the fourth generation are not known
	@test all(code -> isSpeciesKnown(code) == ! (isFourthGeneration(code) || Corpuscles.isdiquark(code)), _catalogueCodes)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "conservation: getBaryonNumber" begin
	for (id, B) ∈ ((1, 1 // 3), (6, 1 // 3), (2212, 1 // 1), (2112, 1 // 1), (3122, 1 // 1), (2224, 1 // 1), (1000010010, 1 // 1), (1000000010, 1 // 1), (1000020040, 4 // 1), (1000260560, 56 // 1), (1010010030, 3 // 1))
		@test @inferred(getBaryonNumber(id)) === B
		@test getBaryonNumber(- id) === - B
		@test getBaryonNumber(PDGID(id)) === B
	end
	for id ∈ (11, -12, 21, 22, 23, 24, 25, 39, 51, 111, -211, 321)
		@test getBaryonNumber(id) === 0 // 1
	end
	@test getBaryonNumber(Particle(-2212)) === -1 // 1
	@test getBaryonNumber(Int32(-2)) === -1 // 3
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "conservation: lepton numbers" begin
	numbers = (getElectronNumber, getMuonNumber, getTauNumber)
	for (i, flavour) ∈ enumerate(((11, 12), (13, 14), (15, 16))), id ∈ flavour, (j, getNumber) ∈ enumerate(numbers)
		@test @inferred(getNumber(id)) === (i == j ? 1 : 0)
		@test getNumber(- id) === (i == j ? -1 : 0)
		@test getNumber(PDGID(id)) === getNumber(Particle(id)) === getNumber(Int32(id)) === getNumber(id)
	end
	for id ∈ (1, -2, 22, 24, 25, 111, 2212, -1000020040)
		@test getLeptonNumber(id) === 0
	end
	known = filter(isSpeciesKnown, _catalogueCodes)
	@test all(id -> getLeptonNumber(id) == sum(getNumber -> getNumber(id), numbers) == (isLepton(id) ? sign(id) : 0), known)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "conservation: numbers of quarks and hadrons" begin
	# quarks: Q - B / 2 = ±1/2 (I₃ plus half of the flavour quantum numbers), so 2 Q - B is odd; hadrons with integer charges have integer baryon numbers
	@test all(id -> isodd(Int(2 * getChargeNumber(id) - getBaryonNumber(id))), 1 : 6)
	# the statistics follow from the numbers of baryons and leptons
	known = filter(id -> isSpeciesKnown(id) && ! isQuark(id) && id ∉ (110, 990, 9990, 130, 310, 20022), _catalogueCodes)
	@test all(id -> isFermion(id) == isodd(Int(getBaryonNumber(id)) + getLeptonNumber(id)), known)
end


# ----------------------------------------------------------------------------------------------- #
