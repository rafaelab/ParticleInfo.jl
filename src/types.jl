public
	ParticleType


###################################################################################################
#                                 particle types (Corpuscles.jl)                                  #
###################################################################################################

@doc """
	ParticleType

General type alias for particles: a PDG code (`Integer`), or the `PDGID` and `Particle` types of `Corpuscles.jl`.

Particles are identified by their codes in the Monte Carlo numbering scheme of the Particle Data Group (PDG), with negative codes for antiparticles (e.g., 11 for the electron, -11 for the positron, and 22 for the photon).
Nuclei use the ten-digit codes `±10LZZZAAAI`, where `L` is the number of strange quarks, `ZZZ` the atomic number, `AAA` the mass number, and `I` the isomer level (e.g., 1000020040 for ⁴He).
The catalogue of `Corpuscles.jl` provides masses, charges, spins, names, and antiparticles (see [`getMass`](@ref)).
"""
const ParticleType = Union{Particle, PDGID, Integer}








###################################################################################################
#                                       useful type aliases                                       #
###################################################################################################


@doc """
	MaybeUnitful{T}

A plain number, which is an S.I. value, or a `Unitful` quantity of type `T` (e.g., `MaybeUnitful{Unitful.Mass}`).
"""
const MaybeUnitful{T} = Union{Real, T}


@doc """
	MassLike

Mass-like quantity: a plain number, in kg, a `Unitful` mass, or a `Unitful` energy, taken as the rest energy ``m c^2``.
"""
const MassLike = Union{Real, Unitful.Mass, Unitful.Energy}


@doc """
	EnergyLike

Energy-like quantity: a plain number, in J, or a `Unitful` energy.
"""
const EnergyLike = MaybeUnitful{Unitful.Energy}


@doc """
	SquaredEnergyLike

Squared-energy-like quantity: a plain number, in J², or a `Unitful` quantity with the dimensions of a squared energy (e.g., in eV²).
"""
const SquaredEnergyLike = MaybeUnitful{Unitful.Quantity{<: Any, dimension(u"J^2")}}



# ----------------------------------------------------------------------------------------------- #
