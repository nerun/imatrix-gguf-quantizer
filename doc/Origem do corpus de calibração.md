# Origem do corpus de calibração do Nerun's Imatrix GGUF Quantizer

1 Dez 2026 (atualizado em 15 Dez 2026)  
Por Daniel Dias Rodrigues (a.k.a. "Nerun")  
Assisted-by: Claude Opus 5.5

## Resumo

O Nerun's Imatrix GGUF Quantizer usa por padrão o `calibration_datav3.txt`, publicado por bartowski. Esse arquivo é, byte a byte (mesmo hash), o `groups_merged-enhancedV3.txt` de Dampf (usuário Dampfinchen no GitHub e no Hugging Face), que ampliou o `groups_merged.txt` de Kalomaze.

Os dois arquivos foram compartilhados em 2024 na [discussão #5263 do llama.cpp](https://github.com/ggml-org/llama.cpp/discussions/5263), sobre imatrix. Depois vieram derivados: a `calibration_data_v5_rc.txt` de tristandruyen e a `calibration_datav5.txt` de bartowski, que acrescenta texto do conjunto de eaddario.

Em dezembro de 2026, seis desses arquivos foram comparados por KL-divergence no Qwen3.5-4B (veja [Testes próprios](#testes-próprios)). Nenhum superou a v3 de forma consistente, e ela continua sendo o padrão.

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

Em 14 de maio de 2024, Dampf publicou três variantes do `groups_merged.txt` de Kalomaze. Ele achou que faltavam histórias, conversas, roleplay em vários estilos e charadas, e acrescentou exemplos tirados de conjuntos públicos do Hugging Face e de sites. Ele não listou as fontes.

| Variante | Conteúdo |
| --- | --- |
| `groups_merged-enhancedV2.txt` | O arquivo de Kalomaze mais os acréscimos de Dampf |
| `groups_merged-enhancedV2-TurboMini.txt` | A V2 mais uma parte menor da calibração de TurboDerp |
| `groups_merged-enhancedV2-MegaTurboDerp.txt` | A V2 mais uma parte maior da calibração de TurboDerp |

Em 24 de maio, publicou a `groups_merged-enhancedV3.txt`, sem explicar o que mudou.

Dampf não deu link para os dados de TurboDerp, mas a origem foi confirmada pelo conteúdo: é a calibração padrão do ExLlamaV2, projeto de turboderp, na pasta [`standard_cal_data`](https://github.com/turboderp-org/exllamav2/tree/master/exllamav2/conversion/standard_cal_data). O que as variantes TurboMini e MegaTurboDerp acrescentam à V2 vem quase todo dali: 89,4% na `MegaTurboDerp` e 73,4% na `TurboMini`.

O material de TurboDerp só entrou nessas duas variantes. A `enhancedV2` simples e a V3 não têm nada dele, e as derivadas posteriores partem da V3: a v3 e a v5 de bartowski, também sem material de TurboDerp, e a v4\_1 e v5\_rc de tristandruyen.

### Desempenho: diferenças pequenas

Os testes foram feitos por InferenceIllusionist, com a ferramenta de perplexidade do llama.cpp. Ele comparou cada modelo comprimido com o original, sem compressão, sempre no mesmo texto de avaliação (a validação do ARC-Challenge). Cada configuração rodou uma única vez, e cada imatrix foi calculada com o arquivo de calibração inteiro. Como texto de avaliação, ele usou o arquivo binário `arc-challenge-validation.bin`, lido como texto corrido (opção `-bf`). Os [testes próprios](#testes-próprios) mostram que essa forma de medir distorce os resultados.

O KLD mede o quanto as respostas do modelo comprimido se afastam das do original. O KLD médio é a medida principal. O KLD 99% e o KLD 99,9% mostram os piores 1% e 0,1% dos tokens, e o KLD máximo, o pior token isolado. Nas tabelas, menor é melhor em todas as colunas, exceto na última.

#### IQ2\_XXS (compressão muito forte), modelo Excalibur-7B

A V3 ainda não existia quando este teste foi feito.

| Arquivo | Perplexidade | KLD médio | KLD 99% | KLD 99,9% | KLD máximo | Mesma resposta mais provável |
| --- | --- | --- | --- | --- | --- | --- |
| `groups_merged` (Kalomaze) | 6,7539 | 0,4641 ± 0,0064 | 3,873 | 7,615 | 12,060 | 77,57% |
| `enhancedV2` (Dampf) | 6,5459 | 0,4498 ± 0,0062 | 3,696 | 7,380 | 11,063 | 78,05% |
| `enhancedV2-TurboMini` (Dampf) | 6,5595 | 0,4418 ± 0,0061 | 3,762 | 6,942 | 11,406 | 78,06% |
| `enhancedV2-MegaTurboDerp` (Dampf) | 6,6108 | 0,4384 ± 0,0061 | 3,661 | 6,950 | 11,516 | 78,03% |

O modelo original teve perplexidade 5,5479.

Nesse nível, as três variantes de Dampf superaram o arquivo de Kalomaze em todas as medidas, quase sempre com folga maior que a margem de erro. Entre elas, as diferenças foram pequenas. As duas versões com TurboDerp tiveram o menor KLD médio e o menor KLD 99,9%, mas empataram entre si. Dampf recomendou a TurboMini, por ser menor e mais rápida de processar que a MegaTurboDerp.

#### Q4\_K\_S (compressão moderada), modelo Llama 3 8B base

| Arquivo | Perplexidade | KLD médio | KLD 99% | KLD 99,9% | KLD máximo | Mesma resposta mais provável |
| --- | --- | --- | --- | --- | --- | --- |
| `groups_merged` (Kalomaze) | 3,1394 | 0,010434 ± 0,000150 | 0,073867 | 0,146927 | 0,4926 | 96,16% |
| `enhancedV2` (Dampf) | 3,1360 | 0,010482 ± 0,000150 | 0,073819 | 0,160037 | 0,3111 | 96,04% |
| `enhancedV2-TurboMini` (Dampf) | 3,1406 | 0,010495 ± 0,000151 | 0,074224 | 0,155217 | 0,3737 | 96,09% |
| `enhancedV2-MegaTurboDerp` (Dampf) | 3,1415 | 0,010586 ± 0,000150 | 0,074779 | 0,154857 | 0,3458 | 96,09% |
| `enhancedV3` (Dampf) | 3,1383 | 0,010202 ± 0,000148 | 0,072964 | 0,161255 | 0,3575 | 96,05% |

O modelo original teve perplexidade 3,1145.

Nesse nível, todos os arquivos ficaram muito próximos do original e uns dos outros. A V3 teve o menor KLD médio, pouco além da margem de erro em relação ao de Kalomaze, e o menor KLD 99%. Em compensação, teve o pior KLD 99,9%, praticamente empatada com a V2. O arquivo de Kalomaze teve o melhor KLD 99,9% e o pior KLD máximo. As versões com TurboDerp, que lideraram no IQ2\_XXS, ficaram um pouco atrás no KLD médio, dentro da margem de erro ou perto dela. Na resposta mais provável, todos empataram dentro da margem de erro (cerca de ± 0,17%). O KLD máximo é o valor de um único token e varia muito, então pesa pouco na comparação.

Dampf considerou a V3 pior que a V2, mas os números não sustentam essa leitura. A V3 tem KLD médio e KLD 99% menores, e as duas empatam no KLD 99,9% e na resposta mais provável. A V2 só vence na perplexidade, por diferença desprezível, e no KLD máximo.

#### Conclusões

- Com cerca de 4 bits ou mais, a escolha entre esses arquivos faz pouca diferença.
- Com compressão muito forte, o texto de calibração mais variado trouxe uma melhora mensurável.
- A V3 não foi testada em IQ2\_XXS nessa discussão. Os [testes próprios](#testes-próprios) cobrem esse nível.
- Os testes são poucos: dois modelos, um único texto de avaliação, modelos base em vez de instruct e nenhuma avaliação com código. Dampf pediu testes com MMLU, com Wikitext e com o Llama 3 8B Instruct, mas eles não foram feitos. Os testes próprios incluem MMLU e Wikitext.

## bartowski: v3, v5 e v6

A `calibration_datav3.txt` de bartowski é a `enhancedV3` de Dampf com outro nome. O [gist](https://gist.github.com/bartowski1182/eb213dccb3571f863da82e99418f81e8) credita Dampf e Kalomaze, e esse é o link usado pelo quantizador.

A [`calibration_datav5.txt`](https://gist.github.com/bartowski1182/82ae9b520227f57d79ba04add13d0d0d), de 2 de janeiro de 2026, tem cerca de 6 vezes o tamanho da v3:

- **Começo (16,7%):** a v3 inteira, copiada sem alterações.
- **Restante (83,3%):** 99,7% encontrado no `combined_all_small.parquet` do [conjunto de eaddario](https://huggingface.co/datasets/eaddario/imatrix-calibration), na versão do commit `d949207`, de 24 de maio de 2025. A v5 usa cerca de 31% desse arquivo.

O conjunto de eaddario não fez parte da discussão do llama.cpp. Ele entra na história só como fonte da v5.

Em agosto de 2026, bartowski passou a usar a receita v6. Ela combina 54 trechos de prosa tirados da v5 com 137 conversas que são formatadas para cada modelo. Segundo [testes do próprio bartowski](https://huggingface.co/blog/bartowski/imatrix-dataset), as diferenças entre v5 e v6 foram pequenas e mistas.

## tristandruyen: v4\_1 e v5\_rc

A [`calibration_data_v5_rc.txt`](https://gist.github.com/tristandruyen/9e207a95c7d75ddf37525d353e00659c) de tristandruyen parte da v3 de bartowski, que aparece inteira e sem alterações no fim dos dois arquivos dele. A `calibration_datav4_1.txt` acrescenta, antes da v3, 42 trechos da Wikipédia em cerca de 22 idiomas, nenhum em inglês (10.065 caracteres, 3,5% do arquivo). São trechos tirados de artigos atuais, sem a formatação do Wikitext. A v5\_rc mantém esses trechos e acrescenta mais 124 mil caracteres, com código e mais texto multilíngue. O objetivo era cobrir melhor modelos MoE esparsos.

Apesar do nome, ela não é a v5 de bartowski: tem cerca de 409 mil caracteres, contra 1,65 milhão.

- Em agosto de 2024, o usuário celunah perguntou na discussão #5263 se alguém a havia testado. Não houve resposta ali.
- Nos comentários do gist, ubergarm comparou as duas no DeepSeek-V3-0324. A diferença ficou dentro da margem de erro, e o autor concordou.
- A [Unsloth](https://unsloth.ai/docs/basics/dynamic-3.0-ggufs#calibration-dataset-overfitting) cita a v3 de bartowski e a v5\_rc em seus testes de comparação. Para as GGUFs que publica, ela diz usar um conjunto próprio.

## Testes próprios

Em dezembro de 2026, seis arquivos foram comparados por KL-divergence no Qwen3.5-4B. Os resultados completos estão em dois relatórios, [KLD Report (JSON)](KLD%20Report%20%28JSON%29.md) e [KLD Report (BIN)](KLD%20Report%20%28BIN%29.md). Cada relatório explica como ler as tabelas e o critério de empate.

### Como foram feitos

- A imatrix foi calculada com `llama-imatrix` sobre uma cópia Q8\_0 do modelo, com o arquivo de calibração inteiro e todas as camadas na GPU (`-ngl all`). Numa primeira tentativa, com parte das camadas na CPU, essas camadas ficaram fora da imatrix. Por isso, cada imatrix foi conferida: todas têm as 248 entradas esperadas para esse modelo.
- Os quants IQ1\_S, IQ2\_XXS, IQ3\_S e Q4\_K\_M foram feitos a partir do BF16, com `llama-quantize --imatrix`.
- O KLD foi medido com `llama-perplexity`, em 64 trechos de 512 tokens, sobre três textos do conjunto de validação [ikawrakow/validation-datasets-for-llama.cpp](https://huggingface.co/datasets/ikawrakow/validation-datasets-for-llama.cpp): a validação do ARC-Challenge, a validação do MMLU e o `wiki.test.raw` (teste do WikiText-2).
- Cada configuração rodou uma única vez.

Os relatórios usam nomes curtos para os arquivos:

| Nome nos relatórios | Arquivo |
| --- | --- |
| Dampf_v2 | `groups_merged-enhancedV2.txt` |
| Dampf_v2tm | `groups_merged-enhancedV2-TurboMini.txt` |
| Dampf_v3 | `groups_merged-enhancedV3.txt` = `calibration_datav3.txt` |
| Bart_v5 | `calibration_datav5.txt` |
| Trist_v4 | `calibration_datav4_1.txt` |
| Trist_v5 | `calibration_data_v5_rc.txt` |

### Os dois relatórios

Os relatórios diferem só na forma do ARC-Challenge e do MMLU. O wiki é o mesmo texto nos dois.

| Relatório | ARC-Challenge e MMLU | Logits de referência |
| --- | --- | --- |
| [KLD Report (JSON)](KLD%20Report%20%28JSON%29.md) | arquivos `.bin` convertidos para JSON com o programa `convert` do próprio conjunto, passados com `-f` | Q8\_0 |
| [KLD Report (BIN)](KLD%20Report%20%28BIN%29.md) | arquivos `.bin` originais, passados com `-bf` | BF16 |

Nos dois casos, o `llama-perplexity` lê o arquivo inteiro como texto corrido. Isso não é a avaliação de múltipla escolha do ARC ou do MMLU, que usa `--multiple-choice` e mede acertos. O que se mede é o KLD sobre o conteúdo do arquivo: perguntas e respostas, mais a sintaxe do JSON ou os bytes do formato binário.

### Por que os resultados mudaram

No wiki, os dois relatórios deram praticamente os mesmos números (no IQ2\_XXS da `calibration_datav4_1.txt`, 0,609853 contra 0,609750). Trocar os logits de referência de Q8\_0 para BF16 não fez diferença prática.

No ARC-Challenge e no MMLU, a classificação virou. A `calibration_datav5.txt`, pior no IQ2\_XXS do JSON, passou a ser a melhor no BIN, com folga sobre todos os outros. As perguntas são as mesmas; muda só o que vem em volta delas. O `arc-challenge-validation.bin` começa com uma tabela de posições em binário: 12% dos bytes do arquivo são nulos e 13,6% não são texto. Lidos como texto, esses bytes viram tokens sem sentido, que o modelo tem de prever.

A distância entre o melhor e o pior arquivo, em KLD médio, mostra o efeito (JSON / BIN):

| Quant | ARC-Challenge | MMLU | wiki |
| --- | --- | --- | --- |
| IQ1\_S | 14,1% / 14,4% | 10,4% / 10,7% | 2,4% / 2,4% |
| IQ2\_XXS | 7,3% / 13,1% | 5,6% / 10,1% | 5,9% / 5,9% |
| IQ3\_S | 2,6% / 15,1% | 2,5% / 12,5% | 5,0% / 4,9% |
| Q4\_K\_M | 4,1% / 6,0% | 5,2% / 5,0% | 2,1% / 1,9% |

Com o binário, a diferença entre os arquivos dobra no IQ2\_XXS e passa de cerca de 2,5% para 12–15% no IQ3\_S. O relatório BIN mede sobretudo como cada quant lida com esses bytes, e não foi usado na decisão. Os testes de InferenceIllusionist na discussão #5263 usaram o mesmo `.bin` como texto e têm a mesma ressalva.

Nenhum dos seis arquivos contém o texto de avaliação. Não foi encontrado nenhum trecho de 60 caracteres dos arquivos no `wiki.test.raw` (desfazendo a formatação do Wikitext), nenhuma das 1.266 perguntas do MMLU testadas e nenhum dos 365 trechos de perguntas do ARC-Challenge.

### Resultados (JSON e wiki)

- **IQ1\_S:** o modelo fica inutilizável com qualquer arquivo. O KLD médio vai de 1,37 a 1,88, e a resposta mais provável coincide com a do original em só 43% a 61% dos tokens. As diferenças entre arquivos nesse nível têm pouco valor prático.
- **IQ3\_S e Q4\_K\_M:** todos empatam com o melhor, exceto a `calibration_datav5.txt` no IQ3\_S do wiki.
- **IQ2\_XXS:** é o único nível em que os arquivos se separam e o modelo ainda é usável.

Veredito de cada arquivo no IQ2\_XXS. Empate significa que a diferença para o melhor não passa da soma das margens de erro dos dois.

| Arquivo | ARC-Challenge (JSON) | MMLU (JSON) | wiki |
| --- | --- | --- | --- |
| `enhancedV2` | melhor | melhor | empate |
| `enhancedV2-TurboMini` | empate | empate | pior |
| `enhancedV3` = `calibration_datav3.txt` | pior | empate | empate |
| `calibration_datav5.txt` | pior | pior | pior |
| `calibration_datav4_1.txt` | pior | empate | melhor |
| `calibration_data_v5_rc.txt` | pior | pior | pior |

A `enhancedV2` é a única que não fica atrás em nenhum teste. A V3 empata no MMLU e no wiki e fica atrás só no ARC-Challenge, por 3,2% no KLD médio, pouco além da margem. Nesse nível, os testes dão uma pequena vantagem à V2, como Dampf havia sugerido. Nos demais níveis, as duas empatam.

A `calibration_datav4_1.txt` difere da V3 só nos 3,5% de trechos multilíngues, e mesmo assim os resultados das duas no IQ1\_S variam até cerca de 4%, às vezes a favor de uma, às vezes da outra. Mudanças pequenas no texto já movem os quants muito baixos tanto quanto trocar de arquivo.

### Decisão

O padrão continua sendo o `calibration_datav3.txt` (= `enhancedV3`). A `enhancedV2` teve o resultado mais consistente no IQ2\_XXS, mas a vantagem é pequena, e manter a v3 evita mudar o quantizador e os model cards já publicados. A v3 também tem link estável no gist de bartowski.

### Limites

- Um único modelo, de 4B, e uma execução por configuração.
- Textos de avaliação só em inglês, sem conversa nem código.
- ARC-Challenge e MMLU medidos como texto, não como tarefa de múltipla escolha.

## Verificações

Os arquivos foram baixados das fontes originais e comparados por SHA-256 e por conteúdo.

| Arquivo | Bytes | SHA-256 |
| --- | --- | --- |
| `groups_merged.txt` (Kalomaze) | 201.119 | `52062b7643edddbbc83435331ed1bc6ffc3eb463fae9df3551df52fb5638f0e8` |
| `groups_merged-enhancedV2.txt` (Dampf) | 280.970 | `f37380265fd32a08cbf6b8e6ee5f2d93e374bcd6d5c4d6b77dd46afc277c5395` |
| `groups_merged-enhancedV3.txt` (Dampf) = `calibration_datav3.txt` (bartowski) | 279.515 | `200e109bcd2b599fabcceaada7f52bbd1e7c8f9ae030b8dc59c011de039a8026` |
| `calibration_datav5.txt` (bartowski) | 1.715.463 | `bd925aea03bec5ddb103d81d72bf033d51f3f9354bacdca06ae8ec222148035b` |
| `combined_all_small.parquet` (eaddario, commit `d949207`) | 2.048.280 | `18d7bbadd66e00bfd9c80991972d8105ada83a67bddeffec38eaf893809492e2` |
| `calibration_datav4_1.txt` (tristandruyen) | 296.502 | `9a1f9031fde80b6adaf6bee952b01028bc9d9834da0d3b10d456a792ce252cfe` |
| `calibration_data_v5_rc.txt` (tristandruyen) | 437.065 | `2a0118c633250aad448cfc2d103e10a731af6974dab1738ca19261fce3587b80` |

Quanto do texto de cada arquivo aparece no outro, nos dois sentidos:

| Arquivo A | Arquivo B | A encontrado em B | B encontrado em A |
| --- | --- | --- | --- |
| `groups_merged` | `enhancedV2` | 100% | 71,4% |
| `groups_merged` | `enhancedV3` | 99,9% | 72,4% |
| `enhancedV2` | `enhancedV3` | 84,1% | 85,4% |
| `enhancedV3` | `datav5` | 100% (começo exato) | 16,7% |
| parte nova da `datav5` | `combined_all_small` (`d949207`) | 99,7% | cerca de 31% |
| `v6_prose.txt` | `datav5` | 100% | 26,6% |
| `enhancedV3` | `v4_1` | 100% (fim exato) | 96,5% |
| `enhancedV3` | `v5_rc` | 100% (fim exato) | 67,2% |
| `v4_1` | `v5_rc` | 100% | 69,1% |

**Método**: blocos de 100 caracteres seguidos e idênticos, ignorando espaços e quebras de linha. Há duas exceções. As linhas da `enhancedV3` com a `datav5`, a `v4_1` e a `v5_rc` comparam o texto exato. A linha do `combined_all_small` compara linhas inteiras, com 20 caracteres ou mais; por blocos de 100 caracteres, 96,1% da parte nova é encontrado. A parte nova da `datav5` é tudo o que vem depois da v3: 1.373.396 caracteres.

## Observações

- **Conteúdo:** a v3 de bartowski, e portanto a v5 de bartowski, inclui um texto de blog abertamente racista e um termo racial num trecho de Moby-Dick. O corpus só orienta a quantização e não treina o modelo, mas o efeito desses trechos não foi medido.
- **Licença:** nenhum dos arquivos traz uma licença para o corpus inteiro, e as fontes dos acréscimos de Dampf não foram listadas. A página do conjunto de eaddario indica licença MIT.
- **Desempenho:** os testes públicos são poucos. Eles não mostram que uma dessas versões seja claramente melhor que as outras. Os [testes próprios](#testes-próprios) chegaram à mesma conclusão: as diferenças só são grandes no IQ1\_S, que é inutilizável com qualquer arquivo.

## Fontes

- [Discussão #5263 do llama.cpp](https://github.com/ggml-org/llama.cpp/discussions/5263)
- [Gist da v3 de bartowski](https://gist.github.com/bartowski1182/eb213dccb3571f863da82e99418f81e8)
- [Gist da v5 de bartowski](https://gist.github.com/bartowski1182/82ae9b520227f57d79ba04add13d0d0d)
- [Gist da v5\_rc de tristandruyen](https://gist.github.com/tristandruyen/9e207a95c7d75ddf37525d353e00659c)
- [Conjunto imatrix-calibration de eaddario](https://huggingface.co/datasets/eaddario/imatrix-calibration)
- [Artigo de bartowski sobre a v6](https://huggingface.co/blog/bartowski/imatrix-dataset)
- [Gist da v6 de bartowski (v6_conversations.json / v6_prose.txt)](https://gist.github.com/bartowski1182/e26453c0404e24eb317543ec5360f87a)
- [Documentação da Unsloth](https://unsloth.ai/docs/basics/dynamic-3.0-ggufs#calibration-dataset-overfitting)
- [ikawrakow/validation-datasets-for-llama.cpp](https://huggingface.co/datasets/ikawrakow/validation-datasets-for-llama.cpp)
- [KLD Report (JSON)](KLD%20Report%20%28JSON%29.md)
- [KLD Report (BIN)](KLD%20Report%20%28BIN%29.md)
