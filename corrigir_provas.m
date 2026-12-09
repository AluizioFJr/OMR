% Configure as listas de imagens e os pesos, depois execute este script.
% As imagens dos gabaritos usam o mesmo modelo das folhas dos alunos.
pastaProjeto = fileparts(mfilename('fullpath'));
arquivosGabaritos = {
    fullfile(pastaProjeto, 'Gabaritos', 'gabarito_A.png')
    fullfile(pastaProjeto, 'Gabaritos', 'gabarito_B.png')
    fullfile(pastaProjeto, 'Gabaritos', 'gabarito_C.png')
    fullfile(pastaProjeto, 'Gabaritos', 'gabarito_D.png')
};
arquivosProvas = {
    fullfile(pastaProjeto, 'Folhas_Resposta', 'fr1.png')
    fullfile(pastaProjeto, 'Folhas_Resposta', 'fr2.png')
    fullfile(pastaProjeto, 'Folhas_Resposta', 'fr3.png')
    fullfile(pastaProjeto, 'Folhas_Resposta', 'fr4.png')
    fullfile(pastaProjeto, 'Folhas_Resposta', 'fr5.png')
    fullfile(pastaProjeto, 'Folhas_Resposta', 'fr6.jpg')
};

% Valor, em pontos, das questões 1 a 50. Edite o vetor para pesos diferentes.
valoresQuestoes = 0.2 * ones(1, 50);
debugPlot = true;

validateattributes(valoresQuestoes, {'numeric'}, ...
    {'real', 'finite', 'nonnegative', 'vector', 'numel', 50});
valoresQuestoes = valoresQuestoes(:)';
notaMaxima = sum(valoresQuestoes);
if ~isfinite(notaMaxima) || notaMaxima <= 0
    error('A soma dos valores das questões deve ser positiva e finita.');
end

% Cada gabarito precisa de uma única marca por questão e de um tipo válido.
gabaritos = struct();
for i = 1:numel(arquivosGabaritos)
    arquivo = arquivosGabaritos{i};
    leitura = ler_folha_resposta_por_foto(arquivo, false);
    tipo = leitura.tipoProva;

    if isempty(tipo)
        error('Marque exatamente um tipo de prova no gabarito: %s', arquivo);
    end
    if isfield(gabaritos, tipo)
        error('Já foi informado um gabarito para o tipo %s.', tipo);
    end
    invalidas = find(leitura.respostas <= 0);
    if ~isempty(invalidas)
        error('Gabarito %s com questões em branco ou múltiplas: %s', ...
            arquivo, mat2str(invalidas));
    end
    gabaritos.(tipo) = leitura.respostas;
end

for i = 1:numel(arquivosProvas)
    arquivo = arquivosProvas{i};
    [~, nome, extensao] = fileparts(arquivo);
    leitura = ler_folha_resposta_por_foto(arquivo, debugPlot);
    tipo = leitura.tipoProva;

    if isempty(tipo)
        fprintf('%s%s: marque exatamente um tipo de prova.\n', nome, extensao);
        continue;
    end
    if ~isfield(gabaritos, tipo)
        fprintf('%s%s: falta o gabarito para o tipo %s.\n', nome, extensao, tipo);
        continue;
    end

    acertos = leitura.respostas == gabaritos.(tipo);
    nota = sum(valoresQuestoes(acertos));
    fprintf('%s%s | Tipo %s | Acertos %d/50 | Nota %.2f/%.2f\n', ...
        nome, extensao, tipo, nnz(acertos), nota, notaMaxima);
    fprintf('  Em branco: %s | Múltiplas: %s\n', ...
        mat2str(find(leitura.respostas == 0)), mat2str(find(leitura.respostas == -1)));
end
