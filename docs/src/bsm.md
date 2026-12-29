# Beyond the Standard Model

```@meta
CurrentModule = ParticleInfo
```

```@setup bsm
using ParticleInfo
```

The Monte Carlo numbering scheme of the PDG reserves codes for hypothetical particles, so that event generators can agree on their names.
The predicates below only read these codes.
A code being assigned says nothing about whether the particle exists, and the catalogue of `Corpuscles.jl` need not contain it.


## How the digits identify them

Write a code of at most seven digits as
```math
\pm \, n \; n_r \; n_L \; n_{q_1} \; n_{q_2} \; n_{q_3} \; n_J ,
```
with leading zeros omitted.
Ordinary mesons and baryons encode their quarks in ``n_{q_1}, n_{q_2}, n_{q_3}`` and their spin in ``n_J``; the two leftmost digits, ``n`` and ``n_r``, identify most of the new-physics models.
Small codes are assigned directly: ±7, ±8, ±17, and ±18 are the fourth generation, 31 to 40 additional gauge and Higgs bosons and the graviton, and 41 to 80 exotic particles.

| Predicate | True for | Codes |
| --- | --- | --- |
| [`isFourthGeneration`](@ref) | fourth-generation quarks and leptons | ±7, ±8, ±17, ±18 |
| [`isGraviton`](@ref) | graviton | ±39 |
| [`isLeptoquark`](@ref) | leptoquark | ±42 |
| [`isALP`](@ref) | axion-like particle (a custom definition) | 51 |
| [`isDarkMatter`](@ref) | generic dark matter, of spin 0, 1/2, or 1 | ±51, ±52, ±53 |
| [`isSupersymmetric`](@ref) | supersymmetric particles and their hadrons | ``n = 1, 2`` |
| [`isRHadron`](@ref) | R-hadrons | ``n = 1, 2``, with ``n_J``, ``n_{q_3}``, ``n_{q_2}`` non-zero |
| [`isTechnicolour`](@ref) | technicolour states | ``n = 3`` |
| [`isExcitedFermion`](@ref) | excited (composite) quarks and leptons | 4000000 plus the code of the quark or lepton |
| [`isHiddenValley`](@ref) | hidden-valley particles | ``n = 4``, ``n_r = 9`` |
| [`isKaluzaKlein`](@ref) | Kaluza–Klein excitations | ``n = 6``, or ``n = 5`` with ``n_r \neq 9``, except 5000040 (black hole) |
| [`isDyon`](@ref), [`isQBall`](@ref) | dyons and Q-balls | as decoded by `Corpuscles.jl` (the PDG has no codes for Q-balls) |

[`isBSM`](@ref) is the union: the fourth generation, the codes 31 to 80, the seven-digit codes with ``n`` from 1 to 6, and Q-balls.
It is `false` for nuclei, for the three known neutrinos (although their masses need new physics), and for the custom codes 9900000 to 9999999, which have no fixed meaning.

```@example bsm
isBSM(1000022), isSupersymmetric(1000022), isBSM(25)
```

```@example bsm
isRHadron(1000993), isRHadron(1000021), isExcitedFermion(4000011), isKaluzaKlein(5100021)
```

The scheme is described in "Monte Carlo Particle Numbering Scheme", S. Navas et al. (Particle Data Group), Physical Review D 110, 030001 (2024), and 2025 update, [pdg.lbl.gov](https://pdg.lbl.gov/2025/reviews/rpp2025-rev-monte-carlo-numbering.pdf).


## Properties of these particles

A predicate recognising a code does not mean that the properties of the particle are available.

- Masses are not available for particles absent from the catalogue: [`getMass`](@ref) raises an [`ErrorParticleNotInCatalogue`](@ref).
- [`getBaryonNumber`](@ref) and [`getLeptonNumber`](@ref) are unknown, except for the graviton and the axion-like particle (see [Baryon and lepton numbers](numbers.md)).
- [`isMeson`](@ref) and [`isBaryon`](@ref), which follow `Corpuscles.jl`, also accept codes of some bound states of new particles, such as R-hadrons.
- [`isLepton`](@ref) rejects sleptons, which have spin 0, but it accepts the counterparts of the leptons in other models, such as excited leptons.
- A particle absent from the catalogue is assumed to differ from its antiparticle, even if the model says otherwise (e.g., for a neutralino or the graviton).
- [`getSpinNumber`](@ref) gives the spins of squarks and sleptons (0), of the gluino, the neutralinos, and the charginos (1/2), and of the gravitino (3/2); [`isFermion`](@ref) and [`isBoson`](@ref) follow. It raises an [`ErrorParticlePropertyUnknown`](@ref) for R-hadrons, whose last digit does not give the total spin, and for any other supersymmetric code. The spins of the other new particles are decoded by `Corpuscles.jl`: check them against the model before using them.

```@example bsm
getSpinNumber(1000022), isFermion(1000022)
```

!!! warning "Charges of new particles"
    [`getChargeNumber`](@ref) decodes the digits of the code with `Corpuscles.jl`, except for the R-mesons of a squark and an antiquark, whose charge follows from their quark content, and for the generic dark-matter states ±52 to ±60, whose charge is unknown ([`ErrorParticlePropertyUnknown`](@ref)).
    Not every class of new particles has been checked: compare these values with the model before using them.
