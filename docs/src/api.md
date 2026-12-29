# API

```@meta
CurrentModule = ParticleInfo
```

```@index
Pages = ["api.md"]
```


## Types and unit systems

```@docs
ParticleType
ɄnitSys
UnitSys
```


## Properties

```@docs
getPDGCode
getParticleName
getMass
getRestEnergy
getCharge
getChargeNumber
getSpin
getSpinNumber
getCorpuscleMass
```


## Nuclei

```@docs
chemicalElementSymbols
getNucleusName
getNucleusId
getNucleusA
getNucleusZ
getNucleusN
getNucleusAZ
getNucleusMass
doesElementExist
createNucleusString
```


## Identification

```@docs
isLepton
isQuark
isMeson
isBaryon
isHadron
isGaugeBoson
isFundamental
isPhoton
isElectron
isNeutrino
isProton
isNeutron
isMuon
isNucleon
isNucleus
isHypernucleus
isHiggs
isFermion
isBoson
isScalar
isVector
isTensor
isSelfConjugate
isCharged
getAntiparticle
```


## Beyond the Standard Model

```@docs
isBSM
isFourthGeneration
isLeptoquark
isDarkMatter
isSupersymmetric
isRHadron
isTechnicolour
isExcitedFermion
isHiddenValley
isKaluzaKlein
isALP
isDyon
isQBall
isGraviton
```


## Neutrinos

```@docs
AbstractNeutrinoFamily
NeutrinoFamilyUnspecified
NeutrinoFamilyStandardModel
NeutrinoFamilyDirac
NeutrinoFamilyMajorana
getNeutrinoRestEnergy
getNeutrinoHelicities
getNeutrinoFlavour
AbstractNeutrinoMassHierarchy
NeutrinoMassHierarchyNormal
NeutrinoMassHierarchyInverted
NeutrinoMassHierarchyDegenerate
NeutrinoMassHierarchyUnspecified
getNeutrinoMassHierarchy
```


## Additive quantum numbers

```@docs
isSpeciesKnown
getBaryonNumber
getLeptonNumber
getElectronNumber
getMuonNumber
getTauNumber
```


## Exceptions

```@docs
ErrorParticleNotInCatalogue
ErrorParticlePropertyUnknown
ErrorNeutrinoNatureUnspecified
```


## Internals

These names are not part of the public API and may change without notice.

```@docs
_generateIsParticleDocString
_getNucleusMass
_checkIsNucleus
_checkIsHypernucleus
_getCatalogueParticle
_getNucleusAZ
_isNucleusCode
_getThreeCharge
_getSquarkMesonThreeCharge
_getSupersymmetricSpinNumber
_catalogueSource
_catalogueMasses
_catalogueThreeCharges
_getCatalogueParticleMass
_getCatalogueMass
_isCatalogueCurrent
_getModelDigits
_checkIsSpeciesKnown
getLeptonFlavourNumber
_isNeutrinoSelfConjugate
MaybeUnitful
MassLike
EnergyLike
SquaredEnergyLike
_buildNeutrinoMasses
_isMassHierarchyConsistent
_computeNeutrinoMasses
_computeHeavierMass
_computeNeutrinoRestEnergy
_propertyNames
```
