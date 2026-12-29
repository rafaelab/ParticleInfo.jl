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
The package therefore asks for it explicitly, through a *nature* (a subtype of [`AbstractNeutrinoNature`](@ref)), passed as an argument.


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
This is an approximation, adequate when the differences between the masses are irrelevant for the problem (e.g., if they are quasi-degenerate), or if the codes 12, 14, and 16 are used as labels of the three mass states.
It is not a prediction of any particular observable: different measurements involve different combinations of the ``m_i`` and of the elements of ``U``, so the number you supply should be chosen for your purpose.
The package describes neither mixing nor oscillations.

The masses themselves are not tabulated.
Oscillation experiments measure differences of squared masses, and the absolute scale is only bounded (below about 1 eV/c²).
Without a nature, the catalogue has only a placeholder, and [`getMass`](@ref) raises an [`ErrorParticlePropertyUnknown`](@ref).


## The four natures

| Nature | Rest energy | Helicities, in units of ħ | Self-conjugate |
| --- | --- | --- | --- |
| [`NeutrinoStandardModel`](@ref) | 0 | -1/2 (ν), +1/2 (ν̄) | no |
| [`NeutrinoDirac`](@ref) | ``m c^2`` | +1/2 and -1/2 | no |
| [`NeutrinoMajorana`](@ref) | ``m c^2`` | +1/2 and -1/2 | yes |
| [`NeutrinoUnspecifiedNature`](@ref) | error | error | error |

In the Standard Model as originally formulated, neutrinos are massless, so helicity is Lorentz invariant and equals chirality (up to the sign for antiparticles): only left-handed neutrinos and right-handed antineutrinos exist.

A *Dirac* neutrino acquires its mass like the other fermions, through a right-handed field that does not take part in the weak interactions.
Particle and antiparticle remain distinct.

A *Majorana* neutrino is its own antiparticle.
Its mass term does not conserve lepton number, which is why the observation of neutrinoless double-β decay would settle the question.

[`NeutrinoUnspecifiedNature`](@ref) is for code that must not make this choice silently: every property that depends on the nature raises an [`ErrorNeutrinoNatureUnspecified`](@ref).


## Constructing massive neutrinos

[`NeutrinoDirac`](@ref) and [`NeutrinoMajorana`](@ref) take either one mass, used for the three flavours, or three masses (electron, muon, and tau flavours).
Each may be a plain number, which is a mass in kg, a `Unitful` mass, or a `Unitful` energy, which is read as the rest energy ``m c^2``.

```@example neutrinos
a = NeutrinoDirac(1e-37)                      # kg
b = NeutrinoDirac(1e-37u"kg")                 # Unitful mass
c = NeutrinoMajorana(0.01u"eV", 0.02u"eV", 0.05u"eV") # rest energies
a == b, uconvert(u"eV", getRestEnergy(16, c))
```

The values above only illustrate the syntax.
Plain numbers and `Unitful` quantities cannot be mixed, and every rest energy must be positive and finite; otherwise an `ArgumentError` is raised.
Use [`NeutrinoStandardModel`](@ref) for massless neutrinos.

A plain number with `Unitful.Energy` in mind is a trap: `NeutrinoDirac(0.05)` is a mass of 0.05 kg, not of 0.05 eV/c².


## Properties that depend on the nature

The nature is the last argument of [`getMass`](@ref), [`getRestEnergy`](@ref), [`isSelfConjugate`](@ref), and [`getAntiparticle`](@ref).
For particles other than neutrinos it has no effect, so one nature can be carried through a calculation involving many species.

```@example neutrinos
dirac, majorana = NeutrinoDirac(0.05u"eV"), NeutrinoMajorana(0.05u"eV")
getMass(ɄnitSys, 14, dirac), getMass(14, NeutrinoStandardModel()), getMass(ɄnitSys, 11, dirac)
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
    getNeutrinoHelicities(12, NeutrinoStandardModel()),
    getNeutrinoHelicities(-12, NeutrinoStandardModel()),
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

A nature is a subtype of [`ParticleInfo.AbstractNeutrinoNature`](@ref AbstractNeutrinoNature) with methods for three functions:

- `getNeutrinoRestEnergy(U, nature, id)`;
- `getNeutrinoHelicities(id, nature)`;
- `isSelfConjugate(id, nature)`, which must also handle particles that are not neutrinos.

[`getMass`](@ref), [`getRestEnergy`](@ref), and [`getAntiparticle`](@ref) then follow.
As an illustration (of the interface, not a realistic model), consider neutrinos whose electron flavour is massless, while the other two are Dirac particles.
It can be built from the existing natures:

```@example neutrinos
struct NeutrinoMasslessElectron{T <: Real} <: ParticleInfo.AbstractNeutrinoNature
    massive::NeutrinoDirac{T}
end

# the existing nature that applies to a given neutrino
natureOf(nature::NeutrinoMasslessElectron, id) = ParticleInfo.getNeutrinoFlavour(id) == 1 ? NeutrinoStandardModel() : nature.massive

function ParticleInfo.getNeutrinoRestEnergy(U, nature::NeutrinoMasslessElectron, id::ParticleInfo.ParticleType)
    return getNeutrinoRestEnergy(U, natureOf(nature, id), id)
end

function ParticleInfo.getNeutrinoHelicities(id::ParticleInfo.ParticleType, nature::NeutrinoMasslessElectron)
    return getNeutrinoHelicities(id, natureOf(nature, id))
end

function ParticleInfo.isSelfConjugate(id::ParticleInfo.ParticleType, nature::NeutrinoMasslessElectron)
    return isNeutrino(id) ? isSelfConjugate(id, natureOf(nature, id)) : isSelfConjugate(id)
end

custom = NeutrinoMasslessElectron(NeutrinoDirac(0.05u"eV"))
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
