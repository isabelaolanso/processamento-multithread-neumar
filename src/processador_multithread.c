
#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <windows.h>

#define STB_IMAGE_IMPLEMENTATION
#include "../include/stb_image.h"

#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "../include/stb_image_write.h"

typedef struct {
    unsigned char *imagem;
    unsigned char *imagem_cinza;
    int inicio;
    int fim;
} DadosThread;

/* Função executada por cada thread */
void *processar_pixels(void *arg) {

    DadosThread *dados = (DadosThread *)arg;

    for (int i = dados->inicio; i < dados->fim; i++) {

        unsigned char R = dados->imagem[i * 3];
        unsigned char G = dados->imagem[i * 3 + 1];
        unsigned char B = dados->imagem[i * 3 + 2];

        unsigned char cinza = (unsigned char)(
            0.299 * R +
            0.587 * G +
            0.114 * B
        );

        dados->imagem_cinza[i * 3]     = cinza;
        dados->imagem_cinza[i * 3 + 1] = cinza;
        dados->imagem_cinza[i * 3 + 2] = cinza;
    }

    return NULL;
}

int main(int argc, char *argv[]) {

    if (argc < 4) {
        printf("Uso: %s <imagem_entrada> <imagem_saida> <numero_threads>\n", argv[0]);
        return 1;
    }

    int largura, altura, canais;

    unsigned char *imagem = stbi_load(
        argv[1],
        &largura,
        &altura,
        &canais,
        3
    );

    if (imagem == NULL) {
        printf("Erro ao carregar a imagem.\n");
        return 1;
    }

    int total_pixels = largura * altura;

    unsigned char *imagem_cinza = malloc(total_pixels * 3);

    if (imagem_cinza == NULL) {
        printf("Erro ao alocar memoria.\n");
        stbi_image_free(imagem);
        return 1;
    }

    int numero_threads = atoi(argv[3]);

    if (numero_threads <= 0) {
        printf("Numero de threads invalido.\n");
        free(imagem_cinza);
        stbi_image_free(imagem);
        return 1;
    }

    if (numero_threads > total_pixels) {
        numero_threads = total_pixels;
    }

    pthread_t *threads = malloc(numero_threads * sizeof(pthread_t));
    DadosThread *dados = malloc(numero_threads * sizeof(DadosThread));

    if (threads == NULL || dados == NULL) {
        printf("Erro ao alocar memoria para threads.\n");
        free(threads);
        free(dados);
        free(imagem_cinza);
        stbi_image_free(imagem);
        return 1;
    }

    LARGE_INTEGER frequencia, inicio, fim;

    QueryPerformanceFrequency(&frequencia);
    QueryPerformanceCounter(&inicio);

    /* Divisão dos pixels entre as threads */
    for (int t = 0; t < numero_threads; t++) {

        dados[t].imagem = imagem;
        dados[t].imagem_cinza = imagem_cinza;

        dados[t].inicio = t * total_pixels / numero_threads;
        dados[t].fim = (t + 1) * total_pixels / numero_threads;

        pthread_create(
            &threads[t],
            NULL,
            processar_pixels,
            &dados[t]
        );
    }

    /* Aguarda todas as threads terminarem */
    for (int t = 0; t < numero_threads; t++) {
        pthread_join(threads[t], NULL);
    }

    QueryPerformanceCounter(&fim);

    double tempo = (double)(fim.QuadPart - inicio.QuadPart)
                  / frequencia.QuadPart;

    if (!stbi_write_jpg(argv[2], largura, altura, 3, imagem_cinza, 100)) {
        printf("Erro ao salvar a imagem.\n");
    } else {
        printf("Imagem convertida com sucesso!\n");
        printf("Dimensoes: %d x %d\n", largura, altura);
        printf("Threads utilizadas: %d\n", numero_threads);
        printf("Tempo de processamento: %.6f ms\n", tempo * 1000.0);
    }

    free(threads);
    free(dados);
    free(imagem_cinza);
    stbi_image_free(imagem);

    return 0;
}
