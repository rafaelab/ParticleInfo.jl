# ParticleInfo.jl

[![CI](https://github.com/rafaelab/ParticleInfo.jl/actions/workflows/CI.yml/badge.svg)](https://github.com/rafaelab/ParticleInfo.jl/actions/workflows/CI.yml)
[![Documentation](https://github.com/rafaelab/ParticleInfo.jl/actions/workflows/Documentation.yml/badge.svg)](https://github.com/rafaelab/ParticleInfo.jl/actions/workflows/Documentation.yml)
[![Docs](https://img.shields.io/badge/docs-dev-blue.svg)](https://rafaelab.github.io/ParticleInfo.jl/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

Basic properties of particles and nuclei, from their PDG Monte Carlo codes: rest mass, rest energy, electric charge, spin, and TeX name, together with predicates to classify particles (lepton, hadron, nucleus, fermion, self-conjugate, …).

It is a thin layer on top of [`Corpuscles.jl`](https://github.com/JuliaPhysics/Corpuscles.jl) (the PDG catalogue), [`Cosmonstants.jl`](https://github.com/rafaelab/Cosmonstants.jl) (physical constants), and [`UnitToggler.jl`](https://github.com/rafaelab/UnitToggler.jl) (unit systems).
Every dimensional quantity is available either as a plain number, always in S.I. units (never natural units), or as a `Unitful` quantity.


## Installation

The package and its dependencies `Cosmonstants.jl` and `UnitToggler.jl` are not registered; they are resolved through the `[sources]` section of `Project.toml` (Julia ≥ 1.11):
```julia
using Pkg
Pkg.add(url = "https://github.com/rafaelab/ParticleInfo.jl")
```


## Example

```julia
using ParticleInfo
using Unitful
import ParticleInfo: ɄnitSys, UnitSys

getMass(11) # 9.1093837139e-31 kg
getMass(ɄnitSys, 11) # 9.1093837139e-31 (kg)
uconvert(u"MeV", getRestEnergy(2212)) # 938.2720894282573 MeV
getChargeNumber(2) # 2//3
getSpinNumber(2214) # 3//2
getParticleName(1000260560) # "^{56}_{26}\\text{Fe}"
isFermion(1000020030) # true
```

See the [documentation](https://rafaelab.github.io/ParticleInfo.jl/) for the conventions, the sources of the masses, and the approximations (e.g., nuclear masses neglect binding energies).
