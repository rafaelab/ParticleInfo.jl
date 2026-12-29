module ParticleInfo


using Cosmonstants
using PrecompileTools
using Unitful
using UnitToggler

import Corpuscles
import Corpuscles:
	Particle,
	PDGID
import UnitToggler:
	AbstractUnitSystem,
	attachUnit,
	getUnitSystem,
	unitifyQuantity


include("units.jl")
include("types.jl")
include("exceptions.jl")
include("neutrinos.jl")
include("catalogue.jl")
include("nucleus.jl")
include("utils.jl")
include("bsm.jl")
include("properties.jl")
include("conservation.jl")
include("precompile.jl")


end # module
