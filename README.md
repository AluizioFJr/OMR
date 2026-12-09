# Reconhecimento Óptico de Marcas (OMR)

Projeto desenvolvido para a disciplina de Processamento Digital de Imagens da Universidade Tecnológica Federal do Paraná (UTFPR) — 2026/2.

**Autor:** Aluizio Ferreira Junior

## 1. Descrição

O projeto consiste na implementação, em MATLAB, de um algoritmo de reconhecimento óptico de marcas (Optical Mark Recognition — OMR), aplicado à correção automática de provas de múltipla escolha.

O sistema utiliza fotografias de folhas de respostas e gabaritos, realizando a detecção dos marcadores de referência, a correção de perspectiva, o reconhecimento das alternativas preenchidas e o cálculo automático das notas.

O modelo utilizado contém 50 questões, cinco alternativas por questão e quatro tipos de prova (A, B, C e D).

## 2. Requisitos

- MATLAB;
- Image Processing Toolbox.

## 3. Instruções para execução

1. Faça o download ou clone este repositório.
2. Abra o MATLAB.
3. Defina a pasta principal do projeto como diretório de trabalho (Current Folder).
4. Mantenha a estrutura original de pastas e arquivos do projeto.
5. Execute o script `corrigir_provas.m`, pressionando o botão Run ou digitando o seguinte comando na Command Window:

   ```matlab
   corrigir_provas
   ```

As imagens de exemplo disponibilizadas no repositório permitem testar o algoritmo sem a necessidade de gerar novas folhas ou fotografias.

## 4. Visualização dos resultados

Para visualizar as etapas intermediárias do processamento, mantenha a seguinte configuração no script `corrigir_provas.m`:

```matlab
debugPlot = true; *
```

* Alguns debugs intermediários mais específicos deixei comentados no código.

Durante a execução, são apresentadas figuras contendo resultados do processamento, como:

- Detecção dos marcadores de referência;
- Retificação da folha de respostas;
- Localização e classificação das marcações.

Na visualização das bolhas, as cores possuem os seguintes significados:

- Azul: bolha não preenchida;
- Verde: marcação única válida;
- Laranja: múltiplas marcações na mesma questão.

A cor verde indica uma marcação válida, não necessariamente uma resposta correta em relação ao gabarito.

Os resultados finais são apresentados na Command Window do MATLAB, incluindo o tipo de prova identificado, a quantidade de acertos, a nota calculada e as questões em branco ou com múltiplas marcações.

Para executar a correção sem as visualizações intermediárias, altere a configuração para:

```matlab
debugPlot = false;
```

## 5. Testes com novas fotografias

Para testar outras folhas de respostas:

1. Utilize o modelo de folha disponibilizado no projeto.
2. Preencha as alternativas desejadas e marque o tipo de prova.
3. Fotografe a folha, garantindo que os quatro marcadores de referência estejam visíveis.
4. Adicione a fotografia à pasta `Folhas_Resposta`.
5. Certifique-se de que existe um gabarito correspondente ao tipo de prova na pasta `Gabaritos`.
6. Execute novamente o script `corrigir_provas.m`.

Recomenda-se utilizar fotografias nítidas, com iluminação adequada e sem obstrução dos marcadores.

O algoritmo permite testar variações de posição, escala, orientação, perspectiva e iluminação, desde que as condições da fotografia possibilitem a identificação dos marcadores e das bolhas.

## 6. Principais arquivos

| Arquivo | Descrição |
|---|---|
| `corrigir_provas.m` | Script principal, responsável pela leitura dos gabaritos, processamento das folhas e cálculo das notas. |
| `ler_folha_resposta_por_foto.m` | Pré-processamento, segmentação, identificação dos marcadores e retificação da fotografia. |
| `ler_folha_resposta_retificada.m` | Localização das bolhas, reconhecimento das marcações e classificação das respostas. |
| `Folhas_Resposta/` | Fotografias das folhas de respostas utilizadas nos testes. |
| `Gabaritos/` | Imagens dos gabaritos utilizados na correção. |

O relatório e os slides da apresentação também estão disponibilizados no repositório.

## 7. Referência

A implementação foi desenvolvida a partir da adaptação do projeto OMR de Ariane Chiminazzo e Matheus Salvi:

https://github.com/achmnzz/OMR

As principais adaptações incluem a segmentação por contraste local, o aprimoramento da seleção dos marcadores, a localização das bolhas por coordenadas fixas, o reconhecimento por contraste local, o tratamento de múltiplas marcações e a correção automática por gabaritos com notas ponderadas.
