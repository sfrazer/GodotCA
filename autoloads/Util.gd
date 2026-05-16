extends Node

const _TIERS: Array = [
	[1e99, "DTg"], [1e96, "UTg"], [1e93, "Tg"],
	[1e90, "NoVg"], [1e87, "OcVg"], [1e84, "SpVg"], [1e81, "SxVg"],
	[1e78, "QiVg"], [1e75, "QaVg"], [1e72, "TVg"], [1e69, "DVg"], [1e66, "UVg"], [1e63, "Vg"],
	[1e60, "NoDc"], [1e57, "OcDc"], [1e54, "SpDc"], [1e51, "SxDc"],
	[1e48, "QiDc"], [1e45, "QaDc"], [1e42, "TDc"], [1e39, "DDc"], [1e36, "UDc"], [1e33, "Dc"],
	[1e30, "No"], [1e27, "Oc"], [1e24, "Sp"], [1e21, "Sx"], [1e18, "Qi"], [1e15, "Qa"],
	[1e12, "T"], [1e9, "B"], [1e6, "M"], [1e3, "K"],
]

static func fmt(n: float) -> String:
	if n < 1000.0:
		if n == floorf(n):
			return str(int(n))
		return "%.2f" % n
	for tier in _TIERS:
		if n >= float(tier[0]):
			return "%.2f%s" % [n / float(tier[0]), tier[1]]
	return str(int(n))

static func fmt_rate(n: float) -> String:
	if n <= 0.0:
		return ""
	return "+%s/s" % fmt(n)
