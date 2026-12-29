# Baryon and lepton numbers

```@meta
CurrentModule = ParticleInfo
```

```@setup numbers
using ParticleInfo
```

Baryon number ``B`` and lepton number ``L`` are additive: the value for a set of particles is the sum of the values of its members, and antiparticles carry the opposite values.
The package gives the *conventional* numbers of a single particle, read from its PDG code.

| Function | Value | Returned type |
| --- | --- | --- |
| [`getBaryonNumber`](@ref) | ``B``: ±1/3 for quarks, ±1 for baryons, ±``A`` for nuclei | `Rational{Int}` |
| [`getLeptonNumber`](@ref) | ``L = L_e + L_\mu + L_\tau`` | `Int` |
| [`getElectronNumber`](@ref) | ``L_e`` (codes ±11 and ±12) | `Int` |
| [`getMuonNumber`](@ref) | ``L_\mu`` (codes ±13 and ±14) | `Int` |
| [`getTauNumber`](@ref) | ``L_\tau`` (codes ±15 and ±16) | `Int` |

```@example numbers
getBaryonNumber(2), getBaryonNumber(-2212), getBaryonNumber(1000020040), getBaryonNumber(211)
```

```@example numbers
getLeptonNumber(-13), getMuonNumber(-13), getElectronNumber(-13), getTauNumber(16)
```


## When the numbers are known

A PDG code does not always determine these numbers, and returning zero in that case would be wrong.
[`isSpeciesKnown`](@ref) tests whether it does; if it does not, the functions above raise an [`ErrorParticlePropertyUnknown`](@ref).

The numbers are known for:
- the six quarks, the three charged leptons, the three neutrinos, and their antiparticles;
- mesons, baryons, and nuclei, including hypernuclei (although other properties of hypernuclei are not supported);
- gauge bosons (including the graviton), the Higgs boson, and the axion-like particle (code 51), for all of which both numbers are zero.

They are not known for diquarks, for a fourth generation, for the other particles [beyond the Standard Model](bsm.md) (e.g., leptoquarks, excited leptons, supersymmetric particles, and R-hadrons), and for the custom codes 9900000 to 9999999.
In some of these cases the numbers depend on the model, so no value could be chosen.

```@example numbers
isSpeciesKnown(2212), isSpeciesKnown(1000993), isSpeciesKnown(42), isSpeciesKnown(2101)
```


## What they do not imply

These numbers are labels of the initial or final states.
**They do not say that any interaction conserves them.**
The Standard Model conserves ``B`` and ``L`` in perturbation theory, but not non-perturbatively (only ``B - L`` survives); neutrino oscillations show that the individual flavour numbers are not conserved; and extensions of the model may violate any of them.
Deciding which conservation laws apply to a process is outside the scope of this package.

For neutrinos, the numbers are taken from the sign of the code, whatever their [nature](neutrinos.md).
A Majorana neutrino has no definite lepton number: the value ±1 is then only a record of how it was produced.
