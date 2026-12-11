# Portado de: scripts/systems/controles.gd (2D v2d-final)
class_name Controles
extends RefCounted
## Controles remapeáveis e configurações salvas (V13: defaultBindings, bindingLabels, setBinding, resetBindings
## e o localStorage — aqui um ConfigFile em user://). Trabalha direto no InputMap da Godot: quem lê
## is_action_pressed("run") passa a ouvir a tecla nova sem mudar nada.
## 3D: as teclas padrão moram em PADROES (as mesmas do project.godot do 2D) e vêm as ações da câmera e do monitor.

## Arquivo das configurações. É variável só para os testes usarem outro arquivo.
static var arquivo: String = "user://configuracoes.cfg"

## [ação, rótulo] na ordem do menu (V13: bindingLabels). "guard" fica de fora: ainda não tem guarda.
const ACOES := [
	["move_up", "Mover para cima"], ["move_down", "Mover para baixo"], ["move_left", "Mover para a esquerda"],
	["move_right", "Mover para a direita"], ["run", "Correr (segurar)"], ["crouch", "Agachar (alterna)"],
	["prone", "Deitar (alterna)"], ["jump", "Pular"], ["interact", "Interagir / vasculhar / pegar"],
	["attack", "Atacar / colher"], ["morder", "Beber sangue (infectado)"], ["transform", "Alternar forma (ratos)"], ["flashlight", "Lanterna"],
	["inventory", "Inventário"], ["fabricacao", "Fabricação"], ["diario", "Diário: Missões"], ["diario_personagem", "Diário: Personagem"],
	["diario_habilidades", "Diário: Habilidades"], ["diario_comunidades", "Diário: Comunidades"], ["diario_conhecimento", "Diário: Conhecimento"], ["minimapa", "Mapa do mundo"], ["salvar_rapido", "Salvar a partida"],
	["carregar_rapido", "Carregar a partida salva"], ["menu", "Menu / configurações"],
	["camera_girar_esq", "Girar a câmera para a esquerda"], ["camera_girar_dir", "Girar a câmera para a direita"],
	["camera_zoom_mais", "Aproximar a câmera"], ["camera_zoom_menos", "Afastar a câmera"],
	["atalho_1", "Atalho 1"], ["atalho_2", "Atalho 2"], ["atalho_3", "Atalho 3"], ["atalho_4", "Atalho 4"],
	["atalho_5", "Atalho 5"], ["atalho_6", "Atalho 6"], ["atalho_7", "Atalho 7"], ["atalho_8", "Atalho 8"],
	["habilidade_1", "Habilidade 1"], ["habilidade_2", "Habilidade 2"], ["habilidade_3", "Habilidade 3"], ["habilidade_4", "Habilidade 4"],
	["painel_dev", "Painel DEV"], ["graficos", "Gráficos (laboratório de benchmark)"]]
## C4 (Victor, 11/12/2026): o painel DEV (Ctrl+F5) é o acesso às ferramentas DEV. O monitor (antes Ctrl+F7) e o
## diagnóstico (antes Ctrl+F8) saíram dos controles e abrem pelo painel; o que estiver salvo para eles no arquivo
## antigo é ignorado. O diagnóstico de áudio do menu principal usa Ctrl+F8 fixo, só no menu (MenuPrincipal).
## Ctrl+F6 só tem efeito no laboratório de benchmark; Ctrl+F9/F10 ficam reservados para a 02.5E.

## 02.5A: F1–F4 ficaram para as habilidades e 1–8 para os atalhos (versão 2). F5–F12 sozinhas são do editor da Godot
## quando o jogo roda integrado (F5/F6 rodar, F7 pausar, F8 parar, F9 pausa forçada, F10–F12 depurador), então as
## ferramentas DEV e o salvar/carregar rápido usam Ctrl+F5…Ctrl+F10 (versão 3; conferido no editor 4.7 em 03/12/2026).
## Quem tinha o arquivo antigo recebe as teclas novas dessas ações uma vez; as outras trocas do jogador ficam.
## Versão 4 (revisão da HUD, 08/12/2026): Inventário I → B, Fabricação Tab → I (Tab fica livre) e Beber sangue B → V
## (B era dele; a ação ainda não tem efeito). Só migra quem ainda estava no padrão antigo e só se a tecla nova estiver
## livre: personalização do jogador nunca é sobrescrita.
## Versão 5 (Victor, 09/12/2026): Inventário B → I e Fabricação I → B (troca entre as duas), com a mesma regra.
## Versão 6 (Victor, 11/12/2026; C3): atalhos individuais do diário (J Missões, P Personagem, K Habilidades,
## O Comunidades, L Conhecimento). Ações novas: quem tem arquivo antigo e já usa uma dessas teclas em outra ação
## continua com a sua; a ação nova fica sem tecla ("—" na tela de controles), nunca rouba a do jogador.
const VERSAO_TECLAS: int = 6
const NOVAS_V6: Array[String] = ["diario_personagem", "diario_habilidades", "diario_comunidades", "diario_conhecimento"]
const MIGRAR_V4: Dictionary = {"inventory": [KEY_I, KEY_B], "fabricacao": [KEY_TAB, KEY_I], "morder": [KEY_B, KEY_V]}
const MIGRAR_V5: Dictionary = {"inventory": [KEY_B, KEY_I], "fabricacao": [KEY_I, KEY_B]}
const MUDARAM_V3: Array[String] = ["painel_dev", "graficos", "monitor_desempenho", "diagnostico", "salvar_rapido", "carregar_rapido"]
const MUDARAM_V2: Array[String] = ["painel_dev", "graficos", "monitor_desempenho", "diagnostico", "salvar_rapido", "carregar_rapido",
	"atalho_1", "atalho_2", "atalho_3", "atalho_4", "atalho_5", "atalho_6", "atalho_7", "atalho_8",
	"habilidade_1", "habilidade_2", "habilidade_3", "habilidade_4"]

## Tecla padrão de cada ação: {"tecla": código físico} ou {"mouse": botão}. As do 2D são as do project.godot dele.
const PADROES := {
	"move_up": {"tecla": KEY_W}, "move_down": {"tecla": KEY_S}, "move_left": {"tecla": KEY_A}, "move_right": {"tecla": KEY_D},
	"run": {"tecla": KEY_SHIFT}, "crouch": {"tecla": KEY_CTRL}, "prone": {"tecla": KEY_Z}, "jump": {"tecla": KEY_SPACE},
	"interact": {"tecla": KEY_E}, "attack": {"mouse": MOUSE_BUTTON_LEFT}, "morder": {"tecla": KEY_V},
	"transform": {"tecla": KEY_Q}, "flashlight": {"tecla": KEY_F}, "inventory": {"tecla": KEY_I}, "fabricacao": {"tecla": KEY_B}, "diario": {"tecla": KEY_J},
	"diario_personagem": {"tecla": KEY_P}, "diario_habilidades": {"tecla": KEY_K}, "diario_comunidades": {"tecla": KEY_O},
	"diario_conhecimento": {"tecla": KEY_L},
	"minimapa": {"tecla": KEY_M}, "salvar_rapido": {"tecla": KEY_F9, "ctrl": true}, "carregar_rapido": {"tecla": KEY_F10, "ctrl": true},
	"menu": {"tecla": KEY_ESCAPE},
	"camera_girar_esq": {"tecla": KEY_COMMA}, "camera_girar_dir": {"tecla": KEY_PERIOD},
	"camera_zoom_mais": {"mouse": MOUSE_BUTTON_WHEEL_UP}, "camera_zoom_menos": {"mouse": MOUSE_BUTTON_WHEEL_DOWN},
	"atalho_1": {"tecla": KEY_1}, "atalho_2": {"tecla": KEY_2}, "atalho_3": {"tecla": KEY_3}, "atalho_4": {"tecla": KEY_4},
	"atalho_5": {"tecla": KEY_5}, "atalho_6": {"tecla": KEY_6}, "atalho_7": {"tecla": KEY_7}, "atalho_8": {"tecla": KEY_8},
	"habilidade_1": {"tecla": KEY_F1}, "habilidade_2": {"tecla": KEY_F2}, "habilidade_3": {"tecla": KEY_F3}, "habilidade_4": {"tecla": KEY_F4},
	"painel_dev": {"tecla": KEY_F5, "ctrl": true}, "graficos": {"tecla": KEY_F6, "ctrl": true}}

static var _padroes: Dictionary = {}        ## ação -> Array[InputEvent] padrão
static var _carregado: bool = false


## Cria as ações que faltam com a tecla padrão, guarda os padrões e aplica o que estiver salvo. Idempotente.
static func iniciar() -> void:
	if _carregado:
		return
	_carregado = true
	for a in ACOES:
		var acao: String = a[0]
		if not InputMap.has_action(acao):
			InputMap.add_action(acao)
			var ev: InputEvent = _de_dict(PADROES.get(acao, {}))
			if ev != null:
				InputMap.action_add_event(acao, ev)
		var padrao: InputEvent = _de_dict(PADROES.get(acao, {}))
		_padroes[acao] = [padrao] if padrao != null else InputMap.action_get_events(acao).duplicate()   # padrão fixo, mesmo reiniciado
	var cfg := ConfigFile.new()
	if cfg.load(arquivo) != OK:
		AudioJogo.carregar(cfg)                    # sem arquivo: volumes padrão (o resto fica como a Godot abriu)
		AudioJogo.aplicar()
		return
	var versao: int = int(cfg.get_value("meta", "versao_teclas", 1))
	var antigo: bool = versao < VERSAO_TECLAS
	for a in ACOES:
		var acao2: String = a[0]
		if (versao < 2 and MUDARAM_V2.has(acao2)) or (versao < 3 and MUDARAM_V3.has(acao2)):
			continue
		var salvo: Variant = cfg.get_value("controles", acao2, null) if cfg.has_section_key("controles", acao2) else null
		var ev2: InputEvent = _de_dict(salvo)
		if ev2 != null:
			_definir(acao2, ev2)
		elif salvo is Dictionary and (salvo as Dictionary).is_empty():
			InputMap.action_erase_events(acao2)     # ficou sem tecla (substituída por outra ação): continua vazia
	if versao < 4:
		_migrar(MIGRAR_V4)
	if versao < 5:
		_migrar(MIGRAR_V5)
	if versao < 6:
		_sem_conflito(NOVAS_V6)
	aplicar_video_audio(cfg)
	if antigo:
		salvar(cfg)


## Migração de versão (v4, v5): primeiro tira quem estava no padrão antigo (a ordem importa: na v4 o B sai do morder
## antes de ir para o inventário; na v5 as duas ações trocam de tecla),
## depois põe a tecla nova se ninguém mais a usa; se estiver ocupada, a ação volta para a tecla antiga.
static func _migrar(tabela: Dictionary) -> void:
	var mover: Array[String] = []
	for acao in tabela:
		var ev: InputEvent = evento(acao)
		if ev is InputEventKey and (ev as InputEventKey).physical_keycode == tabela[acao][0] and not _com_modificador(ev as InputEventKey):
			mover.append(acao)
			InputMap.action_erase_events(acao)
	for acao in mover:
		var novo := InputEventKey.new()
		novo.physical_keycode = tabela[acao][1]
		var livre: bool = true
		for a in ACOES:
			if str(a[0]) != acao and _igual(evento(str(a[0])), novo):
				livre = false
		if not livre:
			novo.physical_keycode = tabela[acao][0]
		_definir(acao, novo)


## Ações que chegaram numa versão nova (sem nada salvo): se a tecla padrão já é de outra ação do jogador, a nova
## fica sem tecla em vez de tomar a dele.
static func _sem_conflito(novas: Array[String]) -> void:
	for acao in novas:
		var ev: InputEvent = evento(acao)
		if ev == null:
			continue
		for a in ACOES:
			var outra: String = a[0]
			if outra != acao and not novas.has(outra) and _igual(evento(outra), ev):
				InputMap.action_erase_events(acao)
				break


static func _com_modificador(k: InputEventKey) -> bool:
	return k.ctrl_pressed or k.shift_pressed or k.alt_pressed or k.meta_pressed


## Evento principal de uma ação (o que o menu mostra e troca).
static func evento(acao: String) -> InputEvent:
	if not InputMap.has_action(acao):
		return null
	var evs: Array[InputEvent] = InputMap.action_get_events(acao)
	return evs[0] if not evs.is_empty() else null


static func nome(acao: String) -> String:
	return nome_evento(evento(acao))


static func rotulo(acao: String) -> String:
	for a in ACOES:
		if a[0] == acao:
			return a[1]
	return acao


static func nome_evento(ev: InputEvent) -> String:
	if ev == null:
		return "—"
	if ev is InputEventMouseButton:
		match (ev as InputEventMouseButton).button_index:
			MOUSE_BUTTON_LEFT: return "Botão esquerdo"
			MOUSE_BUTTON_RIGHT: return "Botão direito"
			MOUSE_BUTTON_MIDDLE: return "Botão do meio"
			MOUSE_BUTTON_WHEEL_UP: return "Rodinha para cima"
			MOUSE_BUTTON_WHEEL_DOWN: return "Rodinha para baixo"
			_: return "Mouse %d" % (ev as InputEventMouseButton).button_index
	if ev is InputEventKey:
		var k := ev as InputEventKey
		var code: Key = k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
		if k.physical_keycode != KEY_NONE and DisplayServer.get_name() != "headless":
			code = DisplayServer.keyboard_get_keycode_from_physical(k.physical_keycode)   # nome no layout do teclado
		match code:
			KEY_SPACE: return "Espaço"
			KEY_ESCAPE: return "ESC"
			KEY_CTRL: return "Ctrl"
			KEY_SHIFT: return "Shift"
			KEY_ALT: return "Alt"
			KEY_TAB: return "Tab"
			KEY_ENTER: return "Enter"
			KEY_COMMA: return "Vírgula"
			KEY_PERIOD: return "Ponto"
		return _prefixo(k) + OS.get_keycode_string(code).to_upper()
	return ev.as_text()


## "Ctrl+", "Shift+", "Alt+" das teclas combinadas.
static func _prefixo(k: InputEventKey) -> String:
	return ("Ctrl+" if k.ctrl_pressed else "") + ("Shift+" if k.shift_pressed else "") + ("Alt+" if k.alt_pressed else "")


static func _eh_modificador(code: Key) -> bool:
	return code in [KEY_CTRL, KEY_SHIFT, KEY_ALT, KEY_META]


## Troca a tecla da ação. Se outra ação usava a mesma tecla, ela perde a tecla; devolve o rótulo dela ("" = nenhuma).
static func trocar(acao: String, ev: InputEvent) -> String:
	var limpo: InputEvent = _limpar(ev)
	var tirada: String = ""
	for a in ACOES:
		var outra: String = a[0]
		if outra != acao and _igual(evento(outra), limpo):
			InputMap.action_erase_events(outra)
			tirada = a[1]
	_definir(acao, limpo)
	salvar()
	return tirada


static func restaurar() -> void:
	for a in ACOES:
		var acao: String = a[0]
		InputMap.action_erase_events(acao)
		for ev in _padroes.get(acao, []):
			InputMap.action_add_event(acao, ev)
	salvar()


static func salvar(cfg: ConfigFile = null) -> void:
	if cfg == null:
		cfg = ConfigFile.new()
		cfg.load(arquivo)                          # mantém vídeo e áudio
	for a in ACOES:
		var acao: String = a[0]
		cfg.set_value("controles", acao, _para_dict(evento(acao)))
	cfg.set_value("meta", "versao_teclas", VERSAO_TECLAS)
	cfg.save(arquivo)


## Forma simples e estável no arquivo: {"tecla": código físico} ou {"mouse": botão}.
static func _para_dict(ev: InputEvent) -> Dictionary:
	if ev is InputEventMouseButton:
		return {"mouse": (ev as InputEventMouseButton).button_index}
	if ev is InputEventKey:
		var k := ev as InputEventKey
		var d: Dictionary = {"tecla": k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode}
		if k.ctrl_pressed:
			d["ctrl"] = true
		if k.shift_pressed:
			d["shift"] = true
		if k.alt_pressed:
			d["alt"] = true
		return d
	return {}


static func _de_dict(d: Variant) -> InputEvent:
	if not (d is Dictionary):
		return null
	var dd: Dictionary = d
	if dd.has("mouse"):
		var m := InputEventMouseButton.new()
		m.button_index = int(dd["mouse"]) as MouseButton
		return m
	if dd.has("tecla"):
		var k := InputEventKey.new()
		k.physical_keycode = int(dd["tecla"]) as Key
		k.ctrl_pressed = bool(dd.get("ctrl", false))
		k.shift_pressed = bool(dd.get("shift", false))
		k.alt_pressed = bool(dd.get("alt", false))
		return k
	return null


static func ler_cfg() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(arquivo)
	return cfg


## Vídeo e áudio salvos (M3D-02.5C2): modo de exibição, resolução e limite de FPS (Exibicao), V-Sync do perfil
## gráfico (Graficos) e os volumes por categoria (AudioJogo).
static func aplicar_video_audio(cfg: ConfigFile) -> void:
	Exibicao.carregar(cfg)
	Exibicao.aplicar_salvo()
	if DisplayServer.get_name() != "headless":
		if Graficos.atual.is_empty():
			Graficos.carregar()
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(Graficos.atual.get("vsync", true)) else DisplayServer.VSYNC_DISABLED)
	AudioJogo.carregar(cfg)
	AudioJogo.aplicar()


## Só a tecla/botão e os modificadores (Ctrl, Shift, Alt), sem estado de "pressionado". Uma tecla modificadora sozinha
## (o Ctrl do agachar) fica sem modificador. É isso que vai para o InputMap e o arquivo.
static func _limpar(ev: InputEvent) -> InputEvent:
	if ev is InputEventMouseButton:
		var m := InputEventMouseButton.new()
		m.button_index = (ev as InputEventMouseButton).button_index
		return m
	var k := InputEventKey.new()
	var ek := ev as InputEventKey
	k.physical_keycode = ek.physical_keycode if ek.physical_keycode != KEY_NONE else ek.keycode
	if not _eh_modificador(k.physical_keycode):
		k.ctrl_pressed = ek.ctrl_pressed
		k.shift_pressed = ek.shift_pressed
		k.alt_pressed = ek.alt_pressed
	return k


static func _igual(a: InputEvent, b: InputEvent) -> bool:
	if a == null or b == null:
		return false
	if a is InputEventMouseButton and b is InputEventMouseButton:
		return (a as InputEventMouseButton).button_index == (b as InputEventMouseButton).button_index
	if a is InputEventKey and b is InputEventKey:
		var ka := a as InputEventKey
		var kb := b as InputEventKey
		var ca: Key = ka.physical_keycode if ka.physical_keycode != KEY_NONE else ka.keycode
		var cb: Key = kb.physical_keycode if kb.physical_keycode != KEY_NONE else kb.keycode
		return ca == cb and ka.ctrl_pressed == kb.ctrl_pressed and ka.shift_pressed == kb.shift_pressed and ka.alt_pressed == kb.alt_pressed
	return false


static func _definir(acao: String, ev: InputEvent) -> void:
	InputMap.action_erase_events(acao)
	InputMap.action_add_event(acao, ev)
