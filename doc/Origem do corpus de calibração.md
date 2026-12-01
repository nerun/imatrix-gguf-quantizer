# Origem do corpus de calibração do Nerun's Imatrix GGUF Quantizer

1 Dez 2026  
Por Daniel Dias Rodrigues (a.k.a. "Nerun")  
Assisted-by: Claude Opus 5.5

## Resumo

O Nerun's Imatrix GGUF Quantizer usa por padrão o `calibration_datav3.txt`, publicado por bartowski. Esse arquivo é, byte a byte (mesmo hash), o `groups_merged-enhancedV3.txt` de Dampf (usuário Dampfinchen no GitHub e no Hugging Face), que ampliou o `groups_merged.txt` de Kalomaze.

Os dois arquivos foram compartilhados em 2024 na [discussão #5263 do llama.cpp](https://github.com/ggml-org/llama.cpp/discussions/5263), sobre imatrix. Depois vieram derivados: a `calibration_data_v5_rc.txt` de tristandruyen e a `calibration_datav5.txt` de bartowski, que acrescenta texto do conjunto de eaddario.

## Kalomaze: o ponto de partida

Kalomaze testou vários textos de calibração até chegar ao `groups_merged.txt`, em 7 de fevereiro de 2024.

| Data | Arquivo | Como ele o descreveu |
| --- | --- | --- |
| 2 fev. 2024 | `group_40.txt` | Texto gerado por outro modelo de 7B, com temperatura alta e contexto curto de propósito |
| 2 fev. 2024 | `group_10_merged.txt` | Cerca de 50 mil tokens pseudoaleatórios |
| 7 fev. 2024 | `groups_merged.txt` | Trechos reais de um conjunto maior, com exemplos de código, cerca de 30 mil tokens |

Os nomes sugerem que ele juntou grupos de texto, mas ele apresentou o `groups_merged.txt` como trechos de um conjunto maior, sem dizer qual. Segundo ele, o arquivo era mais variado que o Wikitext e deu resultados melhores com o mesmo tamanho.

Mais tarde, na mesma discussão, Kalomaze testou outra ideia: escolher os trechos de Wikitext que mais sofrem com a compressão. Com cerca de 40 mil tokens escolhidos assim, o resultado ficou praticamente igual ao de 500 mil tokens. Esse experimento não faz parte do `groups_merged.txt`, e ele não compartilhou o texto resultante.

## Dampf (Dampfinchen): V2 e V3

Em 14 de maio de 2024, Dampf publicou três variantes da `groups_merged.txt` de Kalomaze. Ele achou que faltavam histórias, conversas, roleplay em vários estilos e charadas, e acrescentou exemplos tirados de conjuntos públicos do Hugging Face e de sites. Ele não listou as fontes.

| Variante | Conteúdo |
| --- | --- |
| `groups_merged-enhancedV2.txt` | O arquivo de Kalomaze mais os acréscimos de Dampf |
| `groups_merged-enhancedV2-TurboMini.txt` | A V2 mais uma parte menor da calibração de TurboDerp |
| `groups_merged-enhancedV2-MegaTurboDerp.txt` | A V2 mais uma parte maior da calibração de TurboDerp |

Em 24 de maio, publicou a `groups_merged-enhancedV3.txt`, sem explicar o que mudou.

Dampf não deu link para os dados de TurboDerp, mas a origem foi confirmada pelo conteúdo: é a calibração padrão do ExLlamaV2, projeto de turboderp, na pasta [`standard_cal_data`](https://github.com/turboderp-org/exllamav2/tree/master/exllamav2/conversion/standard_cal_data). O que as variantes TurboMini e MegaTurboDerp acrescentam à V2 vem quase todo dali: 89,4% na `MegaTurboDerp` e 73,4% na `TurboMini`.

O material de TurboDerp só entrou nessas duas variantes. A `enhancedV2` simples e a V3 não têm nada dele, e as derivadas posteriores partem da V3: a v3 e a v5 de bartowski, também sem material de TurboDerp, e a v4\_1 e v5\_rc de tristandruyen.

### Desempenho: os três ficaram parecidos

Os testes foram feitos por InferenceIllusionist. No caso mais completo, com Llama 3 8B base em Q4\_K\_S, as diferenças entre o arquivo de Kalomaze, a V2 e a V3 foram pequenas, e cada um ganhou em alguma medida.

| Arquivo | Perplexidade | KLD médio | KLD máximo | Mesma resposta mais provável |
| --- | --- | --- | --- | --- |
| `groups_merged` (Kalomaze) | 3,1394 | 0,010434 ± 0,000150 | 0,4926 | 96,16% |
| `enhancedV2` (Dampf) | 3,1360 | 0,010482 ± 0,000150 | 0,3111 | 96,04% |
| `enhancedV3` (Dampf) | 3,1383 | 0,010202 ± 0,000148 | 0,3575 | 96,05% |

Menor é melhor nas três primeiras colunas, e maior é melhor na última. O modelo original, sem compressão, teve perplexidade 3,1145.

Na V3, o KLD médio ficou um pouco abaixo do de Kalomaze, perto da margem de erro. As versões com TurboDerp ficaram atrás nesse teste. **Com compressão muito forte (IQ2\_XXS) no modelo Excalibur-7B, o arquivo ampliado V2 se saiu melhor que o de Kalomaze, segundo Dampf**. Ele mesmo considerou a V3 pior que a V2, mas os números acima mostram um quadro misto.

## bartowski: v3, v5 e v6

A `calibration_datav3.txt` de bartowski é a `enhancedV3` de Dampf com outro nome. O [gist](https://gist.github.com/bartowski1182/eb213dccb3571f863da82e99418f81e8) credita Dampf e Kalomaze, e esse é o link usado pelo quantizador.

A [`calibration_datav5.txt`](https://gist.github.com/bartowski1182/82ae9b520227f57d79ba04add13d0d0d), de 2 de janeiro de 2026, tem cerca de 6 vezes o tamanho da v3:

- **Começo (16,7%):** a v3 inteira, copiada sem alterações.
- **Restante (83,3%):** 99,7% encontrado no `combined_all_small.parquet` do [conjunto de eaddario](https://huggingface.co/datasets/eaddario/imatrix-calibration), na versão do commit `d949207`, de 24 de maio de 2025. A v5 usa cerca de 31% desse arquivo.

O conjunto de eaddario não fez parte da discussão do llama.cpp. Ele entra na história só como fonte da v5.

Em agosto de 2026, bartowski passou a usar a receita v6. Ela combina 54 trechos de prosa tirados da v5 com 137 conversas que são formatadas para cada modelo. Segundo [testes do próprio bartowski](https://huggingface.co/blog/bartowski/imatrix-dataset), as diferenças entre v5 e v6 foram pequenas e mistas.

## tristandruyen: v4\_1 e v5\_rc

A [`calibration_data_v5_rc.txt`](https://gist.github.com/tristandruyen/9e207a95c7d75ddf37525d353e00659c) de tristandruyen parte da v3 de bartowski. A v4 acrescentou frases do Wikitext em vários idiomas, e a v5\_rc, exemplos de código. O objetivo era cobrir melhor modelos MoE esparsos.

Apesar do nome, ela não é a v5 de bartowski: tem cerca de 409 mil caracteres, contra 1,65 milhão.

- Em agosto de 2024, o usuário celunah perguntou na discussão #5263 se alguém a havia testado. Não houve resposta ali.
- Nos comentários do gist, ubergarm comparou as duas no DeepSeek-V3-0324. A diferença ficou dentro da margem de erro, e o autor concordou.
- A [Unsloth](https://unsloth.ai/docs/basics/dynamic-3.0-ggufs#calibration-dataset-overfitting) cita a v3 de bartowski e a v5\_rc em seus testes de comparação. Para as GGUFs que publica, ela diz usar um conjunto próprio.

## Verificações

Os arquivos foram baixados das fontes originais e comparados por SHA-256 e por conteúdo.

| Arquivo | Bytes | SHA-256 |
| --- | --- | --- |
| `groups_merged.txt` (Kalomaze) | 201.119 | `52062b7643edddbbc83435331ed1bc6ffc3eb463fae9df3551df52fb5638f0e8` |
| `groups_merged-enhancedV2.txt` (Dampf) | 280.970 | `f37380265fd32a08cbf6b8e6ee5f2d93e374bcd6d5c4d6b77dd46afc277c5395` |
| `groups_merged-enhancedV3.txt` (Dampf) = `calibration_datav3.txt` (bartowski) | 279.515 | `200e109bcd2b599fabcceaada7f52bbd1e7c8f9ae030b8dc59c011de039a8026` |
| `calibration_datav5.txt` (bartowski) | 1.715.463 | `bd925aea03bec5ddb103d81d72bf033d51f3f9354bacdca06ae8ec222148035b` |
| `combined_all_small.parquet` (eaddario, commit `d949207`) | 2.048.280 | `18d7bbadd66e00bfd9c80991972d8105ada83a67bddeffec38eaf893809492e2` |

Quanto do texto de cada arquivo aparece no outro, nos dois sentidos:

| Arquivo A | Arquivo B | A encontrado em B | B encontrado em A |
| --- | --- | --- | --- |
| `groups_merged` | `enhancedV2` | 100% | 71,4% |
| `groups_merged` | `enhancedV3` | 99,9% | 72,4% |
| `enhancedV2` | `enhancedV3` | 84,1% | 85,4% |
| `enhancedV3` | `datav5` | 100% (começo exato) | 16,7% |
| parte nova da `datav5` | `combined_all_small` (`d949207`) | 99,7% | cerca de 31% |
| `v6_prose.txt` | `datav5` | 100% | 26,6% |

**Método**: blocos de 100 caracteres seguidos e idênticos, ignorando espaços e quebras de linha. Há duas exceções. A linha `enhancedV3` e `datav5` compara o texto exato. A linha do `combined_all_small` compara linhas inteiras, com 20 caracteres ou mais; por blocos de 100 caracteres, 96,1% da parte nova é encontrado. A parte nova da `datav5` é tudo o que vem depois da v3: 1.373.396 caracteres.

## Observações

- **Conteúdo:** a v3 de bartowski, e portanto a v5 de bartowski, inclui um texto de blog abertamente racista e um termo racial num trecho de Moby-Dick. O corpus só orienta a quantização e não treina o modelo, mas o efeito desses trechos não foi medido.
- **Licença:** nenhum dos arquivos traz uma licença para o corpus inteiro, e as fontes dos acréscimos de Dampf não foram listadas. A página do conjunto de eaddario indica licença MIT.
- **Desempenho:** os testes públicos são poucos. Eles não mostram que uma dessas versões seja claramente melhor que as outras.

## Fontes

- [Discussão #5263 do llama.cpp](https://github.com/ggml-org/llama.cpp/discussions/5263)
- [Gist da v3 de bartowski](https://gist.github.com/bartowski1182/eb213dccb3571f863da82e99418f81e8)
- [Gist da v5 de bartowski](https://gist.github.com/bartowski1182/82ae9b520227f57d79ba04add13d0d0d)
- [Gist da v5\_rc de tristandruyen](https://gist.github.com/tristandruyen/9e207a95c7d75ddf37525d353e00659c)
- [Conjunto imatrix-calibration de eaddario](https://huggingface.co/datasets/eaddario/imatrix-calibration)
- [Artigo de bartowski sobre a v6](https://huggingface.co/blog/bartowski/imatrix-dataset)
- [Gist da v6 de bartowski (v6_conversations.json / v6_prose.txt)](https://gist.github.com/bartowski1182/e26453c0404e24eb317543ec5360f87a)
- [Documentação da Unsloth](https://unsloth.ai/docs/basics/dynamic-3.0-ggufs#calibration-dataset-overfitting)
