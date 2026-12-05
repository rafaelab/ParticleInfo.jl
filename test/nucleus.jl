###################################################################################################
#                                             nuclei                                              #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@testset "nucleus: getNucleusId" begin
	@test getNucleusId(4, 2) == 1000020040
	@test getNucleusId(56, 26) == 1000260560
	@test getNucleusId(1, 0) == 1000000010
	@test isNucleus(getNucleusId(12, 6))
	@test_throws ArgumentError getNucleusId(2, 3)
	@test_throws ArgumentError getNucleusId(0, 0)
	@test_throws ArgumentError getNucleusId(1000, 1)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "nucleus: A, Z, N" begin
	@test getNucleusAZ(1000260560) == (56, 26)
	@test getNucleusN(1000260560) == 30
	@test getNucleusZ(-1000020040) == -2
	@test getNucleusN(-1000020040) == 2
	@test getNucleusA(PDGID(1000020040)) == getNucleusA(1000020040) == 4
	for (A, Z) ∈ ((1, 1), (4, 2), (238, 92))
		@test getNucleusAZ(getNucleusId(A, Z)) == (A, Z)
	end
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "nucleus: getNucleusMass" begin
	@test getNucleusMass(ɄnitSys, -1000260560) == getNucleusMass(ɄnitSys, 1000260560)
	@test isapprox(getNucleusMass(ɄnitSys, 1000260560), 26 * getCorpuscleMass(ɄnitSys, 2212) + 30 * getCorpuscleMass(ɄnitSys, 2112); rtol = 1e-14)
	@test getNucleusMass(1000020040) == getNucleusMass(UnitSys, 1000020040)
	@test isapprox(ustrip(u"kg", getNucleusMass(UnitSys, 1000020040)), getNucleusMass(ɄnitSys, 1000020040); rtol = 1e-14)
	@test @inferred(getNucleusMass(ɄnitSys, 1000020040)) isa Float64
	@test_throws ArgumentError getNucleusMass(ɄnitSys, 11)
	@test_throws ArgumentError getNucleusMass(ɄnitSys, 1010010030)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "nucleus: names and elements" begin
	@test getNucleusName(1000020040) == "^{4}_{2}\\text{He}"
	@test getNucleusName(PDGID(-1000020040)) == "^{4}_{2}\\overline{\\text{He}}"
	@test createNucleusString(4, 2, "\\text{He}") == "^{4}_{2}\\text{He}"
	@test doesElementExist(1000260560) && doesElementExist(1001183000)
	@test ! doesElementExist(1001193000) && ! doesElementExist(1000000010)
	@test_throws ArgumentError getNucleusName(11)
	@test_throws ArgumentError getNucleusName(1001193000)
end


# ----------------------------------------------------------------------------------------------- #
