export
	getNucleusId,
	getNucleusA,
	getNucleusZ,
	getNucleusN,
	getNucleusAZ

public
	chemicalElementSymbols,
	createNucleusString,
	getNucleusMass,
	getNucleusName,
	doesElementExist




###################################################################################################
#                                      general definitions                                        #
###################################################################################################

@doc """
	chemicalElementSymbols

Symbols of the chemical elements, indexed by their atomic number `Z` (from H, `Z = 1`, to Og, `Z = 118`).
They are used to write the names of nuclei (see [`getParticleName`](@ref)).
"""
const chemicalElementSymbols = ("H", "He", "Li", "Be", "B", "C", "N", "O", "F", "Ne", "Na", "Mg", "Al", "Si", "P", "S", "Cl", "Ar", "K", "Ca", "Sc", "Ti", "V", "Cr", "Mn", "Fe", "Co", "Ni", "Cu", "Zn", "Ga", "Ge", "As", "Se", "Br", "Kr", "Rb", "Sr", "Y", "Zr", "Nb", "Mo", "Tc", "Ru", "Rh", "Pd", "Ag", "Cd", "In", "Sn", "Sb", "Te", "I", "Xe", "Cs", "Ba", "La", "Ce", "Pr", "Nd", "Pm", "Sm", "Eu", "Gd", "Tb", "Dy", "Ho", "Er", "Tm", "Yb", "Lu", "Hf", "Ta", "W", "Re", "Os", "Ir", "Pt", "Au", "Hg", "Tl", "Pb", "Bi", "Po", "At", "Rn", "Fr", "Ra", "Ac", "Th", "Pa", "U", "Np", "Pu", "Am", "Cm", "Bk", "Cf", "Es", "Fm", "Md", "No", "Lr", "Rf", "Db", "Sg", "Bh", "Hs", "Mt", "Ds", "Rg", "Cn", "Nh", "Fl", "Mc", "Lv", "Ts", "Og")



###################################################################################################
#                                    function definitions                                         #
###################################################################################################




# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getNucleusName(id)

TeX name of the nucleus with PDG code `id` (see [`getParticleName`](@ref)).
The (anti)neutron, which has no chemical element, takes the catalogue name of its baryon-style code (±2112), read directly from the catalogue since [`getParticleName`](@ref) would lead back here.
A system of `A > 1` neutrons is named `^{A}_{0}\\text{n}`.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle` of the nucleus

# Output
- `String`: TeX name, as `^{A}_{Z}\\text{X}` (overlined symbol for antinuclei)

# Exceptions
- `ArgumentError` if `id` is not a nucleus, if it is a hypernucleus, or if its atomic number exceeds that of the heaviest known element (118)
"""
function getNucleusName(id::ParticleType)
	_checkIsNucleus(id)
	_checkIsHypernucleus(id)

	A = getNucleusA(id)
	Z = abs(getNucleusZ(id))
	if A == 1 && iszero(Z)
		return _getCatalogueParticle(sign(getPDGCode(id)) * 2112).latex
	end

	iszero(Z) || doesElementExist(id) || throw(ArgumentError("There is no known chemical element with atomic number $Z (PDG code $(getPDGCode(id)))."))
	symbol = iszero(Z) ? "n" : chemicalElementSymbols[Z]
	element = getPDGCode(id) > 0 ? "\\text{$symbol}" : "\\overline{\\text{$symbol}}"

	return createNucleusString(A, Z, element)
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getNucleusId(A, Z)

Get the PDG code `10LZZZAAAI` of the (ordinary, ground-state) nucleus with mass number `A` and atomic number `Z`, i.e., `1000000000 + 10000 Z + 10 A`.

# Exceptions
- `ArgumentError` unless `1 ≤ A < 1000` and `0 ≤ Z ≤ A`
"""
@inline getNucleusId(A::Integer, Z::Integer) = begin
	(1 ≤ A < 1000 && 0 ≤ Z ≤ A) || throw(ArgumentError("There is no nucleus with mass number A = $A and atomic number Z = $Z: it requires 1 ≤ A < 1000 and 0 ≤ Z ≤ A."))
	return 1000000000 + Z * 10000 + A * 10
end


@doc """
	getNucleusA(id)

Get the mass number (A) of a given nucleus, i.e., its number of baryons (nucleons and, for hypernuclei, hyperons).

# Exceptions
- `ArgumentError` if `id` is not a nucleus (see [`isNucleus`](@ref))
"""
@inline getNucleusA(id::ParticleType) = first(getNucleusAZ(id))


@doc """
	getNucleusZ(id)

Get the atomic number (Z) of a given nucleus.
Following `Corpuscles.jl`, it is negative for antinuclei (it is the charge number); use `abs` for the number of (anti)protons.

# Exceptions
- `ArgumentError` if `id` is not a nucleus (see [`isNucleus`](@ref))
"""
@inline getNucleusZ(id::ParticleType) = last(getNucleusAZ(id))


@doc """
	getNucleusN(id)

Get the number of neutrons (N) of a given nucleus, `N = A - |Z| - L`.
Here `L` is the number of strange quarks in the PDG code `±10LZZZAAAI`, which is the number of Λ hyperons in the numbering scheme of the PDG; it is zero for ordinary nuclei.

# Exceptions
- `ArgumentError` if `id` is not a nucleus (see [`isNucleus`](@ref)), or if its code has more protons and Λ hyperons than baryons
"""
@inline getNucleusN(id::ParticleType) = begin
	A, Z = getNucleusAZ(id)
	L = _getNucleusL(getPDGCode(id))
	N = A - abs(Z) - L
	N ≥ 0 || throw(ArgumentError("The PDG code $(getPDGCode(id)) is not that of a nucleus made of protons, neutrons, and Λ hyperons: its mass number A = $A is smaller than |Z| + L = $(abs(Z) + L)."))
	return N
end


@doc """
	getNucleusAZ(id)

Get the mass number (A) and atomic number (Z) of a given nucleus (Z negative for antinuclei, see [`getNucleusZ`](@ref)).

# Exceptions
- `ArgumentError` if `id` is not a nucleus (see [`isNucleus`](@ref))
"""
@inline getNucleusAZ(id::ParticleType) = begin
	_checkIsNucleus(id)
	return _getNucleusAZ(getPDGCode(id))
end



# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getNucleusMass(id)
	getNucleusMass(U, id)

Mass of the nucleus with PDG code `id`, approximated by the masses of its free nucleons (see [`getMass`](@ref)).
The mass is approximated as `Z * mₚ + (A - Z) * mₙ`, where `mₚ` and `mₙ` are the masses of the free proton and neutron in the catalogue of `Corpuscles.jl` (see [`getCorpuscleMass`](@ref)), and `A` and `Z` are the mass number and atomic number of the nucleus.
Antinuclei have the same mass as the corresponding nuclei.
The unit system is either [`ɄnitSys`](@ref) (plain S.I. values) or [`UnitSys`](@ref) (`Unitful` quantities).

# Input
- `U` [`AbstractUnitSystem`]: Unit system, either `ɄnitSys` or `UnitSys` (default `UnitSys`)
- `id` [`ParticleType`]: PDG code of the nucleus

# Output
- `Unitful.Mass`: the mass in kg, if `U` is `UnitSys`
- `Float64`: the mass in kg, if `U` is `ɄnitSys`

# Exceptions
- `ArgumentError` if `id` is not a nucleus, or if it is a hypernucleus
"""
function getNucleusMass(U::AbstractUnitSystem, id::ParticleType)
	@inline
	_checkIsNucleus(id)
	_checkIsHypernucleus(id)
	return _getNucleusMass(U, id)
end

@inline getNucleusMass(id::ParticleType) = getNucleusMass(UnitSys, id)


@doc """
	_getNucleusMass(U, id)

Kernel of [`getNucleusMass`](@ref), without the checks.
`abs(Z)` is used since `Z` is negative for antinuclei.
"""
@inline _getNucleusMass(U::AbstractUnitSystem, id::ParticleType) = begin
	A, Z = _getNucleusAZ(getPDGCode(id))
	return abs(Z) * getCorpuscleMass(U, 2212) + (A - abs(Z)) * getCorpuscleMass(U, 2112)
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	doesElementExist(id)

Check if the chemical element of a nucleus with PDG code `id` exists in the `chemicalElementSymbols` array (see [`getParticleName`](@ref)).

# Input
- `id` [`ParticleType`]: PDG code of the nucleus

# Output
- `Bool`: `true` if the chemical element exists, `false` otherwise

# Exceptions
- `ArgumentError` if `id` is not a nucleus (see [`isNucleus`](@ref))
"""
@inline doesElementExist(id::ParticleType) = begin
	Z = abs(getNucleusZ(id))
	if ! iszero(Z) && Z ≤ length(chemicalElementSymbols)
		return true
	end
	return false
end



###################################################################################################
#                                          helpers                                                #
###################################################################################################

@doc """
	_checkIsNucleus(id)

Throw an `ArgumentError` if `id` is not a nucleus (see [`isNucleus`](@ref)).
"""
@inline _checkIsNucleus(id::ParticleType) = begin
	isNucleus(id) || throw(ArgumentError("The particle with PDG code $(getPDGCode(id)) is not a nucleus."))
	return nothing
end


@doc """
	_checkIsHypernucleus(id)

Throw an `ArgumentError` if `id` is a hypernucleus (see [`isHypernucleus`](@ref)), which is not supported.
"""
@inline _checkIsHypernucleus(id::ParticleType) = begin
	isHypernucleus(id) && throw(ArgumentError("Hypernuclei are not supported, but the PDG code $(getPDGCode(id)) is a hypernucleus."))
	return nothing
end


@doc """
	_getNucleusAZ(code)

Mass number `A` and atomic number `Z` (negative for antinuclei) of the nucleus with PDG code `code`, as a `Tuple{Int, Int}`.
They have the values of `Corpuscles.A` and `Corpuscles.Z`, but are computed from the digits of the code `±10LZZZAAAI` without building a `PDGID` (whose constructor allocates), and are always of type `Int`.
The (anti)proton and the (anti)neutron with their baryon-style codes (±2212 and ±2112) are included.
The code must be that of a nucleus (see [`isNucleus`](@ref)); this is not checked.
"""
@inline _getNucleusAZ(code::Integer) = begin
	codeAbsolute = abs(Int(code))
	codeAbsolute == 2212 && return (1, Int(sign(code)))
	codeAbsolute == 2112 && return (1, 0)
	return ((codeAbsolute ÷ 10) % 1000, ((codeAbsolute ÷ 10_000) % 1000) * Int(sign(code)))
end


@doc """
	_getNucleusL(code)

Number `L` of strange quarks of the nucleus with PDG code `code`, i.e., the digit `L` of `±10LZZZAAAI`.
The code must be that of a nucleus (see [`isNucleus`](@ref)); this is not checked.
"""
@inline _getNucleusL(code::Integer) = (abs(Int(code)) ÷ 10_000_000) % 10


@doc """
	createNucleusString(A, Z, element)

TeX string `^{A}_{Z}element` of a nucleus with mass number `A`, atomic number `Z`, and TeX element symbol `element` (see [`getNucleusName`](@ref)).
"""
@inline createNucleusString(A::Integer, Z::Integer, element::AbstractString) = "^{$A}_{$Z}$element"


# ----------------------------------------------------------------------------------------------- #
