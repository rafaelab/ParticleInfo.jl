export
	isBSM,
	isFourthGeneration,
	isLeptoquark,
	isDarkMatter,
	isSupersymmetric,
	isRHadron,
	isTechnicolour,
	isExcitedFermion,
	isHiddenValley,
	isKaluzaKlein,
	isALP,
	isDyon,
	isQBall,
	isGraviton


###################################################################################################
#                              particles beyond the Standard Model                                #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	isBSM(id)

Test whether a particle is beyond the Standard Model, based on its PDG code.
These are the codes that the numbering scheme of the PDG assigns to new physics, and those of Q-balls:
- the fourth generation of fermions ([`isFourthGeneration`](@ref));
- 31 to 40: additional gauge and Higgs bosons, and the graviton ([`isGraviton`](@ref));
- 41 to 80: exotic particles, e.g., the leptoquark ([`isLeptoquark`](@ref)), generic dark matter ([`isDarkMatter`](@ref)), and axion-like particles ([`isALP`](@ref));
- seven-digit codes whose first digit is 1 to 6: supersymmetry, technicolour, excited fermions, dyons, hidden valleys, and extra dimensions;
- Q-balls ([`isQBall`](@ref)), whose codes are a convention of `Corpuscles.jl`, not of the PDG.

The masses of neutrinos, which also require new physics, are not considered here: the three known neutrinos are particles of the Standard Model.
The custom codes 9900000 to 9999999 have no fixed meaning, and are not considered as beyond the Standard Model.

# Input
- `id` [`ParticleType`]: PDG code (`Integer`), `PDGID`, or `Particle`

# Output
- `Bool`

# Example
```julia
isBSM(1000022) # true (lightest neutralino)
isBSM(25) # false (Higgs boson)
```

# Reference
"Monte Carlo Particle Numbering Scheme"
S. Navas et al. (Particle Data Group)
Physical Review D 110, 030001 (2024), and 2025 update
https://pdg.lbl.gov/2025/reviews/rpp2025-rev-monte-carlo-numbering.pdf
"""
function isBSM(id::ParticleType)
	isNucleus(id) && return false
	return isFourthGeneration(id) || 31 ≤ abs(getPDGCode(id)) ≤ 80 || first(_getModelDigits(id)) ∈ 1 : 6 || isQBall(id)
end


@doc """
	_getModelDigits(id)

The digits `n` and `nᵣ` of a PDG code `±n nᵣ n_L n_q₁ n_q₂ n_q₃ n_J`, i.e., the seventh and the sixth from the right, which identify the models beyond the Standard Model.
They are zero for codes with more than seven digits (e.g., nuclei), which follow other schemes.
"""
@inline _getModelDigits(id::ParticleType) = begin
	code = abs(getPDGCode(id))
	code < 10000000 || return (0, 0)
	return (code ÷ 1000000, (code ÷ 100000) % 10)
end


# ----------------------------------------------------------------------------------------------- #
#

@doc _generateIsParticleDocString(:isFourthGeneration, "fermion of a fourth generation"; extraInfo = "These correspond to PDG codes ±7 (b′), ±8 (t′), ±17 (τ′), and ±18 (its neutrino).")
@inline isFourthGeneration(id::ParticleType) = abs(getPDGCode(id)) ∈ (7, 8, 17, 18)


@doc _generateIsParticleDocString(:isLeptoquark, "leptoquark"; extraInfo = "This corresponds to PDG code ±42.")
@inline isLeptoquark(id::ParticleType) = abs(getPDGCode(id)) == 42


@doc _generateIsParticleDocString(:isDarkMatter, "generic dark-matter particle"; extraInfo = "These correspond to PDG codes ±51, ±52, and ±53, of spins 0, 1/2, and 1. The candidates of specific models have other codes (e.g., 1000022 for the lightest neutralino, see [`isSupersymmetric`](@ref)). Code 51 is also that of axion-like particles (see [`isALP`](@ref)).")
@inline isDarkMatter(id::ParticleType) = abs(getPDGCode(id)) ∈ (51, 52, 53)


@doc _generateIsParticleDocString(:isSupersymmetric, "supersymmetric particle"; extraInfo = "These are the seven-digit PDG codes starting with 1 or 2, which include the hadrons that contain a supersymmetric particle (see [`isRHadron`](@ref)).")
@inline isSupersymmetric(id::ParticleType) = first(_getModelDigits(id)) ∈ (1, 2)


@doc _generateIsParticleDocString(:isRHadron, "R-hadron"; extraInfo = "An R-hadron is a bound state of a long-lived coloured supersymmetric particle with quarks or gluons (e.g., 1000993, of a gluino and a gluon). [`isMeson`](@ref) and [`isBaryon`](@ref), which follow `Corpuscles.jl`, also accept most of these codes, but they count the digit of the supersymmetric particle as a quark: e.g., 1009213, of a gluino, a quark, and an antiquark, is accepted as a baryon.")
@inline isRHadron(id::ParticleType) = begin
	code = abs(getPDGCode(id))
	return isSupersymmetric(id) && all(! iszero, (code % 10, (code ÷ 10) % 10, (code ÷ 100) % 10))
end


@doc _generateIsParticleDocString(:isTechnicolour, "technicolour state"; extraInfo = "These are the seven-digit PDG codes starting with 3.")
@inline isTechnicolour(id::ParticleType) = first(_getModelDigits(id)) == 3


@doc _generateIsParticleDocString(:isExcitedFermion, "excited (composite) quark or lepton"; extraInfo = "Their PDG codes are those of the quarks and leptons plus 4000000 (e.g., 4000011 for the excited electron).")
@inline isExcitedFermion(id::ParticleType) = begin
	code = abs(getPDGCode(id)) - 4000000
	return 1 ≤ code ≤ 8 || 11 ≤ code ≤ 18
end


@doc _generateIsParticleDocString(:isHiddenValley, "hidden-valley particle"; extraInfo = "These are the seven-digit PDG codes starting with 49.")
@inline isHiddenValley(id::ParticleType) = _getModelDigits(id) == (4, 9)


@doc _generateIsParticleDocString(:isKaluzaKlein, "Kaluza–Klein excitation, in models with extra dimensions"; extraInfo = "These are the seven-digit PDG codes starting with 5 or 6, except for 5000040 (black hole) and for those starting with 59 (reserved for dark-matter models).")
@inline isKaluzaKlein(id::ParticleType) = begin
	n, nᵣ = _getModelDigits(id)
	return n == 6 || (n == 5 && nᵣ ≠ 9 && abs(getPDGCode(id)) ≠ 5000040)
end


@doc _generateIsParticleDocString(:isALP, "axion-like particle"; extraInfo = "This is a custom definition for ALPs, which uses the PDG code of generic dark matter of spin 0 (51).")
@inline isALP(id::ParticleType) = getPDGCode(id) == 51


@doc _generateIsParticleDocString(:isDyon, "dyon")
@inline isDyon(id::ParticleType) = Corpuscles.isdyon(getPDGCode(id))


@doc _generateIsParticleDocString(:isQBall, "Q-ball"; extraInfo = "A Q-ball is a particle-like soliton of a scalar field theory, with a conserved global charge Q, commonly considered as a dark-matter candidate. The numbering scheme of the PDG has no codes for Q-balls; those of `Corpuscles.jl` are ±100XXXY0, where XXX.Y is the electric charge.")
@inline isQBall(id::ParticleType) = Corpuscles.isQball(getPDGCode(id))


@doc _generateIsParticleDocString(:isGraviton, "graviton"; extraInfo = "This corresponds to PDG code ±39.")
@inline isGraviton(id::ParticleType) = abs(getPDGCode(id)) == 39


# ----------------------------------------------------------------------------------------------- #
