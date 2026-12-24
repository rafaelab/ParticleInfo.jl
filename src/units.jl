public
	ɄnitSys,
	UnitSys


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	ɄnitSys

Unitless system of `UnitToggler.jl` (an instance of `UnitlessSystem`).
Passed as the first argument of a function returning a dimensional quantity, it selects plain numbers, which are always S.I. values (never natural units).
Its constants are the unitless constants of `Cosmonstants.jl`, read with `getUnitSystemModule` (e.g., `getUnitSystemModule(ɄnitSys).mₑ`, in kg).
"""
const ɄnitSys = UnitlessSystem()


# ----------------------------------------------------------------------------------------------- #
#
@doc """
	UnitSys

Unitful system of `UnitToggler.jl` (an instance of `UnitfullSystem`).
Passed as the first argument of a function returning a dimensional quantity, it selects `Unitful` quantities; this is the default.
Its constants are the unitful constants of `Cosmonstants.jl`, read with `getUnitSystemModule` (e.g., `getUnitSystemModule(UnitSys).mₑ`).
"""
const UnitSys = UnitfullSystem()


# ----------------------------------------------------------------------------------------------- #
