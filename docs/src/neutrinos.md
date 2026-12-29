# Neutrinos

```@meta
CurrentModule = ParticleInfo
```

```@setup neutrinos
using ParticleInfo
using Unitful
import ParticleInfo: ɄnitSys, UnitSys
```

A PDG code fixes the mass, spin, and charge-conjugation properties of an electron.
It does not do so for a neutrino: the code 12 says that a neutrino belongs to the electron flavour, but not what its mass is, which helicities it can have, or whether it is its own antiparticle.
The answers depend on the theory of the neutrino mass, which is not yet established.
The package therefore asks for it explicitly, through a *nature*, passed as an argument.
Its type is a subtype of [`AbstractNeutrinoFamily`](@ref), since it describes the three flavours together (here, a family is not one of the three generations of fermions).


## Flavour states and mass states

The codes ±12, ±14, and ±16 denote the flavour states, i.e., those produced in weak interactions together with the corresponding charged lepton.
They are superpositions of the states of definite mass,
```math
\left| \nu_\alpha \right\rangle = \sum_{i = 1}^{3} U_{\alpha i}^{*} \left| \nu_i \right\rangle , \qquad \alpha = e, \mu, \tau ,
```
where ``U`` is the unitary mixing matrix (Pontecorvo–Maki–Nakagawa–Sakata).
Oscillations show that the masses ``m_i`` differ and that ``U`` is not diagonal.
A flavour state therefore has no definite rest mass.

A nature nevertheless assigns **one effective mass to each flavour**.
This is an approximation, adequate when the differences between the masses are irrelevant for the problem (e.g., if they are quasi-degenerate), or if the codes 12, 14, and 16 are used as labels of the three mass states, as in a family with a normal or an inverted hierarchy (see [Mass hierarchy](@ref)).
It is not a prediction of any particular observable: different measurements involve different combinations of the ``m_i`` and of the elements of ``U``, so the number you supply should be chosen for your purpose.
The package describes neither mixing nor oscillations.

The masses themselves are not tabulated.
Oscillation experiments measure differences of squared masses, and the absolute scale is only bounded (below about 1 eV/c²).
Without a nature, the catalogue has only a placeholder, and [`getMass`](@ref) raises an [`ErrorParticlePropertyUnknown`](@ref).


## The four natures

| Nature | Rest energy | Helicities, in units of ħ | Self-conjugate |
| --- | --- | --- | --- |
| [`NeutrinoFamilyStandardModel`](@ref) | 0 | -1/2 (ν), +1/2 (ν̄) | no |
| [`NeutrinoFamilyDirac`](@ref) | ``m c^2`` | +1/2 and -1/2 | no |
| [`NeutrinoFamilyMajorana`](@ref) | ``m c^2`` | +1/2 and -1/2 | yes |
| [`NeutrinoFamilyUnspecified`](@ref) | error | error | error |

In the Standard Model as originally formulated, neutrinos are massless, so helicity is Lorentz invariant and equals chirality (up to the sign for antiparticles): only left-handed neutrinos and right-handed antineutrinos exist.

A *Dirac* neutrino acquires its mass like the other fermions, through a right-handed field that does not take part in the weak interactions.
Particle and antiparticle remain distinct.

A *Majorana* neutrino is its own antiparticle.
Its mass term does not conserve lepton number, which is why the observation of neutrinoless double-β decay would settle the question.

[`NeutrinoFamilyUnspecified`](@ref) is for code that must not make this choice silently: every property that depends on the nature raises an [`ErrorNeutrinoNatureUnspecified`](@ref).


## Constructing massive neutrinos

[`NeutrinoFamilyDirac`](@ref) and [`NeutrinoFamilyMajorana`](@ref) take one mass, used for the three neutrinos; three masses, for the codes ±12, ±14, and ±16; or the lightest mass and the differences of squared masses (see [Mass hierarchy](@ref)).
Each mass may be a plain number, which is a mass in kg, a `Unitful` mass, or a `Unitful` energy, which is read as the rest energy ``m c^2``.

```@example neutrinos
a = NeutrinoFamilyDirac(1e-37)                      # kg
b = NeutrinoFamilyDirac(1e-37u"kg")                 # Unitful mass
c = NeutrinoFamilyMajorana(0.01u"eV", 0.02u"eV", 0.05u"eV") # rest energies
getMass(12, a) ≈ getMass(12, b), uconvert(u"eV", getRestEnergy(16, c))
```

The masses are stored as they were given (plain numbers in kg, `Unitful` masses, or `Unitful` energies), and the first type parameter of the nature says which.
They are converted only when a property is computed.
So `a` and `b` are of different types, and `a == b` is `false`, but every function of the package gives the same values for both, in the unit system that it is asked for.

```@example neutrinos
a.masses, b.masses, c.masses
```

The values above only illustrate the syntax.
Plain numbers and `Unitful` quantities cannot be mixed, and every rest energy must be positive and finite (the lightest one can be zero, if the hierarchy is normal or inverted); otherwise an `ArgumentError` is raised.
Use [`NeutrinoFamilyStandardModel`](@ref) for massless neutrinos.

A plain number with `Unitful.Energy` in mind is a trap: `NeutrinoFamilyDirac(0.05)` is a mass of 0.05 kg, not of 0.05 eV/c².


## Mass hierarchy

Oscillations measure the differences of squared masses ``\Delta m_{ij}^2 = m_i^2 - m_j^2`` of the mass states ``\nu_1``, ``\nu_2``, and ``\nu_3``.
They give ``m_1 < m_2``, but leave two possibilities for ``\nu_3``, known as hierarchies, or orderings:

| Hierarchy | Order of the masses | ``\Delta m_{21}^2`` | ``\Delta m_{32}^2`` |
| --- | --- | --- | --- |
| [`NeutrinoMassHierarchyNormal`](@ref) | ``m_1 < m_2 < m_3`` | positive | positive |
| [`NeutrinoMassHierarchyInverted`](@ref) | ``m_3 < m_1 < m_2`` | positive | negative |

The differences and the lightest mass, which can be zero, give the three masses.
[`NeutrinoFamilyDirac`](@ref) and [`NeutrinoFamilyMajorana`](@ref) take them in this order: the lightest mass, the differences ``(\Delta m_{21}^2, \Delta m_{32}^2)``, and the hierarchy.

```@example neutrinos
normal = NeutrinoFamilyMajorana(0.01u"eV", (7.5e-5u"eV^2", 2.5e-3u"eV^2"), NeutrinoMassHierarchyNormal())
inverted = NeutrinoFamilyMajorana(0.01u"eV", (7.5e-5u"eV^2", -2.5e-3u"eV^2"), NeutrinoMassHierarchyInverted())
normal.masses, inverted.masses
```

These are round numbers, for illustration: the package does not tabulate the differences.
Take them from a measurement or from a global fit, with attention to its definitions (many quote ``\Delta m_{31}^2 = \Delta m_{32}^2 + \Delta m_{21}^2``, or only absolute values).
The differences are signed, and an `ArgumentError` is raised if they are not those of the hierarchy.
They are given as squared energies, ``\Delta m_{ij}^2 c^4``: in eV², as they are usually quoted, or as plain numbers **in J²**, even though a plain lightest mass is in kg.
The masses have the units of the lightest one.

The hierarchy is a *trait* of the family: it is part of its type, so it is known at compile time, and methods can dispatch on it, whatever the nature.

```@example neutrinos
# code of the lightest neutrino
getLightest(::ParticleInfo.AbstractNeutrinoFamily{NeutrinoMassHierarchyNormal}) = 12
getLightest(::ParticleInfo.AbstractNeutrinoFamily{NeutrinoMassHierarchyInverted}) = 16

getLightest(normal), getLightest(inverted)
```

[`getNeutrinoMassHierarchy`](@ref) returns it, for every family:

- one mass for the three neutrinos means [`NeutrinoMassHierarchyDegenerate`](@ref), which is also the hierarchy of [`NeutrinoFamilyStandardModel`](@ref), whose neutrinos are all massless;
- three masses are followed by their hierarchy, which is checked; without it, the hierarchy is [`NeutrinoMassHierarchyUnspecified`](@ref), whatever the order of the masses, because they may be effective masses of the flavours, for which it has no meaning.

```@example neutrinos
(
    getNeutrinoMassHierarchy(NeutrinoFamilyDirac(0.05u"eV")),
    getNeutrinoMassHierarchy(NeutrinoFamilyDirac(0.01u"eV", 0.02u"eV", 0.05u"eV", NeutrinoMassHierarchyNormal())),
    getNeutrinoMassHierarchy(NeutrinoFamilyDirac(0.01u"eV", 0.02u"eV", 0.05u"eV")),
)
```


## Properties that depend on the nature

The nature is the last argument of [`getMass`](@ref), [`getRestEnergy`](@ref), [`isSelfConjugate`](@ref), and [`getAntiparticle`](@ref).
For particles other than neutrinos it has no effect, so one nature can be carried through a calculation involving many species.

```@example neutrinos
dirac, majorana = NeutrinoFamilyDirac(0.05u"eV"), NeutrinoFamilyMajorana(0.05u"eV")
getMass(ɄnitSys, 14, dirac), getMass(14, NeutrinoFamilyStandardModel()), getMass(ɄnitSys, 11, dirac)
```

A nature describes only the three known flavours.
The code ±18, of a hypothetical fourth generation, satisfies [`isNeutrino`](@ref), but combined with a nature it raises an `ArgumentError`.
[`ParticleInfo.getNeutrinoFlavour`](@ref) returns the index of the flavour (1, 2, or 3).

```@example neutrinos
ParticleInfo.getNeutrinoFlavour(-14)
```


### Helicities

[`getNeutrinoHelicities`](@ref) returns the helicities that are *allowed*, from the largest to the smallest, in units of ħ.
Note that the particle comes first and the nature second, the opposite of the order in [`getNeutrinoRestEnergy`](@ref).

```@example neutrinos
(
    getNeutrinoHelicities(12, NeutrinoFamilyStandardModel()),
    getNeutrinoHelicities(-12, NeutrinoFamilyStandardModel()),
    getNeutrinoHelicities(12, dirac),
)
```

These are not probabilities.
The weak interactions produce ultra-relativistic neutrinos almost only with negative helicity, and antineutrinos with positive helicity; the other state is suppressed by a factor of order ``(m c^2 / E)^2``, where ``E`` is the energy of the neutrino.


### Self-conjugacy and the sign of the code

For Dirac neutrinos, reversing the sign of the code gives a different particle.
For Majorana neutrinos, 14 and -14 denote the same particle, and [`getAntiparticle`](@ref) returns its input unchanged, sign included.

```@example neutrinos
isSelfConjugate(14, dirac), getAntiparticle(14, dirac), isSelfConjugate(14, majorana), getAntiparticle(14, majorana), getAntiparticle(-14, majorana)
```

The sign is then only a label of how the neutrino was produced: what is conventionally called a neutrino comes with a charged antilepton, and behaves (for ultra-relativistic energies) as a left-handed state, while an "antineutrino" behaves as a right-handed one.
Consequently, `14 == -14` is `false` as a comparison of integers, even though both denote the same Majorana particle.
[`getLeptonNumber`](@ref) still reads the sign, and takes no nature (see [Baryon and lepton numbers](numbers.md)).

Without a nature, [`isSelfConjugate`](@ref) and [`getAntiparticle`](@ref) follow the catalogue of `Corpuscles.jl`, which treats neutrinos as Dirac particles.


## Defining a new nature

A nature is a subtype of [`ParticleInfo.AbstractNeutrinoFamily{H}`](@ref AbstractNeutrinoFamily), where `H` is the hierarchy of its masses, with methods for three functions:

- `getNeutrinoRestEnergy(U, nature, id)`;
- `getNeutrinoHelicities(id, nature)`;
- `isSelfConjugate(id, nature)`, which must also handle particles that are not neutrinos.

[`getMass`](@ref), [`getRestEnergy`](@ref), and [`getAntiparticle`](@ref) then follow.
As an illustration (of the interface, not a realistic model), consider neutrinos whose electron flavour is massless, while the other two are Dirac particles.
It can be built from the existing natures:

```@example neutrinos
struct NeutrinoMasslessElectron{N <: NeutrinoFamilyDirac} <: ParticleInfo.AbstractNeutrinoFamily{NeutrinoMassHierarchyUnspecified}
    massive::N
end

# the existing nature that applies to a given neutrino
natureOf(nature::NeutrinoMasslessElectron, id) = ParticleInfo.getNeutrinoFlavour(id) == 1 ? NeutrinoFamilyStandardModel() : nature.massive

function ParticleInfo.getNeutrinoRestEnergy(U, nature::NeutrinoMasslessElectron, id::ParticleInfo.ParticleType)
    return getNeutrinoRestEnergy(U, natureOf(nature, id), id)
end

function ParticleInfo.getNeutrinoHelicities(id::ParticleInfo.ParticleType, nature::NeutrinoMasslessElectron)
    return getNeutrinoHelicities(id, natureOf(nature, id))
end

function ParticleInfo.isSelfConjugate(id::ParticleInfo.ParticleType, nature::NeutrinoMasslessElectron)
    return isNeutrino(id) ? isSelfConjugate(id, natureOf(nature, id)) : isSelfConjugate(id)
end

custom = NeutrinoMasslessElectron(NeutrinoFamilyDirac(0.05u"eV"))
(
    getMass(ɄnitSys, 12, custom),
    uconvert(u"eV", getRestEnergy(14, custom)),
    getNeutrinoHelicities(12, custom),
    getAntiparticle(12, custom),
    isSelfConjugate(22, custom),
)
```

Annotating `id` with [`ParticleInfo.ParticleType`](@ref ParticleType) avoids method ambiguities with the generic methods of the package.
A method that computes a rest energy itself, instead of delegating, must honour the unit system `U`: a value in J for `ɄnitSys`, and a `Unitful` energy for `UnitSys`.
