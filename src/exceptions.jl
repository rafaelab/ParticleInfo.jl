public
	ErrorParticleNotInCatalogue,
	ErrorParticlePropertyUnknown,
	ErrorNeutrinoNatureUnspecified


###################################################################################################
#                                           exceptions                                            #
###################################################################################################


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	ErrorParticleNotInCatalogue <: Exception

A particle is not in the catalogue of `Corpuscles.jl`, which is needed, e.g., for its mass and its name.
It does not mean that the particle does not exist: e.g., ⁴He (PDG code 1000020040), like all nuclei with their nuclear-style codes, is not in the catalogue.

# Fields
- `code` [`Int`]: PDG code that was looked up in the catalogue (the absolute value, for the masses)
"""
struct ErrorParticleNotInCatalogue <: Exception
	code::Int
end


Base.showerror(io::IO, exception::ErrorParticleNotInCatalogue) = begin
	return print(io, "ErrorParticleNotInCatalogue: the particle with PDG code $(exception.code) is not in the catalogue of Corpuscles.jl.")
end



# ----------------------------------------------------------------------------------------------- #
#
@doc """
	ErrorParticlePropertyUnknown <: Exception

A property of a particle is unknown: it is not tabulated (`:mass`), or it cannot be determined from the PDG code (`:charge`, `:spin`, `:baryonNumber`, and `:leptonNumber`).

# Fields
- `code` [`Int`]: PDG code of the particle
- `property` [`Symbol`]: the unknown property
"""
struct ErrorParticlePropertyUnknown <: Exception
	code::Int
	property::Symbol
end



Base.showerror(io::IO, exception::ErrorParticlePropertyUnknown) = begin
	return print(io, "ErrorParticlePropertyUnknown: the $(_propertyNames[exception.property]) of the particle with PDG code $(exception.code) is unknown: it $(exception.property == :mass ? "is not tabulated in Corpuscles.jl" : "cannot be determined from the code").")
end

# ----------------------------------------------------------------------------------------------- #
#
@doc """
	ErrorNeutrinoNatureUnspecified <: Exception

A property of a neutrino depends on its nature, which is [`NeutrinoFamilyUnspecified`](@ref).

# Fields
- `code` [`Int`]: PDG code of the neutrino
- `property` [`Symbol`]: the property that depends on the nature (`:restEnergy`, also for the mass, `:helicity`, or `:selfConjugacy`)
"""
struct ErrorNeutrinoNatureUnspecified <: Exception
	code::Int
	property::Symbol
end

Base.showerror(io::IO, exception::ErrorNeutrinoNatureUnspecified) = begin
	return print(io, "ErrorNeutrinoNatureUnspecified: the $(_propertyNames[exception.property]) of the neutrino with PDG code $(exception.code) depends on its nature, which is unspecified: choose one, e.g., NeutrinoFamilyStandardModel().")
end


###################################################################################################
#                                             helpers                                             #
###################################################################################################


@doc """
	_propertyNames

Names of the properties that the exceptions of the package refer to.
"""
const _propertyNames = (
	mass = "mass",
	charge = "charge",
	spin = "spin",
	baryonNumber = "baryon number",
	leptonNumber = "lepton number",
	restEnergy = "rest energy",
	helicity = "helicity",
	selfConjugacy = "self-conjugacy"
)


# ----------------------------------------------------------------------------------------------- #
