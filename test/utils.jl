# ----------------------------------------------------------------------------------------------- #
#
@testset "utils: particle classes" begin
	@test isLepton(11) && isLepton(-13) && isLepton(12) && ! isLepton(22)
	# sleptons are not leptons, but excited leptons are
	@test ! any(isLepton, (1000011, -1000012, 1000015, 2000013, 1000022)) && isLepton(17) && isLepton(4000011)
	@test isQuark(1) && isQuark(-6) && ! isQuark(2212)
	@test isMeson(211) && ! isMeson(2212)
	@test isBaryon(2212) && isBaryon(-2112) && ! isBaryon(211)
	@test isHadron(211) && isHadron(2212) && ! isHadron(11)
	@test all(isGaugeBoson, (21, 22, 23, 24, -24, 39)) && ! isGaugeBoson(25)
	@test isFundamental(11) && isFundamental(22) && ! isFundamental(2212)
	@test isPhoton(22) && ! isPhoton(23)
	@test isElectron(11) && isElectron(-11) && ! isElectron(13)
	@test all(isNeutrino, (12, -14, 16, 18)) && ! isNeutrino(11)
	@test isMuon(13) && isMuon(-13) && ! isMuon(11)
	@test isALP(51) && ! isALP(25)
	@test ! isDyon(11)
	@test ! isQBall(11)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "utils: nucleons and nuclei" begin
	@test isProton(2212) && isProton(-2212) && isProton(1000010010)
	@test isNeutron(2112) && isNeutron(1000000010) && ! isNeutron(2212)
	@test isNucleon(2212) && isNucleon(1000000010) && ! isNucleon(1000020040)
	@test isNucleus(1000020040) && isNucleus(-1000020040) && isNucleus(2212)
	@test ! isNucleus(11)
	@test isNucleus(1010010030) && isHypernucleus(1010010030) && ! isHypernucleus(1000020040)
	@test ! isNucleus(1000020010) && ! isNucleus(1100020040) && ! isNucleus(999999999)
	@test ! any(isNucleus, (1000000000, -1000000000, 1000000001, 1010000000)) && ! isHypernucleus(1010000000)

	# Corpuscles.jl stores PDG codes as Int32
	@test_throws InexactError isNucleus(3_000_000_000)
	@test_throws InexactError isNucleus(-3_000_000_000)

	for id ∈ (11, 2212, 1000260560, -1000020040, Int32(11), PDGID(1000020040), Particle(-11))
		@test @inferred(isNucleus(id)) isa Bool
		@test @inferred(isHypernucleus(id)) isa Bool
		@test _measureAllocated(isNucleus, id) == 0
		@test _measureAllocated(isHypernucleus, id) == 0
	end
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "utils: input types" begin
	for id ∈ (11, -11, 22, 2212)
		@test isLepton(PDGID(id)) == isLepton(id) == isLepton(Particle(id))
		@test isBaryon(PDGID(id)) == isBaryon(id) == isBaryon(Particle(id))
		@test isFermion(PDGID(id)) == isFermion(id) == isFermion(Particle(id))
	end
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "utils: statistics" begin
	@test all(isFermion, (11, -11, 12, 1, 2212, 2214))
	@test all(isBoson, (22, 21, 23, 24, 25, 39, 51, 111, 211))
	@test isFermion(1000010010) && isFermion(1000020030) && isBoson(1000020040)
	@test isFermion(-1000020030) && isBoson(-1000020040)
end

# ----------------------------------------------------------------------------------------------- #
#
@testset "utils: isSelfConjugate" begin
	@test all(isSelfConjugate, (22, 23, 25, 111))
	@test ! any(isSelfConjugate, (11, -11, 12, 211, 2212, 1000020040))
	@test isSelfConjugate(PDGID(22)) && isSelfConjugate(Particle(22))
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "utils: isCharged" begin
	@test all(isCharged, (11, -11, 1, 211, 2212, 1000020040))
	@test ! any(isCharged, (22, 12, 111, 2112, 1000000010))
	@test ! isCharged(4110000)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "utils: isScalar" begin
	@test all(isScalar, (25, 51, 111, 211))
	@test ! any(isScalar, (11, 22, 39))
	@test_throws ErrorParticlePropertyUnknown isScalar(1000020040)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "utils: isHypernucleus, isGraviton, isHiggs" begin
	@test isHypernucleus(1010010030) && isHypernucleus(-1010010030)
	@test ! any(isHypernucleus, (1000020040, 2212, 11))
	@test isGraviton(39) && ! isGraviton(22)
	@test isHiggs(25) && ! isHiggs(23)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "utils: isVector and isTensor" begin
	@test all(isVector, (22, 23, -24, 113)) && ! any(isVector, (11, 25, 39))
	@test isTensor(39) && ! isTensor(22)
	@test_throws ErrorParticlePropertyUnknown isVector(1000020040)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "utils: nucleons as nuclei" begin
	@test isNucleus(2212) && isFermion(2212) && isFermion(1000010010)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "utils: getAntiparticle" begin
	@test getAntiparticle(11) == -11
	@test getAntiparticle(-11) == 11
	@test getAntiparticle(22) == 22
	@test getAntiparticle(1000020040) == -1000020040
	@test getAntiparticle(PDGID(11)) == PDGID(-11)
	@test getAntiparticle(PDGID(111)) == PDGID(111)
	@test getAntiparticle(Particle(2212)) == Particle(-2212)
	@test getAntiparticle(Particle(22)) == Particle(22)
	@test getAntiparticle(getAntiparticle(13)) == 13
end


# ----------------------------------------------------------------------------------------------- #
