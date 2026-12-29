using Documenter
using ParticleInfo


# ----------------------------------------------------------------------------------------------- #
#
DocMeta.setdocmeta!(ParticleInfo, :DocTestSetup, :(using ParticleInfo); recursive = true)


# ----------------------------------------------------------------------------------------------- #
#
makedocs(;
	sitename = "ParticleInfo.jl",
	authors = "Rafael Alves Batista",
	modules = [ParticleInfo],
	format = Documenter.HTML(;
		prettyurls = get(ENV, "CI", nothing) == "true",
		canonical = "https://rafaelab.github.io/ParticleInfo.jl",
		edit_link = "main",
		collapselevel = 2,
	),
	pages = [
		"Home" => "index.md",
		"Particle properties" => "properties.md",
		"Identification" => "identification.md",
		"Neutrinos" => "neutrinos.md",
		"Baryon and lepton numbers" => "numbers.md",
		"Beyond the Standard Model" => "bsm.md",
		"Exceptions" => "exceptions.md",
		"API" => "api.md",
	],
	workdir = joinpath(@__DIR__, ".."),
	checkdocs = :exports,
	doctest = true,
)


# ----------------------------------------------------------------------------------------------- #
#
deploydocs(;
	repo = "github.com/rafaelab/ParticleInfo.jl.git",
	branch = "gh-pages",
	devbranch = "main",
	versions = nothing,
)


# ----------------------------------------------------------------------------------------------- #
