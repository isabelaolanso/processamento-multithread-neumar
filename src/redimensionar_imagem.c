#define STB_IMAGE_IMPLEMENTATION
#include "../include/stb_image.h"

#define STB_IMAGE_WRITE_IMPLEMENTATION
#include "../include/stb_image_write.h"

#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[])
{
    if (argc != 5)
    {
        printf("Uso: %s <imagem_entrada> <imagem_saida> <largura> <altura>\n", argv[0]);
        return 1;
    }

    const char *imagem_entrada = argv[1];
    const char *imagem_saida = argv[2];

    int nova_largura = atoi(argv[3]);
    int nova_altura = atoi(argv[4]);

    if (nova_largura <= 0 || nova_altura <= 0)
    {
        printf("Erro: largura e altura devem ser maiores que zero.\n");
        return 1;
    }

    int largura_original, altura_original, canais;

    unsigned char *imagem = stbi_load(
        imagem_entrada,
        &largura_original,
        &altura_original,
        &canais,
        3
    );

    if (imagem == NULL)
    {
        printf("Erro ao carregar a imagem.\n");
        return 1;
    }

    unsigned char *imagem_redimensionada =
        (unsigned char *)malloc(nova_largura * nova_altura * 3);

    if (imagem_redimensionada == NULL)
    {
        printf("Erro ao alocar memoria.\n");
        stbi_image_free(imagem);
        return 1;
    }

    for (int y = 0; y < nova_altura; y++)
    {
        for (int x = 0; x < nova_largura; x++)
        {
            int x_original = x * largura_original / nova_largura;
            int y_original = y * altura_original / nova_altura;

            int indice_original =
                (y_original * largura_original + x_original) * 3;

            int indice_novo =
                (y * nova_largura + x) * 3;

            imagem_redimensionada[indice_novo] =
                imagem[indice_original];

            imagem_redimensionada[indice_novo + 1] =
                imagem[indice_original + 1];

            imagem_redimensionada[indice_novo + 2] =
                imagem[indice_original + 2];
        }
    }

    int sucesso = stbi_write_jpg(
        imagem_saida,
        nova_largura,
        nova_altura,
        3,
        imagem_redimensionada,
        95
    );

    if (sucesso)
    {
        printf("Imagem redimensionada com sucesso!\n");
        printf("Original: %d x %d\n", largura_original, altura_original);
        printf("Nova: %d x %d\n", nova_largura, nova_altura);
        printf("Arquivo salvo: %s\n", imagem_saida);
    }
    else
    {
        printf("Erro ao salvar a imagem.\n");
    }

    free(imagem_redimensionada);
    stbi_image_free(imagem);

    return 0;
}