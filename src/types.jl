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


# ----------------------------------------------------------------------------------------------- #
