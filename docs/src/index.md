# ParticleInfo.jl

`ParticleInfo.jl` gives the basic properties of particles and nuclei (rest mass, rest energy, electric charge, spin, and TeX name) from their codes in the Monte Carlo numbering scheme of the Particle Data Group (PDG).
It is a thin layer on top of three packages:

- [`Corpuscles.jl`](https://github.com/JuliaPhysics/Corpuscles.jl), which provides the PDG catalogue of particles and decodes the PDG codes (charges, spins, quark content);
- [`Cosmonstants.jl`](https://rafaelab.github.io/Cosmonstants.jl/), which provides the physical constants (CODATA and PDG);
- [`UnitToggler.jl`](https://github.com/rafaelab/UnitToggler.jl), which provides the unit systems (`UnitlessSystem` and `UnitfullSystem`), through which every function returns either plain S.I. numbers or `Unitful` quantities.

It also answers questions about classes of particles: whether a particle is a lepton, a hadron, a nucleus, a fermion, self-conjugate, and so on ([Identification](identification.md)), including the codes of particles [beyond the Standard Model](bsm.md).
It gives the conventional [baryon and lepton numbers](numbers.md), lets the user choose the [nature of the neutrinos](neutrinos.md), and raises its own [exceptions](exceptions.md) when a property cannot be given.

It describes one particle or nucleus at a time; reactions and processes are outside its scope.


## Installation

The package and its dependencies `Cosmonstants.jl` and `UnitToggler.jl` are not registered.
They are resolved through the `[sources]` section of `Project.toml`, which requires Julia 1.11 or later:
```julia
using Pkg
Pkg.add(url = "https://github.com/rafaelab/ParticleInfo.jl")
```


## Conventions

- **Particle identifiers.**
  A particle is given as a [`ParticleType`](@ref ParticleInfo.ParticleType): its PDG code (an `Integer`), or a `PDGID` or `Particle` of `Corpuscles.jl`.
  Antiparticles have negative codes (e.g., 11 for the electron and -11 for the positron).
  Nuclei have ten-digit codes `±10LZZZAAAI`, where `L` is the number of strange quarks, `ZZZ` the atomic number Z, `AAA` the mass number A, and `I` the isomer level (e.g., 1000020040 for ⁴He and 1000260560 for ⁵⁶Fe).
- **Units.**
  Functions returning a dimensional quantity take the unit system as an optional first argument.
  With [`ɄnitSys`](@ref ParticleInfo.ɄnitSys) (`UnitlessSystem()`), they return plain numbers, which are **always S.I. values** (masses in kg, energies in J, charges in C, angular momenta in J s), never natural units.
  With [`UnitSys`](@ref ParticleInfo.UnitSys) (`UnitfullSystem()`), the default, they return `Unitful` quantities, which can be converted to any compatible unit (e.g., MeV for a rest energy).
  Both representations come from the same implementation and the same constants of `Cosmonstants.jl`.
  Charges are in coulombs; Gaussian units are not used.
- **Dimensionless numbers.**
  The charge number ``z = q / e`` and the spin quantum number ``J`` are exact `Rational{Int}` numbers, independent of the unit system.

`ɄnitSys` and `UnitSys` are public but not exported, to avoid clashes with other packages that define them; import them explicitly:
```julia
using ParticleInfo
import ParticleInfo: ɄnitSys, UnitSys
```
They are identical to those of `Cosmonstants.jl`, whose constants are available as their properties: `ɄnitSys.mₑ` is the electron mass as a plain number (in kg), and `UnitSys.mₑ` the same as a `Unitful` quantity.


## Quick start

```@example index
using ParticleInfo
using Unitful
import ParticleInfo: ɄnitSys, UnitSys

getMass(11)
```

```@example index
getMass(ɄnitSys, 11)
```

```@example index
getRestEnergy(ɄnitSys, 11) == getMass(ɄnitSys, 11) * ɄnitSys.c²
```

```@example index
uconvert(u"MeV", getRestEnergy(2212))
```

```@example index
getChargeNumber(2), getSpinNumber(2214), getParticleName(1000260560)
```

```@example index
isFermion(1000020030), isBoson(1000020040), isSelfConjugate(111)
```
