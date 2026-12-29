export
	NeutrinoFamilyStandardModel,
	NeutrinoFamilyUnspecified,
	NeutrinoFamilyDirac,
	NeutrinoFamilyMajorana,
	NeutrinoMassHierarchyNormal,
	NeutrinoMassHierarchyInverted,
	NeutrinoMassHierarchyDegenerate,
	NeutrinoMassHierarchyUnspecified,
	getNeutrinoRestEnergy,
	getNeutrinoHelicities,
	getNeutrinoMassHierarchy

public
	AbstractNeutrinoFamily,
	AbstractNeutrinoMassHierarchy,
	getNeutrinoFlavour


###################################################################################################
#                                          mass hierarchy                                         #
###################################################################################################


@doc """
	AbstractNeutrinoMassHierarchy

Trait for the hierarchy (also called ordering) of the masses of a family of neutrinos, a type parameter of [`AbstractNeutrinoFamily`](@ref) returned by [`getNeutrinoMassHierarchy`](@ref).
Its subtypes are [`NeutrinoMassHierarchyNormal`](@ref), [`NeutrinoMassHierarchyInverted`](@ref), [`NeutrinoMassHierarchyDegenerate`](@ref), and [`NeutrinoMassHierarchyUnspecified`](@ref); they carry no data, and only label the family.

The hierarchy is that of the mass eigenstates ν₁, ν₂, and ν₃, not of the flavours.
Oscillations give `m₁ < m₂`, but not yet the sign of `m₃² - m₂²`, so both the normal and the inverted hierarchies are possible.
"""
abstract type AbstractNeutrinoMassHierarchy end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoMassHierarchyNormal <: AbstractNeutrinoMassHierarchy

Normal hierarchy of the masses of the neutrinos: `m₁ < m₂ < m₃`.
"""
struct NeutrinoMassHierarchyNormal <: AbstractNeutrinoMassHierarchy
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoMassHierarchyInverted <: AbstractNeutrinoMassHierarchy

Inverted hierarchy of the masses of the neutrinos: `m₃ < m₁ < m₂`.
"""
struct NeutrinoMassHierarchyInverted <: AbstractNeutrinoMassHierarchy
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoMassHierarchyDegenerate <: AbstractNeutrinoMassHierarchy

Equal masses of the neutrinos: `m₁ = m₂ = m₃`.
It is an approximation for masses much larger than their differences, and it is exact for the massless neutrinos of the Standard Model.
"""
struct NeutrinoMassHierarchyDegenerate <: AbstractNeutrinoMassHierarchy
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoMassHierarchyUnspecified <: AbstractNeutrinoMassHierarchy

Unspecified hierarchy of the masses of the neutrinos, e.g., because they are effective masses of the flavours, which have no hierarchy in this sense.
"""
struct NeutrinoMassHierarchyUnspecified <: AbstractNeutrinoMassHierarchy
end


###################################################################################################
#                                       nature of neutrinos                                       #
###################################################################################################


@doc raw"""
	AbstractNeutrinoFamily{H}

Abstract supertype of the families of neutrinos.
A family is the set of the three neutrinos, with a given nature (e.g., Dirac or Majorana) and a given hierarchy of their masses; it is not one of the three generations of fermions.
It fixes what the PDG code alone does not: the masses of the neutrinos, their helicities, and whether they are their own antiparticles.
A nature is always given explicitly, as an argument; it changes neither the catalogue nor any global default, so different natures can be used in the same calculation.

| Nature | Rest energy | Helicities, in units of ħ | Self-conjugate |
| --- | --- | --- | --- |
| [`NeutrinoFamilyUnspecified`](@ref) | unknown | unknown | unknown |
| [`NeutrinoFamilyStandardModel`](@ref) | 0 | -1/2 (neutrinos), +1/2 (antineutrinos) | no |
| [`NeutrinoFamilyDirac`](@ref) | ``m c^2`` | +1/2 and -1/2 | no |
| [`NeutrinoFamilyMajorana`](@ref) | ``m c^2`` | +1/2 and -1/2 | yes |

These natures describe the three known flavours (PDG codes ±12, ±14, and ±16).
The code ±18, of a hypothetical fourth generation, is a neutrino for [`isNeutrino`](@ref), but it raises an `ArgumentError` with all of them.

The PDG codes denote flavour states, which are superpositions of the mass eigenstates.
Assigning one effective mass to each flavour is an approximation, valid when the differences between the masses are irrelevant (e.g., for quasi-degenerate masses), or if the codes 12, 14, and 16 are used as labels of the three mass eigenstates.
Mixing, oscillations, and the populations of the helicities of a beam are not described.

The hierarchy of the masses is a trait: it is part of the type, so that methods can dispatch on it, whatever the nature (e.g., with `AbstractNeutrinoFamily{NeutrinoMassHierarchyNormal}`), and it is known at compile time.
With the normal or the inverted hierarchy, the codes 12, 14, and 16 are labels of ``\nu_1``, ``\nu_2``, and ``\nu_3``.

A new nature is a subtype with a given `H` (e.g., `NeutrinoMassHierarchyUnspecified`), and with methods for [`getNeutrinoRestEnergy`](@ref), [`getNeutrinoHelicities`](@ref), and [`isSelfConjugate`](@ref); [`getMass`](@ref), [`getRestEnergy`](@ref), and [`getAntiparticle`](@ref) follow from them.

# Parameters
- `H` [`<: AbstractNeutrinoMassHierarchy`]: hierarchy of the masses, returned by [`getNeutrinoMassHierarchy`](@ref)
"""
abstract type AbstractNeutrinoFamily{H <: AbstractNeutrinoMassHierarchy} end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoFamilyUnspecified <: AbstractNeutrinoFamily{NeutrinoMassHierarchyUnspecified}

Neutrinos of unspecified nature: the properties that depend on the nature raise an [`ErrorNeutrinoNatureUnspecified`](@ref), so that no choice is made silently.
"""
struct NeutrinoFamilyUnspecified <: AbstractNeutrinoFamily{NeutrinoMassHierarchyUnspecified}
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoFamilyStandardModel <: AbstractNeutrinoFamily{NeutrinoMassHierarchyDegenerate}

Massless neutrinos of the Standard Model, with one helicity each: negative for neutrinos and positive for antineutrinos.
"""
struct NeutrinoFamilyStandardModel <: AbstractNeutrinoFamily{NeutrinoMassHierarchyDegenerate}
end


# ----------------------------------------------------------------------------------------------- #
#
const _docStrNeutrinoNature = raw"""
	Massive neutrinos with both helicities of a spin-1/2 particle.

	The two helicities are those allowed for a massive particle, not their probabilities: the weak interactions produce ultra-relativistic neutrinos almost only with negative helicity (positive, for antineutrinos).

	These constructors are the only functions of the package that take physical quantities; all the others take particle identifiers.

	# Fields
	- `masses` [`NTuple{3, T}`]: masses of the neutrinos with codes ±12, ±14, and ±16

	# Parameters
	- `T` [`<: MassLike`]: type of the masses: `Real` (in kg), `Unitful.Mass`, or `Unitful.Energy`
	- `H` [`<: AbstractNeutrinoMassHierarchy`]: hierarchy of the masses, returned by [`getNeutrinoMassHierarchy`](@ref)

	# Constructors
	- `(mass)`: the same mass for the three neutrinos; the hierarchy is `NeutrinoMassHierarchyDegenerate()`
	- `(m₁, m₂, m₃, hierarchy)`: the masses of the three neutrinos (default hierarchy `NeutrinoMassHierarchyUnspecified()`)
	- `(massLightest, (Δm²₂₁, Δm²₃₂), hierarchy)`: the mass of the lightest neutrino, and the differences of squared masses `Δm²ᵢⱼ = mᵢ² - mⱼ²`, which oscillations measure, as squared energies ``\Delta m^2_{ij} c^4``; the hierarchy is `NeutrinoMassHierarchyNormal()` or `NeutrinoMassHierarchyInverted()`

	With a hierarchy, the masses are those of ``\nu_1``, ``\nu_2``, and ``\nu_3``, and they must follow it.
	Without it, they can also be effective masses of ``\nu_e``, ``\nu_\mu``, and ``\nu_\tau`` (see [`AbstractNeutrinoFamily`](@ref)); therefore, the hierarchy is **not** inferred from their order.

	The differences are signed: `Δm²₂₁` is positive, and `Δm²₃₂` is positive for the normal hierarchy and negative for the inverted one.
	Results given for `Δm²₃₁` must be converted first: `Δm²₃₂ = Δm²₃₁ - Δm²₂₁`.
	The package does not tabulate them.

	Each mass is a plain number, in kg, a `Unitful` mass, or a `Unitful` energy, taken as the rest energy ``m c^2``.
	Each difference is a plain number, **in J²**, or a `Unitful` squared energy (e.g., in eV²), also if the lightest mass is given in kg.
	Plain numbers and `Unitful` quantities cannot be mixed.
	The three masses are promoted to a common floating-point type, but neither their units nor their dimensions are changed, unless they differ; if masses and energies are combined, all are stored as rest energies, in J.
	Masses obtained from the differences have the units of the lightest one.
	They are converted only when a property is computed, to the unit system requested (see [`getNeutrinoRestEnergy`](@ref)).

	The constructor of the field itself, `{T, H}(masses)`, does not check the values.

	# Exceptions
	- `ArgumentError` if a rest energy is not positive and finite (only the lightest neutrino of the normal and inverted hierarchies can be massless; see also [`NeutrinoFamilyStandardModel`](@ref)), if the masses or their differences do not follow the hierarchy, or if plain numbers and `Unitful` quantities are mixed

	# Example
	```julia
	NeutrinoFamilyDirac(1e-37) # 1e-37 kg, i.e., about 0.056 eV/c²
	NeutrinoFamilyMajorana(0.05u"eV") # m c² = 0.05 eV
	# round values, for illustration only: the rest energies are about 0.0100, 0.0132, and 0.0517 eV
	NeutrinoFamilyMajorana(0.01u"eV", (7.5e-5u"eV^2", 2.5e-3u"eV^2"), NeutrinoMassHierarchyNormal())
	```
	"""


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoFamilyDirac{T, H} <: AbstractNeutrinoFamily{H}
	NeutrinoFamilyDirac(mass)
	NeutrinoFamilyDirac(m₁, m₂, m₃, hierarchy)
	NeutrinoFamilyDirac(massLightest, (Δm²₂₁, Δm²₃₂), hierarchy)

For Dirac neutrinos, particle and antiparticle are different.

$(_docStrNeutrinoNature)
"""
struct NeutrinoFamilyDirac{T <: MassLike, H <: AbstractNeutrinoMassHierarchy} <: AbstractNeutrinoFamily{H}
	masses::NTuple{3, T}
end

NeutrinoFamilyDirac(mass::MassLike) = NeutrinoFamilyDirac(mass, mass, mass, NeutrinoMassHierarchyDegenerate())

NeutrinoFamilyDirac(m₁::MassLike, m₂::MassLike, m₃::MassLike, hierarchy::AbstractNeutrinoMassHierarchy = NeutrinoMassHierarchyUnspecified()) = begin
	masses = _buildNeutrinoMasses(hierarchy, m₁, m₂, m₃)
	return NeutrinoFamilyDirac{eltype(masses), typeof(hierarchy)}(masses)
end

NeutrinoFamilyDirac(massLightest::MassLike, Δm²::NTuple{2, SquaredEnergyLike}, hierarchy::Union{NeutrinoMassHierarchyNormal, NeutrinoMassHierarchyInverted}) = begin
	masses = _computeNeutrinoMasses(hierarchy, massLightest, Δm²...)
	return NeutrinoFamilyDirac(masses..., hierarchy)
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	NeutrinoFamilyMajorana{T, H} <: AbstractNeutrinoFamily{H}
	NeutrinoFamilyMajorana(mass)
	NeutrinoFamilyMajorana(m₁, m₂, m₃, hierarchy)
	NeutrinoFamilyMajorana(massLightest, (Δm²₂₁, Δm²₃₂), hierarchy)

Majorana neutrinos are their own antiparticles: the PDG codes of ``\\nu`` and ``\\bar{\\nu}`` denote the same particle, and their sign only labels how it was produced.

$(_docStrNeutrinoNature)
"""
struct NeutrinoFamilyMajorana{T <: MassLike, H <: AbstractNeutrinoMassHierarchy} <: AbstractNeutrinoFamily{H}
	masses::NTuple{3, T}
end

NeutrinoFamilyMajorana(mass::MassLike) = NeutrinoFamilyMajorana(mass, mass, mass, NeutrinoMassHierarchyDegenerate())

NeutrinoFamilyMajorana(m₁::MassLike, m₂::MassLike, m₃::MassLike, hierarchy::AbstractNeutrinoMassHierarchy = NeutrinoMassHierarchyUnspecified()) = begin
	masses = _buildNeutrinoMasses(hierarchy, m₁, m₂, m₃)
	return NeutrinoFamilyMajorana{eltype(masses), typeof(hierarchy)}(masses)
end

NeutrinoFamilyMajorana(massLightest::MassLike, Δm²::NTuple{2, SquaredEnergyLike}, hierarchy::Union{NeutrinoMassHierarchyNormal, NeutrinoMassHierarchyInverted}) = begin
	masses = _computeNeutrinoMasses(hierarchy, massLightest, Δm²...)
	return NeutrinoFamilyMajorana(masses..., hierarchy)
end



###################################################################################################
#                                     properties of neutrinos                                     #
###################################################################################################


@doc """
	getNeutrinoRestEnergy(U, nature, id)
	getNeutrinoRestEnergy(nature, id)

Rest energy of a neutrino or antineutrino of a given nature.
New natures add a method to the first form; [`getRestEnergy`](@ref) and [`getMass`](@ref) use it.

# Input
- `U` [`AbstractUnitSystem`]: the unit system of the output, `UnitSys` (`Unitful` quantities) or `ɄnitSys` (S.I. values) (default `UnitSys`)
- `nature` [`AbstractNeutrinoFamily`]: nature of the neutrino
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Unitful.Energy`: the rest energy in J, if `U` is `UnitSys`
- `Real`: the rest energy in J, if `U` is `ɄnitSys`

# Exceptions
- `ArgumentError` if the particle is not a neutrino of one of the three known flavours
- `ErrorNeutrinoNatureUnspecified` if the nature is [`NeutrinoFamilyUnspecified`](@ref)
"""
@inline getNeutrinoRestEnergy(::AbstractUnitSystem, ::NeutrinoFamilyUnspecified, id::ParticleType) = begin
	getNeutrinoFlavour(id)
	throw(ErrorNeutrinoNatureUnspecified(getPDGCode(id), :restEnergy))
end

@inline getNeutrinoRestEnergy(U::AbstractUnitSystem, ::NeutrinoFamilyStandardModel, id::ParticleType) = begin
	getNeutrinoFlavour(id)
	return attachUnit(U, 0.0, u"J")
end

@inline getNeutrinoRestEnergy(U::AbstractUnitSystem, nature::Union{NeutrinoFamilyDirac, NeutrinoFamilyMajorana}, id::ParticleType) = begin
	return _computeNeutrinoRestEnergy(U, nature.masses[getNeutrinoFlavour(id)])
end

@inline getNeutrinoRestEnergy(nature::AbstractNeutrinoFamily, id::ParticleType) = getNeutrinoRestEnergy(UnitSys, nature, id)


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
	code ∈ (12, 14, 16) || throw(ArgumentError("The particle with PDG code $(getPDGCode(id)) is not a neutrino of one of the three known flavours."))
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
- `nature` [`AbstractNeutrinoFamily`]: nature of the neutrino

# Output
- `Tuple{Vararg{Rational{Int}}}`

# Exceptions
- `ArgumentError` if the particle is not a neutrino of one of the three known flavours
- `ErrorNeutrinoNatureUnspecified` if the nature is [`NeutrinoFamilyUnspecified`](@ref)

# Example
```julia
getNeutrinoHelicities(12, NeutrinoFamilyStandardModel()) # (-1//2,)
getNeutrinoHelicities(12, NeutrinoFamilyDirac(1e-37)) # (1//2, -1//2)
```
"""
@inline getNeutrinoHelicities(id::ParticleType, ::NeutrinoFamilyUnspecified) = begin
	getNeutrinoFlavour(id)
	throw(ErrorNeutrinoNatureUnspecified(getPDGCode(id), :helicity))
end

@inline getNeutrinoHelicities(id::ParticleType, ::NeutrinoFamilyStandardModel) = begin
	getNeutrinoFlavour(id)
	return (getPDGCode(id) > 0 ? -1 // 2 : 1 // 2, )
end

@inline getNeutrinoHelicities(id::ParticleType, ::Union{NeutrinoFamilyDirac, NeutrinoFamilyMajorana}) = begin
	getNeutrinoFlavour(id)
	return (1 // 2, -1 // 2)
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	_isNeutrinoSelfConjugate(id, nature)

Whether a neutrino of a given nature is its own antiparticle (see [`isSelfConjugate`](@ref)).
"""
@inline _isNeutrinoSelfConjugate(id::ParticleType, ::NeutrinoFamilyUnspecified) = begin
	getNeutrinoFlavour(id)
	throw(ErrorNeutrinoNatureUnspecified(getPDGCode(id), :selfConjugacy))
end

@inline _isNeutrinoSelfConjugate(id::ParticleType, ::Union{NeutrinoFamilyStandardModel, NeutrinoFamilyDirac}) = begin
	getNeutrinoFlavour(id)
	return false
end

@inline _isNeutrinoSelfConjugate(id::ParticleType, ::NeutrinoFamilyMajorana) = begin
	getNeutrinoFlavour(id)
	return true
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getNeutrinoMassHierarchy(nature)

Hierarchy of the masses of a family of neutrinos, its type parameter `H` (see [`AbstractNeutrinoMassHierarchy`](@ref)).
It is known at compile time: it is the hierarchy given to the constructor of the family, and it is not inferred from the masses.

# Input
- `nature` [`AbstractNeutrinoFamily`]: nature of the neutrinos

# Output
- `AbstractNeutrinoMassHierarchy`: the hierarchy

# Example
```julia
getNeutrinoMassHierarchy(NeutrinoFamilyDirac(0.01u"eV", 0.02u"eV", 0.05u"eV", NeutrinoMassHierarchyNormal())) # NeutrinoMassHierarchyNormal()
getNeutrinoMassHierarchy(NeutrinoFamilyDirac(0.05u"eV")) # NeutrinoMassHierarchyDegenerate()
```
"""
@inline getNeutrinoMassHierarchy(::AbstractNeutrinoFamily{H}) where {H} = H()



###################################################################################################
#                                             helpers                                             #
###################################################################################################

@doc """
	_buildNeutrinoMasses(hierarchy, m₁, m₂, m₃)

Masses of the three neutrinos (see [`MassLike`](@ref)), promoted to a common floating-point type.
`Unitful` masses and energies have no common type, so if they are combined, the result is the three rest energies, in J.
Throw an `ArgumentError` if plain numbers and `Unitful` quantities are mixed, or if the masses do not follow the hierarchy (see [`_isMassHierarchyConsistent`](@ref)).
"""
function _buildNeutrinoMasses(hierarchy::AbstractNeutrinoMassHierarchy, m₁::MassLike, m₂::MassLike, m₃::MassLike)
	# rejects arguments in different unit systems
	getUnitSystem(m₁, m₂, m₃)
	masses = map(float, (m₁, m₂, m₃))
	restEnergies = map(mass -> _computeNeutrinoRestEnergy(ɄnitSys, mass), masses)
	if ! _isMassHierarchyConsistent(hierarchy, restEnergies...)
		throw(ArgumentError("The rest energies of massive neutrinos must be positive, finite, and consistent with $hierarchy, but the masses are $masses; only the lightest one of the normal and inverted hierarchies can be zero."))
	end

	haveSameDimensions = dimension(m₁) == dimension(m₂) == dimension(m₃)
	return haveSameDimensions ? promote(masses...) : promote((restEnergies .* u"J")...)
end


@doc """
	_isMassHierarchyConsistent(hierarchy, E₁, E₂, E₃)

Whether the rest energies of the three neutrinos, as plain numbers, are finite and follow the hierarchy.
Only the lightest one of the normal and inverted hierarchies can be zero; any other hierarchy imposes no order.
"""
@inline _isMassHierarchyConsistent(::AbstractNeutrinoMassHierarchy, E₁, E₂, E₃) = all(E -> 0 < E < Inf, (E₁, E₂, E₃))
@inline _isMassHierarchyConsistent(::NeutrinoMassHierarchyDegenerate, E₁, E₂, E₃) = 0 < E₁ == E₂ == E₃ < Inf
@inline _isMassHierarchyConsistent(::NeutrinoMassHierarchyNormal, E₁, E₂, E₃) = 0 ≤ E₁ < E₂ < E₃ < Inf
@inline _isMassHierarchyConsistent(::NeutrinoMassHierarchyInverted, E₁, E₂, E₃) = 0 ≤ E₃ < E₁ < E₂ < Inf


@doc """
	_computeNeutrinoMasses(hierarchy, massLightest, Δm²₂₁, Δm²₃₂)

Masses `(m₁, m₂, m₃)`, in the units of the lightest one, from the differences of squared masses, given as squared energies (see [`SquaredEnergyLike`](@ref)).
Throw an `ArgumentError` if plain numbers and `Unitful` quantities are mixed, or if the signs of the differences are not those of the hierarchy; the masses are checked by [`_buildNeutrinoMasses`](@ref).
"""
function _computeNeutrinoMasses(::NeutrinoMassHierarchyNormal, m₁::MassLike, Δm²₂₁::SquaredEnergyLike, Δm²₃₂::SquaredEnergyLike)
	U = getUnitSystem(m₁, Δm²₂₁, Δm²₃₂)
	if Δm²₂₁ ≤ zero(Δm²₂₁) || Δm²₃₂ ≤ zero(Δm²₃₂)
		throw(ArgumentError("The normal hierarchy requires Δm²₂₁ > 0 and Δm²₃₂ > 0, but Δm²₂₁ = $Δm²₂₁ and Δm²₃₂ = $Δm²₃₂ were given."))
	end
	m₂ = _computeHeavierMass(U, m₁, Δm²₂₁)
	m₃ = _computeHeavierMass(U, m₁, Δm²₂₁ + Δm²₃₂)
	return (m₁, m₂, m₃)
end

function _computeNeutrinoMasses(::NeutrinoMassHierarchyInverted, m₃::MassLike, Δm²₂₁::SquaredEnergyLike, Δm²₃₂::SquaredEnergyLike)
	U = getUnitSystem(m₃, Δm²₂₁, Δm²₃₂)
	if zero(Δm²₂₁) ≥ Δm²₂₁ || Δm²₂₁ ≥ - Δm²₃₂
		throw(ArgumentError("The inverted hierarchy requires 0 < Δm²₂₁ < -Δm²₃₂, but Δm²₂₁ = $Δm²₂₁ and Δm²₃₂ = $Δm²₃₂ were given."))
	end
	m₁ = _computeHeavierMass(U, m₃, - Δm²₃₂ - Δm²₂₁)
	m₂ = _computeHeavierMass(U, m₃, - Δm²₃₂)
	return (m₁, m₂, m₃)
end


@doc """
	_computeHeavierMass(U, mass, Δm²)

Mass `√(m² + Δm²)`, in the units of `mass`, where `Δm²` is a squared energy.
The mass is not squared, because `m²` can underflow (e.g., in `Float32`, in kg²).
"""
@inline _computeHeavierMass(U::AbstractUnitSystem, mass::MaybeUnitful{Unitful.Mass}, Δm²) = hypot(mass, uconvert(unit(mass), sqrt(Δm²) / U.c²))
@inline _computeHeavierMass(::AbstractUnitSystem, restEnergy::Unitful.Energy, Δm²) = hypot(restEnergy, uconvert(unit(restEnergy), sqrt(Δm²)))


@doc """
	_computeNeutrinoRestEnergy(U, mass)

Rest energy `m c²`, in J and in the unit system `U`, of a mass (in kg, if it is a plain number); a `Unitful` energy is already a rest energy, and is only converted.
"""
@inline _computeNeutrinoRestEnergy(U::AbstractUnitSystem, mass::Real) = _computeNeutrinoRestEnergy(U, attachUnit(UnitSys, mass, u"kg"))
@inline _computeNeutrinoRestEnergy(U::AbstractUnitSystem, mass::Unitful.Mass) = unitifyQuantity(U, unitifyQuantity(U, mass, u"kg") * U.c², u"J")
@inline _computeNeutrinoRestEnergy(U::AbstractUnitSystem, restEnergy::Unitful.Energy) = unitifyQuantity(U, restEnergy, u"J")




# ----------------------------------------------------------------------------------------------- #
