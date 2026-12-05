using Test
using ParticleInfo
using Unitful

import Corpuscles:
	Particle,
	PDGID

import ParticleInfo:
	ɄnitSys,
	UnitSys,
	getNucleusMass,
	getNucleusName,
	doesElementExist,
	createNucleusString,
	getCorpuscleMass



include("units.jl")
include("nucleus.jl")
include("utils.jl")
include("properties.jl")

