###################################################################################################
#                                 lookup tables of the catalogue                                  #
###################################################################################################


@doc """
	_catalogueSource

Dictionary of the catalogue of `Corpuscles.jl` (`Corpuscles.catalog.particle_dict`) from which the lookup tables [`_catalogueMasses`](@ref) and [`_catalogueThreeCharges`](@ref) were built.
`Corpuscles.jl` reads its catalogue when it is precompiled, as a constant of the module, and so are these tables, so that they cannot be stale or empty in a precompiled image.
`Corpuscles.use_catalog_file` replaces this dictionary at run time; see [`_isCatalogueCurrent`](@ref).
"""
const _catalogueSource = Corpuscles.catalog.particle_dict


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	_getCatalogueParticleMass(particle)

Mass of a `Particle` of the catalogue of `Corpuscles.jl`, in kg, as a `Float64` (negative if it is not tabulated).
The conversion from MeV/c² is resolved at run time, since the type of the mass is not concrete in a `Particle`.
"""
@inline _getCatalogueParticleMass(particle::Particle) = begin
	M = typeof(1.0 * u"kg")
	return ustrip(convert(M, particle.mass.value)::M)
end


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	_catalogueMasses

Masses of the particles in the catalogue of `Corpuscles.jl`, in kg, as `Float64`, indexed by their PDG codes (antiparticles included).
Each mass is converted once from the value of the catalogue (in MeV/c²) by [`_getCatalogueParticleMass`](@ref), which [`getCorpuscleMass`](@ref) used to do at every call, so that the values are the same, bit for bit.
The particles whose mass is not tabulated, for which the catalogue stores the placeholder -1 MeV/c², have a negative entry.
"""
const _catalogueMasses = Dict{Int, Float64}(Int(pdgid.value) => _getCatalogueParticleMass(particle) for (pdgid, particle) ∈ _catalogueSource)


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	_catalogueThreeCharges

Three times the charge numbers, as `Int`, of the particles in the catalogue of `Corpuscles.jl`, indexed by their PDG codes (antiparticles included).
They are computed once by `Corpuscles.threecharge`, which determines the charge from the PDG code, not from the catalogue (see [`getChargeNumber`](@ref)): the catalogue only provides the list of codes.
Codes whose charge cannot be determined are left out.
"""
const _catalogueThreeCharges = Dict{Int, Int}(Int(pdgid.value) => Int(Corpuscles.threecharge(pdgid)) for pdgid ∈ keys(_catalogueSource) if ! isnothing(Corpuscles.threecharge(pdgid)))


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	_isCatalogueCurrent()

Test whether the catalogue of `Corpuscles.jl` is still the one from which the lookup tables were built (see [`_catalogueSource`](@ref)).
It is not after `Corpuscles.use_catalog_file`, which replaces the catalogue (e.g., by that of another year); the masses are then read from the new catalogue, as before the tables existed, but without their speed.
Changes made in place to the dictionary of the catalogue are not detected.
"""
@inline _isCatalogueCurrent() = Corpuscles.catalog.particle_dict === _catalogueSource


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	_getCatalogueMass(code)

Mass of the particle with PDG code `code` in the catalogue of `Corpuscles.jl`, in kg, as a `Float64` (negative if it is not tabulated).
It is read from [`_catalogueMasses`](@ref) if the catalogue is current (see [`_isCatalogueCurrent`](@ref)) and contains `code`; otherwise, it is read from the catalogue itself, which raises the errors of [`_getCatalogueParticle`](@ref) (e.g., an `ArgumentError` if `code` is not in the catalogue).
"""
@inline _getCatalogueMass(code::Integer) = begin
	_isCatalogueCurrent() || return _getCatalogueParticleMass(_getCatalogueParticle(code))
	return get(() -> _getCatalogueParticleMass(_getCatalogueParticle(code)), _catalogueMasses, code)
end


# ----------------------------------------------------------------------------------------------- #
