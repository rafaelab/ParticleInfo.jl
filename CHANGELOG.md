# Change Log


## 0.1.0 (unreleased)

First version.

- Properties of particles from their PDG codes, in both unit systems of `UnitToggler.jl` (`ɄnitSys = UnitlessSystem()` for S.I. values, `UnitSys = UnitfullSystem()` for `Unitful` quantities, the default), with constants from `Cosmonstants.jl`: `getMass`, `getRestEnergy`, `getCharge`, `getSpin`.
- Dimensionless properties as exact rational numbers: `getChargeNumber`, `getSpinNumber`.
- `getParticleName` (TeX names, including nuclei and antinuclei) and `getPDGCode`.
- Nuclei: `getNucleusId`, `getNucleusA`, `getNucleusZ`, `getNucleusN`, `getNucleusAZ` (exported) and `getNucleusMass`, `getNucleusName`, `doesElementExist`, `createNucleusString`, `chemicalElementSymbols` (public); `getCorpuscleMass` (public) for the raw catalogue mass.
- Masses from the catalogue of `Corpuscles.jl` (PDG); nuclei are approximated by their free nucleons (binding energy neglected); untabulated masses (e.g., neutrinos) raise an `ArgumentError`.
- Predicates for classes of particles (`isLepton`, `isHadron`, `isNucleus`, `isFermion`, `isSelfConjugate`, `isScalar`, `isVector`, `isTensor`, …) and `getAntiparticle`, accepting PDG codes, `PDGID`, and `Particle`.
- Documentation, deployed to GitHub Pages.
