class_name Bestiario
## Números de cada enemigo. `paso` son los m/s a los que sus pies no patinan al ritmo normal.

const FICHAS := {
	"orco": {"nombre": "Drogath, orco de guerra", "modelo": "orco", "escala": 1.0, "vida": 180.0, "radio": 0.5, "alto": 2.3,
		"ver": 11.0, "correa": 21.0, "alcance": 2.2, "vel": 2.7, "vuelve": 1.55, "dano": 18.0,
		"quieto": "Idle", "anda": "Walk", "paso": 1.55, "ataca": "Attack", "desde": 0.35, "impacto": 0.80, "fin": 1.65, "empuje": 2.2,
		"descanso": 0.9, "entereza": 2.2, "pasos": 2.0, "tono": 1.0, "peso": 1.0},
	"lobo": {"nombre": "Lobo del Umbral", "modelo": "lobo", "escala": 0.95, "vida": 42.0, "radio": 0.42, "alto": 1.0,
		"ver": 10.0, "correa": 19.0, "alcance": 1.9, "vel": 4.1, "vuelve": 1.3, "dano": 8.0,
		"quieto": "Idle", "anda": "Trot", "paso": 1.3, "corre": "Run", "paso_corre": 4.0, "ataca": "Bite", "desde": 0.0, "impacto": 0.42, "fin": 0.95, "empuje": 4.5,
		"descanso": 1.5, "entereza": 0.9, "pasos": 2.0, "tono": 1.75, "peso": 0.35},
}
