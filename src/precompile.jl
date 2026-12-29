# ----------------------------------------------------------------------------------------------- #
#
@setup_workload begin
	ids = (11, -11, 22, 2212, 1000020040)
	natures = (NeutrinoFamilyStandardModel(), NeutrinoFamilyDirac(1e-37), NeutrinoFamilyMajorana(1e-37))

	@compile_workload begin
		for id ∈ ids
			getPDGCode(PDGID(id))
			getParticleName(id)
			getMass(ɄnitSys, id)
			getMass(UnitSys, id)
			getRestEnergy(ɄnitSys, id)
			getRestEnergy(UnitSys, id)
			getCharge(ɄnitSys, id)
			getCharge(UnitSys, id)
			isNucleus(id)
			isFermion(id)
			isSelfConjugate(id)
			getAntiparticle(id)
			getBaryonNumber(id)
			getLeptonNumber(id)
		end
		for nature ∈ natures
			getMass(ɄnitSys, 12, nature)
			getMass(UnitSys, 12, nature)
			getNeutrinoHelicities(12, nature)
			getAntiparticle(12, nature)
		end
		getSpin(ɄnitSys, 11)
		getSpin(UnitSys, 11)
	end
end


# ----------------------------------------------------------------------------------------------- #
