export
	NeutrinoStandardModel,
	NeutrinoUnspecifiedNature,
	NeutrinoDirac,
	NeutrinoMajorana,
	getNeutrinoRestEnergy,
	getNeutrinoHelicities

public
	AbstractNeutrinoNature,
	getNeutrinoFlavour


###################################################################################################
#                                       nature of neutrinos                                       #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@doc raw"""
	AbstractNeutrinoNature

Abstract supertype of the natures of neutrinos (e.g., Dirac or Majorana), which fix what the PDG code alone does not: their masses, their helicities, and whether they are their own antiparticles.
A nature is always given explicitly, as an argument; it changes neither the catalogue nor any global default, so different natures can be used in the same calculation.

| Nature | Rest energy | Helicities, in units of ħ | Self-conjugate |
| --- | --- | --- | --- |
| [`NeutrinoUnspecifiedNature`](@ref) | unknown | unknown | unknown |
| [`NeutrinoStandardModel`](@ref) | 0 | -1/2 (neutrinos), +1/2 (antineutrinos) | no |
| [`NeutrinoDirac`](@ref) | ``m c^2`` | +1/2 and -1/2 | no |
| [`NeutrinoMajorana`](@ref) | ``m c^2`` | +1/2 and -1/2 | yes |

These natures describe the three known flavours (PDG codes ±12, ±14, and ±16).
The code ±18, of a hypothetical fourth generation, is a neutrino for [`isNeutrino`](@ref), but it raises an `ArgumentError` with all of them.

The PDG codes denote flavour states, which are superpositions of the mass eigenstates.
Assigning one effective mass to each flavour is an approximation, valid when the differences between the masses are irrelevant (e.g., for quasi-degenerate masses), or if the code is taken to denote the mass eigenstate with the largest component.
Mixing, oscillations, and the populations of the helicities of a beam are not described.

A new nature is a subtype with methods for [`getNeutrinoRestEnergy`](@ref), [`getNeutrinoHelicities`](@ref), and [`isSelfConjugate`](@ref); [`getMass`](@ref), [`getRestEnergy`](@ref), and [`getAntiparticle`](@ref) follow from them.
"""
abstract type AbstractNeutrinoNature end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoUnspecifiedNature <: AbstractNeutrinoNature

Neutrinos of unspecified nature: the properties that depend on the nature raise an [`ErrorNeutrinoNatureUnspecified`](@ref), so that no choice is made silently.
"""
struct NeutrinoUnspecifiedNature <: AbstractNeutrinoNature
end

const NeutrinoUnspecified = NeutrinoUnspecifiedNature


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoStandardModel <: AbstractNeutrinoNature

Massless neutrinos of the Standard Model, with one helicity each: negative for neutrinos and positive for antineutrinos.
"""
struct NeutrinoStandardModel <: AbstractNeutrinoNature
end


# ----------------------------------------------------------------------------------------------- #
#
const _docStrNeutrinoNature = raw"""
	Massive neutrinos with both helicities of a spin-1/2 particle.

	The two helicities are those allowed for a massive particle, not their probabilities: the weak interactions produce ultra-relativistic neutrinos almost only with negative helicity (positive, for antineutrinos).

	These constructors are the only functions of the package that take physical quantities; all the others take particle identifiers.

	# Fields
	- `restEnergies` [`NTuple{3, T}`]: rest energies of ``\nu_e``, ``\nu_\mu``, and ``\nu_\tau``, in J

	# Constructors
	- `NeutrinoDirac(massElectron, massMuon, massTau)`, `NeutrinoMajorana(massElectron, massMuon, massTau)`: effective masses of the electron, muon, and tau flavours
	- `NeutrinoDirac(mass)`, `NeutrinoMajorana(mass)`: the same mass for the three flavours

	Each mass is a plain number, in kg, a `Unitful` mass, or a `Unitful` energy, taken as the rest energy ``m c^2``; plain numbers and `Unitful` quantities cannot be mixed.
	Masses are multiplied by ``c^2``, a `Float64`, so `Float32` masses give `Float64` rest energies, and `BigFloat` ones `BigFloat`.

	The constructor of the field itself, from a tuple of three rest energies in J, does not check the values.

	# Exceptions
	- `ArgumentError` if a rest energy is not positive and finite (see [`NeutrinoStandardModel`](@ref) for massless neutrinos), or if plain numbers and `Unitful` quantities are mixed

	# Example
	```julia
	NeutrinoDirac(1e-37) # 1e-37 kg, i.e., about 0.056 eV/c²
	NeutrinoMajorana(0.05u"eV") # m c² = 0.05 eV
	```
	"""


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoDirac{T} <: AbstractNeutrinoNature

For Dirac neutrinos, particle and antiparticle are different.

$(_docStrNeutrinoNature)
"""
struct NeutrinoDirac{T <: Real} <: AbstractNeutrinoNature
	restEnergies::NTuple{3, T}
end

NeutrinoDirac(massElectron::MassLike, massMuon::MassLike, massTau::MassLike) = NeutrinoDirac(computeNeutrinoRestEnergies(massElectron, massMuon, massTau))

NeutrinoDirac(mass::MassLike) = NeutrinoDirac(mass, mass, mass)


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoMajorana{T} <: AbstractNeutrinoNature

Majorana neutrinos are their own antiparticles: the PDG codes of ``\\nu`` and ``\\bar{\\nu}`` denote the same particle, and their sign only labels how it was produced.

$(_docStrNeutrinoNature)
"""
struct NeutrinoMajorana{T <: Real} <: AbstractNeutrinoNature
	restEnergies::NTuple{3, T}
end

NeutrinoMajorana(massElectron::MassLike, massMuon::MassLike, massTau::MassLike) = NeutrinoMajorana(computeNeutrinoRestEnergies(massElectron, massMuon, massTau))
NeutrinoMajorana(mass::MassLike) = NeutrinoMajorana(mass, mass, mass)


@doc """
	computeNeutrinoRestEnergies(massElectron, massMuon, massTau)

Rest energies, in J, of the three flavours of neutrinos, from their masses or rest energies (see [`MassLike`](@ref)).
Throw an `ArgumentError` if plain numbers and `Unitful` quantities are mixed, or if a rest energy is not positive and finite.
"""
function computeNeutrinoRestEnergies(masses::Vararg{MassLike, 3})
	# rejects arguments in different unit systems
	getUnitSystem(masses...)
	restEnergies = promote(map(_computeNeutrinoRestEnergy, masses)...)
	all(E -> 0 < E < Inf, restEnergies) || throw(ArgumentError("The rest energies of massive neutrinos must be positive and finite, but $masses were given."))
	return restEnergies
end


@doc """
	_computeNeutrinoRestEnergy(mass)

Rest energy, in J, of a mass (in kg, if it is a plain number), or of a `Unitful` energy, which is only converted.
"""
@inline _computeNeutrinoRestEnergy(mass::MaybeUnitful{Unitful.Mass}) = float(unitifyQuantity(ɄnitSys, mass, u"kg")) * ɄnitSys.c²
@inline _computeNeutrinoRestEnergy(restEnergy::Unitful.Energy) = float(unitifyQuantity(ɄnitSys, restEnergy, u"J"))


###################################################################################################
#                                     properties of neutrinos                                     #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getNeutrinoRestEnergy(U, nature, id)
	getNeutrinoRestEnergy(nature, id)

Rest energy of a neutrino or antineutrino of a given nature.
New natures add a method to the first form; [`getRestEnergy`](@ref) and [`getMass`](@ref) use it.

# Input
- `U` [`AbstractUnitSystem`]: the unit system of the output, `UnitSys` (`Unitful` quantities) or `ɄnitSys` (S.I. values) (default `UnitSys`)
- `nature` [`AbstractNeutrinoNature`]: nature of the neutrino
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Unitful.Energy`: the rest energy in J, if `U` is `UnitSys`
- `Real`: the rest energy in J, if `U` is `ɄnitSys`

# Exceptions
- `ArgumentError` if the particle is not a neutrino of one of the three known flavours
- `ErrorNeutrinoNatureUnspecified` if the nature is [`NeutrinoUnspecifiedNature`](@ref)
"""
@inline getNeutrinoRestEnergy(::AbstractUnitSystem, ::NeutrinoUnspecified, id::ParticleType) = begin
	getNeutrinoFlavour(id)
	throw(ErrorNeutrinoNatureUnspecified(getPDGCode(id), :restEnergy))
end

@inline getNeutrinoRestEnergy(U::AbstractUnitSystem, ::NeutrinoStandardModel, id::ParticleType) = begin
	getNeutrinoFlavour(id)
	return attachUnit(U, 0.0, u"J")
end

@inline getNeutrinoRestEnergy(U::AbstractUnitSystem, nature::Union{NeutrinoDirac, NeutrinoMajorana}, id::ParticleType) = begin
	return attachUnit(U, nature.restEnergies[getNeutrinoFlavour(id)], u"J")
end

@inline getNeutrinoRestEnergy(nature::AbstractNeutrinoNature, id::ParticleType) = getNeutrinoRestEnergy(UnitSys, nature, id)


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getNeutrinoFlavour(id)

Index of the flavour of a neutrino or antineutrino: 1, 2, or 3 for the electron, muon, and tau flavours.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Int`

# Exceptions
- `ArgumentError` for any other particle, including the neutrino of a fourth generation (±18)
"""
@inline getNeutrinoFlavour(id::ParticleType) = begin
	code = abs(getPDGCode(id))
	if code ∉ (12, 14, 16)
		throw(ArgumentError("The particle with PDG code $(getPDGCode(id)) is not a neutrino of one of the three known flavours."))
	end
	return (code - 10) ÷ 2
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getNeutrinoHelicities(id, nature)

Helicities of a neutrino or antineutrino of a given nature, in units of the reduced Planck constant ħ, from the largest to the smallest.
They are the allowed values, not their relative probabilities.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`
- `nature` [`AbstractNeutrinoNature`]: nature of the neutrino

# Output
- `Tuple{Vararg{Rational{Int}}}`

# Exceptions
- `ArgumentError` if the particle is not a neutrino of one of the three known flavours
- `ErrorNeutrinoNatureUnspecified` if the nature is [`NeutrinoUnspecifiedNature`](@ref)

# Example
```julia
getNeutrinoHelicities(12, NeutrinoStandardModel()) # (-1//2,)
getNeutrinoHelicities(12, NeutrinoDirac(1e-37)) # (1//2, -1//2)
```
"""
@inline getNeutrinoHelicities(id::ParticleType, ::NeutrinoUnspecified) = begin
	getNeutrinoFlavour(id)
	throw(ErrorNeutrinoNatureUnspecified(getPDGCode(id), :helicity))
end

@inline getNeutrinoHelicities(id::ParticleType, ::NeutrinoStandardModel) = begin
	getNeutrinoFlavour(id)
	return (getPDGCode(id) > 0 ? -1 // 2 : 1 // 2, )
end

@inline getNeutrinoHelicities(id::ParticleType, ::Union{NeutrinoDirac, NeutrinoMajorana}) = begin
	getNeutrinoFlavour(id)
	return (1 // 2, -1 // 2)
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	_isNeutrinoSelfConjugate(id, nature)

Whether a neutrino of a given nature is its own antiparticle (see [`isSelfConjugate`](@ref)).
"""
@inline _isNeutrinoSelfConjugate(id::ParticleType, ::NeutrinoUnspecified) = begin
	getNeutrinoFlavour(id)
	throw(ErrorNeutrinoNatureUnspecified(getPDGCode(id), :selfConjugacy))
end

@inline _isNeutrinoSelfConjugate(id::ParticleType, nature::Union{NeutrinoStandardModel, NeutrinoDirac, NeutrinoMajorana}) = begin
	getNeutrinoFlavour(id)
	return nature isa NeutrinoMajorana
end


# ----------------------------------------------------------------------------------------------- #
