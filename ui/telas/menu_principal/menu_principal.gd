class_name MenuPrincipal
extends Control
## Menu principal, a tela inicial do jogo (M3D-02.5C1; estrutura de DECISOES_DESIGN A9.1 e A10.1).
## Modo História · Multiplayer · Configurações · Créditos · Sair, com os submenus. O que depende de sistema que ainda
## não existe (criação de personagem 02.5D, salvamento 02.5E, co-op M3D-06, MMORPG) fica visível e bloqueado, com o
## motivo na nota. Nada fictício: sem saves, servidores ou personagens de mentira.
## Refinamento (07/12/2026, rev. 2 depois do playtest): fundo = arte-chave da vila costeira (sem as criaturas
## sobrepostas, que pareciam colagem), com neblina, fumaça e brasas saindo do fogo do tambor, luz tremulando,
## aproximação lenta e parallax leve; logo com desgaste e corte; trilha provisória composta pelo projeto. PROVISÓRIO:
## a arte unificada com as raças (pendência) ou o cenário 3D entram no lugar de 'fundo' e 'brasas'.
## Acesso DEV: "Novo jogo · DEV" dentro do Modo História (só em build de depuração) ou `-- --cena-teste`.

const CENA_TESTE: String = "res://mundo3d/lugares/teste_cinza/teste_cinza.tscn"
const CIDADE: String = "res://assets/ui/fundos/menu_fundo_provisorio.png"
const SHADER_FUNDO: String = "res://ui/telas/menu_principal/menu_fundo.gdshader"
const SHADER_LOGO: String = "res://ui/telas/menu_principal/menu_logo.gdshader"
const MUSICA: String = "res://assets/audio/musica/menu_trilha_provisoria.wav"
const CREDITOS: String = "res://data/ui/creditos.json"
const VOLUME_DB: float = -4.0                   ## nível da trilha no player; o volume do jogador fica no barramento "Musica" (C2)
const FOGO_UV: Vector2 = Vector2(0.80, 0.435)    ## tambor com fogo na arte-chave (o shader usa o mesmo ponto)
const MOTIVO_SAVE: String = "Disponível com o salvamento (M3D-02.5E)."
const MOTIVO_CRIACAO: String = "Disponível com a criação de personagem (M3D-02.5D)."
const MOTIVO_COOP: String = "Disponível com o cooperativo (M3D-06)."
const MOTIVO_MMO: String = "Disponível quando o modo MMORPG existir (fase futura)."

var fundo: ColorRect
var brasas: CPUParticles2D
var logo: Label
var musica: AudioStreamPlayer
var raiz: Control
var telas: Dictionary = {}                      ## nome -> Control
var pilha: Array[String] = []
var config: PainelConfiguracoes
var nota: Label
var botao_dev: Button = null                    ## "Novo jogo · DEV" (null fora do build de depuração)
var animar: bool = true                         ## as capturas desligam para a imagem sair estável
var sair_do_jogo: Callable = _sair_limpo         ## os testes trocam por outra coisa
## Sem janela (--headless: checagens e testes) a música não toca: lá o áudio é mudo e tocar só deixaria a reprodução
## presa ao fechar à força (--quit-after). O teste dos menus liga isto para verificar a trilha.
static var tocar_sem_janela: bool = false
var _cabecalho: Label
var _descricao: Label
var _coluna: VBoxContainer
var _escala: float = -1.0
var _tam: Vector2 = Vector2.ZERO
var _vao_topo: Control
var _vao_meio: Control
var _parallax: Vector2 = Vector2.ZERO
var tempo: float = 0.0                          ## relógio do fundo animado (só anda com a animação ligada)
var _saindo: bool = false
var _fade_entrada: Tween = null
var diag_audio: Label = null                    ## DEV (Ctrl+F8 no menu): o que a trilha está fazendo de verdade


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = TemaAfterkin.tema_telas()
	Controles.iniciar()
	EscalaInterface.carregar()
	if Graficos.atual.is_empty():
		Graficos.carregar()
	_montar()
	add_child(config)                              # por cima de tudo (fundo, brasas, logo e coluna)
	add_to_group("menu_principal")
	PreferenciasJogo.carregar()
	definir_animacao(PreferenciasJogo.animacoes_menu)      # opção do jogador (Configurações > Jogo, C2)
	_tocar_musica()
	get_tree().auto_accept_quit = false            # fechar a janela passa por _sair_limpo (solta o áudio antes)
	mostrar("principal")
	if "--cena-teste" in OS.get_cmdline_user_args():
		abrir_cena_teste.call_deferred()


func _process(delta: float) -> void:
	var tam: Vector2 = get_viewport().get_visible_rect().size
	if MenuOpcoes.escala_menu(tam) != _escala or tam != _tam:
		_escala = MenuOpcoes.escala_menu(tam)
		_tam = tam
		raiz.scale = Vector2(_escala, _escala)
		raiz.size = tam / _escala
		var sobra: float = raiz.size.y - MenuOpcoes.ALTURA_LOGICA     # telas altas: respiro em cima e no meio
		_vao_topo.custom_minimum_size.y = clampf(sobra * 0.35, 0.0, 90.0)
		_vao_meio.custom_minimum_size.y = clampf(24.0 + sobra * 0.2, 24.0, 56.0)
		(fundo.material as ShaderMaterial).set_shader_parameter("tamanho", tam)
	# parallax leve: o fundo segue o mouse devagar
	var alvo: Vector2 = Vector2.ZERO
	if animar and tam.x > 0.0:
		alvo = (get_viewport().get_mouse_position() / tam - Vector2(0.5, 0.5)) * 2.0
		alvo = alvo.clamp(Vector2(-1, -1), Vector2(1, 1))
	_parallax = _parallax.lerp(alvo, clampf(delta * 1.5, 0.0, 1.0))
	(fundo.material as ShaderMaterial).set_shader_parameter("parallax", _parallax)
	if animar:
		tempo += delta
	(fundo.material as ShaderMaterial).set_shader_parameter("tempo", tempo)
	(fundo.material as ShaderMaterial).set_shader_parameter("camera", camera_em(tempo))
	brasas.position = _ponto_na_tela(FOGO_UV, tam) + Vector2(0, -6)
	(logo.material as ShaderMaterial).set_shader_parameter("tamanho", logo.size)
	if diag_audio != null and diag_audio.visible:
		diag_audio.text = texto_diag_audio()


func _unhandled_input(evento: InputEvent) -> void:
	if eh_diag_audio(evento) and Dev.ativo():
		alternar_diag_audio()
		get_viewport().set_input_as_handled()
		return
	if not (evento.is_action_pressed("menu") or evento.is_action_pressed("ui_cancel")):
		return
	get_viewport().set_input_as_handled()
	if config.visible:
		config.tratar_esc()
		return
	voltar()


## Abre uma tela por cima da atual (ESC ou "Voltar" retornam).
func mostrar(nome: String) -> void:
	if pilha.is_empty() or pilha[-1] != nome:
		pilha.append(nome)
	_exibir()


func voltar() -> void:
	if pilha.size() > 1:
		pilha.pop_back()
		_exibir()


func tela_atual() -> String:
	return pilha[-1]


## Câmera cinematográfica: deriva muito lenta (x, y em UV da arte) e aproximação que respira (z). Ciclos longos e
## primos entre si, então o movimento não se repete de forma perceptível.
static func camera_em(t: float) -> Vector3:
	return Vector3(sin(t * 0.021) * 0.015 + sin(t * 0.0091) * 0.005, cos(t * 0.017) * 0.006, 1.078 + 0.016 * sin(t * 0.038))   # a aproximação mínima cobre deriva + parallax


## Liga/desliga o movimento (fundo vivo, brasas, brilho do logo, parallax). As capturas e a opção do jogador desligam.
func definir_animacao(lig: bool) -> void:
	animar = lig
	(fundo.material as ShaderMaterial).set_shader_parameter("animar", 1.0 if lig else 0.0)
	(logo.material as ShaderMaterial).set_shader_parameter("animar", 1.0 if lig else 0.0)
	brasas.emitting = lig
	if not lig:
		_parallax = Vector2.ZERO


## Entra na cena de testes (atalho de desenvolvimento): a música some em 0,4 s e a cena troca.
func abrir_cena_teste() -> void:
	if _saindo:
		return
	_saindo = true
	get_tree().paused = false
	if _fade_entrada != null:
		_fade_entrada.kill()                          # senão o fade de entrada briga com o de saída
	var tw: Tween = create_tween()
	tw.tween_property(musica, "volume_db", -40.0, 0.4)
	tw.tween_callback(func() -> void: get_tree().change_scene_to_file(CENA_TESTE))


## A música fica num player filho direto da raiz (não do menu): com o player aninhado, fechar o jogo à força deixa a
## reprodução presa no servidor de áudio (aviso de vazamento da Godot 4.7). O menu o libera ao sair.
## DEV: liga/desliga o diagnóstico de áudio no canto da tela (só em build de depuração).
## Desde a C4 a tecla é fixa (Ctrl+F8, só aqui no menu): o diagnóstico do personagem saiu dos controles e abre
## pelo painel DEV da partida. Não é remapeável e não aparece na lista de controles.
static func eh_diag_audio(evento: InputEvent) -> bool:
	if not (evento is InputEventKey):
		return false
	var k: InputEventKey = evento
	return k.pressed and not k.echo and k.physical_keycode == KEY_F8 and k.ctrl_pressed and not k.shift_pressed and not k.alt_pressed



func alternar_diag_audio() -> void:
	if diag_audio == null:
		diag_audio = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA - 1, Color(TemaAfterkin.TEXTO, 0.85))
		diag_audio.name = "DiagAudio"
		diag_audio.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		diag_audio.offset_left = -520
		diag_audio.offset_right = -TemaAfterkin.MARGEM
		diag_audio.offset_top = TemaAfterkin.MARGEM
		diag_audio.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		add_child(diag_audio)
		diag_audio.visible = false
	diag_audio.visible = not diag_audio.visible
	diag_audio.text = texto_diag_audio()


func texto_diag_audio() -> String:
	var bus: int = AudioServer.get_bus_index(musica.bus)
	var pico: float = maxf(AudioServer.get_bus_peak_volume_left_db(bus, 0), AudioServer.get_bus_peak_volume_right_db(bus, 0))
	var lista: AudioStreamPlaylist = musica.stream
	var faixa: String = lista.get_list_stream(0).resource_path.get_file() if lista != null and lista.get_list_stream(0) != null else "—"
	return "ÁUDIO (DEV, Ctrl+F8)
faixa: %s
tocando: %s · posição %.1f s · laço: %s
volume do player: %.1f dB
bus: %s · volume %.1f dB · mudo: %s
sinal no bus: %.1f dB
driver: %s · saída: %s · %d Hz" % [
		faixa, "sim" if musica.playing else "não", musica.get_playback_position(), "sim" if lista != null and lista.loop else "não",
		musica.volume_db, musica.bus, AudioServer.get_bus_volume_db(bus), "sim" if AudioServer.is_bus_mute(bus) else "não",
		pico, str(ProjectSettings.get_setting("audio/driver/driver", "?")), AudioServer.output_device, AudioServer.get_mix_rate()]


func _tocar_musica() -> void:
	musica = AudioStreamPlayer.new()
	musica.name = "MusicaMenu"
	# laço por playlist (emenda sem intervalo)
	var lista := AudioStreamPlaylist.new()
	lista.loop = true
	lista.fade_time = 0.0
	lista.stream_count = 1
	lista.set_list_stream(0, load(MUSICA))
	musica.stream = lista
	musica.bus = AudioJogo.barramento("musica")    # Configurações > Áudio > Música (e o Volume geral, no Master)
	musica.volume_db = -40.0
	musica.autoplay = tocar_sem_janela or DisplayServer.get_name() != "headless"
	musica.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child.call_deferred(musica)
	_fade_entrada = create_tween()
	_fade_entrada.tween_property(musica, "volume_db", VOLUME_DB, 3.0)


func _exit_tree() -> void:
	get_tree().auto_accept_quit = true
	if is_instance_valid(musica):
		musica.queue_free()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_sair_limpo()


## Para a música e fecha um instante depois (o servidor de áudio solta a reprodução; sem aviso de vazamento).
func _sair_limpo() -> void:
	if is_instance_valid(musica):
		musica.stop()
	await get_tree().create_timer(0.15, true).timeout
	get_tree().quit()


func _exibir() -> void:
	var atual: String = pilha[-1]
	for n in telas:
		(telas[n] as Control).visible = n == atual
	var cab: Dictionary = {
		"historia": ["Modo História", "Uma única campanha: sozinho ou com amigos."],
		"multiplayer": ["Multiplayer", "Mundo online compartilhado (MMORPG). Fase futura do projeto."],
		"creditos": ["Créditos", ""]}
	_coluna.visible = atual != "config"            # a tela de configurações é inteira (C2), por cima do fundo
	_cabecalho.visible = cab.has(atual)
	_descricao.visible = cab.has(atual) and str(cab[atual][1]) != ""
	if cab.has(atual):
		_cabecalho.text = str(cab[atual][0]).to_upper()
		_descricao.text = str(cab[atual][1])
	nota.text = ""
	var t: Control = telas[atual]
	if t is MenuOpcoes:
		(t as MenuOpcoes).focar_primeira()
	elif t is PainelConfiguracoes:
		(t as PainelConfiguracoes).abrir()
	else:
		var b: Button = t.find_child("Op_Voltar", true, false)
		if b != null:
			b.grab_focus()


func _montar() -> void:
	fundo = ColorRect.new()
	fundo.name = "Fundo"
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADER_FUNDO)
	var cidade: Texture2D = load(CIDADE)
	mat.set_shader_parameter("cidade", cidade)
	mat.set_shader_parameter("tam_cidade", cidade.get_size())
	fundo.material = mat
	add_child(fundo)
	brasas = _brasas()
	add_child(brasas)
	raiz = Control.new()
	raiz.name = "Raiz"
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	var margem := MarginContainer.new()
	margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	margem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for lado in ["left", "right", "top", "bottom"]:
		margem.add_theme_constant_override("margin_" + lado, int(TemaAfterkin.MARGEM * 3.0) if lado == "left" else int(TemaAfterkin.MARGEM * 2.0))
	raiz.add_child(margem)
	_coluna = VBoxContainer.new()
	_coluna.name = "Coluna"
	_coluna.add_theme_constant_override("separation", 0)
	_coluna.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	margem.add_child(_coluna)
	_vao_topo = _vao(0)
	_coluna.add_child(_vao_topo)
	_montar_logo()
	_vao_meio = _vao(24)
	_coluna.add_child(_vao_meio)
	_cabecalho = TemaAfterkin.titulo("", TemaAfterkin.FONTE_GRANDE, TemaAfterkin.TEXTO)
	_coluna.add_child(_cabecalho)
	_descricao = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA, TemaAfterkin.TEXTO_FRACO)
	_coluna.add_child(_descricao)
	_coluna.add_child(_vao(8))
	var principal := MenuOpcoes.new()
	principal.opcao("Modo História", mostrar.bind("historia"), "", "Campanha: sozinho ou com amigos.")
	principal.opcao("Multiplayer", mostrar.bind("multiplayer"), "", "Mundo online (MMORPG): estrutura do menu, ainda sem acesso.")
	principal.opcao("Configurações", mostrar.bind("config"), "", "Jogo, gráficos, áudio e controles.")
	principal.opcao("Créditos", mostrar.bind("creditos"))
	principal.opcao("Sair", func() -> void: sair_do_jogo.call(), "", "Fechar o jogo.")
	var historia := MenuOpcoes.new()
	historia.opcao("Continuar", Callable(), MOTIVO_SAVE)
	historia.opcao("Novo jogo", Callable(), MOTIVO_CRIACAO)
	if Dev.ativo():
		botao_dev = historia.opcao("Novo jogo · DEV", abrir_cena_teste, "",
			"Só no build de desenvolvimento: entra na cena de testes atual, sem criação de personagem nem salvamento.", "DEV")
	historia.opcao("Carregar jogo", Callable(), MOTIVO_SAVE)
	historia.opcao("Entrar com código", Callable(), MOTIVO_COOP)
	historia.opcao("Voltar", voltar)
	var multi := MenuOpcoes.new()
	multi.opcao("Continuar", Callable(), MOTIVO_MMO)
	multi.opcao("Criar novo personagem", Callable(), MOTIVO_MMO)
	multi.opcao("Selecionar servidor", Callable(), MOTIVO_MMO)
	multi.opcao("Voltar", voltar)
	config = PainelConfiguracoes.new()
	config.voltar.connect(voltar)
	for par in [["principal", principal], ["historia", historia], ["multiplayer", multi], ["creditos", _creditos()]]:
		(par[1] as Control).name = "Tela_" + str(par[0])
		_coluna.add_child(par[1])
		telas[par[0]] = par[1]
	config.name = "Tela_config"
	telas["config"] = config
	for t in telas.values():
		if t is MenuOpcoes:
			(t as MenuOpcoes).destacou.connect(func(s: String) -> void: nota.text = s)
	_coluna.add_child(_vao(8))
	nota = TemaAfterkin.rotulo("", TemaAfterkin.FONTE_PEQUENA, Color(TemaAfterkin.TEXTO, 0.62))
	nota.name = "Nota"
	nota.custom_minimum_size = Vector2(MenuOpcoes.LARGURA + 120, 22)
	nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_coluna.add_child(nota)
	var versao: Label = TemaAfterkin.rotulo("Versão de desenvolvimento %s" % str(ProjectSettings.get_setting("application/config/version", "")),
		TemaAfterkin.FONTE_PEQUENA - 2, Color(TemaAfterkin.TEXTO, 0.4))
	versao.name = "Versao"
	versao.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	versao.offset_left = TemaAfterkin.MARGEM * 3.0
	versao.offset_top = -TemaAfterkin.MARGEM - 22
	versao.offset_bottom = -TemaAfterkin.MARGEM
	raiz.add_child(versao)


## Logo: AFTERKIN com o shader (osso → ferrugem, desgaste, corte vermelho, brilho), um halo avermelhado atrás,
## o subtítulo entre traços e a frase em caixa alta espaçada.
func _montar_logo() -> void:
	var bloco := Control.new()
	bloco.name = "Logo"
	bloco.custom_minimum_size = Vector2(560, 112)
	bloco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coluna.add_child(bloco)
	var halo := TextureRect.new()
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.55, 0.12, 0.08, 0.30), Color(0.55, 0.12, 0.08, 0.0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(0.5, 0.0)
	gt.width = 128
	gt.height = 64
	halo.texture = gt
	halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	halo.stretch_mode = TextureRect.STRETCH_SCALE
	halo.position = Vector2(-70, -40)
	halo.size = Vector2(640, 200)
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bloco.add_child(halo)
	var fonte := FontVariation.new()
	fonte.base_font = ThemeDB.fallback_font
	fonte.variation_embolden = 1.1
	fonte.spacing_glyph = 7
	fonte.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(-0.06, 1.0), Vector2.ZERO)   # leve inclinação
	logo = Label.new()
	logo.name = "Titulo"
	logo.text = "AFTERKIN"
	logo.add_theme_font_override("font", fonte)
	logo.add_theme_font_size_override("font_size", 92)
	logo.add_theme_color_override("font_color", Color.WHITE)
	logo.add_theme_constant_override("outline_size", 0)
	logo.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	logo.add_theme_constant_override("shadow_offset_x", 3)
	logo.add_theme_constant_override("shadow_offset_y", 4)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lm := ShaderMaterial.new()
	lm.shader = load(SHADER_LOGO)
	logo.material = lm
	bloco.add_child(logo)
	var sub := HBoxContainer.new()
	sub.add_theme_constant_override("separation", 12)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coluna.add_child(sub)
	sub.add_child(_traco(36.0, 0.85))
	var nasc: Label = TemaAfterkin.titulo("Nascidos da Ruína", 24, Color(TemaAfterkin.DESTAQUE, 1.0).lightened(0.25))
	nasc.add_theme_constant_override("outline_size", 3)
	sub.add_child(nasc)
	sub.add_child(_traco(120.0, 0.55))
	_coluna.add_child(_vao(10))
	var frase: Label = TemaAfterkin.titulo("Apenas uma raça sobreviverá", TemaAfterkin.FONTE_PEQUENA, Color(TemaAfterkin.TEXTO, 0.66))
	frase.name = "Frase"
	var ff := FontVariation.new()
	ff.base_font = ThemeDB.fallback_font
	ff.spacing_glyph = 4
	frase.add_theme_font_override("font", ff)
	_coluna.add_child(frase)


func _traco(largura: float, alfa: float) -> ColorRect:
	var t := ColorRect.new()
	t.color = Color(TemaAfterkin.DESTAQUE, alfa)
	t.custom_minimum_size = Vector2(largura, 2)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Onde um ponto da arte-chave (UV) cai na tela: o mesmo "cobrir + câmera + parallax" do shader.
func _ponto_na_tela(uv: Vector2, tam: Vector2) -> Vector2:
	var tc: Vector2 = (fundo.material as ShaderMaterial).get_shader_parameter("tam_cidade")
	var cam: Vector3 = camera_em(tempo)
	var escala: float = maxf(tam.x / tc.x, tam.y / tc.y) * cam.z
	return (uv - Vector2(0.5, 0.5) - _parallax * 0.006 - Vector2(cam.x, cam.y)) * tc * escala + tam * 0.5


## Brasas saindo do fogo do tambor e subindo com o calor (CPU, poucas partículas: custo desprezível).
func _brasas() -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Brasas"
	p.amount = 18
	p.lifetime = 3.2
	p.preprocess = 3.0
	p.randomness = 0.6
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(9, 3)
	p.direction = Vector2(-0.3, -1.0)               # a brisa do mar leva as brasas para a esquerda
	p.spread = 22.0
	p.gravity = Vector2(-16.0, -6.0)
	p.initial_velocity_min = 22.0
	p.initial_velocity_max = 55.0
	p.scale_amount_min = 1.2
	p.scale_amount_max = 2.4
	var cor := Gradient.new()
	cor.offsets = PackedFloat32Array([0.0, 0.15, 0.7, 1.0])
	cor.colors = PackedColorArray([Color(1.0, 0.55, 0.2, 0.0), Color(1.0, 0.5, 0.18, 0.85), Color(0.8, 0.3, 0.12, 0.5), Color(0.5, 0.45, 0.4, 0.0)])
	p.color_ramp = cor
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = mat
	return p


func _creditos() -> VBoxContainer:
	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 0)
	var dados: Variant = JSON.parse_string(FileAccess.get_file_as_string(CREDITOS))
	var secoes: Array = (dados as Dictionary).get("secoes", []) if dados is Dictionary else []
	for s in secoes:
		var sec: Dictionary = s
		caixa.add_child(_vao(6))
		caixa.add_child(TemaAfterkin.titulo(str(sec.get("titulo", "")), TemaAfterkin.FONTE_PEQUENA, Color(TemaAfterkin.DESTAQUE, 1.0).lightened(0.25)))
		for l in sec.get("linhas", []):
			caixa.add_child(TemaAfterkin.rotulo(str(l), TemaAfterkin.FONTE_PEQUENA, Color(TemaAfterkin.TEXTO, 0.85)))
	caixa.add_child(_vao(14))
	var fim := MenuOpcoes.new()
	fim.opcao("Voltar", voltar)
	caixa.add_child(fim)
	return caixa


static func _vao(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c
