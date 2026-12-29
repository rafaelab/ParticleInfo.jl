# Exceptions

```@meta
CurrentModule = ParticleInfo
```

```@setup exceptions
using ParticleInfo
```

When a property cannot be given, the package raises an exception instead of returning `NaN`, zero, or another placeholder, which could propagate unnoticed through a calculation.
It distinguishes *why* the value is missing, so that each case can be handled differently.


## The exception types

The three types are public but not exported, so they are written as `ParticleInfo.ErrorParticleNotInCatalogue`, and so on.
They are direct subtypes of `Exception`.

| Type | Meaning | Fields |
| --- | --- | --- |
| [`ErrorParticleNotInCatalogue`](@ref) | the catalogue of `Corpuscles.jl` has no entry for the particle, which is needed, e.g., for its mass or name | `code` |
| [`ErrorParticlePropertyUnknown`](@ref) | the mass is not tabulated, or a charge, spin, baryon number, or lepton number does not follow from the code | `code`, `property` |
| [`ErrorNeutrinoNatureUnspecified`](@ref) | a property depends on the [nature of a neutrino](neutrinos.md), and it is [`NeutrinoFamilyUnspecified`](@ref) | `code`, `property` |

"Not in the catalogue" does not mean "does not exist": ⁴He (code 1000020040), like all nuclei with their nuclear-style codes, is not in the catalogue, and the package builds its mass and name instead.
For masses, the `code` of this exception is the absolute value of the PDG code.

The field `property` is a `Symbol`: `:mass`, `:charge`, `:spin`, `:baryonNumber`, or `:leptonNumber` for an [`ErrorParticlePropertyUnknown`](@ref), and `:restEnergy` (also for the mass), `:helicity`, or `:selfConjugacy` for an [`ErrorNeutrinoNatureUnspecified`](@ref).

```@example exceptions
for f in (() -> getMass(39), () -> getMass(12), () -> getMass(12, NeutrinoFamilyUnspecified()))
    try
        f()
    catch exception
        showerror(stdout, exception)
        println()
    end
end
```

Note the last two cases: a neutrino mass requested *without* a nature is unknown in the catalogue, whereas one requested with the unspecified nature reports that a choice is missing.


## Invalid arguments

Requests that make no sense, or that the package does not support, raise an `ArgumentError`, e.g.:
- a neutrino mass that is not positive and finite, or a mixture of plain and `Unitful` masses;
- a neutrino function applied to a particle that is not one of the three known neutrinos;
- a nuclear function applied to a particle that is not a nucleus;
- the mass or name of a hypernucleus.

A code outside the range of `Int32` (in which `Corpuscles.jl` stores codes) raises an `InexactError` in the functions that test for nuclei, such as [`getMass`](@ref).


## Handling them

Catch the types that you expect, and rethrow everything else.
For instance, to tabulate the masses that are available:

```@example exceptions
function massOrNothing(id)
    try
        return getMass(id)
    catch exception
        exception isa Union{ParticleInfo.ErrorParticleNotInCatalogue, ParticleInfo.ErrorParticlePropertyUnknown} || rethrow()
        return nothing
    end
end

massOrNothing.((11, 12, 39))
```

For baryon and lepton numbers, testing with [`isSpeciesKnown`](@ref) beforehand avoids exceptions altogether.

The fields identify what failed:

```@example exceptions
try
    getLeptonNumber(42)
catch exception
    exception isa ParticleInfo.ErrorParticlePropertyUnknown || rethrow()
    exception.code, exception.property
end
```
