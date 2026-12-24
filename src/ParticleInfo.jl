module ParticleInfo


using Cosmonstants
using PrecompileTools
using Unitful
using UnitToggler

import Corpuscles
import Corpuscles:
	Particle,
	PDGID
import Cosmonstants:
	getUnitSystemModule
import UnitToggler:
	AbstractUnitSystem,
	unitifyQuantity


include("units.jl")
include("types.jl")
include("catalogue.jl")
include("nucleus.jl")
include("utils.jl")
include("properties.jl")
include("precompile.jl")


end # module
