# Particle properties

```@meta
CurrentModule = ParticleInfo
```

```@setup properties
using ParticleInfo
using Unitful
import ParticleInfo: ɄnitSys, UnitSys
```

Every function on this page accepts a PDG code, a `PDGID`, or a `Particle` (see [Conventions](index.md#Conventions)).
Those returning dimensional quantities take the unit system as an optional first argument: [`UnitSys`](@ref) (the default) for `Unitful` quantities, and [`ɄnitSys`](@ref) for plain S.I. values.


## Mass and rest energy

[`getMass`](@ref) gives the rest mass ``m`` of a particle, and [`getRestEnergy`](@ref) its rest energy ``E_0 = m c^2``.
Particles and antiparticles have the same mass, as required by CPT symmetry.

```@example properties
getMass(UnitSys, 13), getMass(ɄnitSys, -13)
```

```@example properties
uconvert(u"GeV", getRestEnergy(25))
```

All masses come from the catalogue of `Corpuscles.jl`, i.e., from the PDG tables (see [`getCorpuscleMass`](@ref)); nuclei are built from the proton and neutron masses of the same catalogue.
Particles whose masses are not tabulated raise an [`ErrorParticlePropertyUnknown`](@ref).
This is the case for the neutrinos: oscillation experiments only measure mass-squared differences, and the absolute masses are only bounded (below about 1 eV/c²), so the catalogue stores a placeholder.
The graviton, which is not in the catalogue, raises an [`ErrorParticleNotInCatalogue`](@ref).

```@example properties
uconvert(u"MeV", getRestEnergy(321))
```

### Quark masses

Quarks are confined, so their masses are not kinematic rest masses, measurable from the trajectory of a free particle.
They are parameters of the QCD Lagrangian, which run with the energy scale ``\mu`` of the process.
The values are the running masses in the ``\overline{\mathrm{MS}}`` renormalisation scheme, at ``\mu = 2 \, \mathrm{GeV}`` for the light quarks (u, d, s) and at ``\mu = \bar{m}`` for c and b.
The top quark decays before it hadronises, and its mass comes from the kinematics of its decay products (direct measurements).
These masses are meaningful as inputs to perturbative calculations, not as the masses of asymptotic states.

### Nuclei

Without a table of nuclear masses, the mass of a nucleus with mass number ``A`` and atomic number ``Z`` is approximated by that of its free nucleons,
```math
m(A, Z) \approx Z \, m_p + (A - Z) \, m_n .
```
The true mass is smaller by the binding energy, ``B(A, Z) / c^2``, so the approximation overestimates it by at most about 1%: 0.76% for ⁴He (B = 28.3 MeV) and 0.94% for ⁵⁶Fe (B = 492 MeV), close to the maximum binding energy per nucleon.
The excitation energies of isomers are also neglected.
This is usually adequate for the kinematics of ultra-high-energy cosmic rays, where the Lorentz factor ``\Gamma = E / (m c^2)`` matters only to this accuracy, but not for nuclear-physics thresholds (e.g., photodisintegration), which depend on the binding energies themselves.

```@example properties
getMass(ɄnitSys, 1000260560) / (26 * getMass(ɄnitSys, 2212) + 30 * getMass(ɄnitSys, 2112))
```

Hypernuclei (nuclei containing strange quarks, ``L > 0``) are not supported.


## Electric charge

[`getChargeNumber`](@ref) gives the charge number ``z = q / e``, i.e., the charge in units of the elementary charge, as an exact rational number determined from the PDG code (quarks have fractional charges).
[`getCharge`](@ref) gives the charge ``q = z e`` in coulombs.

```@example properties
getChargeNumber(1), getChargeNumber(-2), getChargeNumber(1000260560)
```

```@example properties
getCharge(UnitSys, 11), getCharge(ɄnitSys, 11)
```


## Spin

[`getSpinNumber`](@ref) gives the spin quantum number ``J``, and [`getSpin`](@ref) the spin ``J \hbar``.
For hadrons, ``J`` is the total angular momentum in the rest frame, which includes the orbital angular momentum of the constituent quarks (e.g., ``J = 3/2`` for the Δ baryons).
Note that ``J \hbar`` is the largest projection of the spin on a quantisation axis; the magnitude of the spin angular momentum is ``\sqrt{J (J + 1)} \, \hbar``.

```@example properties
getSpinNumber(11), getSpinNumber(22), getSpinNumber(2214)
```

```@example properties
getSpin(UnitSys, 11)
```

The PDG code of a nucleus does not encode the spin of its ground state, so [`getSpinNumber`](@ref) raises an [`ErrorParticlePropertyUnknown`](@ref) for nuclei other than the proton and the neutron.
Their statistics, however, follow from the spin–statistics theorem: a nucleus is a fermion if, and only if, it contains an odd number of nucleons, which [`isFermion`](@ref) uses.

```@example properties
isFermion(1000020030), isFermion(1000020040)
```


## Neutrinos

The PDG code of a neutrino does not give its mass, its helicities, or whether it is its own antiparticle.
They depend on its nature, which is given explicitly: [`NeutrinoStandardModel`](@ref) (massless), [`NeutrinoDirac`](@ref), or [`NeutrinoMajorana`](@ref) (see [`AbstractNeutrinoNature`](@ref) for a comparison, and for the limits of assigning a mass to a flavour).
The nature is the last argument of [`getMass`](@ref), [`getRestEnergy`](@ref), [`isSelfConjugate`](@ref), and [`getAntiparticle`](@ref), and has no effect on particles other than neutrinos.

```@example properties
dirac, majorana = NeutrinoDirac(0.05u"eV"), NeutrinoMajorana(1e-37, 2e-37, 3e-37)
uconvert(u"eV", getRestEnergy(12, dirac)), getMass(ɄnitSys, 14, majorana)
```

The constructors of the massive neutrinos are the only functions of the package that take physical quantities: masses, either plain numbers in kg or `Unitful` masses, or `Unitful` rest energies.

[`getNeutrinoHelicities`](@ref ParticleInfo.getNeutrinoHelicities) gives the allowed helicities, in units of ``\hbar``.

```@example properties
ParticleInfo.getNeutrinoHelicities(12, NeutrinoStandardModel()), ParticleInfo.getNeutrinoHelicities(12, dirac)
```

```@example properties
getAntiparticle(14, dirac), getAntiparticle(14, majorana)
```


## Baryon and lepton numbers

[`getBaryonNumber`](@ref) gives the baryon number ``B``, as an exact rational number, and [`getLeptonNumber`](@ref) the lepton number ``L``, which is the sum of those of the three flavours ([`getElectronNumber`](@ref), [`getMuonNumber`](@ref), and [`getTauNumber`](@ref)).

```@example properties
getBaryonNumber(-1), getBaryonNumber(1000020040), getLeptonNumber(-13), getMuonNumber(14)
```

They are the conventional numbers, given by the PDG code, and do not imply that a theory conserves them.
In particular, the lepton number of a Majorana neutrino is not defined: the sign of its code only labels how it was produced.

If the numbers do not follow from the code (e.g., for leptoquarks, whose numbers depend on the model), these functions raise an [`ErrorParticlePropertyUnknown`](@ref); [`isSpeciesKnown`](@ref) tests it.

```@example properties
isSpeciesKnown(2212), isSpeciesKnown(42)
```


## Errors

Properties that cannot be given raise exceptions of their own types, so that code can handle each case:
[`ErrorParticleNotInCatalogue`](@ref) (the particle is not in the catalogue of `Corpuscles.jl`, which does not mean that it does not exist), [`ErrorParticlePropertyUnknown`](@ref) (a mass that is not tabulated, or a number that does not follow from the PDG code), and [`ErrorNeutrinoNatureUnspecified`](@ref) (a property that depends on the nature of a neutrino, for [`NeutrinoUnspecifiedNature`](@ref)).
Invalid arguments (e.g., a negative neutrino mass, a particle that is not a nucleus or not a neutrino, or a hypernucleus) raise an `ArgumentError`.

```@example properties
try
    getMass(12)
catch exception
    exception isa ParticleInfo.ErrorParticlePropertyUnknown || rethrow()
    exception.code, exception.property
end
```


## Names

[`getParticleName`](@ref) gives the name of a particle in TeX (math mode, without delimiters), from the catalogue of `Corpuscles.jl`, or as ``{}^{A}_{Z}\mathrm{X}`` for nuclei, with the element symbol overlined for antinuclei.

```@example properties
getParticleName(-11), getParticleName(1000020040), getParticleName(-1000020040)
```


## PDG codes

[`getPDGCode`](@ref) converts any [`ParticleType`](@ref) to the plain integer code.

```@example properties
getPDGCode(ParticleInfo.Particle(-2212))
```
