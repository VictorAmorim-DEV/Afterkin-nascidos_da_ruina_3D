extends "res://tests/util/teste_base.gd"
## M3D-02.1: Graficos (perfis, salvar, nada muda sozinho, suporte por renderizador, aplicação),
## ColetorDesempenho (FPS médio, mínimo, 1% low) e o laboratório (terreno, determinismo, benchmark curto).

const ARQ: String = "user://teste_graficos.cfg"


func rodar() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ))
	Controles.arquivo = ARQ
	Controles.iniciar()

	# --- perfis e escolha ---
	checa(Graficos.perfis().size() == 3 and Graficos.perfis().has("baixo") and Graficos.perfis().has("alto"), "perfis Baixo, Médio e Alto")
	Graficos.carregar()
	checa(Graficos.perfil_atual == "medio" and Graficos.atual == Graficos.valores_de("medio"), "primeira vez: perfil Médio")
	var pesados: bool = false
	for p in Graficos.perfis():
		var v: Dictionary = Graficos.valores_de(p)
		if v.has("sdfgi") or v.has("ssr") or v.has("neblina_volumetrica") or v.get("oclusao_ambiental") == "media":
			pesados = true
	checa(not pesados, "nenhum perfil liga GI, reflexos, neblina volumétrica ou SSAO médio")
	checa(Graficos.valores_de("medio")["oclusao_ambiental"] == "desligada", "Médio sem SSAO (PADRAO_TECNICO §5)")
	Graficos.aplicar_perfil("baixo")
	Graficos.atual = {}
	Graficos.carregar()
	checa(Graficos.perfil_atual == "baixo" and Graficos.atual["sombras"] == "baixa", "perfil escolhido fica salvo")
	Graficos.definir("antialiasing", "taa")
	checa(Graficos.perfil_atual == "", "mudar uma opção vira Personalizado")
	Graficos.atual = {}
	Graficos.carregar()
	checa(Graficos.atual["antialiasing"] == "taa" and Graficos.atual["sombras"] == "baixa", "opção personalizada fica salva")
	Graficos.aplicar_perfil("medio")
	Graficos.definir("antialiasing", "fxaa")
	Graficos.definir("antialiasing", "msaa2")
	checa(Graficos.perfil_atual == "medio", "voltar aos valores do perfil o reconhece de novo")

	# --- suporte por renderizador (a escolha não muda) ---
	Graficos.definir("antialiasing", "taa")
	Graficos.definir("oclusao_ambiental", "baixa")
	checa(Graficos.efeito_nao_suportado("antialiasing", "forward_plus") == "", "Forward+: TAA vale")
	checa(Graficos.efeito_nao_suportado("antialiasing", "mobile") != "", "Mobile: TAA avisado como não suportado")
	checa(Graficos.efeito_nao_suportado("oclusao_ambiental", "gl_compatibility") != "", "Compatibility: SSAO avisado")
	checa(Graficos.atual["antialiasing"] == "taa", "o aviso não troca a escolha salva")

	# --- coletor ---
	var col := ColetorDesempenho.new()
	for i in 99:
		col.adicionar(10.0, 100, 5000, 50, 300.0, 0.0)
	col.adicionar(50.0, 200, 9000, 60, 320.0, 0.0)
	var r: Dictionary = col.resumo()
	checa(perto(r["fps_medio"], 1000.0 / 10.4, 0.2), "FPS médio %.1f" % r["fps_medio"])
	checa(perto(r["fps_minimo"], 20.0, 0.01) and perto(r["fps_1pct_low"], 20.0, 0.01), "mínimo e 1%% low pelo pior frame (%.1f / %.1f)" % [r["fps_minimo"], r["fps_1pct_low"]])
	checa(r["draw_calls_max"] == 200 and r["triangulos_max"] == 9000 and perto(r["ram_max_mb"], 320.0, 0.5), "draw calls, triângulos e RAM máximos")
	checa(r["vram_max_mb"] == -1.0, "VRAM indisponível vira -1")

	# --- laboratório ---
	var lab: LaboratorioGrafico = (load("res://mundo3d/lugares/benchmark/benchmark.tscn") as PackedScene).instantiate()
	root.add_child(lab)
	await fisica(60)
	var terreno: MeshInstance3D = lab.get_node("Terreno/Malha")
	var a: AABB = terreno.get_aabb()
	checa(perto(a.size.x, 100.0, 0.01) and perto(a.size.z, 100.0, 0.01), "terreno de 100 × 100 m")
	var normais: PackedVector3Array = terreno.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL]
	checa(normais.size() > 0 and normais[normais.size() / 2].y > 0.5, "normais do terreno para cima")
	checa(lab.get_node("Carga").get_child_count() == 260, "260 blocos de carga")
	checa(lab.jogador.is_on_floor(), "jogador em pé no terreno")
	var lab2: LaboratorioGrafico = (load("res://mundo3d/lugares/benchmark/benchmark.tscn") as PackedScene).instantiate()
	root.add_child(lab2)
	await frames(2)
	var iguais: bool = perto(lab.altura(Vector2(23, -17)), lab2.altura(Vector2(23, -17)), 0.0001) \
		and (lab.get_node("Carga").get_child(100) as Node3D).position.is_equal_approx((lab2.get_node("Carga").get_child(100) as Node3D).position)
	checa(iguais, "cena determinística (mesma semente, mesmo terreno e carga)")
	lab2.queue_free()

	# Graficos.aplicar na viewport e na cena
	Graficos.aplicar_perfil("alto")
	Graficos.aplicar(lab.get_viewport())
	var vp: Viewport = lab.get_viewport()
	var sol: DirectionalLight3D = lab.find_children("*", "DirectionalLight3D", true, false)[0]
	checa(vp.use_taa and sol.directional_shadow_mode == DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS and perto(vp.get_camera_3d().far, 250.0, 0.1), "Alto aplicado: TAA, 4 cascatas, 250 m")
	Graficos.aplicar_perfil("baixo")
	Graficos.aplicar(vp)
	checa(vp.screen_space_aa == Viewport.SCREEN_SPACE_AA_FXAA and perto(vp.scaling_3d_scale, 0.75, 0.001) and perto(sol.directional_shadow_max_distance, 40.0, 0.1), "Baixo aplicado: FXAA, escala 75%, sombra 40 m")
	var env: Environment = vp.world_3d.environment
	checa(env != null and not env.sdfgi_enabled and not env.ssr_enabled and not env.volumetric_fog_enabled, "GI, SSR e neblina volumétrica desligados")
	var antes: Dictionary = Graficos.atual.duplicate()
	Graficos.aplicar(vp)
	Graficos.carregar()
	checa(Graficos.atual == antes, "aplicar e recarregar não mudam a escolha (nada automático)")

	# benchmark curto
	var alvo_antes: Node3D = lab.camera.alvo
	var ctl: Node = lab.jogador.get_node("ControladorLocal")
	lab.pasta_saida = "user://benchmarks_teste"
	lab.rodar_benchmark(1.0)
	checa(lab.rodando and ctl.process_mode == Node.PROCESS_MODE_DISABLED, "benchmark começa e trava o controle do jogador")
	var resultado: Array = []
	lab.benchmark_concluido.connect(func(res: Dictionary) -> void: resultado.append(res))
	var limite: int = Time.get_ticks_msec() + 20000          # aquecimento 5 s + 1 s medindo
	while resultado.is_empty() and Time.get_ticks_msec() < limite:
		await process_frame
	checa(resultado.size() == 1, "benchmark terminou")
	if resultado.size() == 1:
		var res: Dictionary = resultado[0]
		for k in ["fps_medio", "fps_minimo", "fps_1pct_low", "frame_ms_medio", "draw_calls_medio", "triangulos_medio", "ram_max_mb", "vram_max_mb", "renderizador", "perfil", "configuracao"]:
			checa(res.has(k), "resultado tem \"%s\"" % k)
		checa(res["perfil"] == "baixo" and res["frames"] > 10, "perfil registrado e %d frames medidos" % res["frames"])
	checa(lab.camera.alvo == alvo_antes and ctl.process_mode == Node.PROCESS_MODE_INHERIT, "no fim, câmera e controle voltam ao jogador")
	checa(FileAccess.file_exists("user://benchmarks_teste/resumo.csv"), "resultado salvo (JSON + resumo.csv)")
	for f in DirAccess.get_files_at("user://benchmarks_teste"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://benchmarks_teste/" + f))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://benchmarks_teste"))

	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ))
