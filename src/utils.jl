export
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
	isALP,
	isDyon,
	isQBall,
	isGraviton,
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

@doc _generateIsParticleDocString(:isLepton, "lepton or antilepton")
@inline isLepton(id::ParticleType) = Corpuscles.islepton(getPDGCode(id))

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

@doc _generateIsParticleDocString(:isNeutrino, "neutrino or antineutrino"; extraInfo = "These correspond to PDG codes ±12, ±14, and ±16. Code ±18 is reserved for a hypothetical fourth-generation (or sterile) neutrino.")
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

Kernel of [`isNucleus`](@ref), equivalent to `Corpuscles.isnucleus(code)`, but computed from the digits of the PDG code without building a `PDGID` (whose constructor allocates).
The codes of nuclei have ten digits, `±10LZZZAAAI`: the two leading digits are 1 and 0 (`10⁹ ≤ |code| < 1.1 × 10⁹`), and the mass number `A` cannot be smaller than the atomic number `Z`.
Hypernuclei (`L ≠ 0`) are included, and so are the baryon-style codes of the proton and the neutron (±2212 and ±2112).
As in `Corpuscles.jl`, which stores PDG codes as `Int32`, a code outside the range of `Int32` raises an `InexactError`.
"""
@inline _isNucleusCode(code::Integer) = begin
	codeAbsolute = abs(Int(Int32(code)))
	(codeAbsolute == 2112 || codeAbsolute == 2212) && return true
	codeAbsolute ÷ 100_000_000 == 10 || return false
	return (codeAbsolute ÷ 10) % 1000 ≥ (codeAbsolute ÷ 10_000) % 1000
end


@doc _generateIsParticleDocString(:isALP, "axion-like particle"; extraInfo = "This is a custom definition for ALPs, as a scalar dark-matter particle (PDG code 51).")
@inline isALP(id::ParticleType) = getPDGCode(id) == 51

@doc _generateIsParticleDocString(:isDyon, "dyon")
@inline isDyon(id::ParticleType) = Corpuscles.isdyon(getPDGCode(id))

@doc _generateIsParticleDocString(:isQBall, "Q-ball"; extraInfo = "A Q-ball is a particle-like soliton of a scalar field theory, with a conserved global charge Q, commonly considered as a dark-matter candidate.")
@inline isQBall(id::ParticleType) = Corpuscles.isQball(getPDGCode(id))

@doc _generateIsParticleDocString(:isHypernucleus, "hypernucleus"; extraInfo = "A hypernucleus is a nucleus containing one or more strange quarks. Hypernuclei are not supported by this package.")
@inline isHypernucleus(id::ParticleType) = isNucleus(id) && (abs(getPDGCode(id)) ÷ 10_000_000) % 10 ≠ 0

@doc _generateIsParticleDocString(:isGraviton, "graviton"; extraInfo = "This is a custom definition for the graviton, as a massless spin-2 particle (PDG code 39).")
@inline isGraviton(id::ParticleType) = abs(getPDGCode(id)) == 39

@doc _generateIsParticleDocString(:isHiggs, "Higgs boson"; extraInfo = "This is a custom definition for the Higgs boson, as a massive spin-0 particle (PDG code 25).")
@inline isHiggs(id::ParticleType) = abs(getPDGCode(id)) == 25


###################################################################################################
#                                    charge conjugation and spin                                  #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	isSelfConjugate(id)

Test whether a particle is its own antiparticle (e.g., the photon, the π⁰, and the Z⁰), according to the catalogue of `Corpuscles.jl`.
A particle is self-conjugate if the catalogue does not list a distinct antiparticle for it.
Particles absent from the catalogue (e.g., nuclei) are assumed to have a distinct antiparticle.
Neutrinos are treated as Dirac particles, as in the catalogue; whether they are Majorana particles is an open experimental question.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Bool`

# Example
```julia
isSelfConjugate(22) # true
isSelfConjugate(-11) # false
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


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	isCharged(id)

Test whether a particle carries electric charge, according to `Corpuscles.jl`.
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
	threeCharge = Corpuscles.threecharge(getPDGCode(id))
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
- `ArgumentError` if the spin of the particle is unknown (see [`getSpinNumber`](@ref))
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
- `ArgumentError` if the spin of the particle is unknown (see [`getSpinNumber`](@ref))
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
- `ArgumentError` if the spin of the particle is unknown (see [`getSpinNumber`](@ref))
"""
@inline isTensor(id::ParticleType) = getSpinNumber(id) == 2


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	getAntiparticle(id)

Antiparticle of a particle, of the same type as the input, obtained by reversing the sign of its PDG code.
Self-conjugate particles (see [`isSelfConjugate`](@ref)) are their own antiparticles.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Integer`, `PDGID`, or `Particle`, matching the type of `id`
"""
@inline getAntiparticle(id::Integer) = isSelfConjugate(id) ? id : - id
@inline getAntiparticle(id::PDGID) = isSelfConjugate(id) ? id : PDGID(- id.value)
@inline getAntiparticle(id::Particle) = - id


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
