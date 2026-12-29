# ----------------------------------------------------------------------------------------------- #
#
@testset "bsm: classes" begin
	# predicate => codes of its class, from the numbering scheme of the PDG
	classes = (
		isFourthGeneration => (7, 8, 17, 18),
		isGraviton => (39, ),
		isLeptoquark => (42, ),
		isDarkMatter => (51, 52, 53),
		isSupersymmetric => (1000011, 2000001, 1000022, 1000993, 1009213),
		isRHadron => (1000993, 1009213, 1000612),
		isTechnicolour => (3000111, 3100021),
		isExcitedFermion => (4000001, 4000011),
		isDyon => (4110010, 4120010),
		isHiddenValley => (4900021, 4900111),
		isKaluzaKlein => (5000011, 5100039, 6000001),
		isQBall => (10000150, ),
	)
	codes = unique(vcat([collect(last(class)) for class ∈ classes]...))
	overlaps = Dict(isSupersymmetric => (1000612, ))
	for (predicate, members) ∈ classes, code ∈ codes
		@test predicate(code) == (code ∈ members || code ∈ get(overlaps, predicate, ()))
		@test predicate(- code) == predicate(code)
	end
	@test all(isBSM, codes) && all(code -> isBSM(- code), codes)
	@test isALP(51) && isBSM(51)
	@test isBSM(5000040) && ! isKaluzaKlein(5000040)
	@test isBSM(5900001) && ! isKaluzaKlein(5900001)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "bsm: isBSM" begin
	@test ! any(isBSM, (1, -6, 11, 16, 21, 22, 23, -24, 25, 111, 2212, 1103, 9000221, 9900012, 100420413))
	@test ! any(isBSM, (1000010010, -1000020040, 1010010030, 1000922380))
	# the fourth generation is the only one in the catalogue
	@test Set(filter(isBSM, _catalogueCodes)) == Set(filter(isFourthGeneration, _catalogueCodes))
	@test isBSM(PDGID(1000022)) && ! isBSM(Particle(-11))
	@test @inferred(isBSM(11)) isa Bool
end


# ----------------------------------------------------------------------------------------------- #
