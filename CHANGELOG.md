# Change Log



---
## 0.4.0 - 2026-12-29

### Exceptions

- **Breaking:** some failures that raised an `ArgumentError` now raise exceptions of their own, which are not subtypes of it: `ErrorParticleNotInCatalogue` (particle absent from the catalogue of `Corpuscles.jl`), `ErrorParticlePropertyUnknown` (untabulated mass, or unknown charge, spin, baryon number, or lepton number), and `ErrorNeutrinoNatureUnspecified` (property that depends on an unspecified neutrino nature). They are public, but not exported. Invalid arguments still raise an `ArgumentError`.

### Neutrinos

- Natures of neutrinos: `NeutrinoFamilyStandardModel`, `NeutrinoFamilyDirac`, `NeutrinoFamilyMajorana`, and `NeutrinoFamilyUnspecified` (exported), and `AbstractNeutrinoFamily` (public). `NeutrinoFamilyDirac` and `NeutrinoFamilyMajorana` take one mass, three masses, or the lightest mass and the differences of squared masses `(Δm²₂₁, Δm²₃₂)`. The masses are plain numbers in kg, `Unitful` masses, or `Unitful` rest energies; the differences are squared energies, as plain numbers in J², or `Unitful` quantities (e.g., in eV²). They store the masses as given, and their first type parameter follows them (`Real`, `Unitful.Mass`, or `Unitful.Energy`). Every rest energy must be positive and finite, except that of the lightest neutrino in the normal and inverted hierarchies, which can be zero.
- `getMass`, `getRestEnergy`, `isSelfConjugate`, and `getAntiparticle` accept a nature as their last argument, e.g., `getMass(12, NeutrinoFamilyStandardModel())`. Without it, they are unchanged: the masses of neutrinos are still unknown (`ErrorParticlePropertyUnknown`).
- `getNeutrinoRestEnergy` and `getNeutrinoHelicities` (exported).
- `getNeutrinoFlavour` (public): 1, 2, or 3 for the electron, muon, and tau flavours.
- The hierarchy of the masses is a trait of a family, the parameter `H` of `AbstractNeutrinoFamily{H}`, given to the constructors of `NeutrinoFamilyDirac` and `NeutrinoFamilyMajorana` as the last argument, checked against the masses, and returned by `getNeutrinoMassHierarchy` (exported): `NeutrinoMassHierarchyNormal`, `NeutrinoMassHierarchyInverted`, `NeutrinoMassHierarchyDegenerate` (one mass for the three neutrinos, and the Standard Model), or `NeutrinoMassHierarchyUnspecified` (exported), subtypes of `AbstractNeutrinoMassHierarchy` (public).

### Quantum numbers

- `getBaryonNumber`, `getLeptonNumber`, `getElectronNumber`, `getMuonNumber`, and `getTauNumber`, exact numbers obtained from the PDG code.
- `isSpeciesKnown` tests whether these numbers follow from the PDG code; if they do not (e.g., for diquarks, leptoquarks, and supersymmetric particles), the functions above raise an `ErrorParticlePropertyUnknown`.

### Particles beyond the Standard Model

- `isBSM`, and predicates for classes of particles: `isFourthGeneration`, `isLeptoquark`, `isDarkMatter`, `isSupersymmetric`, `isRHadron`, `isTechnicolour`, `isExcitedFermion`, `isHiddenValley`, and `isKaluzaKlein`.

### Properties

- **Breaking:** `getSpinNumber` (and therefore `getSpin`, `isFermion`, `isBoson`, `isScalar`, `isVector`, and `isTensor`) no longer gives supersymmetric particles the spins of their Standard Model partners: it returns 0 for squarks and sleptons, 1/2 for the gluino, the neutralinos, and the charginos, and 3/2 for the gravitino. For R-hadrons, other supersymmetric codes, the reggeon (110), the pomeron (990), and the odderon (9990), it raises an `ErrorParticlePropertyUnknown`.
- **Breaking:** `getChargeNumber` (and therefore `getCharge` and `isCharged`) gives the R-mesons of a down-type squark and an up-type antiquark their charge of -1 instead of +1 (+1 instead of -1 for negative codes), and the charges of the generic dark-matter states ±52 to ±60 are now unknown (`ErrorParticlePropertyUnknown`, and `isCharged` is `false`).

### Nuclei

- **Breaking:** `getNucleusA`, `getNucleusZ`, `getNucleusN`, `getNucleusAZ`, and `doesElementExist` raise an `ArgumentError` for particles that are not nuclei; before, they returned `nothing` or raised a `MethodError`.
- **Breaking:** `getNucleusN` no longer counts the hyperons of hypernuclei as neutrons (e.g., 1 instead of 2 for the hypertriton).
- **Breaking:** codes with mass number zero (e.g., 1000000000) are no longer nuclei for `isNucleus`, so that `getMass` raises an `ErrorParticleNotInCatalogue` instead of returning zero.
- `getParticleName` names systems of more than one neutron `^{A}_{0}\text{n}`, instead of giving them the name of the neutron.

### Identification

- **Breaking:** `isLepton` is `false` for sleptons, which have spin 0.

### Documentation

- New pages on neutrinos, on baryon and lepton numbers, on particles beyond the Standard Model, and on exceptions.
- Corrected statements on Q-ball codes (absent from the numbering scheme of the PDG), R-hadrons, the neutrino of a fourth generation, the reading of neutrino codes as mass states, `getCorpuscleName`, and the example of orbital angular momentum.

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

