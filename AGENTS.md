# Repository Instructions: ParticleInfo.jl

These instructions apply throughout the repository and add to my global ones.
Preserve the conventions below; existing inconsistencies are not a reason to replace them with generic defaults.


## Scope

ParticleInfo.jl is a thin, fast layer over Corpuscles.jl: properties of particles (mass, rest energy, charge, spin, names, classes, antiparticles) and of nuclei, from their PDG codes.
Inputs are particle identifiers, never physical quantities: `ParticleType = Union{Particle, PDGID, Integer}` (`src/types.jl`).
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
- `types.jl`: `ParticleType`.
- `catalogue.jl`: lookup tables of masses (kg, `Float64`) and three-charges, built from the catalogue of Corpuscles.jl when the package is precompiled; `_isCatalogueCurrent()` detects `Corpuscles.use_catalog_file`, after which the masses are read from the new catalogue at every call (correct, but slower).
- `nucleus.jl`: nuclei decoded from the digits of their PDG codes (`±10LZZZAAAI`); nuclear masses are the sum of the free-nucleon masses (binding energy neglected).
- `utils.jl`: predicates (`isLepton`, `isNucleus`, …) and `getAntiparticle`.
- `properties.jl`: `getMass`, `getRestEnergy`, `getCharge`, `getSpin`, and their dimensionless counterparts.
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
- Untabulated masses (e.g., neutrinos), unknown codes, hypernuclei where unsupported, and nonexistent elements raise an `ArgumentError`; do not return `NaN` or a placeholder instead.
- A change to the catalogue tables must keep values, types, and exceptions unchanged, and must keep working after `Corpuscles.use_catalog_file`.


## Environment & Git Worktree Rules
1. **Strict Path Boundaries:** Never create, move, or operate on Git repositories or worktrees inside cloud-synced folders (such as Dropbox, OneDrive, iCloud, or Google Drive). Keep all repositories and worktrees strictly inside local, unsynced directories (e.g., `~/dev` or `C:\Projects`).
2. **Worktree Creation:** When creating a new Git worktree, always place it in a sibling directory outside any synced path using `git worktree add ../<branch-name> <branch-name>`. Never nest a worktree inside the main repository folder.
3. **Sequential Git Commands:** Never run parallel or background Git commands (e.g., running `git status`, `git checkout`, or `git commit` simultaneously). Wait for one Git process to finish before starting another to avoid `index.lock` collisions.
4. **Lock File Handling:** If a `.git/index.lock` error occurs, stop immediately. Do not delete lock files automatically or force-push; inspect running processes first and report the state to the user.
5. **Pre-Flight Check:** Before modifying files or creating worktrees, verify the current working directory (`pwd`) is not inside a Dropbox directory.
