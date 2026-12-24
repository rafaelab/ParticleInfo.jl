using Test
using ParticleInfo
using Unitful

import Corpuscles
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
	getCorpuscleMass,
	getUnitSystemModule


# `@allocated` after a warm-up call, inside a function, since globals allocate
_measureAllocated(f::F, args...) where {F} = begin
	f(args...)
	return @allocated f(args...)
end



include("units.jl")
include("nucleus.jl")
include("utils.jl")
include("properties.jl")
include("catalogue.jl")

