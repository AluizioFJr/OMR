# Correção de provas por OMR em MATLAB

O programa corrige folhas de 50 questões de múltipla escolha, com cinco alternativas por questão e até quatro tipos de prova. Ele retifica a foto pelos quatro marcadores de canto, mede o contraste local nas posições das bolhas e compara as marcas com as do gabarito fotografado.

## Executar os exemplos

Abra esta pasta no MATLAB com a Image Processing Toolbox e execute:

```matlab
corrigir_provas
```

O script lê os quatro gabaritos em `Gabaritos/` e corrige as cinco imagens em `Folhas_Resposta/`. Com `debugPlot = true`, as figuras mostram os marcadores, a retificação e a classificação das bolhas. A saída no console mostra os acertos, a nota e as questões em branco ou com múltiplas marcações.

## Usar suas fotos

1. Imprima `Output/folha_prova.png` e preencha uma folha de gabarito por tipo usado. Marque o tipo e exatamente uma alternativa por questão no gabarito.
2. Fotografe as folhas em cores, com o papel plano e os quatro marcadores dentro do enquadramento.
3. Em `corrigir_provas.m`, ajuste `arquivosGabaritos` e `arquivosProvas`. Configure `valoresQuestoes` com 50 valores, na ordem das questões. O padrão é 0,2 ponto por questão. Questões em branco ou com múltiplas marcas valem zero.

## Arquivos principais

- `corrigir_provas.m` importa gabaritos por imagem, valida as marcações e calcula a nota ponderada.
- `ler_folha_resposta_por_foto.m` detecta os quatro marcadores e aplica a transformação projetiva.
- `ler_folha_resposta_retificada.m` mede o contraste entre o interior de cada bolha e uma região próxima do papel e classifica as marcações nas posições conhecidas do modelo.

## Créditos

A folha, as imagens de exemplo e a rotina de retificação vêm do projeto de Ariane Chiminazzo e Matheus Salvi (IF69D, UTFPR, 2025.2). Esta adaptação acrescenta a leitura por posições fixas, o tratamento explícito de marcações múltiplas, a leitura dos gabaritos por imagem e a nota ponderada. Os arquivos em `Slides_e_Relatorio/` e `Resultados/` documentam o projeto original. [Repositório original](https://github.com/achmnzz/OMR)
