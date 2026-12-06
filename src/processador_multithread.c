#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <windows.h>

#define STB_IMAGE_IMPLEMENTATION
#include "../include/stb_image.h"

#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "../include/stb_image_write.h"

// Estrutura que armazena os dados necessários para cada thread
typedef struct {
    unsigned char *imagem;       // Endereço da imagem colorida
    unsigned char *imagem_cinza; // Endereço da imagem em escala de cinza
    int inicio;                  // Primeiro pixel que será processado
    int fim;                     // Limite final dos pixels (não incluso)
} DadosThread;

/* Função executada por cada thread */
void *processar_pixels(void *arg) {

    // Conversão de tipo (casting): arg é um ponteiro genérico,
    // mas aponta para uma estrutura do tipo DadosThread
    DadosThread *dados = (DadosThread *)arg;

    // Laço que determina quais pixels serão processados pela thread
    for (int i = dados->inicio; i < dados->fim; i++) {

        // Obtendo os valores dos componentes RGB de cada pixel
        unsigned char R = dados->imagem[i * 3];
        unsigned char G = dados->imagem[i * 3 + 1];
        unsigned char B = dados->imagem[i * 3 + 2];

        // Convertendo o pixel colorido para a escala de cinza
        // utilizando a fórmula ponderada dos componentes RGB
        unsigned char cinza = (unsigned char)(
            0.299 * R +
            0.587 * G +
            0.114 * B
        );

        // Atribuindo o mesmo valor de cinza aos três canais RGB
        dados->imagem_cinza[i * 3]     = cinza;
        dados->imagem_cinza[i * 3 + 1] = cinza;
        dados->imagem_cinza[i * 3 + 2] = cinza;
    }

    return NULL; // Indica que a função da thread terminou
}

int main(int argc, char *argv[]) {

    // argc informa a quantidade de argumentos recebidos
    // argv é o vetor que armazena esses argumentos
    if (argc < 4) {
        printf("Uso: %s <imagem_entrada> <imagem_saida> <numero_threads>\n", argv[0]);
        return 1;
    }

    int largura, altura, canais;

    // Carregando a imagem para a memória
    unsigned char *imagem = stbi_load(
        argv[1],
        &largura,
        &altura,
        &canais,
        3 // Solicita a imagem com três canais: RGB
    );

    if (imagem == NULL) {
        printf("Erro ao carregar a imagem.\n");
        return 1;
    }

    // Calculando a quantidade total de pixels da imagem
    int total_pixels = largura * altura;

    // Alocando memória para a imagem em escala de cinza.
    // São utilizados três espaços por pixel, pois a imagem
    // continuará armazenando os componentes RGB
    unsigned char *imagem_cinza = malloc(total_pixels * 3);

    if (imagem_cinza == NULL) {
        printf("Erro ao alocar memoria.\n");
        stbi_image_free(imagem);
        return 1;
    }

    // A função atoi converte uma string em um número inteiro
    // para definir a quantidade de threads
    int numero_threads = atoi(argv[3]);

    if (numero_threads <= 0) {
        printf("Numero de threads invalido.\n");
        free(imagem_cinza);
        stbi_image_free(imagem);
        return 1;
    }

    // Impede a criação de mais threads do que pixels disponíveis
    if (numero_threads > total_pixels) {
        numero_threads = total_pixels;
    }

    // Alocando memória para armazenar os identificadores das threads
    pthread_t *threads = malloc(numero_threads * sizeof(pthread_t));

    // Alocando uma estrutura DadosThread para cada thread
    DadosThread *dados = malloc(numero_threads * sizeof(DadosThread));

    if (threads == NULL || dados == NULL) {
        printf("Erro ao alocar memoria para threads.\n");
        free(threads);
        free(dados);
        free(imagem_cinza);
        stbi_image_free(imagem);
        return 1;
    }

    // Variáveis utilizadas para medir o tempo de execução
    LARGE_INTEGER frequencia, inicio, fim;

    // Armazena a frequência do contador de alta precisão
    // e registra o instante inicial da execução
    QueryPerformanceFrequency(&frequencia);
    QueryPerformanceCounter(&inicio);

    /* Divisão dos pixels entre as threads */
    for (int t = 0; t < numero_threads; t++) {

        // Cada thread recebe os endereços das imagens
        dados[t].imagem = imagem;
        dados[t].imagem_cinza = imagem_cinza;

        // Fórmula que determina a região de pixels de cada thread
        // Distribui os pixels de maneira proporcional entre as threads
        dados[t].inicio = t * total_pixels / numero_threads;
        dados[t].fim = (t + 1) * total_pixels / numero_threads;

        // Criando a thread e enviando os dados necessários
        pthread_create(
            &threads[t],          // Endereço onde será armazenado o identificador
            NULL,                 // Utiliza os atributos padrão da thread
            processar_pixels,     // Função que será executada pela thread
            &dados[t]             // Dados enviados para a função
        );
    }

    /* Aguarda todas as threads terminarem */
    for (int t = 0; t < numero_threads; t++) {

        // Faz a thread principal esperar até que a thread indicada termine
        pthread_join(threads[t], NULL);
    }

    // Registra o instante final após o término de todas as threads
    QueryPerformanceCounter(&fim);

    // Calculando o tempo total de execução em segundos
    double tempo = (double)(fim.QuadPart - inicio.QuadPart)
                  / frequencia.QuadPart;

    // Salvando a imagem convertida no formato JPG
    if (!stbi_write_jpg(argv[2], largura, altura, 3, imagem_cinza, 100)) {
        printf("Erro ao salvar a imagem.\n");
    } else {
        printf("Imagem convertida com sucesso!\n");
        printf("Dimensoes: %d x %d\n", largura, altura);
        printf("Threads utilizadas: %d\n", numero_threads);
        printf("Tempo de processamento: %.6f segundos\n", tempo);
    }

    // Liberando a memória alocada durante a execução
    free(threads);
    free(dados);
    free(imagem_cinza);
    stbi_image_free(imagem);

    return 0;
}