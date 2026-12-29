export
	isSpeciesKnown,
	getBaryonNumber,
	getLeptonNumber,
	getElectronNumber,
	getMuonNumber,
	getTauNumber


###################################################################################################
#                                    additive quantum numbers                                     #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getBaryonNumber(id)

Baryon number of a particle: 1/3 for quarks, 1 for baryons, the mass number `A` for nuclei (including hypernuclei), the opposite for their antiparticles, and 0 for the other particles of [`isSpeciesKnown`](@ref).
It is a dimensionless, exact rational number.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Rational{Int}`

# Exceptions
- `ErrorParticlePropertyUnknown` if the baryon number cannot be determined from the PDG code (see [`isSpeciesKnown`](@ref))

# Example
```julia
getBaryonNumber(-2) # -1//3
getBaryonNumber(1000020040) # 4//1
```
"""
function getBaryonNumber(id::ParticleType)
	_checkIsSpeciesKnown(id, :baryonNumber)
	code = getPDGCode(id)

	if isNucleus(id)
		return sign(code) * first(_getNucleusAZ(code)) // 1
	end
	if abs(code) ≤ 6
		return sign(code) // 3
	end

	return (isBaryon(id) ? sign(code) : 0) // 1
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getLeptonNumber(id)

Total lepton number of a particle: 1 for leptons, -1 for antileptons, and 0 for the other particles of [`isSpeciesKnown`](@ref).
It is the sum of the numbers of the three flavours, [`getElectronNumber`](@ref), [`getMuonNumber`](@ref), and [`getTauNumber`](@ref).

These are the conventional numbers given by the sign of the PDG code.
They do not imply that a theory conserves them, and for neutrinos they do not depend on their nature.
In particular, Majorana neutrinos have no definite lepton number: for them, the sign is only a label of how they were produced (see [`NeutrinoFamilyMajorana`](@ref)).

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Int`

# Exceptions
- `ErrorParticlePropertyUnknown` if the lepton number cannot be determined from the PDG code (see [`isSpeciesKnown`](@ref))

# Example
```julia
getLeptonNumber(-13) # -1
getMuonNumber(-13) # -1
getElectronNumber(-13) # 0
```
"""
function getLeptonNumber(id::ParticleType)
	return getElectronNumber(id) + getMuonNumber(id) + getTauNumber(id)
end


@doc """
	getElectronNumber(id)

Lepton number of the electron flavour (PDG codes ±11 and ±12); [`getLeptonNumber`](@ref) describes the input, the output, and the exceptions.
"""
function getElectronNumber(id::ParticleType)
	return getLeptonFlavourNumber(id, 1)
end


@doc """
	getMuonNumber(id)

Lepton number of the muon flavour (PDG codes ±13 and ±14); [`getLeptonNumber`](@ref) describes the input, the output, and the exceptions.
"""
function getMuonNumber(id::ParticleType)
	return getLeptonFlavourNumber(id, 2)
end


@doc """
	getTauNumber(id)

Lepton number of the tau flavour (PDG codes ±15 and ±16); [`getLeptonNumber`](@ref) describes the input, the output, and the exceptions.
"""
function getTauNumber(id::ParticleType)
	return getLeptonFlavourNumber(id, 3)
end


@doc """
	getLeptonFlavourNumber(id, flavour)

Lepton number of a particle for a flavour: 1, 2, or 3 for the electron, muon, and tau flavours (see [`getLeptonNumber`](@ref)).
"""
@inline getLeptonFlavourNumber(id::ParticleType, flavour::Int) = begin
	_checkIsSpeciesKnown(id, :leptonNumber)
	code = getPDGCode(id)
	return abs(code) ∈ (9 + 2 * flavour, 10 + 2 * flavour) ? sign(code) : 0
end


# ----------------------------------------------------------------------------------------------- #
