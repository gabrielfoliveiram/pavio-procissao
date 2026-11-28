# Pavio: A Procissão

Roguelite de horror em que uma chama de vela guia uma procissão de peregrinos poço abaixo.
Este repositório guarda o **protótipo cinza (fase 1)**: só formas simples, sem arte, para testar se
posicionar peregrinos e combinar Ex-votos já é divertido.

## Como abrir

1. Instale o [Godot 4.3](https://godotengine.org/download) (versão padrão, GDScript).
2. No Godot, **Importar** → escolha o arquivo `project.godot` desta pasta.
3. Aperte **F5** para jogar.

## Controles

| Ação | Tecla |
| --- | --- |
| Selecionar peregrino | clique nele |
| Mover / trocar de vaga | com um selecionado, clique em outra vaga |
| Cancelar seleção | botão direito |
| Diminuir / aumentar a chama | `Q` / `E` ou roda do mouse |
| Recomeçar | `R` |

## Regras do protótipo

- **Formação:** 3 fileiras (Frente, Meio, Trás) com até 4 vagas cada. Inimigos sempre batem na fileira
  mais à frente que tiver alguém.
- **Chama:** intensidade de 1 a 5. Mais forte = luz maior e mais dano, mas gasta muito mais cera.
  O Meio fica sempre na luz. Inimigos fora da luz levam metade do dano; peregrinos fora dela atacam mais devagar.
- **Cera:** é vida da partida e moeda. Cai o tempo todo e volta quando você mata inimigos. Chegou a zero, acabou.
- **Andares:** cada andar manda uma onda maior. Ao limpar, você escolhe 1 de 3 Ex-votos e a procissão é curada.

### Ex-votos em 4 camadas

Todo ataque é montado em 4 camadas, e os Ex-votos trocam camadas e números de quem está numa fileira (ou de todos):

| Camada | Opções |
| --- | --- |
| Forma | Projétil, Área, Corrente |
| Elemento | Neutro, Fogo (queima), Cera (deixa lento e rende cera extra), Sombra (forte no escuro, fraco na luz) |
| Gatilho | A cada X s, Ao ser atingido, Ao matar |
| Alvo | Mais próximo, Mais fraco, Mais forte, Aleatório |

Os Ex-votos são aplicados na ordem em que foram pegos: o último que mexe numa camada é o que vale.
Como eles valem por fileira, **mudar um peregrino de fileira muda o ataque dele**.

## Estrutura

```
data/
  peregrinos/   fichas dos peregrinos (.tres, editáveis no Inspector)
  exvotos/      os Ex-votos (.tres)
scenes/main.tscn
scripts/
  run.gd        autoload "Run": chama, cera, andar, Ex-votos
  main.gd       monta o andar e controla as ondas
  procissao.gd  formação, posicionamento e luz
  hud.gd        interface
  dados/        tipos, Ataque (montagem das camadas), PeregrinoDados, ExVoto
  combate/      peregrino, inimigo, combate, projétil, efeitos
tests/          testes que rodam sem abrir a janela
```

### Criar um Ex-voto novo

No Godot: clique com o botão direito em `data/exvotos` → **Novo Recurso** → `ExVoto`. Preencha nome, descrição,
portador e as camadas (0 = manter). Ele entra no sorteio sozinho, sem mexer em código.

## Testes e simulação

```bash
# testes do sistema de camadas
godot --headless --path . -s res://tests/teste_camadas.gd

# partida automática (escolhe Ex-votos sozinho e imprime um resumo por andar)
godot --headless --path . --fixed-fps 60 -- --auto
```
