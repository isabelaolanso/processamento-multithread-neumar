
#include <stdio.h>
#include <stdlib.h>
#include <windows.h>

#define STB_IMAGE_IMPLEMENTATION
#include "../include/stb_image.h"

#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "../include/stb_image_write.h"

int main(int argc, char *argv[]) {

    if (argc < 3) {
        printf("Uso: %s <imagem_entrada> <imagem_saida>\n", argv[0]);
        return 1;
    }

    int largura, altura, canais;

    // Carrega a imagem
    unsigned char *imagem = stbi_load(argv[1], &largura, &altura, &canais, 3);

    if (imagem == NULL) {
        printf("Erro ao carregar a imagem.\n");
        return 1;
    }

    // Como carregamos a imagem com 3 canais, teremos RGB
    canais = 3;

    // Aloca memória para a imagem em escala de cinza
    unsigned char *imagem_cinza = malloc(largura * altura * canais);

    if (imagem_cinza == NULL) {
        printf("Erro ao alocar memoria.\n");
        stbi_image_free(imagem);
        return 1;
    }

    LARGE_INTEGER frequencia, inicio, fim;

    QueryPerformanceFrequency(&frequencia);
    QueryPerformanceCounter(&inicio);

    // Processamento sequencial
    for (int i = 0; i < largura * altura; i++) {

        unsigned char R = imagem[i * 3];
        unsigned char G = imagem[i * 3 + 1];
        unsigned char B = imagem[i * 3 + 2];

        unsigned char cinza = (unsigned char)(
            0.299 * R +
            0.587 * G +
            0.114 * B
        );

        imagem_cinza[i * 3]     = cinza;
        imagem_cinza[i * 3 + 1] = cinza;
        imagem_cinza[i * 3 + 2] = cinza;
    }

    QueryPerformanceCounter(&fim);

    double tempo = (double)(fim.QuadPart - inicio.QuadPart)
                   / frequencia.QuadPart;

    // Salva a imagem resultante
    if (!stbi_write_jpg(argv[2], largura, altura, 3, imagem_cinza, 100)) {
        printf("Erro ao salvar a imagem.\n");
    } else {
        printf("Imagem convertida com sucesso!\n");
        printf("Dimensoes: %d x %d\n", largura, altura);
        printf("Tempo de processamento: %.6f ms\n", tempo * 1000.0);
    }

    // Libera memoria
    stbi_image_free(imagem);
    free(imagem_cinza);

    return 0;
}
