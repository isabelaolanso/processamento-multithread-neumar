# ==========================================
# 1. IMPORTAÇÃO DOS DADOS BRUTOS
# ==========================================
dados <- read.csv(
  "experimentos/resultados_brutos.csv",
  sep = ";",
  dec = ",",
  stringsAsFactors = FALSE
)

head(dados)
nrow(dados)
str(dados)

# ==========================================
# 2. ESTATISTICAS DESCRITIVAS
# ==========================================

# Tempo medio
tabela_media <- aggregate(
  tempo_s ~ imagem + resolucao + metodo + threads,
  data = dados,
  FUN = mean
)

# Mediana
tabela_mediana <- aggregate(
  tempo_s ~ imagem + resolucao + metodo + threads,
  data = dados,
  FUN = median
)

# Desvio padrao
tabela_desvio <- aggregate(
  tempo_s ~ imagem + resolucao + metodo + threads,
  data = dados,
  FUN = sd
)

# Quantidade de repeticoes
tabela_repeticoes <- aggregate(
  tempo_s ~ imagem + resolucao + metodo + threads,
  data = dados,
  FUN = length
)

# Renomear colunas
names(tabela_media)[5] <- "tempo_medio_s"
names(tabela_mediana)[5] <- "mediana_s"
names(tabela_desvio)[5] <- "desvio_padrao_s"
names(tabela_repeticoes)[5] <- "repeticoes"

# Consolidar as tabelas
resumo <- merge(
  tabela_media,
  tabela_mediana,
  by = c("imagem", "resolucao", "metodo", "threads")
)

resumo <- merge(
  resumo,
  tabela_desvio,
  by = c("imagem", "resolucao", "metodo", "threads")
)

resumo <- merge(
  resumo,
  tabela_repeticoes,
  by = c("imagem", "resolucao", "metodo", "threads")
)

# Visualizar tabela
print(resumo)

# ==========================================
# 3. SPEEDUP E REDUCAO PERCENTUAL
# ==========================================

# Obter o tempo medio sequencial de cada imagem
tempo_sequencial <- resumo$tempo_medio_s[
  resumo$metodo == "sequencial"
]

names(tempo_sequencial) <- resumo$imagem[
  resumo$metodo == "sequencial"
]

# Associar o tempo sequencial correspondente a cada imagem
resumo$tempo_sequencial_s <- tempo_sequencial[
  resumo$imagem
]

# Calcular speedup
resumo$speedup <- resumo$tempo_sequencial_s /
  resumo$tempo_medio_s

# Calcular reducao percentual do tempo
resumo$reducao_percentual <- (
  (resumo$tempo_sequencial_s - resumo$tempo_medio_s) /
    resumo$tempo_sequencial_s
) * 100

# Para o processamento sequencial, definir speedup = 1
# e reducao = 0
resumo$speedup[resumo$metodo == "sequencial"] <- 1

resumo$reducao_percentual[
  resumo$metodo == "sequencial"
] <- 0

# Visualizar os resultados
print(resumo)

# ==========================================
# 4. MELHOR CONFIGURACAO POR RESOLUCAO
# ==========================================

# Filtrar apenas configuracoes multithread
multithread <- resumo[
  resumo$metodo == "multithread",
]

# Encontrar a configuracao com maior speedup para cada imagem
melhores <- do.call(
  rbind,
  lapply(
    split(multithread, multithread$imagem),
    function(grupo) {
      grupo[which.max(grupo$speedup), ]
    }
  )
)

# Ordenar por resolucao
melhores <- melhores[
  order(melhores$imagem),
]

# Visualizar melhores configuracoes
print(melhores)

# ==========================================
# 5. EXPORTAR RESULTADOS
# ==========================================

# Salvar tabela completa
write.csv2(
  resumo,
  "analise/resumo_resultados.csv",
  row.names = FALSE
)

# Salvar tabela das melhores configuracoes
write.csv2(
  melhores,
  "analise/melhores_configuracoes.csv",
  row.names = FALSE
)

cat("Arquivos exportados com sucesso!\n")

# ==========================================
# 6. GRAFICOS DE TEMPO DE EXECUCAO
# ==========================================

# Criar pasta para os graficos
dir.create("analise/graficos", showWarnings = FALSE)

# Separar os tamanhos de imagem
imagens <- unique(resumo$imagem)

# Criar um grafico para cada imagem
for (img in imagens) {
  
  dados_grafico <- resumo[resumo$imagem == img, ]
  
  # Ordenar as configuracoes
  dados_grafico <- dados_grafico[
    order(dados_grafico$threads),
  ]
  
  png(
    filename = paste0("analise/graficos/tempo_", img, ".png"),
    width = 1000,
    height = 700
  )
  
  barplot(
    dados_grafico$tempo_medio_s,
    names.arg = ifelse(
      dados_grafico$metodo == "sequencial",
      "Sequencial",
      paste(dados_grafico$threads, "threads")
    ),
    main = paste("Tempo medio de execucao -", img),
    xlab = "Configuracao",
    ylab = "Tempo medio (segundos)",
    col = "steelblue",
    border = "black"
  )
  
  dev.off()
}

cat("Graficos de tempo criados com sucesso!\n")

# ==========================================
# 7. GRAFICOS DE SPEEDUP
# ==========================================

for (img in imagens) {
  
  dados_grafico <- resumo[resumo$imagem == img, ]
  
  dados_grafico <- dados_grafico[
    order(dados_grafico$threads),
  ]
  
  png(
    filename = paste0("analise/graficos/speedup_", img, ".png"),
    width = 1000,
    height = 700
  )
  
  barplot(
    dados_grafico$speedup,
    names.arg = ifelse(
      dados_grafico$metodo == "sequencial",
      "Sequencial",
      paste(dados_grafico$threads, "threads")
    ),
    main = paste("Speedup -", img),
    xlab = "Configuracao",
    ylab = "Speedup",
    col = "darkorange",
    border = "black",
    ylim = c(0, max(dados_grafico$speedup) * 1.2
    )
  )
  
  # Linha de referencia: speedup = 1
  abline(h = 1, lty = 2, lwd = 2, col = "red")
  
  dev.off()
}

cat("Graficos de speedup criados com sucesso!\n")

# ==========================================
# 8. GRAFICOS DE VARIABILIDADE (BOXPLOTS)
# ==========================================

for (img in imagens) {
  
  dados_boxplot <- dados[dados$imagem == img, ]
  
  # Criar nomes das configuracoes
  dados_boxplot$configuracao <- ifelse(
    dados_boxplot$metodo == "sequencial",
    "Sequencial",
    paste(dados_boxplot$threads, "threads")
  )
  
  # Definir ordem das configuracoes
  ordem <- c(
    "Sequencial",
    "1 threads",
    "2 threads",
    "4 threads",
    "8 threads",
    "16 threads"
  )
  
  dados_boxplot$configuracao <- factor(
    dados_boxplot$configuracao,
    levels = ordem
  )
  
  png(
    filename = paste0("analise/graficos/variabilidade_", img, ".png"),
    width = 1000,
    height = 700
  )
  
  boxplot(
    tempo_s ~ configuracao,
    data = dados_boxplot,
    main = paste("Variabilidade dos tempos -", img),
    xlab = "Configuracao",
    ylab = "Tempo de execucao (segundos)",
    col = "lightblue",
    border = "black"
  )
  
  dev.off()
}

cat("Graficos de variabilidade criados com sucesso!\n")

# ==========================================
# 9. TABELA FINAL DE RESULTADOS
# ==========================================

tabela_final <- melhores[, c(
  "imagem",
  "resolucao",
  "threads",
  "tempo_medio_s",
  "speedup",
  "reducao_percentual"
)]

# Arredondar os resultados
tabela_final$tempo_medio_s <- round(
  tabela_final$tempo_medio_s, 6
)

tabela_final$speedup <- round(
  tabela_final$speedup, 2
)

tabela_final$reducao_percentual <- round(
  tabela_final$reducao_percentual, 2
)

names(tabela_final) <- c(
  "Imagem",
  "Resolucao",
  "Threads",
  "Tempo_medio_s",
  "Speedup",
  "Reducao_percentual"
)

print(tabela_final)

# Exportar tabela final
write.csv2(
  tabela_final,
  "analise/tabela_final_resultados.csv",
  row.names = FALSE
)

cat("Tabela final exportada com sucesso!\n")

# ==========================================
# 10. GRAFICO DE LINHAS DAS REPETICOES
# ==========================================

for (img in imagens) {
  
  dados_linhas <- dados[dados$imagem == img, ]
  
  # Criar identificacao das configuracoes
  dados_linhas$configuracao <- ifelse(
    dados_linhas$metodo == "sequencial",
    "Sequencial",
    paste(dados_linhas$threads, "threads")
  )
  
  # Ordem das configuracoes
  ordem_config <- c(
    "Sequencial",
    "1 threads",
    "2 threads",
    "4 threads",
    "8 threads",
    "16 threads"
  )
  
  # Manter somente configuracoes existentes
  ordem_config <- ordem_config[
    ordem_config %in% dados_linhas$configuracao
  ]
  
  dados_linhas$configuracao <- factor(
    dados_linhas$configuracao,
    levels = ordem_config
  )
  
  # Criar posicoes no eixo X
  dados_linhas$posicao <- as.numeric(
    dados_linhas$configuracao
  )
  
  png(
    filename = paste0(
      "analise/graficos/linhas_repeticoes_",
      img,
      ".png"
    ),
    width = 1200,
    height = 800
  )
  
  # Criar grafico vazio
  plot(
    NA,
    xlim = c(1, length(ordem_config)),
    ylim = range(dados_linhas$tempo_s),
    xaxt = "n",
    xlab = "Configuracao",
    ylab = "Tempo de execucao (segundos)",
    main = paste("Variacao das repeticoes -", img)
  )
  
  # Configuracoes no eixo X
  axis(
    1,
    at = 1:length(ordem_config),
    labels = ordem_config
  )
  
  # Cores para cada repeticao
  cores <- c(
    "blue",
    "red",
    "darkgreen",
    "purple",
    "orange"
  )
  
  # Desenhar linhas e pontos de cada repeticao
  for (rep in 1:5) {
    
    dados_rep <- dados_linhas[
      dados_linhas$repeticao == rep,
    ]
    
    dados_rep <- dados_rep[
      order(dados_rep$posicao),
    ]
    
    lines(
      dados_rep$posicao,
      dados_rep$tempo_s,
      type = "b",
      col = cores[rep],
      pch = 16,
      lwd = 2
    )
  }
  
  # Legenda
  legend(
    "topright",
    legend = paste("Repeticao", 1:5),
    col = cores,
    pch = 16,
    lty = 1,
    lwd = 2,
    bty = "n"
  )
  
  dev.off()
}

cat("Graficos de linhas das repeticoes criados!\n")

# ==========================================
# 11. COEFICIENTE DE VARIACAO (CV)
# ==========================================

# Calcular o coeficiente de variacao
resumo$coeficiente_variacao <- (
  resumo$desvio_padrao_s / resumo$tempo_medio_s
) * 100

# Arredondar para facilitar a leitura
resumo$coeficiente_variacao <- round(
  resumo$coeficiente_variacao,
  2
)

# Exibir os resultados
print(
  resumo[, c(
    "imagem",
    "metodo",
    "threads",
    "tempo_medio_s",
    "desvio_padrao_s",
    "coeficiente_variacao"
  )]
)

# Exportar tabela de coeficiente de variacao
write.csv2(
  resumo[, c(
    "imagem",
    "metodo",
    "threads",
    "tempo_medio_s",
    "desvio_padrao_s",
    "coeficiente_variacao"
  )],
  "analise/coeficiente_variacao.csv",
  row.names = FALSE
)

cat("Coeficiente de variacao calculado e exportado!\n")

# ==========================================
# 12. TABELA CONSOLIDADA DOS RESULTADOS
# ==========================================

tabela_consolidada <- resumo[, c(
  "imagem",
  "resolucao",
  "metodo",
  "threads",
  "tempo_medio_s",
  "mediana_s",
  "desvio_padrao_s",
  "speedup",
  "reducao_percentual",
  "coeficiente_variacao"
)]

# Arredondar os valores para facilitar a leitura
tabela_consolidada$tempo_medio_s <- round(
  tabela_consolidada$tempo_medio_s, 6
)

tabela_consolidada$mediana_s <- round(
  tabela_consolidada$mediana_s, 6
)

tabela_consolidada$desvio_padrao_s <- round(
  tabela_consolidada$desvio_padrao_s, 6
)

tabela_consolidada$speedup <- round(
  tabela_consolidada$speedup, 3
)

tabela_consolidada$reducao_percentual <- round(
  tabela_consolidada$reducao_percentual, 2
)

# Exibir tabela
print(tabela_consolidada)

# Exportar tabela consolidada
write.csv2(
  tabela_consolidada,
  "analise/tabela_consolidada.csv",
  row.names = FALSE
)

cat("Tabela consolidada exportada com sucesso!\n")

# ==========================================
# 13. GANHO OU PERDA AO AUMENTAR THREADS
# ==========================================

# Selecionar apenas configuracoes multithread
dados_threads <- resumo[
  resumo$metodo == "multithread",
]

# Criar lista para armazenar resultados
comparacoes <- list()

# Analisar cada tamanho de imagem separadamente
for (img in unique(dados_threads$imagem)) {
  
  grupo <- dados_threads[
    dados_threads$imagem == img,
  ]
  
  # Ordenar pelo numero de threads
  grupo <- grupo[order(grupo$threads), ]
  
  # Comparar configuracoes consecutivas
  if (nrow(grupo) > 1) {
    
    for (i in 2:nrow(grupo)) {
      
      tempo_anterior <- grupo$tempo_medio_s[i - 1]
      tempo_atual <- grupo$tempo_medio_s[i]
      
      ganho_percentual <- (
        (tempo_anterior - tempo_atual) /
          tempo_anterior
      ) * 100
      
      comparacoes[[length(comparacoes) + 1]] <- data.frame(
        imagem = img,
        threads_anterior = grupo$threads[i - 1],
        threads_atual = grupo$threads[i],
        tempo_anterior_s = tempo_anterior,
        tempo_atual_s = tempo_atual,
        ganho_perda_percentual = ganho_percentual
      )
    }
  }
}

# Juntar todas as comparacoes
analise_ganho_threads <- do.call(
  rbind,
  comparacoes
)

# Arredondar valores
analise_ganho_threads$tempo_anterior_s <- round(
  analise_ganho_threads$tempo_anterior_s,
  6
)

analise_ganho_threads$tempo_atual_s <- round(
  analise_ganho_threads$tempo_atual_s,
  6
)

analise_ganho_threads$ganho_perda_percentual <- round(
  analise_ganho_threads$ganho_perda_percentual,
  2
)

# Exibir tabela
print(analise_ganho_threads)

# Exportar resultados
write.csv2(
  analise_ganho_threads,
  "analise/ganho_ao_aumentar_threads.csv",
  row.names = FALSE
)

cat("Analise de ganho e perda entre threads concluida!\n")
