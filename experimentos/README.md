
# Experimentos de processamento de imagens

## Objetivo

Avaliar o desempenho do processamento de imagens em escala de cinza utilizando uma implementação sequencial e uma implementação multithread em C, observando como o tempo de processamento varia de acordo com a resolução da imagem e a quantidade de threads utilizada.

## Imagens utilizadas

Foram utilizadas três versões de uma mesma imagem, em diferentes resoluções:

| Categoria | Resolução | Número de pixels |
|---|---:|---:|
| Pequena | 800 × 662 | 529.600 |
| Original | 1600 × 1324 | 2.118.400 |
| Grande | 3200 × 2648 | 8.473.600 |

As imagens de menor e maior resolução foram geradas a partir da imagem original utilizando o programa de redimensionamento desenvolvido em C.

## Configurações testadas

Para cada resolução, foram realizadas execuções com:

- Processamento sequencial;
- Multithread com 2 threads;
- Multithread com 4 threads;
- Multithread com 8 threads;
- Multithread com 16 threads.

Adicionalmente, foi realizado um experimento com 1 thread na implementação multithread, utilizando a imagem original, para observar o desempenho dessa implementação sem divisão do trabalho entre múltiplas threads.

## Repetições

Cada configuração principal foi executada cinco vezes.

Os experimentos totalizam 80 execuções registradas:

| Resolução | Configurações | Execuções |
|---|---|---:|
| Pequena (800 × 662) | Sequencial, 2, 4, 8 e 16 threads | 25 |
| Original (1600 × 1324) | Sequencial, 1, 2, 4, 8 e 16 threads | 30 |
| Grande (3200 × 2648) | Sequencial, 2, 4, 8 e 16 threads | 25 |
| **Total** | | **80** |

Cada configuração foi executada cinco vezes, e os tempos individuais foram registrados para posterior análise.

## Dados brutos

O arquivo `resultados_brutos.csv` contém os tempos individuais das execuções, com as seguintes colunas:

- **imagem:** identificação da resolução utilizada;
- **resolucao:** dimensões da imagem;
- **metodo:** sequencial ou multithread;
- **threads:** quantidade de threads utilizada;
- **repeticao:** número da repetição;
- **tempo_s:** tempo de processamento em segundos.

Os valores foram registrados sem excluir resultados atípicos das séries válidas.

Uma série anterior de cinco execuções com 16 threads para a imagem grande foi descartada e substituída por uma nova série de cinco execuções. Apenas a série substituta está incluída nos dados brutos utilizados na análise.

## Métricas de análise

Os resultados são analisados por meio das seguintes métricas:

### Tempo médio

Média aritmética dos cinco tempos registrados para cada configuração.

### Speedup

Compara o tempo sequencial com o tempo da execução multithread:

`Speedup = Tempo sequencial / Tempo multithread`

Valores maiores que 1 indicam que a execução multithread foi mais rápida que a sequencial.

### Redução percentual do tempo

Calculada em relação ao tempo sequencial:

`Redução (%) = [(Tempo sequencial - Tempo multithread) / Tempo sequencial] × 100`

Valores positivos representam redução no tempo de processamento. Valores negativos indicam que a execução multithread foi mais lenta que a sequencial.

## Observação metodológica

Na implementação sequencial, a medição do tempo contempla o processamento dos pixels.

Na implementação multithread, a medição contempla o processamento, incluindo o custo de criação e finalização das threads.

Essa diferença deve ser considerada na interpretação e comparação dos resultados, principalmente nas imagens de menor resolução, nas quais a sobrecarga de gerenciamento de threads pode representar uma parcela maior do tempo total.

Os programas exibem o tempo de execução em milissegundos, enquanto os dados brutos dos experimentos permanecem registrados em segundos no arquivo CSV.

## Arquivos

- `resultados_brutos.csv`: tempos individuais de todas as execuções consideradas na análise.
- `historico_cmd.txt`: histórico dos comandos executados no CMD durante o desenvolvimento e a experimentação.
