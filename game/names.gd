class_name Names
const A := ["Al", "Bra", "Cor", "Dag", "Ed", "Fen", "Gar", "Hal", "Is", "Jor", "Kel", "Lor", "Mar", "Nor", "Os", "Per", "Rho", "Sig", "Tor", "Ul", "Val", "Wen", "Yr", "El", "Ser", "Mi", "Thal", "Bryn", "Cae", "Dro"]
const B := ["dric", "na", "win", "mund", "ra", "len", "gar", "ia", "bert", "wyn", "da", "ric", "lia", "vor", "mir", "eth", "ssa", "dan", "ka", "rin", "las", "tha", "ran", "nor"]
const C := ["Ash", "Stone", "Fair", "Black", "Oaken", "Grey", "Wolf", "Bright", "Under", "Thorn", "Hollow", "Iron", "Red", "Frost", "Mill", "Marsh"]; const D := ["wood", "hand", "brook", "mane", "hill", "ward", "vale", "forge", "helm", "field", "barrow", "shield", "bane", "well"]
static func first(r: RandomNumberGenerator) -> String:
	return A[r.randi() % A.size()] + B[r.randi() % B.size()]
static func surname(r: RandomNumberGenerator) -> String:
	return C[r.randi() % C.size()] + D[r.randi() % D.size()]
static func full(r: RandomNumberGenerator) -> String:
	return first(r) + " " + surname(r)
