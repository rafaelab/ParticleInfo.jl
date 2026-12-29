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


###################################################################################################
#                                   version-specific workarounds                                  #
###################################################################################################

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


###################################################################################################
#                                      format of the summary                                      #
###################################################################################################

# Pad the name of a test set with spaces up to `lineLength` characters. 
# The columns of the summaries ("Pass", "Total", "Time") are aligned.
# Names that do not fit are broken into two lines, at a space if possible.
function formatTestName(name::AbstractString; lineLength::Integer = 80)
	length(name) < lineLength && return rpad(name, lineLength)

	idxLimit = nextind(name, 0, lineLength)
	idxSpace = findprev(' ', name, idxLimit)
	firstLine = isnothing(idxSpace) ? first(name, lineLength - 1) : name[1 : prevind(name, idxSpace)]
	secondLine = lstrip(chopprefix(name, firstLine))
	return firstLine * "\n" * rpad(secondLine, lineLength)
end


# Apply `formatTestName` to the outermost test sets of a file: `include(formatTestSet, file)`.
# The files themselves do not depend on it, so that each of them can also be run separately.
formatTestSet(expression) = expression
function formatTestSet(expression::Expr)
	if expression.head === :macrocall && first(expression.args) === Symbol("@testset")
		return Expr(:macrocall, map(arg -> arg isa String ? formatTestName(arg) : arg, expression.args)...)
	end
	return expression
end



include(formatTestSet, "units.jl")
include(formatTestSet, "nucleus.jl")
include(formatTestSet, "utils.jl")
include(formatTestSet, "properties.jl")
include(formatTestSet, "catalogue.jl")
include(formatTestSet, "neutrinos.jl")
include(formatTestSet, "bsm.jl")
include(formatTestSet, "conservation.jl")
include(formatTestSet, "exceptions.jl")

