class_name MathUtil
extends Node


## Given the sequence
## [code]x[0] = base; x[n] = (x[n-1] + add) * damp[/code]
## in a continuous form, compute [code]x[dt][/code].
static func add_damp(
		base: Variant, add: Variant,
		damp: float, dt: float) -> Variant:
	var damp_pow := pow(damp, dt)
	return add * damp * (1.0 - damp_pow) / (1.0 - damp) + base * damp_pow


## Compute a geometric convergence of a scalar or vector value from [param from]
## to [param to], at a ratio of [param convergence] over [param dt] temporal
## units.
## [br][br]
## This is a continuous form of the sequence
## [code]x[0] = from; x[n] = (to - x[n-1]) * convergence[/code] at
## [code]x[dt][/code].
static func geo_converge(
		from: Variant, to: Variant,
		convergence: float, dt: float) -> Variant:
	return to - (to - from) * pow(1.0 - convergence, dt)


## Returns true if two vectors are "basically" equal.
static func vec_fuzzy_eq(a: Variant, b: Variant) -> bool:
	return (a - b).length_squared() < 1e-8
