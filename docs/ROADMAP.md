# ROADMAP.md — Soul Forge

Roadmap do Soul Forge, jogo mobile de batalha por turnos em Godot 4.7. Cada fase termina antes da próxima começar; marque as tarefas conforme forem concluídas.

## Fase 1 — Núcleo estável

Objetivo: uma partida completa contra a IA, sem bugs e equilibrada.

Os códigos B e D se referem aos itens do [bugs.md](bugs.md).

- [x] Implementar a Ressurreição na Forja dos guerreiros, com espera crescente a cada derrota.
- [x] Simular partidas IA contra IA e anotar os bugs (180 duelos, ver [bugs.md](bugs.md)).
- [x] Corrigir os bugs de interface B1 a B4.
- [ ] Jogar uma partida completa contra a IA no celular e anotar os bugs.
- [ ] Decidir quais efeitos são permanentes e quais duram algumas rodadas (buff do campeão, Terra, Vento, Trevas). Resolve o D3 (Ares forte demais).
- [ ] Revisar custos e chances dos baús de ouro e diamante (D2: baús decidem o duelo).
- [ ] Revisar o ritmo de invocação de peões, hoje 2 por rodada (D5: peões pesam pouco).
- [ ] Reduzir a faixa aleatória de SPD dos guerreiros, hoje 2 a 9 (D7: SPD pesa pouco).
- [ ] Fazer as runas elementais ativarem com mais frequência (D1).
- [ ] Reduzir a vantagem de quem joga primeiro (D6).

## Fase 2 — Personagens próprios

Objetivo: substituir os campeões provisórios por personagens originais.

- [ ] Definir o tema e o estilo dos personagens do Soul Forge.
- [ ] Criar os campeões originais, cada um com atributos e uma habilidade.
- [ ] Dar identidade aos guerreiros (classes ou tipos, em vez de atributos totalmente aleatórios).
- [ ] Montar uma planilha de balanceamento com vida, ATK, DEF e SPD de cada unidade.

## Fase 3 — Arte e sensação

Objetivo: o jogo ficar bonito e gostoso de jogar.

- [x] Usar o tabuleiro Arena da Floresta.
- [ ] Criar outras arenas.
- [ ] Criar sprites das unidades.
- [ ] Animações de ataque e efeitos visuais das runas.
- [ ] Sons e música.

## Fase 4 — Progressão fora da partida

Objetivo: dar motivo para o jogador voltar.

- [x] Escolha de campeão antes do duelo (já existe no menu, com os campeões provisórios).
- [ ] Coleção de runas ou desbloqueios entre partidas.
- [ ] Salvar o progresso do jogador.

## Fase 5 — Publicação

Objetivo: colocar o jogo nas mãos de outras pessoas.

- [ ] Exportar para Android e testar em vários aparelhos.
- [ ] Criar um tutorial curto para novos jogadores.
- [ ] Publicar uma versão de teste para amigos.
