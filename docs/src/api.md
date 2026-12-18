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
isALP
isDyon
isQBall
isGraviton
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
_catalogueSource
_catalogueMasses
_catalogueThreeCharges
_getCatalogueParticleMass
_getCatalogueMass
_isCatalogueCurrent
```
