export
	getPDGCode,
	getParticleName,
	getMass,
	getRestEnergy,
	getCharge,
	getChargeNumber,
	getSpin,
	getSpinNumber

public
	getCorpuscleMass,
	getCorpuscleName


###################################################################################################
#                                         identification                                          #
###################################################################################################

@doc """
	getParticleName(id)

Name of a particle in TeX format (math mode, without delimiters).
For nuclei (see [`isNucleus`](@ref)), the format is `^{A}_{Z}\\text{X}`, where `X` is the symbol of the chemical element (e.g., `^{4}_{2}\\text{He}`); for antinuclei, the symbol is overlined (`^{4}_{2}\\overline{\\text{He}}`).
Following `Corpuscles.jl`, this includes the proton with its baryon-style code (`getParticleName(2212) == "^{1}_{1}\\text{H}"`); the (anti)neutron, which has no chemical element, keeps its catalogue name, and a system of `A > 1` neutrons is named `^{A}_{0}\\text{n}`.
The isomer level of a nucleus is not represented.
For other particles, the TeX name in the catalogue of `Corpuscles.jl` is returned.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `String`: TeX representation of the name of the particle

# Exceptions
- `ErrorParticleNotInCatalogue` if the particle is not a nucleus and not in the catalogue of `Corpuscles.jl`
- `ArgumentError` if it is a hypernucleus, or if its atomic number exceeds that of the heaviest known element (118)
"""
@inline getParticleName(id::ParticleType) = isNucleus(id) ? getNucleusName(id) : getCorpuscleName(id)



###################################################################################################
#                                              mass                                               #
###################################################################################################

@doc """
	getMass(U, id)
	getMass(id)
	getMass(U, id, nature)
	getMass(id, nature)

Rest mass of a particle.
Particles and antiparticles have the same mass.

Every mass comes from the catalogue of `Corpuscles.jl` (PDG values, see [`getCorpuscleMass`](@ref)); nuclei are built from the masses of the proton and the neutron in that catalogue (see [`getNucleusMass`](@ref)).
Particles whose mass is not tabulated there (e.g., the neutrinos, for which `Corpuscles.jl` stores a placeholder) raise an [`ErrorParticlePropertyUnknown`](@ref), and those absent from it (e.g., the graviton) an [`ErrorParticleNotInCatalogue`](@ref).
With a `nature`, the masses of the neutrinos come from it instead (see [`AbstractNeutrinoFamily`](@ref)), as their rest energies divided by c².

The masses of the quarks are not kinematic rest masses, since quarks are confined: they are running masses in the MS-bar scheme (at μ = 2 GeV for u, d, and s, and at μ = m̄ for c and b), except for the top quark, whose mass comes from direct measurements.

The mass of a nucleus with mass number A and atomic number Z is approximated by that of its free nucleons, `Z mₚ + (A - Z) mₙ`.
This neglects the binding energy, so it overestimates the mass by up to about 1% (e.g., by 0.9% for ⁵⁶Fe), and it neglects the excitation energy of isomers.

# Input
- `U` [`AbstractUnitSystem`]: the unit system of the output, `UnitSys` (`Unitful` quantities) or `ɄnitSys` (S.I. values) (default `UnitSys`)
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`
- `nature` [`AbstractNeutrinoFamily`]: nature of the neutrinos; it has no effect on other particles

# Output
- `Unitful.Mass`: the mass in kg, if `U` is `UnitSys`
- `Float64`: the mass in kg, if `U` is `ɄnitSys` (for a neutrino with a `nature`, the type of its masses promoted with `Float64`)

# Exceptions
- `ErrorParticleNotInCatalogue` if the particle is not in the catalogue of `Corpuscles.jl`
- `ErrorParticlePropertyUnknown` if its mass is not tabulated there (e.g., for the neutrinos and some resonances)
- `ArgumentError` if it is a hypernucleus
- for neutrinos with a `nature`, those of [`getNeutrinoRestEnergy`](@ref)

# Example
```julia
getMass(11) # 9.1093837139e-31 kg
getMass(ɄnitSys, -2212) # 1.67262192595e-27
getMass(ɄnitSys, 1000020040) # 6.69509885302e-27 (⁴He, without binding energy)
getMass(12, NeutrinoFamilyStandardModel()) # 0.0 kg
```
"""
@inline getMass(U::AbstractUnitSystem, id::ParticleType) = isNucleus(id) ? getNucleusMass(U, id) : getCorpuscleMass(U, id)
@inline getMass(id::ParticleType) = getMass(UnitSys, id)
@inline getMass(U::AbstractUnitSystem, id::ParticleType, nature::AbstractNeutrinoFamily) = isNeutrino(id) ? unitifyQuantity(U, getNeutrinoRestEnergy(U, nature, id) / U.c², u"kg") : getMass(U, id)
@inline getMass(id::ParticleType, nature::AbstractNeutrinoFamily) = getMass(UnitSys, id, nature)



# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getCorpuscleMass(U, id)
	getCorpuscleMass(id)

Mass of a particle, as tabulated in the catalogue of `Corpuscles.jl`.
This is what [`getMass`](@ref) returns for every particle other than a nucleus.
The catalogue is queried with `abs(id)`, since particles and antiparticles have the same mass (the catalogue has no negative codes for self-conjugate particles, e.g., -22).
The masses of the catalogue are converted to kg once, when the package is precompiled, and then looked up by code; after `Corpuscles.use_catalog_file`, they are read from the new catalogue at every call instead, which is slower.

# Input
- `U` [`AbstractUnitSystem`]: the unit system of the output, `UnitSys` (`Unitful` quantities) or `ɄnitSys` (S.I. values) (default `UnitSys`)
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Unitful.Mass`: the mass in kg, if `U` is `UnitSys`
- `Float64`: the mass in kg, if `U` is `ɄnitSys`

# Exceptions
- `ErrorParticleNotInCatalogue` if the particle is not in the catalogue
- `ErrorParticlePropertyUnknown` if its mass is not tabulated (`Corpuscles.jl` stores the placeholder `-1`, e.g., for the neutrinos)
"""
@inline getCorpuscleMass(U::AbstractUnitSystem, id::ParticleType) = begin
	m = _getCatalogueMass(abs(getPDGCode(id))) * u"kg"

	if m < zero(m)
		throw(ErrorParticlePropertyUnknown(getPDGCode(id), :mass))
	end
	
	return unitifyQuantity(U, m, u"kg")
end

@inline getCorpuscleMass(id::ParticleType) = getCorpuscleMass(UnitSys, id)



###################################################################################################
#                                             energy                                              #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getRestEnergy(U, id)
	getRestEnergy(id)
	getRestEnergy(U, id, nature)
	getRestEnergy(id, nature)

Rest energy of a particle, `E₀ = m c²`, where `m` is its rest mass (see [`getMass`](@ref), which describes the sources and approximations) and `c` the speed of light in vacuum.
With a `nature`, the rest energies of the neutrinos come from it instead (see [`getNeutrinoRestEnergy`](@ref)).

# Input
- `U` [`AbstractUnitSystem`]: the unit system of the output, `UnitSys` (`Unitful` quantities) or `ɄnitSys` (S.I. values) (default `UnitSys`)
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`
- `nature` [`AbstractNeutrinoFamily`]: nature of the neutrinos; it has no effect on other particles

# Output
- `Unitful.Energy`: the rest energy in J, if `U` is `UnitSys`
- `Float64`: the rest energy in J, if `U` is `ɄnitSys` (for a neutrino with a `nature`, a `Real` that follows the type of its masses)

# Exceptions
- the same as [`getMass`](@ref)

# Example
```julia
getRestEnergy(11) # 8.18710578796845e-14 J
uconvert(u"MeV", getRestEnergy(11)) # 0.510998950691753 MeV
```
"""
@inline getRestEnergy(U::AbstractUnitSystem, id::ParticleType) = unitifyQuantity(U, getMass(U, id) * U.c², u"J")
@inline getRestEnergy(id::ParticleType) = getRestEnergy(UnitSys, id)
@inline getRestEnergy(U::AbstractUnitSystem, id::ParticleType, nature::AbstractNeutrinoFamily) = isNeutrino(id) ? getNeutrinoRestEnergy(U, nature, id) : getRestEnergy(U, id)
@inline getRestEnergy(id::ParticleType, nature::AbstractNeutrinoFamily) = getRestEnergy(UnitSys, id, nature)


###################################################################################################
#                                             charge                                              #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getCharge(U, id)
	getCharge(id)

Electric charge of a particle, `q = z e`, where `z` is its charge number (see [`getChargeNumber`](@ref)) and `e` the elementary charge.
The charge is given in coulombs, in both unit systems (S.I. units, not Gaussian units).

# Input
- `U` [`AbstractUnitSystem`]: the unit system of the output, `UnitSys` (`Unitful` quantities) or `ɄnitSys` (S.I. values) (default `UnitSys`)
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Unitful.Charge`: the charge in C, if `U` is `UnitSys`
- `Float64`: the charge in C, if `U` is `ɄnitSys`

# Exceptions
- `ErrorParticlePropertyUnknown` if the charge cannot be determined from the PDG code (see [`getChargeNumber`](@ref))

# Example
```julia
getCharge(11) # -1.602176634e-19 C
getCharge(ɄnitSys, 1) # -5.340588779999999e-20 (down quark, -e/3)
```
"""
@inline getCharge(U::AbstractUnitSystem, id::ParticleType) = unitifyQuantity(U, getChargeNumber(id) * U.e, u"C")
@inline getCharge(id::ParticleType) = getCharge(UnitSys, id)


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getChargeNumber(id)

Charge number of a particle, `z = q / e`, i.e., its electric charge in units of the elementary charge `e` (e.g., -1 for electrons, +1 for positrons, -1/3 for down quarks, and Z for nuclei).
It is a dimensionless, exact rational number, determined from the PDG code by `Corpuscles.jl`, with two exceptions.
For the R-mesons of a squark q̃ and an antiquark q̄ (codes `±n000q̃qnJ`, with `n` equal to 1 or 2), it is `Q(q̃) - Q(q)`, the sign of the code being that of the squark (`Corpuscles.jl` gets the sign wrong for a down-type squark with an up-type antiquark).
The charges of the generic dark-matter states, ±52 to ±60, are unknown, while code 51, the axion-like particle (see [`isALP`](@ref)), is neutral.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Rational{Int}`

# Exceptions
- `ErrorParticlePropertyUnknown` if the charge cannot be determined from the PDG code, as for the generic dark-matter states (±52 to ±60)

# Example
```julia
getChargeNumber(-11) # 1//1
getChargeNumber(2) # 2//3
getChargeNumber(1000260560) # 26//1
getChargeNumber(1000522) # -1//1 (R-meson of a sbottom and an up antiquark)
```
"""
@inline getChargeNumber(id::ParticleType) = begin
	threeCharge = _getThreeCharge(getPDGCode(id))
	if isnothing(threeCharge)
		throw(ErrorParticlePropertyUnknown(getPDGCode(id), :charge))
	end
	return Int(threeCharge) // 3
end

@inline getChargeNumber(::AbstractUnitSystem, id::ParticleType) = getChargeNumber(id)


@doc """
	_getThreeCharge(code)

Three times the charge number of the particle with PDG code `code`, as an `Int`, or `nothing` if it cannot be determined from the code.
It has the value of `Corpuscles.threecharge(code)`, without its allocations, except for the generic dark-matter states ±52 to ±60 (`nothing`) and the squark–antiquark R-mesons (see [`_getSquarkMesonThreeCharge`](@ref)).
For nuclei (see [`isNucleus`](@ref)), it is `3 Z`, from the digits of the code (see [`_getNucleusAZ`](@ref)); for the codes of the catalogue of `Corpuscles.jl`, it is read from [`_catalogueThreeCharges`](@ref); any other code is passed to `Corpuscles.threecharge`.
"""
@inline _getThreeCharge(code::Integer) = begin
	if _isNucleusCode(code)
		return 3 * last(_getNucleusAZ(code))
	end

	codeAbsolute = abs(Int(code))
	# generic dark matter; code 51 is left out, since it is the axion-like particle
	52 ≤ codeAbsolute ≤ 60 && return nothing

	threeChargeSquarkMeson = _getSquarkMesonThreeCharge(codeAbsolute)
	if ! isnothing(threeChargeSquarkMeson)
		return code < 0 ? - threeChargeSquarkMeson : threeChargeSquarkMeson
	end
	
	threeCharge = get(_catalogueThreeCharges, code, nothing)
	if ! isnothing(threeCharge)
		return threeCharge
	end

	threeCharge = Corpuscles.threecharge(code)
	return isnothing(threeCharge) ? nothing : Int(threeCharge)::Int
end


@doc """
	_getSquarkMesonThreeCharge(code)

Three times the charge number of the R-meson of a squark and an antiquark with PDG code `code` (non-negative), or `nothing` if `code` is not of this kind.
These codes are `n000q̃qnJ`, with `n` equal to 1 or 2, the flavours `q̃` of the squark and `q` of the antiquark from 1 to 6, and `nJ` non-zero; the charge is `3 (Q(q̃) - Q(q))`.
"""
@inline _getSquarkMesonThreeCharge(code::Integer) = begin
	(code ÷ 1000000 ∈ (1, 2) && code % 1000000 < 1000) || return nothing
	squark = (code ÷ 100) % 10
	quark = (code ÷ 10) % 10
	(1 ≤ squark ≤ 6 && 1 ≤ quark ≤ 6 && code % 10 ≠ 0) || return nothing

	# three times the charge of a quark: 2 for up-type (even) and -1 for down-type (odd) flavours
	return (iseven(squark) ? 2 : -1) - (iseven(quark) ? 2 : -1)
end


###################################################################################################
#                                              spin                                               #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getSpin(U, id)
	getSpin(id)

Spin of a particle, `J ħ`, where `J` is its spin quantum number (see [`getSpinNumber`](@ref)) and `ħ` the reduced Planck constant.
This is the largest projection of the spin on a quantisation axis; the magnitude of the spin angular momentum is `√(J (J + 1)) ħ` instead.

# Input
- `U` [`AbstractUnitSystem`]: the unit system of the output, `UnitSys` (`Unitful` quantities) or `ɄnitSys` (S.I. values) (default `UnitSys`)
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Unitful.Quantity`: the spin in J s, if `U` is `UnitSys`
- `Float64`: the spin in J s, if `U` is `ɄnitSys`

# Exceptions
- `ErrorParticlePropertyUnknown` if the spin is unknown (see [`getSpinNumber`](@ref))

# Example
```julia
getSpin(11) # 5.272859088230782e-35 J s
getSpin(ɄnitSys, 22) # 1.0545718176461565e-34
```
"""
@inline getSpin(U::AbstractUnitSystem, id::ParticleType) = unitifyQuantity(U, getSpinNumber(id) * U.ħ, u"J * s")
@inline getSpin(id::ParticleType) = getSpin(UnitSys, id)


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getSpinNumber(id)

Spin quantum number `J` of a particle, i.e., its spin in units of the reduced Planck constant ħ (e.g., 1/2 for electrons, 1 for photons, and 0 for the Higgs boson).
For hadrons, this is the total angular momentum in the rest frame, which includes the orbital angular momentum of the constituents.
It is determined from the PDG code by `Corpuscles.jl`, complemented by the spins of the Higgs boson (0), the graviton (2), and the axion-like particle (0, see [`isALP`](@ref)).
The spins of supersymmetric particles (see [`isSupersymmetric`](@ref)) do not come from `Corpuscles.jl`, which reads their codes as those of their Standard Model partners:
0 for squarks and sleptons, 1/2 for the gluino, the neutralinos, and the charginos, and 3/2 for the gravitino.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Rational{Int}`

# Exceptions
- `ErrorParticlePropertyUnknown` if the spin is unknown; this is the case for:
	- nuclei other than the proton and the neutron, since their ground-state spins are not encoded in their PDG codes (see [`isFermion`](@ref) for their statistics);
	- R-hadrons (see [`isRHadron`](@ref)), since the last digit of their codes gives only the spin of the light quarks and gluons, not the total spin;
	- supersymmetric codes other than those of the particles listed above;
	- the reggeon (110), the pomeron (990), and the odderon (9990), which have no definite spin.
"""
function getSpinNumber(id::ParticleType)
	id0 = abs(getPDGCode(id))

	# not defined in PDG
	isALP(id0) && return 0 // 1
	isGraviton(id0) && return 2 // 1
	isHiggs(id0) && return 0 // 1

	if isSupersymmetric(id0)
		spinNumber = _getSupersymmetricSpinNumber(id0)
		isnothing(spinNumber) && throw(ErrorParticlePropertyUnknown(getPDGCode(id), :spin))
		return spinNumber
	end

	# reggeon, pomeron, and odderon: no definite spin
	id0 ∈ (110, 990, 9990) && throw(ErrorParticlePropertyUnknown(getPDGCode(id), :spin))

	spinMultiplicity = Corpuscles.jspin(id0)
	if isnothing(spinMultiplicity)
		throw(ErrorParticlePropertyUnknown(getPDGCode(id), :spin))
	end

	return (Int(spinMultiplicity) - 1) // 2
end

@inline getSpinNumber(::AbstractUnitSystem, id::ParticleType) = getSpinNumber(getPDGCode(id))


@doc """
	_getSupersymmetricSpinNumber(code)

Spin quantum number of the supersymmetric particle with PDG code `code` (non-negative), or `nothing` if it does not follow from the code.
It covers the squarks and sleptons, the gluino, the neutralinos, the charginos, and the gravitino, but not the R-hadrons.
"""
@inline _getSupersymmetricSpinNumber(code::Integer) = begin
	code ∈ (1000021, 1000022, 1000023, 1000024, 1000025, 1000035, 1000037) && return 1 // 2
	code == 1000039 && return 3 // 2

	# squarks and sleptons: n00000q and n0000ll, with n = 1 or 2
	partner = code % 1000000
	(1 ≤ partner ≤ 6 || 11 ≤ partner ≤ 16) && return 0 // 1

	return nothing
end



###################################################################################################
#                                             helpers                                             #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getCorpuscleName(id)

Get the TeX name of a particle in the catalogue of `Corpuscles.jl`, without delimiters.
The catalogue contains the (anti)proton and the (anti)neutron with their baryon-style codes (±2212 and ±2112), but not nuclei, whose names are given by [`getParticleName`](@ref).

# Exceptions
- `ErrorParticleNotInCatalogue` if the particle is not in the catalogue
"""
@inline getCorpuscleName(id::ParticleType) = _getCatalogueParticle(getPDGCode(id)).latex


@doc """
	_getCatalogueParticle(id)

The `Particle` with PDG code `id` in the catalogue of `Corpuscles.jl`.
Throw an [`ErrorParticleNotInCatalogue`](@ref) (instead of the `KeyError` of `Corpuscles.jl`) if it is not in the catalogue.
"""
function _getCatalogueParticle(id::Integer)
	return try
		Particle(id)
	catch exception
		exception isa KeyError || rethrow()
		throw(ErrorParticleNotInCatalogue(id))
	end
end


# ----------------------------------------------------------------------------------------------- #
