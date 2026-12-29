export
	isSpeciesKnown,
	isLepton,
	isQuark,
	isMeson,
	isBaryon,
	isHadron,
	isGaugeBoson,
	isFundamental,
	isPhoton,
	isElectron,
	isNeutrino,
	isProton,
	isNeutron,
	isMuon,
	isFermion,
	isBoson,
	isNucleon,
	isNucleus,
	isHypernucleus,
	isHiggs,
	isSelfConjugate,
	isCharged,
	isScalar,
	isVector,
	isTensor,
	getAntiparticle


###################################################################################################
#                                      type identification                                        #
###################################################################################################




# ----------------------------------------------------------------------------------------------- #
#
@doc """
	isSpeciesKnown(id)

Test whether the baryon and lepton numbers of a particle follow from its PDG code (see [`getBaryonNumber`](@ref) and [`getLeptonNumber`](@ref)).
This is the case for:
- the six quarks, the three charged leptons, the three neutrinos, and their antiparticles;
- mesons, baryons, and nuclei (including hypernuclei);
- gauge bosons (including the graviton, see [`isGaugeBoson`](@ref)), the Higgs boson, and axion-like particles (see [`isALP`](@ref)), for which both numbers are taken as zero, as is conventional.

Other codes are not known, because the numbers are not zero, or depend on the model: diquarks, the fourth generation, and the other particles beyond the Standard Model (see [`isBSM`](@ref)), such as leptoquarks, excited leptons, and supersymmetric particles, including R-hadrons.
The custom codes 9900000 to 9999999 are not known either, since their digits have no fixed meaning.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Bool`

# Example
```julia
isSpeciesKnown(-2212) # true
isSpeciesKnown(42) # false (leptoquark)
```
"""
function isSpeciesKnown(id::ParticleType)
	code = abs(getPDGCode(id))

	isNucleus(id) && return true
	(1 ≤ code ≤ 6 || 11 ≤ code ≤ 16) && return true
	(isGaugeBoson(id) || isHiggs(id) || isALP(id)) && return true

	# isBaryon and isMeson only read the last four digits, so they accept R-hadrons and custom codes
	first(_getModelDigits(id)) ∈ 1 : 8 && return false
	9900000 ≤ code ≤ 9999999 && return false

	return isBaryon(id) || isMeson(id)
end


@doc """
	_checkIsSpeciesKnown(id, property)

Throw an [`ErrorParticlePropertyUnknown`](@ref) if the quantum number `property` (`:baryonNumber` or `:leptonNumber`) does not follow from the PDG code of the particle (see [`isSpeciesKnown`](@ref)).
"""
@inline _checkIsSpeciesKnown(id::ParticleType, property::Symbol) = begin
	if ! isSpeciesKnown(id)
		throw(ErrorParticlePropertyUnknown(getPDGCode(id), property))
	end
	return nothing
end



# ----------------------------------------------------------------------------------------------- #
#
@doc """
	_generateIsParticleDocString(func::Symbol, particle::String; extraInfo::String = "")

Helper function to generate the docstrings of the `is<Particle>` predicates.

# Input
- `func` [`Symbol`]: name of the predicate
- `particle` [`String`]: name of the class of particles, in prose
- `extraInfo` [`String`]: further remarks, appended to the description (default `""`)

# Output
- `String`: the docstring
"""
function _generateIsParticleDocString(func::Symbol, particle::String; extraInfo::String = "")
	return """
		$(func)(id)

	Test whether a particle is a $(particle), based on its PDG code.
	$(extraInfo)

	# Input
	- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

	# Output
	- `Bool`
	"""
end


# ----------------------------------------------------------------------------------------------- #
#

@doc _generateIsParticleDocString(:isLepton, "lepton or antilepton"; extraInfo = "The sleptons, which have spin 0, are not leptons (see [`isSupersymmetric`](@ref)). Following `Corpuscles.jl`, the fourth generation and the counterparts of the leptons in other models (e.g., excited leptons) are accepted.")
@inline isLepton(id::ParticleType) = Corpuscles.islepton(getPDGCode(id)) && ! isSupersymmetric(id)

@doc _generateIsParticleDocString(:isQuark, "quark or antiquark")
@inline isQuark(id::ParticleType) = Corpuscles.isquark(getPDGCode(id))

@doc _generateIsParticleDocString(:isMeson, "meson")
@inline isMeson(id::ParticleType) = Corpuscles.ismeson(getPDGCode(id))

@doc _generateIsParticleDocString(:isBaryon, "baryon or antibaryon"; extraInfo = "Nuclei are not considered baryons, except for the proton and the neutron with their baryon-style codes (2212 and 2112).")
@inline isBaryon(id::ParticleType) = Corpuscles.isbaryon(getPDGCode(id))

@doc _generateIsParticleDocString(:isHadron, "hadron")
@inline isHadron(id::ParticleType) = Corpuscles.ishadron(getPDGCode(id))

@doc _generateIsParticleDocString(:isGaugeBoson, "gauge boson"; extraInfo = "These correspond to PDG codes 21 (gluon), 22 (photon), 23 (Z⁰), and ±24 (W±). The graviton (PDG code 39) is also included in this definition.")
@inline isGaugeBoson(id::ParticleType) = abs(getPDGCode(id)) ∈ (21, 22, 23, 24, 39)

@doc _generateIsParticleDocString(:isFundamental, "fundamental particle"; extraInfo = "(The real meaning of 'fundamental', from a philosophical perspective, is overlooked for this definition.)")
@inline isFundamental(id::ParticleType) = Corpuscles.isfundamental(getPDGCode(id))

@doc _generateIsParticleDocString(:isPhoton, "photon")
@inline isPhoton(id::ParticleType) = getPDGCode(id) == 22

@doc _generateIsParticleDocString(:isElectron, "electron or positron")
@inline isElectron(id::ParticleType) = abs(getPDGCode(id)) == 11

@doc _generateIsParticleDocString(:isNeutrino, "neutrino or antineutrino"; extraInfo = "These correspond to PDG codes ±12, ±14, and ±16. Code ±18, of the neutrino of a hypothetical fourth generation, is also accepted.")
@inline isNeutrino(id::ParticleType) = abs(getPDGCode(id)) ∈ (12, 14, 16, 18)

@doc _generateIsParticleDocString(:isProton, "proton or antiproton"; extraInfo = "Both the baryon-style (±2212) and the nuclear-style (±1000010010) codes are accepted.")
@inline isProton(id::ParticleType) = abs(getPDGCode(id)) ∈ (2212, 1000010010)

@doc _generateIsParticleDocString(:isNeutron, "neutron or antineutron"; extraInfo = "Both the baryon-style (±2112) and the nuclear-style (±1000000010) codes are accepted.")
@inline isNeutron(id::ParticleType) = abs(getPDGCode(id)) ∈ (2112, 1000000010)

@doc _generateIsParticleDocString(:isMuon, "muon or antimuon")
@inline isMuon(id::ParticleType) = abs(getPDGCode(id)) == 13

@doc _generateIsParticleDocString(:isFermion, "fermion"; extraInfo = "For nuclei, whose ground-state spin is not encoded in the PDG code, the spin-statistics connection is used: a nucleus is a fermion if its mass number is odd.")
@inline isFermion(id::ParticleType) = begin
	isNucleus(id) && return isodd(Corpuscles.A(getPDGCode(id)))
	return isodd(Int(2 * getSpinNumber(id)))
end

@doc _generateIsParticleDocString(:isBoson, "boson"; extraInfo = "This is the complement of [`isFermion`](@ref).")
@inline isBoson(id::ParticleType) = ! isFermion(id)

@doc _generateIsParticleDocString(:isNucleon, "nucleon"; extraInfo = "This checks both codes for protons and neutrons (baryon-style and nuclear-style).")
@inline isNucleon(id::ParticleType) = isProton(id) || isNeutron(id)

@doc _generateIsParticleDocString(:isNucleus, "nucleus or antinucleus"; extraInfo = "Following `Corpuscles.jl`, the proton and the neutron are nuclei, also with their baryon-style codes (2212 and 2112).")
@inline isNucleus(id::ParticleType) = _isNucleusCode(getPDGCode(id))


@doc """
	_isNucleusCode(code)

Kernel of [`isNucleus`](@ref), computed from the digits of the PDG code without building a `PDGID` (whose constructor allocates).
It is equivalent to `Corpuscles.isnucleus(code)`, except for the codes with `A = 0`, which `Corpuscles.jl` accepts: a nucleus has at least one baryon.
The codes of nuclei have ten digits, `±10LZZZAAAI`: the two leading digits are 1 and 0 (`10⁹ ≤ |code| < 1.1 × 10⁹`), and the mass number `A` cannot be zero, nor smaller than the atomic number `Z`.
Hypernuclei (`L ≠ 0`) are included, and so are the baryon-style codes of the proton and the neutron (±2212 and ±2112).
As in `Corpuscles.jl`, which stores PDG codes as `Int32`, a code outside the range of `Int32` raises an `InexactError`.
"""
@inline _isNucleusCode(code::Integer) = begin
	codeAbsolute = abs(Int(Int32(code)))
	(codeAbsolute == 2112 || codeAbsolute == 2212) && return true
	codeAbsolute ÷ 100_000_000 == 10 || return false
	return (codeAbsolute ÷ 10) % 1000 ≥ max(1, (codeAbsolute ÷ 10_000) % 1000)
end


@doc _generateIsParticleDocString(:isHypernucleus, "hypernucleus"; extraInfo = "A hypernucleus is a nucleus containing one or more strange quarks. Their masses and names are not supported by this package.")
@inline isHypernucleus(id::ParticleType) = isNucleus(id) && _getNucleusL(getPDGCode(id)) ≠ 0

@doc _generateIsParticleDocString(:isHiggs, "Higgs boson"; extraInfo = "This corresponds to PDG code 25.")
@inline isHiggs(id::ParticleType) = abs(getPDGCode(id)) == 25


###################################################################################################
#                                    charge conjugation and spin                                  #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	isSelfConjugate(id)
	isSelfConjugate(id, nature)

Test whether a particle is its own antiparticle (e.g., the photon, the π⁰, and the Z⁰), according to the catalogue of `Corpuscles.jl`.
A particle is self-conjugate if the catalogue does not list a distinct antiparticle for it.
Particles absent from the catalogue (e.g., nuclei) are assumed to have a distinct antiparticle.
Neutrinos are treated as Dirac particles, as in the catalogue; whether they are Majorana particles is an open experimental question.
With a `nature`, neutrinos follow it instead (see [`AbstractNeutrinoFamily`](@ref)); it has no effect on other particles.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`
- `nature` [`AbstractNeutrinoFamily`]: nature of the neutrinos

# Output
- `Bool`

# Exceptions
- `ErrorNeutrinoNatureUnspecified` for neutrinos, if the `nature` is [`NeutrinoFamilyUnspecified`](@ref)
- `ArgumentError` for neutrinos with a `nature`, if their flavour is not one of the three known ones

# Example
```julia
isSelfConjugate(22) # true
isSelfConjugate(-11) # false
isSelfConjugate(12, NeutrinoFamilyMajorana(1e-37)) # true
```
"""
function isSelfConjugate(id::ParticleType)
	idAbsolute = abs(getPDGCode(id))
	particle = try
		Particle(idAbsolute)
	catch exception
		exception isa KeyError || rethrow()
		return false
	end
	return getPDGCode(- particle) == idAbsolute
end

@inline isSelfConjugate(id::ParticleType, nature::AbstractNeutrinoFamily) = isNeutrino(id) ? _isNeutrinoSelfConjugate(id, nature) : isSelfConjugate(id)


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	isCharged(id)

Test whether a particle carries electric charge, according to its charge number (see [`getChargeNumber`](@ref)).
Particles whose charge cannot be determined from their PDG code are considered neutral.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Bool`

# Example
```julia
isCharged(-11) # true
isCharged(1000020040) # true
isCharged(22) # false
```
"""
@inline isCharged(id::ParticleType) = begin
	threeCharge = _getThreeCharge(getPDGCode(id))
	return ! isnothing(threeCharge) && ! iszero(threeCharge)
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	isScalar(id)

Test whether a particle is a scalar (spin 0), using [`getSpinNumber`](@ref).

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Bool`

# Exceptions
- `ErrorParticlePropertyUnknown` if the spin of the particle is unknown (see [`getSpinNumber`](@ref))
"""
@inline isScalar(id::ParticleType) = iszero(getSpinNumber(id))


@doc """
	isVector(id)

Test whether a particle is a vector (spin 1), using [`getSpinNumber`](@ref).

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Bool`

# Exceptions
- `ErrorParticlePropertyUnknown` if the spin of the particle is unknown (see [`getSpinNumber`](@ref))
"""
@inline isVector(id::ParticleType) = getSpinNumber(id) == 1


@doc """
	isTensor(id)

Test whether a particle is a tensor (spin 2), using [`getSpinNumber`](@ref).

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Bool`

# Exceptions
- `ErrorParticlePropertyUnknown` if the spin of the particle is unknown (see [`getSpinNumber`](@ref))
"""
@inline isTensor(id::ParticleType) = getSpinNumber(id) == 2


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getAntiparticle(id)
	getAntiparticle(id, nature)

Antiparticle of a particle, of the same type as the input, obtained by reversing the sign of its PDG code.
Self-conjugate particles (see [`isSelfConjugate`](@ref)) are their own antiparticles.
Without a `nature`, neutrinos are treated as Dirac particles.
Majorana neutrinos keep their code, including its sign: 14 and -14 are then the same particle, produced in different ways.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`
- `nature` [`AbstractNeutrinoFamily`]: nature of the neutrinos; it has no effect on other particles

# Output
- `Integer`, `PDGID`, or `Particle`, matching the type of `id`

# Exceptions
- for neutrinos with a `nature`, those of [`isSelfConjugate`](@ref)
"""
@inline getAntiparticle(id::Integer) = isSelfConjugate(id) ? id : - id
@inline getAntiparticle(id::PDGID) = isSelfConjugate(id) ? id : PDGID(- id.value)
@inline getAntiparticle(id::Particle) = - id
@inline getAntiparticle(id::ParticleType, nature::AbstractNeutrinoFamily) = isNeutrino(id) && isSelfConjugate(id, nature) ? id : getAntiparticle(id)


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getPDGCode(id)

PDG Monte Carlo id of a particle, as a plain integer (negative for antiparticles).

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Int`
"""
@inline getPDGCode(id::Integer) = Int(id)
@inline getPDGCode(id::PDGID) = Int(id.value)
@inline getPDGCode(id::Particle) = Int(id.pdgid.value)


# ----------------------------------------------------------------------------------------------- #
