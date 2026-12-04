# Harvest Taskbar

Fazendinha e pescaria que mora numa faixa fina no canto inferior direito da tela, logo acima da
barra de tarefas do Windows. Clique na seta para expandir o painel (Mochila, Loja, Oficina, Diário, Opções).

![faixa](docs/screenshots/collapsed.png)

## Como rodar

1. Instale o **Godot 4.7** (versão padrão, não precisa de .NET).
2. Abra o Godot, *Importar* e escolha `project.godot` desta pasta.
3. Aperte **F5**. A janela aparece sem borda, sempre no topo, acima da barra de tarefas.

Para gerar um `.exe`: *Projeto > Exportar > Adicionar > Windows Desktop* (baixe os templates
quando pedir) e exporte para `build/windows/HarvestTaskbar.exe`.

## Versão de navegador

A mesma fazendinha roda numa aba do navegador, numa página só: pomar, cercado e faixa lado a lado
embaixo, a cozinha acima da faixa, e o painel, o livro e o tutorial no alto da página. O cenário
se ajusta à aba em escala inteira (3x ou 2x). Não há pegador, solzinho nem botão de sair.

- Cena: `scenes/web_main.tscn` (`scripts/web_main.gd`). O `project.godot` troca a cena principal
  só na exportação web (`run/main_scene.web`); a versão de desktop continua igual.
- Exportar: *Projeto > Exportar > Web* (sem threads, então não precisa de cabeçalhos COOP/COEP),
  ou `godot --headless --path . --export-release "Web" build/web/index.html`.
- Testar local: `python -m http.server 8060 --directory build/web` e abrir `http://localhost:8060`.
  Abrir o `index.html` direto do disco não funciona.
- O progresso fica no armazenamento do navegador (IndexedDB), separado do save do desktop. O jogo
  salva 2 s depois de cada ação e ao trocar de aba.
- Para publicar, suba a pasta `build/web` no itch.io (projeto HTML) ou em qualquer hospedagem estática.

## Como jogar

| Ação | Como |
|---|---|
| Plantar | Clique num canteiro vazio (usa a semente escolhida na Mochila) |
| Regar | Clique num canteiro crescendo: corta 30% do tempo restante (mais com regador melhor) |
| Colher | Clique quando o fruto aparecer e brilhar |
| Pescar | Clique no lago, espere o **!** e clique; depois clique quando o marcador estiver no verde |
| Vender / comprar / fabricar | Seta na faixa abre o painel (Mochila, Loja, Oficina, Diário, Opções) |
| Cercado de animais | Compre na Loja e clique na porteira à esquerda: o cercado abre numa janela à esquerda |
| Coletar ovo, lã, leite, trufa | Clique no animal adulto quando aparecer o balão. Os produtos acumulam até 3 enquanto você está fora |
| Pomar | Compre na Loja (depois do cercado). No cercado, saia pela porteira da esquerda: o pomar abre ao lado |
| Colher frutas | Compre mudas na Loja; quando a árvore cresce, clique nela para colher (as frutas acumulam até 2 colheitas) |
| Vender animal / cortar árvore | Loja > **Vender** ou **Cortar**: devolve metade do preço e libera o lugar |
| Vender tudo | Mochila > **Vender tudo**: vende colheitas, frutas, peixes e pratos, mas guarda ovo, leite, lã, trufa e itens da Oficina |
| Cozinha | Compre na Loja e clique na casinha: o fazendeiro entra e a cozinha abre acima do jogo |
| Cozinhar | Clique nos ingredientes da prateleira (vão para a panela; clique neles para tirar), depois no fogão. O prato cozinha pelo relógio (8 s a 1 min) e aparece no balcão: clique para pegar. Combinação certa descobre a receita; errada vira Gororoba |
| Livro de receitas | Clique no livro na cozinha: mostra as receitas conhecidas e cozinha direto por ele |
| Doces, pães, bolos e tortas | Loja > Cozinha: o **Tacho de cobre** libera os doces (goiabada, cocada, doce de leite...) e o **Forno a lenha** libera pães, bolos, tortas e pudim |
| Som | Opções > Som: liga/desliga a música e os efeitos sonoros (fica salvo) |
| Idioma | Opções > Idioma: Português ou English, troca na hora (na primeira vez segue o idioma do sistema) |
| Fixar o cercado, o pomar ou a cozinha | Alfinete no canto superior direito: fica aberto mesmo com o fazendeiro fora |
| Recolher no sol | Botão **_** na faixa: o jogo vira um solzinho e continua rodando. Pontinho vermelho = algo pronto. Clique no sol para voltar |
| Mover | Segure e arraste os pontinhos (faixa, cercado) ou **:: Mover** (cozinha). O sol também pode ser arrastado. As posições ficam salvas |
| Tutorial | Aparece na primeira vez. Para rever, devolver as janelas ao canto ou apagar o progresso: Opções |
| Sair | Botão **x** (salva antes de fechar) |

São 9 culturas (cenoura, alface, batata, trigo, milho, tomate, cana, morango e abóbora), cada uma
com desenho próprio em 4 fases (broto, muda, crescida, pronta) e folhas que balançam ao vento.
Todas rendem perto de 4 moedas por minuto por canteiro; as lentas rendem um pouco menos, mas pedem
menos cliques. Trigo, milho e cana viram farinha, fubá e açúcar na Oficina.

![plantas](docs/screenshots/plantas.png)

Um rio corre embaixo da faixa e do cercado, refletindo plantas, animais e o fazendeiro.

![rio](docs/screenshots/rio.png)

![cercado](docs/screenshots/cercado.png)

Animais: galinha (ovo), ovelha (lã), vaca (leite) e porco (trufa), até 4 no cercado. Nascem
filhotes e começam a produzir quando ficam adultos. A Oficina transforma produtos e colheitas em
itens que valem mais (maionese, queijo, manteiga, farinha, fubá, açúcar, novelo, suéter, azeite de trufa).

![pomar](docs/screenshots/pomar.png)

O pomar fica à esquerda do cercado e tem 4 lugares para árvores grandes: limoeiro, laranjeira,
goiabeira, macieira e coqueiro. A muda cresce pelo relógio, floresce perto da colheita e dá
de 2 a 3 frutas por ciclo.

![loja](docs/screenshots/loja.png)

A Loja, a Mochila e a Oficina mostram cada item com o desenho dele, para você ver o que está
comprando ou vendendo.

![cozinha](docs/screenshots/cozinha.png)

A Cozinha tem 36 pratos que começam escondidos no livro de receitas: 21 no fogão, 6 doces no tacho
e 9 pães, bolos e tortas no forno. Você descobre testando combinações na panela, ou ganha a receita
por conquistas. Combinação de tacho ou forno sem a melhoria não gasta nada: só avisa o que falta.
Pratos valem cerca de 1,4 a 1,6 vez os ingredientes.

São 38 conquistas (pescar, colher, coletar, fazer na Oficina, cozinhar, juntar moedas...). Cada uma
revela uma receita ou dá moedas, e o progresso fica no Diário.

A música é gerada pelo jogo enquanto toca: acordes suaves e uma melodia que nunca se repete igual.
Os efeitos (plantar, regar, colher, pescar, vender, conquistar...) também são sintetizados por
código, sem arquivos de áudio.

As plantas e os animais crescem pelo relógio do sistema, inclusive com o jogo fechado. O jogo salva a cada 30 s
e ao sair, em `%APPDATA%\Godot\app_userdata\Harvest Taskbar\save.json` (com `.bak`). A posição
das janelas e o tutorial concluído ficam em `settings.cfg`, as opções de som em `audio.cfg` e o idioma em `options.cfg`,
na mesma pasta.

## Estrutura

| Arquivo | Papel |
|---|---|
| `scripts/main.gd` | Janela: posição acima da taskbar, expandir/recolher, área de clique (passthrough) |
| `scripts/strip_view.gd` | A faixa: personagem, canteiros, lago, porteira, minigame de pesca |
| `scripts/pet_view.gd` | Cercado de animais (janela à esquerda) |
| `scripts/orchard_view.gd` | Pomar com árvores frutíferas (janela à esquerda do cercado) |
| `scripts/kitchen_view.gd` | Cozinha desenhada: prateleira, panela/fogão, livro e balcão (janela acima) |
| `scripts/recipe_book_ui.gd` | Livro de receitas (pop-up acima da cozinha) |
| `scripts/web_main.gd` | Versão de navegador: todos os lugares numa página só |
| `scripts/sun_view.gd` | Jogo recolhido no solzinho |
| `scripts/tutorial_ui.gd` | Passos do tutorial |
| `scripts/panel_ui.gd` | Painel expandido (Mochila, Loja, Oficina, Diário) |
| `scripts/game_state.gd` | Autoload `Game`: economia, canteiros, pesca, save atômico |
| `scripts/data.gd` | Tabelas de culturas, peixes, animais, receitas, pratos, conquistas e preços |
| `scripts/pixel_art.gd` | Sprites em pixel art desenhados por código (plantas, árvores, pratos, ícones) |
| `scripts/item_icon.gd` | Ícone de item para as listas do painel |
| `scripts/i18n.gd` | Idiomas: dicionário português → inglês e escolha salva em `options.cfg` |
| `scripts/sound.gd` | Autoload `Sound`: efeitos e música generativa sintetizados, liga/desliga em `audio.cfg` |
| `scripts/river_view.gd` + `shaders/river_reflection.gdshader` | Rio embaixo da faixa e do cercado, refletindo a cena com ondulação |
| `tests/test_game.gd` | Teste headless da lógica |

Tamanho: a faixa tem 160x32 pixels lógicos de cena mais 12 de rio (`RIVER_H` em `strip_view.gd`);
`PIXEL` em `main.gd` define a escala (3 = 480x132).

## Testes

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/test_game.gd
```

Truque de teste: rodando pelo editor (F5), clique 5 vezes rápido na moeda da faixa para ganhar
+1000 moedas. Não funciona no `.exe` exportado sem depuração.

## Skills de agente

`.claude/skills/` contém skills de
[awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills)
(router, Godot, save-systems, game-ui-ux, game-feel, create-game-assets, game-docs e outras),
com a licença original em `LICENSE-awesome-gamedev-agent-skills`.

## Idiomas

O texto do jogo é escrito em português direto no código, dentro de `tr("...")`. O inglês fica em
`scripts/i18n.gd` (dicionário `EN`). Para um texto novo, use `tr("texto em português")` e acrescente
a tradução no dicionário; o teste avisa se algum `tr()` ficar sem inglês.

![opções](docs/screenshots/opcoes.png)
