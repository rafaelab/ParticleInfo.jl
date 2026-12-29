# ----------------------------------------------------------------------------------------------- #
#
# the exception thrown by f, to inspect its fields
_catchException(f) = try
	f()
	nothing
catch exception
	exception
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "exceptions: fields" begin
	# -39 is looked up in the catalogue as 39 for its mass, but as it is for its name
	@test _catchException(() -> getMass(-39)) === ErrorParticleNotInCatalogue(39)
	@test _catchException(() -> getParticleName(39)) === ErrorParticleNotInCatalogue(39)
	@test _catchException(() -> getMass(-12)) === ErrorParticlePropertyUnknown(-12, :mass)
	@test _catchException(() -> getChargeNumber(4110000)) === ErrorParticlePropertyUnknown(4110000, :charge)
	@test _catchException(() -> getSpinNumber(-1000020040)) === ErrorParticlePropertyUnknown(-1000020040, :spin)
	@test _catchException(() -> getBaryonNumber(42)) === ErrorParticlePropertyUnknown(42, :baryonNumber)
	@test _catchException(() -> getLeptonNumber(-42)) === ErrorParticlePropertyUnknown(-42, :leptonNumber)
	@test _catchException(() -> getMass(-14, NeutrinoFamilyUnspecified())) === ErrorNeutrinoNatureUnspecified(-14, :restEnergy)
	@test _catchException(() -> getNeutrinoHelicities(12, NeutrinoFamilyUnspecified())) === ErrorNeutrinoNatureUnspecified(12, :helicity)
	@test _catchException(() -> getAntiparticle(16, NeutrinoFamilyUnspecified())) === ErrorNeutrinoNatureUnspecified(16, :selfConjugacy)
end


# ----------------------------------------------------------------------------------------------- #
#
@testset "exceptions: messages" begin
	@test sprint(showerror, ErrorParticleNotInCatalogue(39)) == "ErrorParticleNotInCatalogue: the particle with PDG code 39 is not in the catalogue of Corpuscles.jl."
	@test sprint(showerror, ErrorParticlePropertyUnknown(12, :mass)) == "ErrorParticlePropertyUnknown: the mass of the particle with PDG code 12 is unknown: it is not tabulated in Corpuscles.jl."
	@test sprint(showerror, ErrorParticlePropertyUnknown(42, :baryonNumber)) == "ErrorParticlePropertyUnknown: the baryon number of the particle with PDG code 42 is unknown: it cannot be determined from the code."
	@test sprint(showerror, ErrorNeutrinoNatureUnspecified(12, :restEnergy)) == "ErrorNeutrinoNatureUnspecified: the rest energy of the neutrino with PDG code 12 depends on its nature, which is unspecified: choose one, e.g., NeutrinoFamilyStandardModel()."
	for property ∈ keys(ParticleInfo._propertyNames)
		@test ! isempty(sprint(showerror, ErrorParticlePropertyUnknown(1, property)))
	end
end


# ----------------------------------------------------------------------------------------------- #
