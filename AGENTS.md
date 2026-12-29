# Repository Instructions: ParticleInfo.jl

These instructions apply throughout the repository and add to my global ones.
Preserve the conventions below; existing inconsistencies are not a reason to replace them with generic defaults.


## Scope

ParticleInfo.jl is a thin, fast layer over Corpuscles.jl: properties of particles (mass, rest energy, charge, spin, names, classes, antiparticles) and of nuclei, from their PDG codes.
Inputs are particle identifiers, never physical quantities: `ParticleType = Union{Particle, PDGID, Integer}` (`src/types.jl`); the only exception is the masses (or rest energies), and the differences of squared masses, given to the natures of neutrinos (`src/neutrinos.jl`).
Constants come from Cosmonstants.jl; the unit systems and `unitifyQuantity` come from UnitToggler.jl.


## Commands

```sh
julia --project=. --startup-file=no -e 'using Pkg; Pkg.test()'
julia --project=docs --startup-file=no -e 'using Pkg; Pkg.instantiate(); include("docs/make.jl")'
```

- Cosmonstants.jl and UnitToggler.jl are tracked from their `main` branches through `[sources]`, so upstream changes can break this package without any change to `[compat]`. After they move, run `Pkg.update(["UnitToggler", "Cosmonstants"])` in both environments; `Manifest.toml` and `docs/Manifest.toml` are git-ignored.
- The docs run doctests (`doctest = true`) and require every exported name to appear in a page (`checkdocs = :exports`). Deployment is skipped locally; the warning saying so is expected.


## Architecture

- `units.jl`: the package's own constants `ɄnitSys = UnitlessSystem()` and `UnitSys = UnitfullSystem()` (public); UnitToggler.jl 0.4 no longer defines these names, and those of Cosmonstants.jl are the same singletons.
- `types.jl`: `ParticleType`, and the aliases of the masses and energies given to the natures of neutrinos.
- `exceptions.jl`: the exception types of the package.
- `catalogue.jl`: lookup tables of masses (kg, `Float64`) and three-charges, built from the catalogue of Corpuscles.jl when the package is precompiled; `_isCatalogueCurrent()` detects `Corpuscles.use_catalog_file`, after which the masses are read from the new catalogue at every call (correct, but slower).
- `nucleus.jl`: nuclei decoded from the digits of their PDG codes (`±10LZZZAAAI`); nuclear masses are the sum of the free-nucleon masses (binding energy neglected).
- `utils.jl`: predicates (`isLepton`, `isNucleus`, …) and `getAntiparticle`.
- `properties.jl`: `getMass`, `getRestEnergy`, `getCharge`, `getSpin`, and their dimensionless counterparts.
- `neutrinos.jl`: the natures of neutrinos (`AbstractNeutrinoFamily{H}`), with the hierarchy of their masses as a trait `H`, and their rest energies and helicities.
- `bsm.jl`: predicates for particles beyond the Standard Model.
- `conservation.jl`: baryon and lepton numbers.
- `precompile.jl`: the PrecompileTools workload; it fails at precompilation if a property function breaks.
- Each file opens with its `export` and `public` blocks. Tests mirror the source files.


## Units

Plain numbers are S.I. values (kg, J, C, J s), never natural units or `c = 1`.
Because the inputs carry no units, the unit system of the **output** is an explicit first argument, and the unitful system is the default:

```julia
@inline getCharge(U::AbstractUnitSystem, id::ParticleType) = unitifyQuantity(U, getChargeNumber(id) * U.e, u"C")
@inline getCharge(id::ParticleType) = getCharge(UnitSys, id)
```

- Read constants as `U.name` (e.g., `U.c²`), a shorthand for `getUnitSystemModule(U).name`. Cosmonstants.jl (≥ 1.5.2) defines it by deliberate type piracy (`Base.getproperty` on the unit systems of UnitToggler.jl), which is accepted here; do not define such methods in this package.
- Pass the result through `unitifyQuantity(U, x, unit)` with a literal S.I. unit, so that the output unit is fixed in both systems.
- Dimensionless properties (`getChargeNumber`, `getSpinNumber`) return exact `Rational`s and ignore `U`.
- Do not strip units or write numerical values of constants to get around dispatch or dimension errors. Do not reimplement the unit systems, `getUnitSystem`, or the constant namespaces here: they belong to UnitToggler.jl and Cosmonstants.jl.


## Invariants enforced by the tests

- Masses and charges are identical (`===`) to those of Corpuscles.jl for the whole catalogue, and to the free-nucleon sum for nuclei.
- `getMass`, `getCorpuscleMass`, `getNucleusMass`, `getRestEnergy`, `getCharge`, `getChargeNumber`, `isNucleus`, and `isHypernucleus` do not allocate, in both unit systems and for PDG codes, `PDGID`, and `Particle`; the property functions are type-stable (`@inferred`).
- Untabulated masses (e.g., neutrinos) and unknown numbers raise an `ErrorParticlePropertyUnknown`, codes absent from the catalogue an `ErrorParticleNotInCatalogue`, and unspecified neutrino natures an `ErrorNeutrinoNatureUnspecified`; invalid arguments, hypernuclei where unsupported, and nonexistent elements raise an `ArgumentError`. Do not return `NaN` or a placeholder instead.
- A change to the catalogue tables must keep values, types, and exceptions unchanged, and must keep working after `Corpuscles.use_catalog_file`.


## Environment & Git Worktree Rules
1. **Cloud-synced repositories:** Work in this Dropbox/ProtonDrive/GoogleDrive repository is permitted. Avoid concurrent Git operations on the same repository from other processes or devices, and do not proceed if Dropbox reports sync conflicts affecting the repository; report them to the user.
2. **Worktree creation:** Prefer a local, unsynced directory such as `~/dev` for new worktrees; never nest a worktree inside the main repository folder. Inspect the existing worktrees before creating one, and do not remove or alter another worktree without the user's permission.
3. **Sequential Git commands:** Never run parallel or background Git commands (e.g., `git status`, `git checkout`, or `git commit`) on this repository or its worktrees. Wait for one Git process to finish before starting another to avoid lock collisions.
4. **Lock file handling:** If a Git lock error occurs, stop the affected operation. Do not delete lock files automatically or retry destructively; inspect running processes first and report the state to the user. Never force-push.
5. **Pre-flight check:** Before modifying files or creating worktrees, verify the working directory and run `git status --short`. Preserve existing changes and do not reset, discard, or overwrite them without the user's permission.
