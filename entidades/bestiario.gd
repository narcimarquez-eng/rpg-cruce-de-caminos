class_name Bestiario
## Números de cada enemigo. `paso` son los m/s a los que sus pies no patinan al ritmo normal.

const FICHAS := {
	"orco": {"nombre": "Drogath, orco de guerra", "modelo": "orco", "escala": 1.0, "vida": 180.0, "radio": 0.5, "alto": 2.3,
		"ver": 11.0, "correa": 21.0, "alcance": 2.2, "vel": 2.7, "vuelve": 1.55, "dano": 18.0,
		"quieto": "Idle", "anda": "Walk", "paso": 1.55, "ataca": "Attack", "desde": 0.35, "impacto": 0.80, "fin": 1.65, "empuje": 2.2,
		"descanso": 0.9, "entereza": 2.2, "pasos": 2.0, "tono": 1.0, "peso": 1.0, "exp": 60},
	"lobo": {"nombre": "Lobo del Umbral", "modelo": "lobo", "escala": 0.95, "vida": 42.0, "radio": 0.42, "alto": 1.0,
		"ver": 10.0, "correa": 19.0, "alcance": 1.9, "vel": 4.1, "vuelve": 1.3, "dano": 8.0,
		"quieto": "Idle", "anda": "Trot", "paso": 1.3, "corre": "Run", "paso_corre": 4.0, "ataca": "Bite", "desde": 0.0, "impacto": 0.42, "fin": 0.95, "empuje": 4.5,
		"descanso": 1.5, "entereza": 0.9, "pasos": 2.0, "tono": 1.75, "peso": 0.35, "exp": 15},
	"saqueador": {"nombre": "Saqueador del Umbral", "modelo": "saqueador", "escala": 0.97, "vida": 105.0, "radio": 0.42, "alto": 2.0,
		"ver": 12.0, "correa": 20.0, "alcance": 2.1, "vel": 3.6, "vuelve": 1.4, "dano": 12.0,
		"quieto": "Idle", "anda": "Walk", "paso": 1.02, "corre": "run", "paso_corre": 5.5, "ataca": "Attack", "desde": 0.15, "impacto": 0.72, "fin": 1.40, "empuje": 2.6,
		"descanso": 1.3, "entereza": 1.4, "pasos": 2.0, "tono": 1.18, "peso": 0.7, "exp": 25},
	# `tiro`: ataca de lejos, y si te acercas a menos de `huye` recula
	"chaman": {"nombre": "Chamán del Umbral", "modelo": "chaman", "escala": 0.97, "vida": 130.0, "radio": 0.42, "alto": 2.0,
		"ver": 15.0, "correa": 20.0, "alcance": 13.0, "huye": 4.5, "vel": 3.0, "vuelve": 1.6, "dano": 14.0, "tiro": Color(0.55, 0.35, 1.0),
		"quieto": "Idle", "anda": "Walk", "paso": 1.02, "corre": "run", "paso_corre": 5.5, "ataca": "ElementalShot", "desde": 0.2, "impacto": 0.80, "fin": 1.70, "empuje": 0.0,
		"descanso": 1.5, "entereza": 1.8, "pasos": 2.0, "tono": 0.85, "peso": 0.6, "exp": 40},
	# `otro`: el ataque que intercala; con `area` golpea a su alrededor y lo avisa en el suelo
	"aldric": {"nombre": "Aldric, el caballero sin guerra", "modelo": "aldric", "escala": 1.22, "vida": 620.0, "radio": 0.5, "alto": 2.4,
		"ver": 12.0, "correa": 22.0, "alcance": 2.7, "vel": 3.3, "vuelve": 1.5, "dano": 21.0,
		"quieto": "Idle", "anda": "Walk", "paso": 1.25, "corre": "run", "paso_corre": 6.5, "ataca": "StunCombo", "desde": 1.3, "ritmo": 0.5, "impacto": 0.80, "fin": 1.60, "empuje": 3.0,
		"otro": {"ataca": "WhirlwindSpin", "desde": 0.0, "ritmo": 0.8, "impacto": 1.10, "fin": 2.0, "area": 4.2, "dano": 28.0, "empuje": 0.0},
		"empuna": {"modelo": "mandoble_hueso", "hueso": "RightHand", "en": Vector3(0, 0, 0), "giro": Vector3(90, 0, 0), "escala": 1.4},
		"descanso": 0.8, "entereza": 3.0, "pasos": 2.0, "tono": 0.8, "peso": 1.1, "exp": 120},
}
