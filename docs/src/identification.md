# Identification

```@meta
CurrentModule = ParticleInfo
```

```@setup identification
using ParticleInfo
```

The predicates on this page classify particles from their PDG codes.
They accept a PDG code, a `PDGID`, or a `Particle`, and return a `Bool`.
Most of them delegate to the decoding of PDG codes by `Corpuscles.jl`, so they also work for particles that are not in its catalogue.


## Classes of particles

| Predicate | True for |
| --- | --- |
| [`isLepton`](@ref) | charged leptons and neutrinos, and their antiparticles |
| [`isQuark`](@ref) | quarks and antiquarks |
| [`isMeson`](@ref), [`isBaryon`](@ref), [`isHadron`](@ref) | mesons, baryons, and both |
| [`isGaugeBoson`](@ref) | gluon, photon, Z⁰, W±, and graviton |
| [`isFundamental`](@ref) | quarks, leptons, and gauge and Higgs bosons |
| [`isNucleon`](@ref), [`isProton`](@ref), [`isNeutron`](@ref) | (anti)nucleons, with baryon-style or nuclear-style codes |
| [`isNucleus`](@ref) | (anti)nuclei, including the proton and the neutron |
| [`isPhoton`](@ref), [`isElectron`](@ref), [`isMuon`](@ref), [`isNeutrino`](@ref) | the named particles and their antiparticles |

```@example identification
isLepton(-13), isHadron(211), isNucleus(1000080160), isGaugeBoson(25)
```

The proton has two PDG codes: the baryon-style code 2212 and the nuclear-style code 1000010010 (the nucleus of ¹H); similarly, the neutron has 2112 and 1000000010.
The predicates for nucleons accept both.

```@example identification
isProton(2212), isProton(1000010010)
```


## Beyond the Standard Model

[`isBSM`](@ref) tests whether a code is one of those that the PDG assigns to particles beyond the Standard Model.
The other predicates select some of their classes.

| Predicate | True for |
| --- | --- |
| [`isFourthGeneration`](@ref) | quarks and leptons of a fourth generation |
| [`isLeptoquark`](@ref) | the leptoquark |
| [`isDarkMatter`](@ref) | generic dark matter, of spin 0, 1/2, or 1 |
| [`isSupersymmetric`](@ref), [`isRHadron`](@ref) | supersymmetric particles, and the hadrons that contain them |
| [`isTechnicolour`](@ref) | technicolour states |
| [`isExcitedFermion`](@ref) | excited (composite) quarks and leptons |
| [`isHiddenValley`](@ref) | particles of a hidden valley |
| [`isKaluzaKlein`](@ref) | Kaluza–Klein excitations |
| [`isALP`](@ref), [`isDyon`](@ref), [`isQBall`](@ref), [`isGraviton`](@ref) | the named particles |

```@example identification
isBSM(1000022), isSupersymmetric(1000022), isBSM(25)
```

The properties of these particles are, in general, not known from their codes.
[`isMeson`](@ref) and [`isBaryon`](@ref), which follow `Corpuscles.jl`, also accept codes of bound states of new particles, such as R-hadrons.


## Statistics and spin

[`isFermion`](@ref) and [`isBoson`](@ref) follow from the spin quantum number (see [`getSpinNumber`](@ref)), or, for nuclei, from the parity of the mass number.
[`isScalar`](@ref), [`isVector`](@ref), and [`isTensor`](@ref) test whether the spin is 0, 1, or 2.

```@example identification
isFermion(11), isBoson(22), isScalar(25)
```


## Charge conjugation

[`isSelfConjugate`](@ref) tests whether a particle is its own antiparticle, and [`getAntiparticle`](@ref) returns the antiparticle, with the same type as the input.
A particle is self-conjugate if the catalogue of `Corpuscles.jl` does not list a distinct antiparticle for it; particles absent from the catalogue, such as nuclei, are assumed to have one.
Neutrinos are treated as Dirac particles; whether they are their own antiparticles (Majorana particles) is an open question, probed by searches for neutrinoless double-β decay.
Both functions accept the nature of the neutrinos as a second argument (see [Neutrinos](properties.md#Neutrinos)).

```@example identification
isSelfConjugate(111), isSelfConjugate(211), getAntiparticle(211), getAntiparticle(22)
```

[`isCharged`](@ref) tests whether the electric charge is non-zero.

```@example identification
isCharged(2112), isCharged(-1000020040)
```
