# Spec: <nome da funcionalidade>

- **Status:** Rascunho | Em revisão | Aprovada | Implementada
- **Autor:** <quem escreveu>
- **Data:** <dd/mm/aaaa>
- **Fase do roadmap:** <ex.: Fase 1 — Núcleo estável>

> Uma spec deve caber em uma ou duas telas. Se passou disso, divida em duas.

## 1. O que é e por que existe

Duas ou três frases. Qual problema resolve ou que experiência cria para o jogador?
Se resolve um item do [bugs.md](../bugs.md), citar o código (ex.: D2).

## 2. Regras

Lista curta e objetiva do comportamento. Cada linha deve ser testável.
Valores numéricos ficam em `game_data.gd`; aqui entram só os valores iniciais,
marcados como (provisório) quando ainda forem ajustar.

## 3. Exemplos

Pelo menos um exemplo com números, passo a passo. Ele serve de caso de teste.

## 4. Como isso afeta o resto

- Regras do GDD que mudam ou ficam obsoletas.
- Sistemas que interagem (runas, baús, IA, prévia do confronto, interface).
- Impacto no equilíbrio esperado e o que pode piorar.

## 5. Como testar

- **Teste dirigido:** situação montada à mão e o resultado esperado.
- **Simulação IA contra IA:** quantos duelos e qual métrica deve ficar em qual faixa.
- **No editor do Godot:** passos para ver a funcionalidade na tela (F5 → ...).

## 6. Em aberto

- [ ] Perguntas ainda sem resposta (decidir com o Igor).

## 7. Arquivos que devem mudar

Lista dos scripts e documentos afetados, para quem for implementar.

## 8. Ao concluir

- [ ] Implementado
- [ ] Testado (simulação e editor)
- [ ] GDD atualizado
- [ ] ROADMAP e bugs.md marcados
