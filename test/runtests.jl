using Test
using ParticleInfo
using Unitful

import Corpuscles
import Corpuscles:
	Particle,
	PDGID

import Cosmonstants
import Cosmonstants:
	getUnitSystemModule

import ParticleInfo:
	ɄnitSys,
	UnitSys,
	ErrorParticleNotInCatalogue,
	ErrorParticlePropertyUnknown,
	ErrorNeutrinoNatureUnspecified,
	NeutrinoFamilyUnspecified,
	getNeutrinoRestEnergy,
	getNeutrinoHelicities,
	getNeutrinoFlavour,
	getNucleusMass,
	getNucleusName,
	doesElementExist,
	createNucleusString,
	getCorpuscleMass


# This solves issue #1 (https://github.com/rafaelab/ParticleInfo.jl/issues/1)
# `@allocated` after a warm-up call, inside a function, since globals allocate
@static if VERSION < v"1.12"
	# `Vararg{Any, N}` forces specialisation on the arity: with a bare `args...`, Julia ≤ 1.11 compiles `f(args...)` as a dynamic call and counts the boxed result (16 B)
	_measureAllocated(f::F, args::Vararg{Any, N}) where {F, N} = begin
		f(args...)
		return @allocated f(args...)
	end
else
	_measureAllocated(f::F, args...) where {F} = begin
		f(args...)
		return @allocated f(args...)
	end
end



include("units.jl")
include("nucleus.jl")
include("utils.jl")
include("properties.jl")
include("catalogue.jl")
include("neutrinos.jl")
include("bsm.jl")
include("conservation.jl")
include("exceptions.jl")

