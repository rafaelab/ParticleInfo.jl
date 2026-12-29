# Change Log



---
## [current]

### Exceptions

- **Breaking:** some failures that raised an `ArgumentError` now raise exceptions of their own, which are not subtypes of it: `ErrorParticleNotInCatalogue` (particle absent from the catalogue of `Corpuscles.jl`), `ErrorParticlePropertyUnknown` (untabulated mass, or unknown charge, spin, baryon number, or lepton number), and `ErrorNeutrinoNatureUnspecified` (property that depends on an unspecified neutrino nature). They are public, but not exported. Invalid arguments still raise an `ArgumentError`.

### Neutrinos

- Natures of neutrinos: `NeutrinoStandardModel`, `NeutrinoDirac`, `NeutrinoMajorana`, and `NeutrinoUnspecifiedNature` (exported), and `AbstractNeutrinoNature` (public). `NeutrinoDirac` and `NeutrinoMajorana` take one mass, or one per flavour: plain numbers in kg, `Unitful` masses, or `Unitful` rest energies.
- `getMass`, `getRestEnergy`, `isSelfConjugate`, and `getAntiparticle` accept a nature as their last argument, e.g., `getMass(12, NeutrinoStandardModel())`. Without it, they are unchanged: the masses of neutrinos are still unknown (`ErrorParticlePropertyUnknown`).
- `getNeutrinoRestEnergy` and `getNeutrinoHelicities` (exported).
- `getNeutrinoFlavour` (public): 1, 2, or 3 for the electron, muon, and tau flavours.

### Quantum numbers

- `getBaryonNumber`, `getLeptonNumber`, `getElectronNumber`, `getMuonNumber`, and `getTauNumber`, exact numbers obtained from the PDG code.
- `isSpeciesKnown` tests whether these numbers follow from the PDG code; if they do not (e.g., for diquarks, leptoquarks, and supersymmetric particles), the functions above raise an `ErrorParticlePropertyUnknown`.

### Particles beyond the Standard Model

- `isBSM`, and predicates for classes of particles: `isFourthGeneration`, `isLeptoquark`, `isDarkMatter`, `isSupersymmetric`, `isRHadron`, `isTechnicolour`, `isExcitedFermion`, `isHiddenValley`, and `isKaluzaKlein`.


---
## 0.3.1 - 2026-12-27

### Dependencies

- Requires `UnitToggler.jl` 0.4 and `Cosmonstants.jl` 1.5.2; `UnitToggler.jl` 0.3 is no longer supported.

### Unit systems

- The constants of `Cosmonstants.jl` are again properties of `ɄnitSys` and `UnitSys`, since `Cosmonstants.jl` 1.5.2 restored that shorthand: `ɄnitSys.mₑ` is `getUnitSystemModule(ɄnitSys).mₑ`, which still works. `getRestEnergy`, `getCharge`, and `getSpin` read `c²`, `e`, and `ħ` in this way; their values, types, and allocations are unchanged.
- `ɄnitSys` and `UnitSys` are still defined, and public, in this package; `UnitToggler.jl` 0.4 no longer defines constants of these names.


---
## 0.3.0 - 2026-12-24

### Dependencies

- Compatible with `UnitToggler.jl` 0.3 (and therefore with `Cosmonstants.jl` 1.5.1, the version of its `main` branch that requires it); `UnitToggler.jl` 0.2 is no longer supported.
- **Breaking:** the constants of `Cosmonstants.jl` are no longer properties of `ɄnitSys` and `UnitSys`, since `Cosmonstants.jl` 1.5.1 removed that forwarding (it was type piracy on the unit systems of `UnitToggler.jl`): write `getUnitSystemModule(ɄnitSys).mₑ` instead of `ɄnitSys.mₑ`. `getUnitSystemModule` comes from `Cosmonstants.jl`. The docstrings of `ɄnitSys` and `UnitSys` say so. `getRestEnergy`, `getCharge`, and `getSpin` read `c²`, `e`, and `ħ` in this way; their values, types, and allocations are unchanged.

### Performance

- `getMass`, `getCorpuscleMass`, `getRestEnergy`, `getCharge`, `getChargeNumber`, `getNucleusMass`, `isNucleus`, and `isHypernucleus` no longer allocate with PDG codes, `PDGID`, or `Particle` inputs, in both unit systems, and are 10 to 30 times faster (e.g., `getRestEnergy(ɄnitSys, 11)`: 230 ns and 304 B before, 13 ns and 0 B after).
- The masses (in kg) and the charges of the particles of the catalogue of `Corpuscles.jl` are tabulated once, when the package is precompiled, as `Corpuscles.jl` does with its catalogue; nuclei and `isNucleus` are decoded from the digits of the PDG code. The values, their types, and the exceptions are unchanged, bit for bit, for the whole catalogue.
- After `Corpuscles.use_catalog_file`, the masses are read from the new catalogue at every call, as before, but without the speed-up.


---
## 0.2.0 (unreleased)

- Properties of particles from their PDG codes, in both unit systems of `UnitToggler.jl` (`ɄnitSys = UnitlessSystem()` for S.I. values, `UnitSys = UnitfullSystem()` for `Unitful` quantities, the default), with constants from `Cosmonstants.jl`: `getMass`, `getRestEnergy`, `getCharge`, `getSpin`.
- Dimensionless properties as exact rational numbers: `getChargeNumber`, `getSpinNumber`.
- `getParticleName` (TeX names, including nuclei and antinuclei) and `getPDGCode`.
- Nuclei: `getNucleusId`, `getNucleusA`, `getNucleusZ`, `getNucleusN`, `getNucleusAZ` (exported) and `getNucleusMass`, `getNucleusName`, `doesElementExist`, `createNucleusString`, `chemicalElementSymbols` (public); `getCorpuscleMass` (public) for the raw catalogue mass.
- Masses from the catalogue of `Corpuscles.jl` (PDG); nuclei are approximated by their free nucleons (binding energy neglected); untabulated masses (e.g., neutrinos) raise an `ArgumentError`.
- Predicates for classes of particles (`isLepton`, `isHadron`, `isNucleus`, `isFermion`, `isSelfConjugate`, `isScalar`, `isVector`, `isTensor`, …) and `getAntiparticle`, accepting PDG codes, `PDGID`, and `Particle`.
- Documentation, deployed to GitHub Pages.


---
## 0.1.0 (unreleased)

First version.

